"use strict";

import { BVH, BVHArrays, BVHLeaf, BVHNode, Bounding } from "./bvh";
import { BIAS_32, POW32M1, POW32M2, Vector, matrix_vector_mul, transpose, vector_add } from "../lib/math";
import { Instance } from "./instance";
import { Transform } from "./transform";
import { PointLight } from "./point-light";

const USE_BFS = false;
// The deepest leaf the shaders' walks of the instances' BVH reach, which end once their stack holds 16 nodes: a node of
// depth d is popped with at most its ancestors' d other children waiting and pushes two, d + 2 <= 15 above a leaf
const MAX_DEPTH = 14;

export class IndexedInstance {
    instance: Instance;
    bounding: Bounding;
    id: number;

    constructor(instance: Instance, bounding: Bounding, id: number) {
        this.instance = instance;
        this.bounding = bounding;
        this.id = id;
    }

    *[Symbol.iterator]() {
        yield this.bounding.min;
        yield this.bounding.max;
    }
}

export class IndexedPointLight {
    pointLight: PointLight;
    bounding: Bounding;
    id: number;

    constructor(pointLight: PointLight, bounding: Bounding, id: number) {
        this.pointLight = pointLight;
        this.bounding = bounding;
        this.id = id;
    }

    *[Symbol.iterator]() {
        yield this.bounding.min;
        yield this.bounding.max;
    }
}

// Indexed Instance BVH class for constructing dynamic BVHs for instances
export class SceneBVH extends BVH<IndexedInstance | IndexedPointLight> {
    _instanceIDMap: Map<number, IndexedInstance> = new Map();

    constructor(objects: Array<IndexedInstance | IndexedPointLight>) {
        const boxes = objects.flatMap(({ bounding: { min, max } }) => [min.x, min.y, min.z, -max.x, -max.y, -max.z]);
        super(objects, new Float32Array(boxes), MAX_DEPTH, USE_BFS);
        for (let object of objects) {
            if (object instanceof IndexedInstance) this._instanceIDMap.set(object.id, object); 
        }
    }

    getInstanceById(id: number): IndexedInstance | null {
        return this._instanceIDMap.get(id) ?? null;
    }

    toArrays(): BVHArrays {
        const boundingVertices: Array<number> = [];
        const bvh: Array<number> = [];

        const leafHook = (leaf: BVHLeaf<IndexedInstance | IndexedPointLight>) => {
            const firstIsPointLight: boolean = leaf.children[0] instanceof IndexedPointLight;
            const secondIsPointLight: boolean = leaf.children[1] instanceof IndexedPointLight;

            if (firstIsPointLight) {
                let indexedPointLight: IndexedPointLight = leaf.children[0]! as IndexedPointLight;
                boundingVertices.push(... (indexedPointLight.pointLight.position),  indexedPointLight.pointLight.variance, 0, indexedPointLight.id);
            } else {
                boundingVertices.push(...(leaf.children[0]?.bounding.min ?? new Vector(0, 0, 0)), ...(leaf.children[0]?.bounding.max ?? new Vector(0, 0, 0)));
            }

            if (secondIsPointLight) {
                let indexedPointLight: IndexedPointLight = leaf.children[1]! as IndexedPointLight;
                boundingVertices.push(... (indexedPointLight.pointLight.position),  indexedPointLight.pointLight.variance, 0, indexedPointLight.id);
            } else {
                boundingVertices.push(...(leaf.children[1]?.bounding.min ?? new Vector(0, 0, 0)), ...(leaf.children[1]?.bounding.max ?? new Vector(0, 0, 0)));
            }

            bvh.push(0,
                firstIsPointLight ? POW32M2 : (leaf.children[0]?.id ?? POW32M1), 
                secondIsPointLight ? POW32M2 : (leaf.children[1]?.id ?? POW32M1)
            );
        }

        const nodeHook = (node: BVHNode<IndexedInstance | IndexedPointLight>) => {
            // boundingVertices.push(node.bounding.min.x, node.bounding.min.y, node.bounding.min.z, node.bounding.max.x, node.bounding.max.y, node.bounding.max.z);
            boundingVertices.push(  ...(node.children[0]?.bounding.min ?? new Vector(0, 0, 0)), ...(node.children[0]?.bounding.max ?? new Vector(0, 0, 0)),
                                    ...(node.children[1]?.bounding.min ?? new Vector(0, 0, 0)), ...(node.children[1]?.bounding.max ?? new Vector(0, 0, 0)));
            bvh.push(1, node.children[0]?.id ?? POW32M1, node.children[1]?.id ?? POW32M1);
        }
        
        // Traverse tree using dfs or bfs starting from root
        if (USE_BFS) this.bfsTraverse(nodeHook, leafHook, this.root);
        else this.dfsTraverse(nodeHook, leafHook, this.root);

        return { boundingVertices, bvh };
    }

    static fromObjects(instances: Array<Instance> | Set<Instance>, pointLights: Array<PointLight> | Set<PointLight>): SceneBVH {
        let objects: Array<IndexedInstance | IndexedPointLight> = [];
        let instanceID: number = 0;
        // Iterate over instances, assigning ids and calculate boundings
        for (let instance of instances) {
            const id = instanceID++;
            if (instance.prototype.triangles.length === 0) continue;
            const untransformedBounding: Bounding = instance.prototype.bounding;
            // Get all corners of bounding volume
            const corners: Array<Vector<3>> = [
                new Vector(untransformedBounding.min.x, untransformedBounding.min.y, untransformedBounding.min.z),
                new Vector(untransformedBounding.min.x, untransformedBounding.min.y, untransformedBounding.max.z),
                new Vector(untransformedBounding.min.x, untransformedBounding.max.y, untransformedBounding.min.z),
                new Vector(untransformedBounding.min.x, untransformedBounding.max.y, untransformedBounding.max.z),
                new Vector(untransformedBounding.max.x, untransformedBounding.min.y, untransformedBounding.min.z),
                new Vector(untransformedBounding.max.x, untransformedBounding.min.y, untransformedBounding.max.z),
                new Vector(untransformedBounding.max.x, untransformedBounding.max.y, untransformedBounding.min.z),
                new Vector(untransformedBounding.max.x, untransformedBounding.max.y, untransformedBounding.max.z)
            ];

            // Get transform
            const transform: Transform = instance.transform;
            const rotation = transpose(transform.matrix);
            const transformedBounding: Bounding = { min: new Vector(Infinity, Infinity, Infinity), max: new Vector(-Infinity, -Infinity, -Infinity) };
            // Transform all corners
            for (let corner of corners) {
                const transformedCorner = vector_add(matrix_vector_mul(rotation, corner), transform.position);
                transformedBounding.min.x = Math.min(transformedBounding.min.x, transformedCorner.x) - BIAS_32;
                transformedBounding.min.y = Math.min(transformedBounding.min.y, transformedCorner.y) - BIAS_32;
                transformedBounding.min.z = Math.min(transformedBounding.min.z, transformedCorner.z) - BIAS_32;
                transformedBounding.max.x = Math.max(transformedBounding.max.x, transformedCorner.x) + BIAS_32;
                transformedBounding.max.y = Math.max(transformedBounding.max.y, transformedCorner.y) + BIAS_32;
                transformedBounding.max.z = Math.max(transformedBounding.max.z, transformedCorner.z) + BIAS_32;
            }
            // Push indexed instance
            objects.push(new IndexedInstance(instance, transformedBounding, id));
        }

        let pointLightID: number = 0;
        // Iterate over point lights, assigning ids and calculate boundings
        for (let pointLight of pointLights) {
            // Calculate bounding by substracting / adding variance to center
            const bounding: Bounding = { min: new Vector(pointLight.position.x - pointLight.variance, pointLight.position.y - pointLight.variance, pointLight.position.z - pointLight.variance),
                                          max: new Vector(pointLight.position.x + pointLight.variance, pointLight.position.y + pointLight.variance, pointLight.position.z + pointLight.variance) };
            objects.push(new IndexedPointLight(pointLight, bounding, pointLightID ++));
        }
        // Return indexed instance BVH
        return new SceneBVH(objects);
    }
}