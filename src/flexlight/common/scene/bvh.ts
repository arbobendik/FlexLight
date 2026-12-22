"use strict";

import { Triangle } from "./triangle-bvh";
import { IndexedInstance, IndexedPointLight } from "./scene-bvh";
import { Vector, vector_difference } from "../lib/math";


const BVH_MAX_INSTANCES_PER_LEAF = 2;
const BVH_MAX_CHILDREN_PER_NODE = 2;
const BVH_BUCKETS = 12;


export interface Bounding {
    min: Vector<3>;
    max: Vector<3>;
}

export class BVHLeaf<T extends Triangle | IndexedInstance | IndexedPointLight> {
    children: Array<T>;
    bounding: Bounding;
    id: number;
    private _offset: number | undefined;
    
    constructor(children: Array<T>, bounding: Bounding, id: number) {
        this.children = children;
        this.bounding = bounding;
        this.id = id;
    }

    set offset(offset: number) {
        this._offset = offset;
    }

    get offset(): number {
        if (this._offset) return this._offset;
        else throw new Error("Offset not set for BVHLeaf with id: " + this.id);
    }

    destroy() {
        // Dereference children
        this.children = [];
    }

    *[Symbol.iterator]() {
        for (let child of this.children) {
            yield child;
        }
    }
}

export class BVHNode<T extends Triangle | IndexedInstance | IndexedPointLight> {
    children: Array<BVHNode<T> | BVHLeaf<T>>;
    bounding: Bounding;
    id: number;
    private _offset: number | undefined;

    constructor(children: Array<BVHNode<T> | BVHLeaf<T>>, bounding: Bounding, id: number) {
        this.children = children;
        this.bounding = bounding;
        this.id = id;
    }

    set offset(offset: number) {
        this._offset = offset;
    }

    get offset(): number {
        if (this._offset) return this._offset;
        else throw new Error("Offset not set for BVHNode with id: " + this.id);
    }

    destroy() {
        // Dereference children
        for (let child of this.children) child.destroy();
        this.children = [];
    }

    *[Symbol.iterator]() {
        for (let child of this.children) {
            yield child;
        }
    }
}

export interface BVHArrays {
    boundingVertices: Array<number>;
    bvh: Array<number>;
}


export abstract class BVH<T extends Triangle | IndexedInstance | IndexedPointLight> {
    root: BVHNode<T> | BVHLeaf<T>;
    private objects: Array<T>;
    // The objects' boxes as low and negated high, a union the least of each
    private boxes: Float32Array;
    // Room for the split of one node after the other
    private readonly buckets = new Float32Array(BVH_BUCKETS * 6);
    private readonly counts = new Uint32Array(BVH_BUCKETS);
    private readonly side = new Float32Array(6);
    private readonly below = new Float64Array(BVH_BUCKETS);
    private readonly rest: Uint32Array;

    constructor(objects: Array<T>, boxes: Float32Array, maxDepth: number, useBFS: boolean = false) {
        this.objects = objects;
        this.boxes = boxes;
        const indices = Uint32Array.from(objects.keys());
        this.rest = new Uint32Array(objects.length);
        this.root = useBFS ? this.subdivideTreeBFS(indices, maxDepth) : this.subdivideTreeDFS(indices, maxDepth);
    }

    // Union of the objects' boxes
    private tightenBounding(objects: Uint32Array): Bounding {
        const { boxes, side } = this;
        side.fill(Infinity);
        for (let i = 0; i < objects.length; i++) for (let k = 0, o = objects[i]! * 6; k < 6; k++) if (boxes[o + k]! < side[k]!) side[k] = boxes[o + k]!;
        return { min: new Vector(side[0]!, side[1]!, side[2]!), max: new Vector(-side[3]!, -side[4]!, -side[5]!) };
    }

    // Twice the centre of an object's box
    private centre(object: number, axis: number): number {
        return this.boxes[object * 6 + axis]! - this.boxes[object * 6 + axis + 3]!;
    }

    // Objects parted between buckets of their boxes' centres where the surface area heuristic is least, each side's cost
    // its box's area times the leaves it fills; undefined where all centres are one or a side holds more than most
    private split(objects: Uint32Array, most: number): { objectsInBound0: Uint32Array, objectsInBound1: Uint32Array } | undefined {
        const { boxes, buckets, counts, side, below, rest } = this;
        let least = Infinity, at = 0, larger = 0, along: ((object: number) => number) | undefined;
        for (let axis = 0; axis < 3; axis++) {
            let low = Infinity, high = -Infinity;
            for (let i = 0; i < objects.length; i++) {
                const centre = this.centre(objects[i]!, axis);
                low = Math.min(low, centre), high = Math.max(high, centre);
            }
            if (low === high) continue;
            const bucket = (object: number): number => Math.min(Math.trunc(BVH_BUCKETS * (this.centre(object, axis) - low) / (high - low)), BVH_BUCKETS - 1);
            buckets.fill(Infinity);
            counts.fill(0);
            for (let i = 0; i < objects.length; i++) {
                const b = bucket(objects[i]!);
                for (let k = 0, o = objects[i]! * 6; k < 6; k++) if (boxes[o + k]! < buckets[b * 6 + k]!) buckets[b * 6 + k] = boxes[o + k]!;
                counts[b]!++;
            }
            let count = 0;
            // Cost of the side that bucket b joins, never empty, as the outer buckets hold the outer centres
            const join = (b: number): number => {
                for (let k = 0; k < 6; k++) side[k] = Math.min(side[k]!, buckets[b * 6 + k]!);
                count += counts[b]!;
                const x = side[0]! + side[3]!, y = side[1]! + side[4]!, z = side[2]! + side[5]!;
                return (x * y + y * z + z * x) * Math.ceil(count / BVH_MAX_INSTANCES_PER_LEAF);
            };
            side.fill(Infinity);
            for (let b = 0; b < BVH_BUCKETS; b++) below[b] = counts[b] ? join(b) : below[b - 1]!;
            side.fill(Infinity);
            count = 0;
            for (let b = BVH_BUCKETS - 1; b > 0; b--) if (counts[b]) {
                const total = join(b) + below[b - 1]!;
                if (total < least) least = total, along = bucket, at = b, larger = Math.max(count, objects.length - count);
            }
        }
        if (!along || larger > most) return undefined;
        let count0 = 0, count1 = 0;
        for (let i = 0; i < objects.length; i++) if (along(objects[i]!) < at) objects[count0++] = objects[i]!; else rest[count1++] = objects[i]!;
        for (let i = 0; i < count1; i++) objects[count0 + i] = rest[i]!;
        return { objectsInBound0: objects.subarray(0, count0), objectsInBound1: objects.subarray(count0) };
    }


    // No leaf holds more than BVH_MAX_INSTANCES_PER_LEAF objects or lies below maxDepth, for as many objects as the leaves
    // there hold: a split is taken only if the leaves of the levels left below hold each of its sides, else they are
    // halved by their centres, and what the levels below a node hold is twice what they hold below its children
    private subdivideTreeDFS(objects: Uint32Array, maxDepth: number): BVHNode<T> | BVHLeaf<T> {
        // Ids in the order of the nodes' first visits
        let nextId = 0;
        const stepDFS = (objects: Uint32Array, depth: number): BVHNode<T> | BVHLeaf<T> => {
            const id = nextId++;
            // Tighten bounding
            const bounding = this.tightenBounding(objects);
            // Base case: if there are less than BVH_MAX_INSTANCES_PER_LEAF instances, return a leaf
            if (objects.length <= BVH_MAX_INSTANCES_PER_LEAF) return new BVHLeaf(Array.from(objects, (object) => this.objects[object]!), bounding, id);
            
            const most = Math.min(BVH_MAX_INSTANCES_PER_LEAF * 2 ** (maxDepth - depth - 1), objects.length - 1), half = Math.ceil(objects.length / 2);
            const split = this.split(objects, most), axis = BVH.longestAxis(bounding);
            if (!split) objects.sort((a, b) => this.centre(a, axis) - this.centre(b, axis));
            const { objectsInBound0, objectsInBound1 } = split ?? { objectsInBound0: objects.subarray(0, half), objectsInBound1: objects.subarray(half) };
            // Recursively subdivide bounding volumes, neither empty
            return new BVHNode([stepDFS(objectsInBound0, depth + 1), stepDFS(objectsInBound1, depth + 1)], bounding, id);
        }
        return stepDFS(objects, 0);
    }

    private subdivideTreeBFS(objects: Uint32Array, maxDepth: number = Infinity): BVHNode<T> | BVHLeaf<T> {
        // Helper type to track nodes that need processing
        type QueueItem = { objects: Uint32Array, depth: number, parent: BVHNode<T> | undefined };
        // Initialize queue with root level
        const queue: Array<QueueItem> = [{ objects, depth: 0, parent: undefined }];
        // Map to store created nodes, keyed by their id
        const nodesMap = new Map<number, BVHNode<T> | BVHLeaf<T>>();
        let nextAvailableId = 0;


        let setNode = (bounding: Bounding, parent: BVHNode<T> | undefined): BVHNode<T> => {
            const id = nextAvailableId++;
            let node = new BVHNode<T>([], bounding, id);
            if (parent) parent.children.push(node);
            nodesMap.set(id, node);
            return node;
        }

        const setLeaf = (objects: Uint32Array, bounding: Bounding, parent: BVHNode<T> | undefined): BVHLeaf<T> => {
            const id = nextAvailableId++;
            let leaf = new BVHLeaf(Array.from(objects, (object) => this.objects[object]!), bounding, id);
            if (parent) parent.children.push(leaf);
            nodesMap.set(id, leaf);
            return leaf;
        }

        while (queue.length > 0) {
            // const current = queue.shift()!;
            const { objects: currentObjects, depth, parent } = queue.shift()!;
            if (depth > maxDepth) throw new Error("Depth limit exceeded");
            // Get bounding box for current node
            const bounding = this.tightenBounding(currentObjects);

            // Check if we should create a leaf
            if (currentObjects.length <= BVH_MAX_INSTANCES_PER_LEAF || depth > maxDepth) {
                setLeaf(currentObjects, bounding, parent);
                continue;
            }

            // Try to split the node
            const split = this.split(currentObjects, Infinity);
            // Create temporary node with empty children array
            const node = setNode(bounding, parent);
            // If split not possible, create flat tree
            if (!split) {
                const objectsPerChild: number = Math.ceil(currentObjects.length / BVH_MAX_CHILDREN_PER_NODE);
                for (let i = 0; i < currentObjects.length; i += objectsPerChild) {
                    const childObjects = currentObjects.slice(i, Math.min(i + objectsPerChild, currentObjects.length + 1));
                    queue.push({ objects: childObjects, depth: depth + 1, parent: node });
                }
            } else {
                const { objectsInBound0, objectsInBound1 } = split;
                if (objectsInBound0.length > 0) {
                    queue.push({ objects: objectsInBound0, depth: depth + 1, parent: node });
                }
    
                if (objectsInBound1.length > 0) {
                    queue.push({ objects: objectsInBound1, depth: depth + 1, parent: node });
                }
            }
        }
        return nodesMap.get(0)!;
    }

    dfsConcatArrays(nodeHook: (node: BVHNode<T>) => void, leafHook: (leaf: BVHLeaf<T>) => void, root: BVHNode<T> | BVHLeaf<T>) {
        if (root instanceof BVHLeaf) {
            leafHook(root);
        } else if (root instanceof BVHNode) {
            nodeHook(root);
            for (let child of root.children) this.dfsConcatArrays(nodeHook, leafHook, child);
        }
    }

    dfsTraverse (nodeHook: (node: BVHNode<T>) => void, leafHook: (leaf: BVHLeaf<T>) => void, root: BVHNode<T> | BVHLeaf<T>) {
        if (root instanceof BVHLeaf) {
            leafHook(root);
        } else if (root instanceof BVHNode) {
            nodeHook(root);
            for (let child of root.children) this.dfsTraverse(nodeHook, leafHook, child);
        }
    }

    bfsTraverse (nodeHook: (node: BVHNode<T>) => void, leafHook: (leaf: BVHLeaf<T>) => void, root: BVHNode<T> | BVHLeaf<T>) {
        const queue: Array<BVHNode<T> | BVHLeaf<T>> = [root];
        while (queue.length > 0) {
            const current = queue.shift()!;
            if (current instanceof BVHLeaf) {
                leafHook(current);
            } else if (current instanceof BVHNode) {
                nodeHook(current);
                queue.push(...current.children);
            }
        }
    }

    protected static longestAxis(bounding: Bounding): number {
        const diff = vector_difference(bounding.max, bounding.min);
        return diff.x > diff.y && diff.x > diff.z ? 0 : diff.y > diff.z ? 1 : 2;
    }
}
