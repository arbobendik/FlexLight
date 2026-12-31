// Texture.destroy() compaction, on the CPU alone, after `bash ./build-script`: freeing a texture subtracts its freed
// pixel count (textureDataBuffer.length / 4) from subsequent textures' saved pixel offsets so they still point at their
// compacted RGBA pixels inside textureDataBufferManager.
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
const F = await import("../public/build/flexlight/flexlight.js");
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
process.exit(bad ? 1 : 0);
