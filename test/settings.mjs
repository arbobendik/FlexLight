// Every setting of the settings' page is there again once the page is loaded anew, on stand-ins for the browser after
// `bash ./build-script`.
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
const load = () => {
  const engine = { api: "webgpu", rendererType: "pathtracer", camera: { fov: 60 }, config: {} };
  return createConfigUI(engine).children.flatMap((section) => section.children).filter((control) => control.key);
};
// Another value than the one shown, which each kind of control allows
const other = ({ type, value, options, max }) => type === "checkbox" ? !value : type === "select" ? options.find((option) => option !== value) : Number(max);
const chosen = new Map(load().map((control) => [control.key, control.value = other(control)]));
const lost = load().filter(({ key, value }) => value !== chosen.get(key));
console.log(`${chosen.size} settings${lost.length ? `, lost: ${lost.map(({ name, key, value }) => `${name} (${value} for ${chosen.get(key)})`).join(", ")}, WRONG` : " kept"}`);
process.exit(chosen.size && !lost.length ? 0 : 1);
