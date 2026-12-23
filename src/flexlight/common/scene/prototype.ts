"use strict";

import { BufferManager } from "../buffer/buffer-manager";
import { TypedArrayView } from "../buffer/typed-array-view";
import { Bounding, BVHArrays } from "./bvh";
import { TriangleBVH } from "./triangle-bvh";
import { Material } from "./material";
import { Vector } from "../lib/math";
import { ObjectPrototype } from "./parser";
import { ObjParser } from "./obj-parser";
import { GltfParser } from "./gltf-parser";
// import { Float16Array } from "../buffer/float-16-array";

export const TRIANGLE_SIZE = 24;
// Share of its area a mesh's area vectors may add up to where it counts as closed: 0 of a closed one, 0.02 of a head with holes at its eyes, 1 of a plane
const OPEN_SHARE = 0.1;

export class Prototype {
    // Buffer managers

    // Triangle data: V V V N N N UV UV UV
    private static _triangleManager = new BufferManager(Float16Array);
    static get triangleManager () { return this._triangleManager; }
    // BVH structure: 0|1 B|T B|T B|T
    private static _BVHManager = new BufferManager(Uint32Array);
    static get BVHManager () { return this._BVHManager; }
    // Bounding vertices: Bx By Bz
    private static _boundingVertexManager = new BufferManager(Float16Array);
    static get boundingVertexManager () { return this._boundingVertexManager; }

    // Default material
    static readonly DEFAULT_MATERIAL = new Material();

    // Buffers
    readonly triangles: TypedArrayView<Float16Array<ArrayBuffer>>;
    readonly bvh: TypedArrayView<Uint32Array<ArrayBuffer>>;
    readonly boundingVertices: TypedArrayView<Float16Array<ArrayBuffer>>;
    readonly bounding: Bounding;
    // Whether the mesh encloses a volume, whose glass absorbs all the way through it, not a pane built as one plane
    readonly closed: boolean;
    readonly material: Material;
    readonly label: string;
    // Construct using arrays
    constructor(
        triangles: Float16Array<ArrayBuffer> | Array<number>,
        bvh: Uint32Array<ArrayBuffer> | Array<number>,
        boundingVertices: Float16Array<ArrayBuffer> | Array<number>,
        bounding: Bounding,
        material: Material,
        label: string
    ) {
        this.triangles = Prototype._triangleManager.allocateArray(triangles);
        this.bvh = Prototype._BVHManager.allocateArray(bvh);
        this.boundingVertices = Prototype._boundingVertexManager.allocateArray(boundingVertices);
        this.bounding = bounding;
        this.closed = Prototype.isClosed(triangles);
        this.material = material;
        this.label = label;
    }


    // The integral of the outward normal over a closed surface is 0, so its triangles' area vectors add up to nothing; those of
    // a tube open at both ends too, which counts as closed
    private static isClosed(triangles: Float16Array<ArrayBuffer> | Array<number>): boolean {
        let sumX = 0, sumY = 0, sumZ = 0, area = 0;
        for (let i = 0; i < triangles.length; i += TRIANGLE_SIZE) {
            const ax = triangles[i + 3]! - triangles[i]!, ay = triangles[i + 4]! - triangles[i + 1]!, az = triangles[i + 5]! - triangles[i + 2]!;
            const bx = triangles[i + 6]! - triangles[i]!, by = triangles[i + 7]! - triangles[i + 1]!, bz = triangles[i + 8]! - triangles[i + 2]!;
            const x = ay * bz - az * by, y = az * bx - ax * bz, z = ax * by - ay * bx;
            sumX += x; sumY += y; sumZ += z;
            area += Math.sqrt(x * x + y * y + z * z);
        }
        return Math.hypot(sumX, sumY, sumZ) < OPEN_SHARE * area;
    }

    static async fromTriangleArray(objectPrototype: ObjectPrototype) {
        const bvh: TriangleBVH = TriangleBVH.fromPrototypeArray(objectPrototype.triangles);
        // if (name) console.log("BVH", name, bvh);
        const bounding = { min: new Vector<3>(bvh.root.bounding.min.x, bvh.root.bounding.min.y, bvh.root.bounding.min.z), max: new Vector<3>(bvh.root.bounding.max.x, bvh.root.bounding.max.y, bvh.root.bounding.max.z) };
        const bvhArrays: BVHArrays = bvh.toArrays();

        // console.log("Object prototype material", objectPrototype.material);
        // if (name) console.log("BVH Arrays", name, bvhArrays);
        return new Prototype(objectPrototype.triangles, bvhArrays.bvh, bvhArrays.boundingVertices, bounding, objectPrototype.material, objectPrototype.label);
    }

    // Construct from GLTF file
    static async *fromGltf(gltfPath: string): AsyncGenerator<Prototype> {
        // Parse GLTF file
        const prototypeArrayGenerator: AsyncGenerator<ObjectPrototype> = GltfParser.parse(gltfPath);
        // Construct prototype
        for await (const prototypeArray of prototypeArrayGenerator) {
            console.log("Object triangle count:", prototypeArray.triangles.length / TRIANGLE_SIZE);
            console.log("Object prototype material", prototypeArray.material);
            yield Prototype.fromTriangleArray(prototypeArray);
        }
    }

    // Construct from OBJ file, whose v grows up the image as the format has it, or down with vDown
    static async *fromObj(objPath: string, mtlPath: string | undefined = undefined, vDown: boolean = false): AsyncGenerator<Prototype> {
        let materials: Map<string, Material> = new Map();
        if (mtlPath) materials = await ObjParser.loadMaterials(mtlPath);
        console.log("Materials", materials);
        // Parse OBJ file
        const prototypeArrayGenerator: AsyncGenerator<ObjectPrototype> = ObjParser.parse(objPath, materials, true, vDown);
        console.log("Prototype array generator", prototypeArrayGenerator);
        // Construct prototype
        for await (const prototypeArray of prototypeArrayGenerator) {
            console.log("Object triangle count:", prototypeArray.triangles.length / TRIANGLE_SIZE);
            console.log("Object prototype material", prototypeArray.material);
            yield Prototype.fromTriangleArray(prototypeArray);
        }
    }

    static async fromObjStatic(objPath: string, mtlPath: string | undefined = undefined, vDown: boolean = false): Promise<Prototype> {
        let materials: Map<string, Material> = new Map();
        if (mtlPath) materials = await ObjParser.loadMaterials(mtlPath);
        // Accumulate triangles
        let triangles: Array<number> = [];
        // Parse OBJ file
        const objectPrototypeGenerator: AsyncGenerator<ObjectPrototype> = ObjParser.parse(objPath, materials, false, vDown);
        for await (const objectPrototype of objectPrototypeGenerator) {
            const oldLength = triangles.length;
            triangles.length += objectPrototype.triangles.length;
            for (let i = 0; i < objectPrototype.triangles.length; i++) triangles[oldLength + i] = objectPrototype.triangles[i]!;
        }
        
        console.log("Triangle count:", triangles.length / TRIANGLE_SIZE);
        // Construct prototype does not support imported materials as only one material per instance is supported
        return Prototype.fromTriangleArray({ triangles, material: new Material(), label: objPath });
    }

    destroy() {
        // Free all buffers
        Prototype._triangleManager.freeArray(this.triangles);
        Prototype._BVHManager.freeArray(this.bvh);
        Prototype._boundingVertexManager.freeArray(this.boundingVertices);
    }
}