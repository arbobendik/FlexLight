// The build-script's own success or failure, on a copy of src with `make` left out: it ends with 0 and writes the loader when all
// compiles, and with an error when a file of the engine, of the settings' page or of the loader doesn't.
import { appendFileSync, cpSync, existsSync, mkdirSync, mkdtempSync, rmSync, writeFileSync } from "node:fs";
import { spawnSync } from "node:child_process";
import { tmpdir } from "node:os";
import { delimiter, join } from "node:path";

const root = mkdtempSync(join(tmpdir(), "flexlight-build-"));
process.on("exit", () => rmSync(root, { recursive: true, force: true }));
writeFileSync(join(root, "make"), "#!/bin/sh\n", { mode: 0o755 });
const build = (name, broken) => {
  const folder = join(root, name);
  cpSync(new URL("../src", import.meta.url), join(folder, "src"), { recursive: true, verbatimSymlinks: true });
  cpSync(new URL("../build-script", import.meta.url), join(folder, "build-script"));
  for (const file of ["glsl/pathtracer.glsl", "wgsl/pathtracer.wgsl", "wgsl-restir/pathtracer.wgsl"])
    mkdirSync(join(folder, "flexkernels/build", file, ".."), { recursive: true }), writeFileSync(join(folder, "flexkernels/build", file), "");
  writeFileSync(join(folder, "flexkernels/Makefile"), "");  // The submodule is there, so the build-script doesn't fetch it
  if (broken) appendFileSync(join(folder, "src", broken), "\nconst = ;\n");
  const { status, stdout, stderr } = spawnSync("bash", ["./build-script"], { cwd: folder, encoding: "utf8",
    env: { ...process.env, PATH: root + delimiter + process.env.PATH } });
  const right = broken ? status !== 0 : status === 0 && existsSync(join(folder, "public/build/loader/load-script.js"));
  console.log(`${broken ?? "all"} ${broken ? "broken" : "whole"}: build-script ends with ${status}${right ? "" : ", WRONG"}`);
  if (!right) console.log((stdout + stderr).split("\n").filter((line) => /error/i.test(line)).slice(0, 5).join("\n"));
  return right;
};
const right = [build("whole"), build("engine", "flexlight/flexlight.ts"), build("settings", "config-ui/config-ui.ts"), build("loader", "loader/load-script.ts")];
process.exit(right.every(Boolean) ? 0 : 1);
