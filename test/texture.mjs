// Texture.destroy() compaction, on the CPU alone, after `bash ./build-script`: freeing a texture subtracts its freed
// pixel count (textureDataBuffer.length / 4) from subsequent textures' saved pixel offsets so they still point at their
// compacted RGBA pixels inside textureDataBufferManager. An emissive texture, or a mesh, that takes the place of a destroyed one
// has its mean emission computed anew, and the light BVH built from it.
const LOG = console.log;
globalThis.window = globalThis;
globalThis.addEventListener = () => {};
globalThis.WebGL2RenderingContext = globalThis.WebGLRenderingContext = new Proxy({}, { get: () => 0 });
globalThis.document = {
  createElement: () => {
    const ctx = {
      imageSmoothingEnabled: false,
      drawImage(img, _x, _y, w, h) { this._fill = img.fill; this._w = w; this._h = h; },
      getImageData(_x, _y, w, h) { const data = new Uint8ClampedArray(w * h * 4).fill(this._fill); return { data }; },
    };
    return { width: 0, height: 0, getContext: () => ctx };
  },
};
const F = await import(process.argv[2] ?? "../public/build/flexlight/flexlight.js");
console.log = () => {};
const texA = new F.AlbedoTexture({ width: 16, height: 16, fill: 11 });
const texB = new F.AlbedoTexture({ width: 4, height: 4, fill: 22 });
const texC = new F.AlbedoTexture({ width: 2, height: 2, fill: 33 });
await new Promise((r) => setTimeout(r, 0));
console.log = LOG;
let bad = 0;
const check = (name, ok, detail) => { console.log(`${name}: ${ok ? "ok" : "WRONG"} (${detail})`); if (!ok) bad++; };
const dataView = () => F.Texture.textureDataBufferManager.bufferView;
const pixelAt = (t) => dataView()[t.textureInstanceBuffer[0] * 4];
check("initial", texA.textureInstanceBuffer[0] === 0 && texB.textureInstanceBuffer[0] === 256 && texC.textureInstanceBuffer[0] === 272,
  `offsets=[${texA.textureInstanceBuffer[0]},${texB.textureInstanceBuffer[0]},${texC.textureInstanceBuffer[0]}]`);
texA.destroy();
check("afterDestroyA", texB.textureInstanceBuffer[0] === 0 && texC.textureInstanceBuffer[0] === 16
  && texB.textureInstanceBufferId === 0 && texC.textureInstanceBufferId === 1
  && pixelAt(texB) === 22 && pixelAt(texC) === 33,
  `offsets=[${texB.textureInstanceBuffer[0]},${texC.textureInstanceBuffer[0]}] ids=[${texB.textureInstanceBufferId},${texC.textureInstanceBufferId}] pixels=[${pixelAt(texB)},${pixelAt(texC)}] totalPx=${dataView().length / 4}`);
texB.destroy();
check("afterDestroyB", texC.textureInstanceBuffer[0] === 0 && texC.textureInstanceBufferId === 0 && pixelAt(texC) === 33,
  `offset=${texC.textureInstanceBuffer[0]} id=${texC.textureInstanceBufferId} pixel=${pixelAt(texC)} totalPx=${dataView().length / 4}`);
texC.destroy();

const triangle = (size) => F.Prototype.fromTriangleArray({ label: "triangle", material: new F.Material(), triangles: [0, 0, 0, size, 0, 0, 0, size, 0, 0, 0, 1, 0, 0, 1, 0, 0, 1, 0, 0, size, 0, 0, size] });
const scene = new F.Scene(), places = new Set();
// A frame of the path tracer, which has the emission computed where it is stale, here as given, and goes on with the next
const frame = (emission) => {
  scene.updateBuffers();
  const stale = scene.triangleEmissionStale;
  if (stale) scene.triangleEmission = new Float32Array([emission]), scene.triangleEmissionKey = scene.emissiveTextureKey, scene.updateBuffers();
  places.add(scene.instanceUintManager.bufferView.join());
  return [stale, scene.lightTreeManager.bufferView.join()];
};
// An instance of a new mesh, in the place of the one before
const light = async (size, look, before) => {
  if (before) scene.remove(before), before.prototype.destroy();
  return Object.assign(scene.instance(await triangle(size)), look);
};
const filled = async (fill) => {
  const texture = new F.EmissiveTexture({ width: 1, height: 1, fill });
  await new Promise((r) => setTimeout(r, 0));
  return texture;
};
const black = await filled(0), textured = await light(1, { emissive: black }), [firstStale, dark] = frame(0), [stillStale] = frame(0);
black.destroy();
const white = textured.emissive = await filled(255), [whiteStale, bright] = frame(3);
check("emissionOfAnotherTexture", firstStale && !stillStale && whiteStale && bright !== dark && places.size === 1, `stale=[${firstStale},${stillStale},${whiteStale}] treeChanged=${bright !== dark} places=${places.size}`);
const swapped = await light(1, { emissive: white }, textured), [meshStale] = frame(1);
check("emissionOfAnotherMesh", meshStale && places.size === 1, `stale=${meshStale} places=${places.size}`);
places.clear();
const material = new F.Material();
material.emissive = new F.Vector(1, 1, 1);
const small = await light(1, { material }, swapped), [, smallTree] = frame(0);
await light(2, { material }, small);
const [, largeTree] = frame(0);
check("meshOfAColourLamp", largeTree !== smallTree && places.size === 1, `treeChanged=${largeTree !== smallTree} places=${places.size}`);
process.exit(bad ? 1 : 0);
