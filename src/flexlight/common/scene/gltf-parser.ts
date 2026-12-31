"use strict";

import { cross, normalize, Vector, vector_difference } from "../lib/math";
import { Material } from "./material";
import { ObjectPrototype } from "./parser";
import { Parser } from "./parser";

// Basic GLTF type definitions
interface GltfNode {
    mesh?: number;
    children?: number[];
    name?: string;
    matrix?: number[];
    translation?: [number, number, number];
    rotation?: [number, number, number, number];
    scale?: [number, number, number];
}

interface Gltf {
    extensionsUsed?: string[];
    extensionsRequired?: string[];
    scene?: number;
    scenes?: { nodes?: number[] }[];
    nodes?: GltfNode[];
    meshes: { primitives: GltfPrimitive[]; name?: string }[];
    materials?: {
        name?: string;
        pbrMetallicRoughness?: {
            baseColorFactor?: [number, number, number, number];
            metallicFactor?: number;
            roughnessFactor?: number;
        };
        emissiveFactor?: [number, number, number];
        extensions?: {
            KHR_materials_specular?: { specularFactor?: number; specularColorFactor?: [number, number, number] };
            KHR_materials_anisotropy?: { anisotropyStrength?: number; anisotropyRotation?: number };
            KHR_materials_dispersion?: { dispersion?: number };
        };
    }[];
    accessors: {
        bufferView?: number;
        byteOffset?: number;
        componentType: number;
        normalized?: boolean;
        count: number;
        type: "SCALAR" | "VEC2" | "VEC3" | "VEC4";
        sparse?: {
            count: number;
            indices: { bufferView: number; byteOffset?: number; componentType: number };
            values: { bufferView: number; byteOffset?: number };
        };
    }[];
    bufferViews?: {
        buffer: number;
        byteOffset?: number;
        byteLength: number;
        byteStride?: number;
    }[];
    buffers?: { uri: string; byteLength: number }[];
}

interface GltfPrimitive {
    attributes: {
        POSITION?: number;
        NORMAL?: number;
        TEXCOORD_0?: number;
    };
    indices?: number;
    material?: number;
    mode?: number;
}

const COMPONENT_ARRAYS = {
    5120: Int8Array, // BYTE
    5121: Uint8Array, // UNSIGNED_BYTE
    5122: Int16Array, // SHORT
    5123: Uint16Array, // UNSIGNED_SHORT
    5125: Uint32Array, // UNSIGNED_INT
    5126: Float32Array // FLOAT
};

const COMPONENT_COUNTS = { "SCALAR": 1, "VEC2": 2, "VEC3": 3, "VEC4": 4 };

const SUPPORTED_EXTENSIONS = new Set([
    "KHR_materials_specular",
    "KHR_materials_anisotropy",
    "KHR_materials_dispersion"
]);

const getAccessorData = (gltf: Gltf, accessorIndex: number, buffers: ArrayBuffer[]): Float32Array | Uint32Array | Uint16Array | Int16Array | Uint8Array | Int8Array => {
    const accessor = gltf.accessors[accessorIndex];
    if (!accessor) {
        throw new Error(`Accessor with index ${accessorIndex} not found.`);
    }
    const ComponentArray = COMPONENT_ARRAYS[accessor.componentType as keyof typeof COMPONENT_ARRAYS];
    if (!ComponentArray) throw new Error(`Unsupported componentType: ${accessor.componentType}`);
    const componentCount = COMPONENT_COUNTS[accessor.type];
    if (!componentCount) throw new Error(`Unsupported type: ${accessor.type}`);
    const count = accessor.count;
    const length = count * componentCount;

    let raw: Float32Array | Uint32Array | Uint16Array | Int16Array | Uint8Array | Int8Array;
    if (accessor.bufferView === undefined) {
        // glTF 2.0 §3.6.2.1: accessors without a bufferView are zero-initialized
        raw = new ComponentArray(length);
    } else {
        const bufferView = gltf.bufferViews?.[accessor.bufferView];
        if (!bufferView) {
            throw new Error(`BufferView with index ${accessor.bufferView} not found.`);
        }
        let buffer = buffers[bufferView.buffer];
        if (!buffer) {
            throw new Error(`Buffer with index ${bufferView.buffer} not found.`);
        }
        let byteOffset = (bufferView.byteOffset || 0) + (accessor.byteOffset || 0);
        const componentSize = ComponentArray.BYTES_PER_ELEMENT;
        // Interleaved attributes: copy each element out of its stride, so the views below read them packed
        if (bufferView.byteStride && bufferView.byteStride !== componentSize * componentCount) {
            const packed = new Uint8Array(length * componentSize);
            for (let i = 0; i < count; i++) packed.set(new Uint8Array(buffer, byteOffset + i * bufferView.byteStride, componentSize * componentCount), i * componentSize * componentCount);
            buffer = packed.buffer, byteOffset = 0;
        }
        raw = new ComponentArray(buffer, byteOffset, length);
    }
    if (accessor.sparse) {
        // glTF 2.0 §3.6.2.3: apply sparse index/value overrides onto a private copy
        const { count: sCount, indices: sIdx, values: sVal } = accessor.sparse;
        const idxBv = gltf.bufferViews?.[sIdx.bufferView], valBv = gltf.bufferViews?.[sVal.bufferView];
        const idxBuf = idxBv ? buffers[idxBv.buffer] : undefined, valBuf = valBv ? buffers[valBv.buffer] : undefined;
        const IdxArray = sIdx.componentType === 5121 ? Uint8Array : sIdx.componentType === 5123 ? Uint16Array : sIdx.componentType === 5125 ? Uint32Array : undefined;
        if (!idxBv || !valBv || !idxBuf || !valBuf || !IdxArray) throw new Error(`Invalid sparse accessor at index ${accessorIndex}.`);
        if (accessor.bufferView !== undefined) raw = raw.slice();
        const idxData = new IdxArray(idxBuf, (idxBv.byteOffset || 0) + (sIdx.byteOffset || 0), sCount);
        const valData = new ComponentArray(valBuf, (valBv.byteOffset || 0) + (sVal.byteOffset || 0), sCount * componentCount);
        for (let i = 0; i < sCount; i++) {
            const dst = idxData[i]! * componentCount, src = i * componentCount;
            for (let c = 0; c < componentCount; c++) raw[dst + c] = valData[src + c]!;
        }
    }
    if (!accessor.normalized) return raw;
    // glTF 2.0 §3.6.2.2: normalize integer components to [0, 1] or [-1, 1]
    const scale =
        accessor.componentType === 5120 ? 1 / 127 :
        accessor.componentType === 5121 ? 1 / 255 :
        accessor.componentType === 5122 ? 1 / 32767 :
        accessor.componentType === 5123 ? 1 / 65535 : 0;
    if (!scale) return raw;
    const normalized = new Float32Array(length);
    for (let i = 0; i < length; i++) normalized[i] = Math.max(raw[i]! * scale, -1);
    return normalized;
}


type Mat4 = [number, number, number, number, number, number, number, number, number, number, number, number, number, number, number, number];
const IDENTITY_MAT4: Mat4 = [1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1];

// Column-major 4x4 matrix product a * b (glTF 2.0 §3.7.3.1)
const mulMat4 = (a: Mat4, b: Mat4): Mat4 => {
    const out = new Array<number>(16) as Mat4;
    for (let c = 0; c < 4; c++) {
        const b0 = b[c * 4]!, b1 = b[c * 4 + 1]!, b2 = b[c * 4 + 2]!, b3 = b[c * 4 + 3]!;
        for (let r = 0; r < 4; r++) out[c * 4 + r] = a[r]! * b0 + a[4 + r]! * b1 + a[8 + r]! * b2 + a[12 + r]! * b3;
    }
    return out;
};

// Local 4x4 column-major transform of a glTF node: matrix or T * R * S
const nodeLocalMatrix = (node: GltfNode): Mat4 => {
    if (node.matrix && node.matrix.length === 16) return node.matrix.slice(0, 16) as Mat4;
    const [tx, ty, tz] = node.translation ?? [0, 0, 0];
    const [sx, sy, sz] = node.scale ?? [1, 1, 1];
    let [qx, qy, qz, qw] = node.rotation ?? [0, 0, 0, 1];
    const ql = Math.hypot(qx, qy, qz, qw);
    if (ql > 0) qx /= ql, qy /= ql, qz /= ql, qw /= ql; else qx = 0, qy = 0, qz = 0, qw = 1;
    const xx = qx * qx, yy = qy * qy, zz = qz * qz, xy = qx * qy, xz = qx * qz, yz = qy * qz, xw = qx * qw, yw = qy * qw, zw = qz * qw;
    return [
        (1 - 2 * (yy + zz)) * sx, 2 * (xy + zw) * sx, 2 * (xz - yw) * sx, 0,
        2 * (xy - zw) * sy, (1 - 2 * (xx + zz)) * sy, 2 * (yz + xw) * sy, 0,
        2 * (xz + yw) * sz, 2 * (yz - xw) * sz, (1 - 2 * (xx + yy)) * sz, 0,
        tx, ty, tz, 1
    ];
};

// Determinant and inverse-transpose of the upper-left 3x3 (column-major)
const normalMatrix = (m: Mat4): { det: number; invT: number[] } => {
    const a00 = m[0], a10 = m[1], a20 = m[2], a01 = m[4], a11 = m[5], a21 = m[6], a02 = m[8], a12 = m[9], a22 = m[10];
    const c00 = a11 * a22 - a21 * a12, c10 = a21 * a02 - a01 * a22, c20 = a01 * a12 - a11 * a02;
    const c01 = a20 * a12 - a10 * a22, c11 = a00 * a22 - a20 * a02, c21 = a10 * a02 - a00 * a12;
    const c02 = a10 * a21 - a20 * a11, c12 = a20 * a01 - a00 * a21, c22 = a00 * a11 - a10 * a01;
    const det = a00 * c00 + a10 * c10 + a20 * c20;
    if (Math.abs(det) < 1e-18) return { det, invT: [a00, a10, a20, a01, a11, a21, a02, a12, a22] };
    const inv = 1 / det;
    return { det, invT: [c00 * inv, c10 * inv, c20 * inv, c01 * inv, c11 * inv, c21 * inv, c02 * inv, c12 * inv, c22 * inv] };
};

export class GltfParser extends Parser {
    // Create object from .gltf file
    static async *parse(path: string): AsyncGenerator<ObjectPrototype> {
        console.log("Fetching GLTF file:", path);
        const gltfUrl = new URL(path, window.location.href);
        const gltfResponse = await fetch(gltfUrl);
        const gltf = await gltfResponse.json() as Gltf;
        console.log("Parsed GLTF JSON:", gltf);
        // glTF 2.0 §3.10.2: reject assets requiring extensions this loader does not support
        const unsupported = [...new Set((gltf.extensionsRequired ?? []).filter((ext) => !SUPPORTED_EXTENSIONS.has(ext)))];
        if (unsupported.length > 0) {
            throw new Error(`Unsupported required glTF extension(s): ${unsupported.join(", ")}`);
        }


        console.log("Loading buffers...");
        const buffers: ArrayBuffer[] = await Promise.all((gltf.buffers ?? []).map(async (bufferInfo, i) => {
            const bufferUrl = new URL(bufferInfo.uri, gltfUrl.href);
            console.log(`Fetching buffer ${i}:`, bufferUrl.href);
            const bufferResponse = await fetch(bufferUrl);
            const arrayBuffer = await bufferResponse.arrayBuffer();
            console.log(`Buffer ${i} loaded, size:`, arrayBuffer.byteLength);
            return arrayBuffer;
        }));
        console.log("All buffers loaded.");

        console.log("Parsing materials...");
        const materials: Material[] = (gltf.materials || []).map((mat, i) => {
            console.log(`Parsing material ${i}:`, mat);
            const material = new Material();
            if (mat.pbrMetallicRoughness?.baseColorFactor) {
                material.color = new Vector(...mat.pbrMetallicRoughness.baseColorFactor.slice(0, 3) as [number, number, number]);
            }
            if (mat.emissiveFactor) {
                material.emissive = new Vector(...mat.emissiveFactor);
            }
            // glTF 2.0 §5.22: omitted metallicFactor and roughnessFactor default to 1.0
            material.metallic = mat.pbrMetallicRoughness?.metallicFactor ?? 1;
            material.roughness = mat.pbrMetallicRoughness?.roughnessFactor ?? 1;
            // The dielectric's reflectance at normal incidence scaled and tinted, as Blender maps the extension onto
            // its Specular IOR Level, twice which the factor is, and Specular Tint
            const specular = mat.extensions?.KHR_materials_specular;
            if (specular?.specularFactor !== undefined) material.specularLevel = specular.specularFactor;
            if (specular?.specularColorFactor) material.specularTint = new Vector(...specular.specularColorFactor);
            // The extension's roughness along the UV map's tangent, mix(alpha, 1, strength^2), and alpha across it, as
            // Blender's aspect about the roughness of their geometric mean, turned counterclockwise by its rotation;
            // floor alpha across the tangent at 1e-6 * along so roughness=0 with strength>0 keeps its anisotropy
            const anisotropy = mat.extensions?.KHR_materials_anisotropy, strength = anisotropy?.anisotropyStrength ?? 0;
            if (strength > 0) {
                const r2 = material.roughness ** 2, along = r2 + (1 - r2) * strength ** 2, alpha = Math.max(r2, 1e-6 * along);
                material.roughness = (alpha * along) ** 0.25;
                material.anisotropy = (1 - alpha / along) / 0.9;
                material.anisotropicRotation = (anisotropy?.anisotropyRotation ?? 0) / (2 * Math.PI);
                material.tangentSource = "uv";
            }
            // The extension's dispersion is 20 / V, Blender's 1 / V
            // => dispersion = extension's dispersion / 20
            const dispersion = mat.extensions?.KHR_materials_dispersion?.dispersion;
            if (dispersion !== undefined) material.dispersion = dispersion / 20;
            console.log(`Created material ${i}:`, material);
            return material;
        });
        console.log("All materials parsed.");

        // Walk the selected scene (glTF 2.0 §3.7.1) and bake parent * local world transforms into static geometry
        const nodes = gltf.nodes ?? [];
        const selectedScene = gltf.scenes && gltf.scenes.length > 0 ? gltf.scenes[gltf.scene ?? 0] : undefined;
        let roots: number[];
        if (selectedScene) {
            roots = selectedScene.nodes ?? [];
        } else {
            const childSet = new Set<number>();
            for (const n of nodes) for (const c of n.children ?? []) childSet.add(c);
            roots = nodes.map((_, idx) => idx).filter((idx) => !childSet.has(idx));
        }
        const resolved: { nodeIndex: number; node: GltfNode; world: Mat4 }[] = [];
        const visiting = new Set<number>();
        const walk = (nodeIndex: number, parentWorld: Mat4) => {
            const node = nodes[nodeIndex];
            if (!node || visiting.has(nodeIndex)) return;
            visiting.add(nodeIndex);
            const world = mulMat4(parentWorld, nodeLocalMatrix(node));
            if (node.mesh !== undefined) resolved.push({ nodeIndex, node, world });
            for (const child of node.children ?? []) walk(child, world);
            visiting.delete(nodeIndex);
        };
        for (const root of roots) walk(root, IDENTITY_MAT4);

        for (const { nodeIndex: i, node, world } of resolved) {
            console.log(`Processing node ${i}:`, node);
            const mesh = gltf.meshes[node.mesh!];
            if (!mesh) {
                console.log(`Mesh ${node.mesh} not found for node ${i}, skipping.`);
                continue;
            }
            console.log(`Processing mesh ${node.mesh} for node ${i}:`, mesh);
            const { det, invT } = normalMatrix(world);
            const flip = det < 0;
            const xformPos = (src: Float32Array, idx: number): [number, number, number] => {
                const x = src[idx * 3]!, y = src[idx * 3 + 1]!, z = src[idx * 3 + 2]!;
                return [
                    world[0] * x + world[4] * y + world[8] * z + world[12],
                    world[1] * x + world[5] * y + world[9] * z + world[13],
                    world[2] * x + world[6] * y + world[10] * z + world[14]
                ];
            };
            const xformNorm = (src: Float32Array, idx: number): [number, number, number] => {
                const x = src[idx * 3]!, y = src[idx * 3 + 1]!, z = src[idx * 3 + 2]!;
                const nx = invT[0]! * x + invT[3]! * y + invT[6]! * z;
                const ny = invT[1]! * x + invT[4]! * y + invT[7]! * z;
                const nz = invT[2]! * x + invT[5]! * y + invT[8]! * z;
                const len = Math.hypot(nx, ny, nz);
                return len > 0 ? [nx / len, ny / len, nz / len] : [0, 0, 1];
            };

            for (const [j, primitive] of mesh.primitives.entries()) {
                console.log(`Processing primitive ${j} of mesh ${node.mesh}:`, primitive);
                if (primitive.mode !== undefined && primitive.mode !== 4) { // 4 is TRIANGLES
                    console.warn(`Unsupported primitive mode: ${primitive.mode}, skipping primitive.`);
                    continue;
                }

                const attributes = primitive.attributes;
                if (attributes.POSITION === undefined) {
                    console.warn("Primitive has no POSITION attribute, skipping.");
                    continue;
                }
                
                console.log("Getting position data...");
                const positionsAccessor = gltf.accessors[attributes.POSITION];
                if (!positionsAccessor) {
                    console.warn("Position accessor not found, skipping.");
                    continue;
                }

                const positions = getAccessorData(gltf, attributes.POSITION, buffers) as Float32Array;
                console.log("Got position data, count:", positionsAccessor.count);

                let normals: Float32Array | undefined;
                if (attributes.NORMAL !== undefined) {
                    console.log("Getting normal data...");
                    normals = getAccessorData(gltf, attributes.NORMAL, buffers) as Float32Array;
                    console.log("Got normal data.");
                }
                
                let uvs: Float32Array | undefined;
                if (attributes.TEXCOORD_0 !== undefined) {
                    console.log("Getting UV data...");
                    uvs = getAccessorData(gltf, attributes.TEXCOORD_0, buffers) as Float32Array;
                    console.log("Got UV data.");
                }

                let indices: ReturnType<typeof getAccessorData> | undefined;
                if (primitive.indices !== undefined) {
                    console.log("Getting indices data...");
                    indices = getAccessorData(gltf, primitive.indices, buffers);
                    console.log("Got indices data, length:", indices.length);
                }
                
                const triangles: number[] = [];
                console.log("Generating triangles...");

                // Vertices in their own order where there are no indices
                for (let i = 0; i < (indices ? indices.length : positionsAccessor.count); i += 3) {
                    const i0 = indices ? indices[i] : i;
                    const i1 = indices ? indices[i+1] : i + 1;
                    const i2 = indices ? indices[i+2] : i + 2;

                    if (i0 === undefined || i1 === undefined || i2 === undefined) {
                        console.warn("Incomplete triangle in indices array");
                        continue;
                    }

                    const a = i0, b = flip ? i2 : i1, c = flip ? i1 : i2;
                    const p0 = xformPos(positions, a);
                    const p1 = xformPos(positions, b);
                    const p2 = xformPos(positions, c);

                    triangles.push(...p0, ...p1, ...p2);

                    if (normals) {
                        triangles.push(...xformNorm(normals, a), ...xformNorm(normals, b), ...xformNorm(normals, c));
                    } else {
                        const v0 = new Vector<3>(...p0);
                        const v1 = new Vector<3>(...p1);
                        const v2 = new Vector<3>(...p2);
                        const normal = normalize(cross(vector_difference(v1, v0), vector_difference(v2, v0)));
                        triangles.push(...normal, ...normal, ...normal);
                    }
                    if (uvs) {
                        triangles.push(...uvs.subarray(a * 2, a * 2 + 2));
                        triangles.push(...uvs.subarray(b * 2, b * 2 + 2));
                        triangles.push(...uvs.subarray(c * 2, c * 2 + 2));
                    } else {
                        triangles.push(0,0, 0,0, 0,0);
                    }
                }

                let material: Material;
                if (primitive.material !== undefined && materials[primitive.material]) {
                    material = materials[primitive.material]!;
                    console.log(`Assigned material ${primitive.material} to primitive.`);
                } else {
                    // glTF 2.0 §3.7.2 / §5.22: default material has metallicFactor 1.0 and roughnessFactor 1.0
                    material = new Material(undefined, undefined, 1, 1);
                    console.log("Assigned default material to primitive.");
                }
                const label = mesh.name ?? node.name ?? `mesh_${node.mesh}_primitive`;
                
                console.log(`Generated ${triangles.length / 24} triangles for primitive. Label: ${label}`);

                if (triangles.length > 0) {
                    console.log("Yielding object prototype.");
                    yield { triangles, material, label };
                }
            }
        }
        console.log("Finished parsing all nodes.");
    }
}