"use strict";

import { BVH, BVHLeaf, BVHNode, BVHArrays } from "./bvh";
import { POW32M1 } from "../lib/math";
import { TRIANGLE_SIZE } from "./prototype";

const USE_BFS = false;
// The deepest leaf the shaders' walks of a triangle BVH reach, which end once their stack holds 24 nodes: a node of
// depth d is popped with at most its ancestors' d other children waiting and pushes two, d + 2 <= 23 above a leaf
const MAX_DEPTH = 22;


// Triangle BVH class for constructing static BVHs for triangle meshes
export class TriangleBVH extends BVH<number> {
    // The triangles' corners, three vertices each
    private readonly corners: Float32Array;

    constructor(corners: Float32Array) {
        // Of the corners as the half floats the shaders read, which are the boxes' own numbers too: exact, the room is the ray's
        const boxes = new Float32Array(corners.length / 9 * 6), stored = Float32Array.from(new Float16Array(corners), (x, k) => Number.isFinite(x) ? x : corners[k]!);
        for (let i = 0, j = 0; i < corners.length; i += 9, j += 6) for (let axis = 0; axis < 3; axis++) {
            const a = stored[i + axis]!, b = stored[i + axis + 3]!, c = stored[i + axis + 6]!;
            boxes[j + axis] = Math.min(a, b, c);
            boxes[j + axis + 3] = -Math.max(a, b, c);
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
