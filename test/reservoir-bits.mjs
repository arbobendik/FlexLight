// A stored reservoir's transparent bounces, bits 27-31 of layer 4's instance index, through pathtracer-compute.wgsl's
// own storeReservoir, loadReservoir and storedInstance on Dawn: each instance and count back as stored, the
// background's UINT_MAX with none; the instance transforms of the device's most instances bound, one more refused
import { readFileSync } from "node:fs";
import { create, globals } from "webgpu";

Object.assign(globalThis, globals);
const gpu = create([]);
const device = await (await gpu.requestAdapter()).requestDevice();
const source = (file) => readFileSync(new URL(`../src/flexlight/webgpu/shaders/${file}`, import.meta.url), "utf8");
const compute = source("pathtracer-compute.wgsl"), kernels = source("flexkernels-restir/pathtracer.wgsl");
const take = (text, start) => { const i = text.indexOf(start); return text.slice(i, text.indexOf("\n}", i) + 2); };
const shared = [compute.match(/const UINT_MAX: u32 = \d+u;/)[0], take(compute, "struct Hit {"),
  take(kernels, "struct Reservoir\n"), ...["loadReservoir", "storeReservoir", "storedInstance"].map((f) => take(compute,
  `fn ${f}(`))].join("\n");
const store = device.createShaderModule({ code: shared + `
@group(0) @binding(0) var stored: texture_storage_2d_array<rgba32uint, write>;
@group(0) @binding(1) var<storage, read> cases: array<vec2<u32>>;
@compute @workgroup_size(1) fn main(@builtin(global_invocation_id) id: vec3<u32>) {
    var r: Reservoir;
    r.bounces = cases[id.x].y;
    var x1: Hit;
    x1.instance_index = cases[id.x].x;
    storeReservoir(stored, vec2<i32>(i32(id.x), 0), r, x1);
}` });
const load = device.createShaderModule({ code: shared + `
@group(0) @binding(0) var stored: texture_2d_array<u32>;
@group(0) @binding(1) var<storage, read_write> loaded: array<vec2<u32>>;
@compute @workgroup_size(1) fn main(@builtin(global_invocation_id) id: vec3<u32>) {
    let p: vec2<i32> = vec2<i32>(i32(id.x), 0);
    loaded[id.x] = vec2<u32>(storedInstance(textureLoad(stored, p, 4, 0).z), loadReservoir(stored, p).bounces);
}` });
// Instance, the walk's bounces (other kinds' fields set too, which the texel does not keep), the transparent count
const MOST = device.limits.maxStorageBufferBindingSize / 128, UINT_MAX = 0xFFFFFFFF, KINDS = 0x00C30C3;
const CASES = [[0, 0], [12345, 5], [MOST - 1, 30], [MOST - 1, 31], [0x7FFFFFF, 30], [UINT_MAX, 17]];
const input = new Uint32Array(CASES.flatMap(([i, t]) => [i, KINDS | t << 24]));
const texture = device.createTexture({ size: [CASES.length, 1, 5], format: "rgba32uint",
  usage: GPUTextureUsage.STORAGE_BINDING | GPUTextureUsage.TEXTURE_BINDING });
const buffer = (size, usage) => device.createBuffer({ size, usage });
const cases = buffer(input.byteLength, GPUBufferUsage.STORAGE | GPUBufferUsage.COPY_DST);
const loaded = buffer(input.byteLength, GPUBufferUsage.STORAGE | GPUBufferUsage.COPY_SRC);
const read = buffer(input.byteLength, GPUBufferUsage.MAP_READ | GPUBufferUsage.COPY_DST);
device.queue.writeBuffer(cases, 0, input);
const encoder = device.createCommandEncoder();
for (const [module, resources] of [[store, [texture.createView({ dimension: "2d-array" }), { buffer: cases }]],
  [load, [texture.createView({ dimension: "2d-array" }), { buffer: loaded }]]]) {
  const pipeline = device.createComputePipeline({ layout: "auto", compute: { module, entryPoint: "main" } });
  const pass = encoder.beginComputePass();
  pass.setPipeline(pipeline);
  pass.setBindGroup(0, device.createBindGroup({ layout: pipeline.getBindGroupLayout(0),
    entries: resources.map((resource, binding) => ({ binding, resource })) }));
  pass.dispatchWorkgroups(CASES.length);
  pass.end();
}
encoder.copyBufferToBuffer(loaded, 0, read, 0, input.byteLength);
device.queue.submit([encoder.finish()]);
await read.mapAsync(GPUMapMode.READ);
const out = new Uint32Array(read.getMappedRange().slice(0));
let failed = 0;
CASES.forEach(([i, t], k) => {
  const want = i === UINT_MAX ? [UINT_MAX, 0] : [i, t << 24 >>> 0], got = [out[2 * k], out[2 * k + 1]];
  const ok = got[0] === want[0] && got[1] === want[1];
  failed += !ok;
  console.log(`instance ${i}, transparent ${t}: loaded ${got[0]}, ${got[1] >>> 24}${ok ? "" : "  FAILED"}`);
});
// The bound: the instance transforms, 2 of 64 bytes each, bound as the path tracer binds them (pathtracer.ts:636)
const transforms = device.createShaderModule({ code: `struct Transform { rotation: mat3x3<f32>, shift: vec3<f32> };
@group(0) @binding(0) var<storage, read> instance_transform: array<Transform>;
@compute @workgroup_size(1) fn main() { _ = instance_transform[0]; }` });
const layout = device.createComputePipeline({ layout: "auto", compute: { module: transforms, entryPoint: "main" } })
  .getBindGroupLayout(0);
const binds = async (instances) => {
  const transform = buffer(instances * 128, GPUBufferUsage.STORAGE);
  device.pushErrorScope("validation");
  device.createBindGroup({ layout, entries: [{ binding: 0, resource: { buffer: transform } }] });
  const error = await device.popErrorScope();
  transform.destroy();
  return !error;
};
const most = await binds(MOST), past = await binds(MOST + 1);
failed += !most || past || MOST >= 0x7FFFFFF;
console.log(`${MOST} instances bound: ${most}; ${MOST + 1}: ${past}; within bits 0-26: ${MOST < 0x7FFFFFF}`);
process.exit(failed ? 1 : 0);
