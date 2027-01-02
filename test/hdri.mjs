// Radiance HDR EXPOSURE header decoding, on the CPU alone, after `bash ./build-script`: repeated EXPOSURE lines
// multiply cumulatively per the Radiance spec, and EnvironmentMap divides decoded RGBE radiance by that exposure.
// COLORCORR lines do so for each primary. XYZE texels aren't RGB, so a file of them is refused.
const LOG = console.log;
globalThis.window = globalThis;
globalThis.addEventListener = () => {};
globalThis.WebGL2RenderingContext = globalThis.WebGLRenderingContext = new Proxy({}, { get: () => 0 });
const F = await import("../public/build/flexlight/flexlight.js");
console.log = LOG;

const makeHDR = (headerLines, format = "32-bit_rle_rgbe") => {
  const w = 8;
  const header = ["#?RADIANCE", `FORMAT=${format}`, ...headerLines, "", `-Y 1 +X ${w}`, ""].join("\n");
  // RGBE (128, 64, 32, 129) -> raw (1.0, 0.5, 0.25)
  const scanline = [2, 2, 0, w, 128 + w, 128, 128 + w, 64, 128 + w, 32, 128 + w, 129];
  const bytes = Uint8Array.from([...new TextEncoder().encode(header), ...scanline]);
  return new DataView(bytes.buffer);
};

let bad = 0;
const approx = (a, b) => Math.abs(a - b) <= 1e-6;
const check = (name, env, expR, expG, expB) => {
  const [r, g, b] = env.imageArray;
  const ok = approx(r, expR) && approx(g, expG) && approx(b, expB);
  console.log(`${name}: ${ok ? "ok" : "WRONG"} (got=[${r},${g},${b}] want=[${expR},${expG},${expB}])`);
  if (!ok) bad++;
};

check("noHeader", new F.EnvironmentMap(makeHDR([])), 1, 0.5, 0.25);
check("exposure2", new F.EnvironmentMap(makeHDR(["EXPOSURE=2.0"])), 0.5, 0.25, 0.125);
check("exposure025", new F.EnvironmentMap(makeHDR(["EXPOSURE=0.25"])), 4, 2, 1);
check("cumulative", new F.EnvironmentMap(makeHDR(["EXPOSURE=2.0", "EXPOSURE=2.0"])), 0.25, 0.125, 0.0625);
check("cumulativeAndCaller", new F.EnvironmentMap(makeHDR(["EXPOSURE=2.0", "EXPOSURE=0.5", "EXPOSURE=4.0"]), 0.5), 0.125, 0.0625, 0.03125);
check("nonPositiveIgnored", new F.EnvironmentMap(makeHDR(["EXPOSURE=2.0", "EXPOSURE=0", "EXPOSURE=-1", "EXPOSURE=nan"])), 0.5, 0.25, 0.125);
check("colorCorr", new F.EnvironmentMap(makeHDR(["COLORCORR= 2.0 1.0 0.5"])), 0.5, 0.5, 0.5);
check("colorCorrCumulative", new F.EnvironmentMap(makeHDR(["COLORCORR=2 1 1", "COLORCORR=2  4 0.5"])), 0.25, 0.125, 0.5);
check("colorCorrAndExposure", new F.EnvironmentMap(makeHDR(["EXPOSURE=2.0", "COLORCORR=2 1 1"])), 0.25, 0.25, 0.125);
check("colorCorrInvalidIgnored", new F.EnvironmentMap(makeHDR(["COLORCORR=2 1 1", "COLORCORR=0 1 1", "COLORCORR=nan 1 1", "COLORCORR=3"])), 0.5, 0.5, 0.25);
const said = await Promise.resolve().then(() => new F.EnvironmentMap(makeHDR([], "32-bit_rle_xyze"))).then(() => "read as RGB, WRONG", ({ message }) => `refused, ${message}`);
console.log(`xyze: ${said}`);
if (said.endsWith("WRONG")) bad++;
process.exit(bad ? 1 : 0);
