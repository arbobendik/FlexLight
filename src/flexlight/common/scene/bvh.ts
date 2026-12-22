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

    constructor(objects: Array<T>, maxDepth: number, useBFS: boolean = false) {
        this.root = useBFS ? this.subdivideTreeBFS(objects, maxDepth) : this.subdivideTreeDFS(objects, maxDepth);
    }

    // Union of the objects' boxes
    private tightenBounding(objects: Array<T>): Bounding {
        const bounding: Bounding = { min: new Vector(Infinity, Infinity, Infinity), max: new Vector(-Infinity, -Infinity, -Infinity) };
        for (const { bounding: { min, max } } of objects) for (let axis = 0; axis < 3; axis++) {
            if (min[axis]! < bounding.min[axis]!) bounding.min[axis] = min[axis]!;
            if (max[axis]! > bounding.max[axis]!) bounding.max[axis] = max[axis]!;
        }
        return bounding;
    }

    // Objects parted between buckets of their boxes' centres where the surface area heuristic is least, each side's cost
    // its box's area times the leaves it fills; undefined where all centres are one
    private split(objects: Array<T>): { objectsInBound0: Array<T>, objectsInBound1: Array<T>} | undefined {
        // Boxes as low and negated high, a union the least of each
        const boxes = new Float64Array(BVH_BUCKETS * 6), counts = new Uint32Array(BVH_BUCKETS), side = new Float64Array(6), below = new Float64Array(BVH_BUCKETS);
        let least = Infinity, at = 0, along: ((object: T) => number) | undefined;
        for (let axis = 0; axis < 3; axis++) {
            const centre = ({ bounding: { min, max } }: T): number => min[axis]! + max[axis]!;
            let low = Infinity, high = -Infinity;
            for (const object of objects) low = Math.min(low, centre(object)), high = Math.max(high, centre(object));
            if (low === high) continue;
            const bucket = (object: T): number => Math.min(Math.trunc(BVH_BUCKETS * (centre(object) - low) / (high - low)), BVH_BUCKETS - 1);
            boxes.fill(Infinity);
            counts.fill(0);
            for (const object of objects) {
                const b = bucket(object), { min, max } = object.bounding;
                for (let k = 0; k < 3; k++) {
                    if (min[k]! < boxes[b * 6 + k]!) boxes[b * 6 + k] = min[k]!;
                    if (-max[k]! < boxes[b * 6 + k + 3]!) boxes[b * 6 + k + 3] = -max[k]!;
                }
                counts[b]!++;
            }
            let count = 0;
            // Cost of the side that bucket b joins, never empty, as the outer buckets hold the outer centres
            const join = (b: number): number => {
                for (let k = 0; k < 6; k++) side[k] = Math.min(side[k]!, boxes[b * 6 + k]!);
                count += counts[b]!;
                const x = side[0]! + side[3]!, y = side[1]! + side[4]!, z = side[2]! + side[5]!;
                return (x * y + y * z + z * x) * Math.ceil(count / BVH_MAX_INSTANCES_PER_LEAF);
            };
            side.fill(Infinity);
            for (let b = 0; b < BVH_BUCKETS; b++) below[b] = join(b);
            side.fill(Infinity);
            count = 0;
            for (let b = BVH_BUCKETS - 1; b > 0; b--) {
                const total = join(b) + below[b - 1]!;
                if (total < least) least = total, along = bucket, at = b;
            }
        }
        if (!along) return undefined;
        const objectsInBound0: Array<T> = [], objectsInBound1: Array<T> = [];
        for (const object of objects) (along(object) < at ? objectsInBound0 : objectsInBound1).push(object);
        return { objectsInBound0, objectsInBound1 };
    }


    // No leaf holds more than BVH_MAX_INSTANCES_PER_LEAF objects or lies below maxDepth, for as many objects as the leaves
    // there hold: a split is taken only if the leaves of the levels left below hold each of its sides, else they are
    // halved by their centres, and what the levels below a node hold is twice what they hold below its children
    private subdivideTreeDFS(objects: Array<T>, maxDepth: number): BVHNode<T> | BVHLeaf<T> {
        let stepDFS = (objects: Array<T>, depth: number = 0, startingId: number = 0): { node: BVHNode<T> | BVHLeaf<T>, nextId: number } => {
            // Tighten bounding
            const bounding = this.tightenBounding(objects);
            // Base case: if there are less than BVH_MAX_INSTANCES_PER_LEAF instances, return a leaf
            if (objects.length <= BVH_MAX_INSTANCES_PER_LEAF) return { node: new BVHLeaf(objects, bounding, startingId), nextId: startingId + 1 };
            
            const split = this.split(objects), half = Math.ceil(objects.length / 2);
            const most = Math.min(BVH_MAX_INSTANCES_PER_LEAF * 2 ** (maxDepth - depth - 1), objects.length - 1);
            const fits = split && Math.max(split.objectsInBound0.length, split.objectsInBound1.length) <= most;
            const axis = BVH.longestAxis(bounding), centre = ({ bounding: { min, max } }: T): number => min[axis] + max[axis];
            const sorted = fits ? [] : [...objects].sort((a, b) => centre(a) - centre(b));
            const { objectsInBound0, objectsInBound1 } = fits ? split : { objectsInBound0: sorted.slice(0, half), objectsInBound1: sorted.slice(half) };

            let children: Array<BVHNode<T> | BVHLeaf<T>> = [];
            // Assign ids to children
            let nextId = startingId + 1;
            // Recursively subdivide bounding volumes if respective bounding volumes contain instances
            if (objectsInBound0.length > 0) {
                const child = stepDFS(objectsInBound0, depth + 1, nextId);
                children.push(child.node);
                nextId = child.nextId;
            }

            if (objectsInBound1.length > 0) {
                const child = stepDFS(objectsInBound1, depth + 1, nextId);
                children.push(child.node);
                nextId = child.nextId;
            }

            return { node: new BVHNode(children, bounding, startingId), nextId: nextId };
        }


        return stepDFS(objects, 0, 0).node;
    }

    private subdivideTreeBFS(objects: Array<T>, maxDepth: number = Infinity): BVHNode<T> | BVHLeaf<T> {
        // Helper type to track nodes that need processing
        type QueueItem = { objects: Array<T>, depth: number, parent: BVHNode<T> | undefined };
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

        const setLeaf = (objects: Array<T>, bounding: Bounding, parent: BVHNode<T> | undefined): BVHLeaf<T> => {
            const id = nextAvailableId++;
            let leaf = new BVHLeaf(objects, bounding, id);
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
            const split = this.split(currentObjects);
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

    protected static longestAxis(bounding: Bounding): "x" | "y" | "z" {
        const diff = vector_difference(bounding.max, bounding.min);
        return diff.x > diff.y && diff.x > diff.z ? "x" : diff.y > diff.z ? "y" : "z";
    }
}
