// TypedArrayView symbol property access, on the CPU alone, after `bash ./build-script`: symbol reads return
// target[prop] and symbol writes return false without throwing on Number(prop), both before and after freeing
// another prototype shifts the view in BufferManager.
globalThis.window = globalThis;
globalThis.addEventListener = () => {};
globalThis.WebGL2RenderingContext = globalThis.WebGLRenderingContext = new Proxy({}, { get: () => 0 });
const F = await import("../public/build/flexlight/flexlight.js");
const TRIS_A = [1, 2, 3, 4, 5, 6, 7, 8, 9, 0, 0, 1, 0, 0, 1, 0, 0, 1, 0.25, 0.5, 0.75, 0.25, 0.5, 0.75];
const TRIS_B = [10, 11, 12, 13, 14, 15, 16, 17, 18, 0, 1, 0, 0, 1, 0, 0, 1, 0, 0.5, 0.25, 0.5, 0.75, 0.25, 0.5];
const WANT = Array.from(new Float16Array(TRIS_B));
const FIRST = await F.Prototype.fromTriangleArray({ triangles: TRIS_A, material: new F.Material(), label: "a" });
const SECOND = await F.Prototype.fromTriangleArray({ triangles: TRIS_B, material: new F.Material(), label: "b" });
let bad = 0;
const SAME = (a, b) => a.length === b.length && a.every((v, i) => v === b[i]);
const CHECK = (name, ok, detail) => { console.log(`${name}: ${ok ? "ok" : "WRONG"} (${detail})`); if (!ok) bad++; };
const VERIFY = (phase, view) => {
  const fromArr = Array.from(view);
  const spreadArr = [...view];
  const iterArr = [];
  for (const v of view) iterArr.push(v);
  const f32 = Array.from(new Float32Array(view));
  const concatted = [].concat(view);
  const templated = `${view}`;
  const tag = Object.prototype.toString.call(view);
  const sym = Symbol("custom");
  const setSym = Reflect.set(view, sym, 42);
  const getSym = view[sym];
  CHECK(`${phase}:Array.from`, SAME(fromArr, WANT), `len=${fromArr.length}`);
  CHECK(`${phase}:spread`, SAME(spreadArr, WANT), `len=${spreadArr.length}`);
  CHECK(`${phase}:for..of`, SAME(iterArr, WANT), `len=${iterArr.length}`);
  CHECK(`${phase}:Float32Array`, SAME(f32, WANT), `len=${f32.length}`);
  CHECK(`${phase}:concat`, concatted.length === 1 && concatted[0] === view, `len=${concatted.length}`);
  CHECK(`${phase}:template`, templated === WANT.join(","), `len=${templated.length}`);
  CHECK(`${phase}:toStringTag`, tag === "[object Float16Array]", tag);
  CHECK(`${phase}:setSymbol`, setSym === false && getSym === undefined, `set=${setSym} get=${getSym}`);
};
const OFFSET_BEFORE = SECOND.triangles.byteOffset;
CHECK("initialOffset", OFFSET_BEFORE > 0, `byteOffset=${OFFSET_BEFORE}`);
VERIFY("before", SECOND.triangles);
FIRST.destroy();
const OFFSET_AFTER = SECOND.triangles.byteOffset;
CHECK("shiftedOffset", OFFSET_AFTER === 0 && OFFSET_AFTER < OFFSET_BEFORE, `byteOffset=${OFFSET_AFTER}`);
VERIFY("after", SECOND.triangles);
SECOND.destroy();
process.exit(bad ? 1 : 0);
