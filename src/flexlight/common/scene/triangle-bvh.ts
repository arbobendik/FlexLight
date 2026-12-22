"use strict";

import { BVH, BVHLeaf, BVHNode, BVHArrays } from "./bvh";
import { POW32M1 } from "../lib/math";
import { TRIANGLE_SIZE } from "./prototype";

const USE_BFS = false;
// The deepest leaf the shaders' walks of a triangle BVH reach, which end once their stack holds 24 nodes: a node of
// depth d is popped with at most its ancestors' d other children waiting and pushes two, d + 2 <= 23 above a leaf
const MAX_DEPTH = 22;
// A box's margin, a 1024th of its coordinate from 1 on: a half float's step at least, as boxes and corners are stored in those
const BIASFP16 = 0.0009765625;
const margin = (x: number): number => BIASFP16 * Math.max(1, Math.abs(x));


// Triangle BVH class for constructing static BVHs for triangle meshes
export class TriangleBVH extends BVH<number> {
    // The triangles' corners, three vertices each
    private readonly corners: Float32Array;

    constructor(corners: Float32Array) {
        const boxes = new Float32Array(corners.length / 9 * 6);
        for (let i = 0, j = 0; i < corners.length; i += 9, j += 6) for (let axis = 0; axis < 3; axis++) {
            const a = corners[i + axis]!, b = corners[i + axis + 3]!, c = corners[i + axis + 6]!;
            const low = Math.min(a, b, c), high = Math.max(a, b, c);
            boxes[j + axis] = low - margin(low);
            boxes[j + axis + 3] = -(high + margin(high));
        }
        super(Array.from({ length: corners.length / 9 }, (_, i) => i), boxes, MAX_DEPTH, USE_BFS);
        this.corners = corners;
    }

    toArrays(): BVHArrays {
        const boundingVertices: Array<number> = [];
        const bvh: Array<number> = [];

        const nodeHook = (node: BVHNode<number>) => {
            for (const { bounding: { min, max } } of node.children) boundingVertices.push(min[0]!, min[1]!, min[2]!, max[0]!, max[1]!, max[2]!);
            boundingVertices.push(0, 0, 0, 0, 0, 0, 0, 0);
            bvh.push(1, node.children[0]?.id ?? POW32M1, node.children[1]?.id ?? POW32M1, POW32M1);
        };


        const leafHook = (leaf: BVHLeaf<number>) => {
            for (let i = 0; i < 2; i++) for (let k = 0; k < 9; k++) boundingVertices.push(this.corners[leaf.children[i]! * 9 + k] ?? 0);
            boundingVertices.push(0, 0);
            bvh.push(0, leaf.children[0] ?? POW32M1, leaf.children[1] ?? POW32M1, POW32M1);
        };
        
        // Traverse tree using dfs or bfs starting from root
        if (USE_BFS) this.bfsTraverse(nodeHook, leafHook, this.root);
        else this.dfsTraverse(nodeHook, leafHook, this.root);
        
        return { boundingVertices, bvh };
    }

    /*
    private static subdivideTreeBFS(triangles: Array<Triangle>, startingId: number = 0, parentId: number = 0): BVHNode<Triangle> | BVHLeaf<Triangle> {
        // Initialize queue with root node data
        let queue: Array<{
            triangles: Array<Triangle>,
            startingId: number,
            parentId: number
        }> = [{triangles, startingId, parentId}];

        // Map to store constructed nodes by their id
        let constructedNodes: Map<number, BVHNode<Triangle> | BVHLeaf<Triangle>> = new Map();

        while (queue.length > 0) {
            const {triangles, startingId, parentId} = queue.shift()!;
            const parent = constructedNodes.get(parentId) as BVHNode<Triangle>;
            
            // Tighten bounding
            const bounding = TriangleBVH.tightenBounding(triangles);
            let node: BVHNode<Triangle> | BVHLeaf<Triangle>;

            // Base case: if there are less than BVH_MAX_TRIANGLES_PER_LEAF triangles, create a leaf
            if (triangles.length <= BVH_MAX_TRIANGLES_PER_LEAF) {
                node = new BVHLeaf(triangles, bounding, startingId, startingId + 1);
                constructedNodes.set(startingId, node);
                parent?.children.push(node);
                continue;
            }

            // Split bounding into two sub bounding volumes along the axis minimizing the cost
            const intervals = 2;
            let splitAlongAxis: "x" | "y" | "z" = "x";
            let splitAt: number = 0;
            let minCost: number = Infinity;

            // Find best split
            for (let axis of ["x", "y", "z"] as Array<"x" | "y" | "z">) {
                let splitDistIncrement = (bounding.max[axis] - bounding.min[axis]) / intervals;

                for (let i = 1; i < intervals; i++) {
                    const bounding0Max = new Vector(bounding.max);
                    const bounding1Min = new Vector(bounding.min);
                    bounding0Max[axis] = bounding.min[axis] + i * splitDistIncrement;
                    bounding1Min[axis] = bounding.min[axis] + i * splitDistIncrement;

                    const bounding0 = { min: bounding.min, max: bounding0Max };
                    const bounding1 = { min: bounding1Min, max: bounding.max };

                    const cost = TriangleBVH.evaluateSplitCost(triangles, bounding0, bounding1);
                    if (cost < minCost) {
                        minCost = cost;
                        splitAlongAxis = axis;
                        splitAt = bounding.min[axis] + i * splitDistIncrement;
                    }
                }
            }

            // If no subdivision is possible, create flat tree
            if (minCost === Infinity) {
                node = TriangleBVH.fillFlatTree(triangles, startingId, parentId);
                constructedNodes.set(startingId, node);
                parent?.children.push(node);
                continue;
            }

            // Create split bounding volumes
            const bounding0Max = new Vector(bounding.max);
            const bounding1Min = new Vector(bounding.min);
            bounding0Max[splitAlongAxis] = splitAt;
            bounding1Min[splitAlongAxis] = splitAt;

            const bounding0 = { min: bounding.min, max: bounding0Max };
            const bounding1 = { min: bounding1Min, max: bounding.max };

            // Sort triangles into bounding volumes
            const trianglesInBound0: Array<Triangle> = [];
            const trianglesInBound1: Array<Triangle> = [];

            for (let triangle of triangles) {
                const in0 = TriangleBVH.isTriangleInBounding(triangle, bounding0);
                const in1 = TriangleBVH.isTriangleInBounding(triangle, bounding1);
                if (in1) trianglesInBound1.push(triangle);
                else trianglesInBound0.push(triangle);
            }

            let children: Array<BVHNode<Triangle> | BVHLeaf<Triangle>> = [];
            let nextId = startingId + 1;

            // Add children to queue
            if (trianglesInBound0.length > 0) {
                queue.push({
                    triangles: trianglesInBound0,
                    startingId: nextId,
                    parentId: startingId
                });
                nextId += 1;
            }

            if (trianglesInBound1.length > 0) {
                queue.push({
                    triangles: trianglesInBound1,
                    startingId: nextId,
                    parentId: startingId
                });
                nextId += 1;
            }

            node = new BVHNode(children, bounding, startingId, nextId);
            constructedNodes.set(startingId, node);
            parent?.children.push(node);
        }

        return constructedNodes.get(startingId) as BVHNode<Triangle> | BVHLeaf<Triangle>;
    }
    */

    static fromPrototypeArray(prototypeArray: Array<number>): TriangleBVH {
        const corners = new Float32Array(prototypeArray.length / TRIANGLE_SIZE * 9);
        // Iterate over triangles in format V V V N N N UV UV UV
        for (let i = 0, j = 0; i < prototypeArray.length; i += TRIANGLE_SIZE) for (let k = 0; k < 9; k++) corners[j++] = prototypeArray[i + k]!;
        // Subdivide tree
        return new TriangleBVH(corners);
    }

    destroy() {
        this.root.destroy();
    }
}
