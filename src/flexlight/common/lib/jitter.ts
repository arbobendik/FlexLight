"use strict";

import { Vector, vector_scale } from "./math";

// Frames temporal antialiasing averages, each with a jitter of its own
export const FRAMES: number = 8;

const halton = (index: number, base: number): number => {
    let result: number = 0;
    let f: number = 1;
    while (index > 0) {
        f = f / base;
        result = result + f * (index % base);
        index = Math.floor(index / base);
    }
    return result;
};

// Halton sequence with base 2 for x and base 3 for y coordinate
export const RANDOM_VECS: Array<Vector<2>> = Array.from({ length: FRAMES }, (_, i) => new Vector(halton(i, 2) - 0.5, halton(i, 3) - 0.5));

// Jitter of the frame rendered next, which renderFrame will store at frameIndex + 1
export const nextJitter = (frameIndex: number, canvas: HTMLCanvasElement): Vector<2> => {
    let scale = 0.4 / Math.min(canvas.width, canvas.height);
    return vector_scale(RANDOM_VECS[(frameIndex + 1) % FRAMES]!, scale);
};
