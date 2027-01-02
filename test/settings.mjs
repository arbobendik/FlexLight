// Every setting of the settings' page is there again once the page is loaded anew, on stand-ins for the browser after
// `bash ./build-script`. Without WebGPU the backend's shows the WebGL2 that draws, at the start and after WebGPU is chosen, which
// stays stored for a browser that has it.
const BUNDLE = process.argv[2] ?? "../public/build/config-ui/config-ui.js";
class Element extends EventTarget {
  children = [];
  appendChild(child) { this.children.push(child); return child; }
  replaceChildren() { this.children = []; }
}
const stored = new Map();
Object.assign(globalThis, { HTMLElement: Element, HTMLInputElement: Element, HTMLSelectElement: Element, customElements: { define() {} },
  document: { createElement: () => new Element() },
  localStorage: { getItem: (name) => stored.get(name) ?? null, setItem: (name, value) => stored.set(name, value) } });
const { createConfigUI } = await import(BUNDLE);
const controls = (engine) => createConfigUI(engine).children.flatMap((section) => section.children).filter((control) => control.key);
const load = () => controls({ api: "webgpu", rendererType: "pathtracer", camera: { fov: 60 }, config: {} });
// Another value than the one shown, which each kind of control allows
const other = ({ type, value, options, max }) => type === "checkbox" ? !value : type === "select" ? options.find((option) => option !== value) : Number(max);
const chosen = new Map(load().map((control) => [control.key, control.value = other(control)]));
const lost = load().filter(({ key, value }) => value !== chosen.get(key));
console.log(`${chosen.size} settings${lost.length ? `, lost: ${lost.map(({ name, key, value }) => `${name} (${value} for ${chosen.get(key)})`).join(", ")}, WRONG` : " kept"}`);
stored.clear();
// An engine as FlexLight is without WebGPU
const without = { rendererType: "pathtracer", camera: { fov: 60 }, config: {}, get api() { return "webgl2"; }, set api(_) {} };
const backend = controls(without).find(({ key }) => key === "api"), shown = [backend.select.value];
backend.select.value = "webgpu";
backend.select.dispatchEvent(new Event("change"));
shown.push(backend.select.value);
const honest = String(shown) === "webgl2,webgl2" && backend.value === "webgl2" && stored.get("Backend") === "webgpu";
console.log(`without WebGPU the backend shows ${shown.join(" at the start, ")} after webgpu is chosen, ${stored.get("Backend")} stored${honest ? "" : ", WRONG"}`);
process.exit(chosen.size && !lost.length && honest ? 0 : 1);
