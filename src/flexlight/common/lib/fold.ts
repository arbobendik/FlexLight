"use strict";

// A statement of FlexKernels' generated WGSL or GLSL: a line, or a block under its heads, "if" with the "else" that follows it
type Statement = string | { head: string, body: Array<Statement>, other?: Array<Statement> };

const JUMP = /^(return\b.*|break|continue|discard);$/;

const parse = (lines: Array<string>, at: { line: number }): Array<Statement> => {
    const body: Array<Statement> = [];
    while (at.line < lines.length) {
        const line = lines[at.line++]!;
        if (line === "}") return body;
        if (line !== "{") { body.push(line); continue; }
        const last = body.at(-1), block = parse(lines, at);
        if (last === "else") {
            body.pop();
            (body.at(-1) as { other?: Array<Statement> }).other = block;
        } else if (typeof last === "string" && !/[;}]$/.test(last)) {
            body[body.length - 1] = { head: last, body: block };
        } else body.push({ head: "", body: block });
    }
    return body;
};

const print = (body: Array<Statement>, indent = "    "): string => body.map((s) => typeof s === "string" ? indent + s
    : `${s.head && `${indent}${s.head}\n`}${indent}{\n${print(s.body, indent + "    ")}\n${indent}}${s.other ? `\n${indent}else\n${indent}{\n${print(s.other, indent + "    ")}\n${indent}}` : ""}`).join("\n");

const NUMBER = String.raw`-?\d+(?:\.\d+)?(?:e[+-]?\d+)?[fuU]?`, COMPARED = new RegExp(`(?<![\\w.)])(${NUMBER})(==|!=|<=|>=|<|>)(${NUMBER})(?![\\w.(])`);
const SELECT_ARG = String.raw`(?:[^(),]|\([^()]*\))+`;
const SELECT_CONST = new RegExp(String.raw`\bselect\(\s*(${SELECT_ARG}),\s*(${SELECT_ARG}),\s*(true|false)\s*\)`, "g");
const SELECT_SAME = new RegExp(String.raw`\bselect\(\s*(${SELECT_ARG}),\s*\1,\s*[\w.]+\s*\)`, "g");
const PURE_CALL = /\b(?!u32|i32|f32|vec[234]|u?int)\w+\(/;

// The literal an expression of constants alone comes to, a truth or a number, undefined of any other
const literal = (expression: string, known: Map<string, string>): string | undefined => {
    let e = expression.replace(/\b[A-Za-z_]\w*\b/g, (name) => known.get(name) ?? name).replace(/\s+/g, "").replace(/\b(?:[ui]32|u?int)\((\d+)U?\)/g, "$1");
    for (let before = ""; before !== e;) {
        before = e;
        e = e.replace(/(?<!\w)\((true|false)\)/g, "$1").replace(new RegExp(`(?<!\\w)\\((${NUMBER})\\)`, "g"), "$1").replace(/!true/g, "false").replace(/!false/g, "true");
        e = e.replace(/select\(([^(),]+),([^(),]+),(true|false)\)/g, (_, a, b, c) => c === "true" ? b : a);
        e = e.replace(/select\(([^(),]+),\1,[^(),]+\)/g, "$1");
        e = e.replace(/(?<!\w)0>>(?:\([^()]*(?:\([^()]*\)[^()]*)*\)|[\w.]+)/g, "0");
        e = e.replace(/(?<!\w)(\d+)>>(\d+)(?!\w)/g, (_, a, b) => String(Number(a) >>> Number(b)));
        e = e.replace(/(?<!\w)(?:0&\d+|\d+&0)(?!\w)/g, "0").replace(/(?<!\w)(\d+)&(\d+)(?!\w)/g, (_, a, b) => String((Number(a) & Number(b)) >>> 0));
        e = e.replace(COMPARED, (_, a, operator, b) => {
            const x = parseFloat(a), y = parseFloat(b);
            return String(operator === "==" ? x === y : operator === "!=" ? x !== y : operator === "<" ? x < y : operator === ">" ? x > y : operator === "<=" ? x <= y : x >= y);
        });
        if (/^[truefals()!&|]*$/.test(e) && !/!\(/.test(e)) e = e.replace(/(true|false)&&(true|false)/, (_, a, b) => String(a === "true" && b === "true"));
        if (/^[truefals()!|]*$/.test(e) && !/!\(/.test(e)) e = e.replace(/(true|false)\|\|(true|false)/, (_, a, b) => String(a === "true" || b === "true"));
    }
    return e === "true" || e === "false" || new RegExp(`^${NUMBER}$`).test(e) ? e : undefined;
};

type Known = Map<string, string>;

const NAME = /(?<![@.])\b[A-Za-z_]\w*\b/g;

// What holds after either of two ways
const both = (a: Known | undefined, b: Known | undefined): Known | undefined => a && b ? new Map([...a].filter(([name, value]) => b.get(name) === value)) : a ?? b;

// What a statement declares or sets: the text in front of the name, the name, the type behind it and the value
const SET = /^((?:const )?[A-Za-z]\w* )?(\w+)( : [^=]+)? = (.*);$/;
// A literal a variable may stand for, a truth, a number or a number of a given type
const PLAIN = new RegExp(`^(?:true|false|${NUMBER}|(?:[ui]32|u?int)\\(\\d+U?\\))$`);

// The variables a statement may write, by name, by address or handed to a function that writes its parameters
const written = (body: Array<Statement>, writers: Set<string>): Array<string> => body.flatMap((s) => {
    if (typeof s !== "string") return [...written([s.head], writers), ...written(s.body, writers), ...written(s.other ?? [], writers)];
    const words = Array.from(s.matchAll(NAME), ([name]) => name);
    if (words.some((name) => writers.has(name))) return words;
    return [...Array.from(s.matchAll(/&\(*(\w+)/g), ([, name]) => name!), SET.exec(s)?.[2] ?? /^\w+/.exec(s)?.[0] ?? ""];
});

const breaksOut = (body: Array<Statement>): boolean => body.some((s) => typeof s === "string" ? s === "break;"
    : !/^(?:loop|for\b|while\b)/.test(s.head) && (breaksOut(s.body) || breaksOut(s.other ?? [])));

const continues = (body: Array<Statement>): boolean => body.some((s) => typeof s === "string" ? s === "continue;"
    : !/^(?:loop|for\b|while\b)/.test(s.head) && (continues(s.body) || continues(s.other ?? [])));

const unwrapLoop = (stmts: Array<Statement>, jump = "break;"): Array<Statement> | undefined => {
    const out: Array<Statement> = [], hasJump = jump === "break;" ? breaksOut : continues;
    const tailJump = (b: Array<Statement>) => b.at(-1) === jump && !hasJump(b.slice(0, -1));
    for (let i = 0; i < stmts.length; i++) {
        const s = stmts[i]!;
        if (typeof s === "string") {
            if (s === jump) return out;
            out.push(s);
            if (JUMP.test(s)) return out;
            continue;
        }
        if (/^(?:loop|for\b|while\b)/.test(s.head) || (!hasJump(s.body) && !hasJump(s.other ?? []))) { out.push(s); continue; }
        const rest = stmts.slice(i + 1);
        if (s.head === "" && tailJump(s.body)) return [...out, { head: "", body: s.body.slice(0, -1) }];
        if (!/^if\(/.test(s.head)) return undefined;
        const bJ = hasJump(s.body), oJ = hasJump(s.other ?? []);
        if (bJ && oJ) {
            const a = unwrapLoop(s.body, jump), b = unwrapLoop(s.other ?? [], jump);
            return a && b ? [...out, { head: s.head, body: a, ...(b.length && { other: b }) }] : undefined;
        }
        if (bJ && tailJump(s.body)) {
            const b = unwrapLoop([...(s.other?.length ? [{ head: "", body: s.other }] : []), ...rest], jump);
            return b ? [...out, { head: s.head, body: s.body.slice(0, -1), ...(b.length && { other: b }) }] : undefined;
        }
        if (oJ && tailJump(s.other ?? [])) {
            const a = unwrapLoop([...(s.body.length ? [{ head: "", body: s.body }] : []), ...rest], jump);
            return a ? [...out, { head: s.head, body: a, ...(s.other!.length > 1 && { other: s.other!.slice(0, -1) }) }] : undefined;
        }
        return undefined;
    }
    return jump === "continue;" ? out : undefined;
};

const simplify = (text: string): string => {
    let out = text;
    for (let before = ""; before !== out;) {
        before = out;
        out = out.replace(SELECT_CONST, (m, a, b, c) => b.includes("environment_map_size") || PURE_CALL.test(a) || PURE_CALL.test(b) ? m : c === "true" ? b : a)
            .replace(SELECT_SAME, "$1");
    }
    return out;
};

// Follows a body with the literals its variables hold, leaving out the branches they rule out. Returns what holds at its end,
// nothing where that is never reached; ways out of the innermost loop go to breaks
const fold = (body: Array<Statement>, before: Known, breaks: Array<Known>, calls: Known, writers: Set<string>): { body: Array<Statement>, after?: Known } => {
    const kept: Array<Statement> = [], known = new Map(before);
    const filled = (text: string) => simplify(text.replace(NAME, (name) => known.get(name)?.replace(/^-.*/, "($&)") ?? name));
    const value = (text: string) => literal(calls.size ? text.replace(/\b(\w+)\((?:[^()]|\((?:[^()]|\([^()]*\))*\))*\)/g, (call, name) => calls.get(name) ?? call) : text, known);
    for (const s of body) {
        if (typeof s === "string") {
            if (JUMP.test(s)) {
                if (s === "break;") breaks.push(known);
                return { body: [...kept, /^return\b/.test(s) ? filled(s) : s] };
            }
            const set = SET.exec(s), names = written([s], writers), v = set ? value(set[4]!) : undefined;
            // One that hands an address or a parameter to write stays as it is, except indexed array writes whose index/value fold
            if (!set || names.some((name) => name !== set[2])) {
                const elem = /^(\w+)\[([^\]]+)\] = (.*);$/.exec(s);
                kept.push(elem && !writers.has(elem[1]!) && !/&/.test(elem[3]!) ? `${elem[1]}[${filled(elem[2]!)}] = ${filled(elem[3]!)};` : s);
                for (const name of names) known.delete(name);
                continue;
            }
            const typed = v !== undefined && /^\d+$/.test(v) && set[3] === " : u32" ? `u32(${v})` : undefined;
            const text = v === "true" || v === "false" ? v : typed ?? filled(set[4]!);
            kept.push(`${set[1] ?? ""}${set[2]}${set[3] ?? ""} = ${text};`);
            known.delete(set[2]!);
            if (PLAIN.test(text)) known.set(set[2]!, text);
            continue;
        }
        const condition = /^if\((.*)\)$/.exec(s.head)?.[1], truth = condition === undefined ? undefined : value(condition);
        let after: Known | undefined;
        if (truth !== undefined || s.head === "") {
            const block = fold((truth === "false" ? s.other : s.body) ?? [], known, breaks, calls, writers);
            if (block.body.length) kept.push({ head: "", body: block.body });
            after = block.after;
        } else if (condition !== undefined) {
            const a = fold(s.body, known, breaks, calls, writers), b = fold(s.other ?? [], known, breaks, calls, writers);
            kept.push({ head: /&/.test(condition.replace(/&&/g, "")) ? s.head : `if(${filled(condition)})`, body: a.body, ...(b.body.length && { other: b.body }) });
            after = both(a.after, b.after);
        } else {
            // A loop whose first turn always leaves runs once; what any other writes isn't known on its next turn
            let start = new Map(known), ways: Array<Known> = [], block: { body: Array<Statement>, after?: Known };
            if (s.head === "loop") {
                block = fold(s.body, start, ways, calls, writers);
                if (block.after || continues(block.body)) {
                    start = new Map(known), ways = [];
                    for (const name of written([s], writers)) start.delete(name);
                    block = fold(s.body, start, ways, calls, writers);
                }
            } else {
                for (const name of written([s], writers)) start.delete(name);
                block = fold(s.body, start, ways, calls, writers);
            }
            const unwrapped = s.head === "loop" && !block.after && !continues(block.body) ? unwrapLoop(block.body) : undefined;
            if (unwrapped) {
                if (unwrapped.length) kept.push({ head: "", body: unwrapped });
            } else kept.push({ head: s.head, body: block.body });
            after = s.head === "loop" ? ways.reduce<Known | undefined>(both, undefined) : start;
        }
        if (!after) {
            // Firefox's compiler wants a return after a loop that never ends
            const last = body.at(-1)!;
            if (s.head === "loop" && s !== last && typeof last === "string" && /^return\b/.test(last)) kept.push(last);
            return { body: kept };
        }
        known.clear();
        for (const [name, literal] of after) known.set(name, literal);
    }
    return { body: kept, after: known };
};

// A function to its closing brace at the start of a line or on its own line, with the attributes in front, in WGSL or GLSL
const FUNCTION = /^(?:(?:@[^\n]*\n)*(?:@[^\n]* )?fn|(?!struct\b|const\b|uniform\b|layout\b|return\b|else\b)[A-Za-z]\w*) (\w+)\((?:[^\n;]*\{[^\n]*\}$|[^{;]*\{\n[^]*?^\}$)/gm;

// What FlexKernels' records hold where a constant is off: a coat's frame has no IOR, a sheen's row is none
const FIELDS: Array<[string, string, string, string]> = [["COAT", "CoatFrame", "ior", "0.0"], ["COAT", "Weights", "p_coat", "0.0"], ["COAT", "Material", "coat", "0.0"], ["COAT", "Surface", "material\\.coat", "0.0"], ["SHEEN", "SheenRow", "on", "false"], ["SHEEN", "SheenProfile", "on", "false"], ["SHEEN", "Weights", "p_sheen_velvet", "0.0"], ["TRANSLUCENT", "Weights", "translucent_share", "0.0"], ["ANISOTROPY", "AnisotropicFrame", "alphas.x", "0.0"], ["ANISOTROPY", "AnisotropicFrame", "alphas.y", "0.0"], ["ANISOTROPY", "Material", "anisotropy", "0.0"], ["ANISOTROPY", "Surface", "material\\.anisotropy", "0.0"], ["DISPERSION", "Material", "dispersion", "0.0"], ["DISPERSION", "Surface", "material\\.dispersion", "0.0"], ["TRANSMISSION", "Material", "transmission", "0.0"], ["TRANSMISSION", "Surface", "material\\.transmission", "0.0"], ["TRANSMISSION", "Weights", "p_refract", "0.0"], ["METALLIC", "Material", "metallic", "0.0"], ["METALLIC", "Surface", "material\\.metallic", "0.0"]];
const PURE_FNS = /\b(?:select|array|ManifoldPoint_0|bounceKind|dot|cross|abs|min|max|sign|normalize|length|sqrt|pow|exp|log|clamp|mix|all|any|bitcast|extractBits|insertBits|rgb_to_greyscale|isTranslucent_0|arrivalLobe_0|wrongSide_0|resamplingTarget|NEEVertex_has_0|\w+_x24init_\d+)\b/g;
const isPure = (expr: string): boolean => !expr.includes("&") && !PURE_CALL.test(expr.replace(PURE_FNS, "u32"));

// calls: the functions that return one literal whatever they are given, which this one joins if it does
const foldFunction = (name: string, text: string, given: Known, calls: Known, writers: Set<string>): string => {
    let source = text;
    for (const [constant, type, field, held] of FIELDS) if (given.get(constant) === "false")
        for (const [, wgsl, glsl] of text.matchAll(new RegExp(`\\b(\\w+) : ${type}\\b|\\b${type} (\\w+)\\b(?!\\()`, "g")))
            source = source.replace(new RegExp(`\\b${wgsl ?? glsl}\\.${field}\\b(?! = )`, "g"), held);
    if (given.get("TRANSLUCENT") === "false") source = source.replace(/\brgb_to_greyscale\(\w+(?:\.\w+)*\.translucent\)/g, "0.0");
    const open = source.indexOf("{\n"), lines = source.slice(open + 2, -1).split("\n").map((l) => l.trim()).filter(Boolean);
    let printed = print(fold(parse(lines, { line: 0 }), given, [], calls, writers).body);
    const outLines = printed.split("\n");
    const aliasRx = /^\s*var (_S\d+) : (?:Surface|TreeSample|Material|Weights|Facets|Hit|Ray|Reservoir|Domain|array<[^>]+>) = (\w+);$/;
    for (let i = 0; i < outLines.length; i++) {
        const m = aliasRx.exec(outLines[i]!);
        if (!m || m[1] === m[2]) continue;
        const alias = m[1]!, src = m[2]!;
        const aWord = new RegExp(`\\b${alias}\\b`, "g"), aWrite = new RegExp(`(?:\\b${alias}(?:\\.[\\w.]+|\\[[^\\]]+\\])*\\s*=|&\\(?${alias}\\b)`);
        const sWrite = new RegExp(`(?:\\b${src}(?:\\.[\\w.]+|\\[[^\\]]+\\])*\\s*=|&\\(?${src}\\b)`);
        let last = -1, checkEnd = -1, ok = true, depth = 0;
        const loopDepths: Array<{ d: number, active: boolean }> = [];
        for (let j = i + 1; j < outLines.length; j++) {
            const line = outLines[j]!.trim(), prev = j > i + 1 ? outLines[j - 1]!.trim() : "";
            if (line === "{") { depth++; if (/^(?:loop|for\b|while\b)/.test(prev)) loopDepths.push({ d: depth, active: false }); }
            else if (line === "}") {
                if (loopDepths.length && loopDepths.at(-1)!.d === depth) { if (loopDepths.pop()!.active) checkEnd = Math.max(checkEnd, j); }
                if (depth === 0) break;
                depth--;
            }
            if (aWord.test(line)) {
                aWord.lastIndex = 0;
                if (aWrite.test(line) || new RegExp(`\\bvar\\s+${alias}\\b`).test(line)) { ok = false; break; }
                last = j; checkEnd = Math.max(checkEnd, j);
                for (const l of loopDepths) l.active = true;
            }
        }
        if (!ok || last < 0) continue;
        for (let j = i + 1; j <= checkEnd; j++) if (sWrite.test(outLines[j]!)) { ok = false; break; }
        if (!ok) continue;
        outLines[i] = "";
        for (let j = i + 1; j <= last; j++) outLines[j] = outLines[j]!.replace(aWord, src);
    }
    printed = outLines.filter((l) => l.length > 0).join("\n");
    const isWgsl = /^(?:@|fn\b)/.test(text);
    const params = new Set(Array.from(source.slice(0, open).matchAll(NAME), ([w]) => w));
    for (let pass = 0; pass < 8; pass++) {
        const ls = printed.split("\n"), decls = new Set<string>(), reads = new Set<string>(), impure = new Set<string>();
        for (const raw of ls) {
            const t = raw.trim();
            const d0 = isWgsl ? /^(?:var|const) (\w+) : [^=;]+;$/.exec(t) : null;
            if (d0) { decls.add(d0[1]!); continue; }
            const asgn = isWgsl ? /^(?:(var|const) )?(\w+)(?: : [^=]+)? = (.*);$/.exec(t) : /^(?:(?:Surface|Material|TreeSample|Weights|Facets) )?(_S\d+) = (.*);$/.exec(t);
            if (asgn) {
                const v = isWgsl ? asgn[2]! : asgn[1]!, rhs = isWgsl ? asgn[3]! : asgn[2]!;
                if (!isWgsl || asgn[1]) decls.add(v);
                if (!isPure(rhs)) impure.add(v);
                for (const [w] of rhs.matchAll(NAME)) reads.add(w);
                continue;
            }
            for (const [w] of t.matchAll(NAME)) reads.add(w);
        }
        const dead = new Set([...decls].filter((v) => !params.has(v) && !reads.has(v) && !impure.has(v)));
        const keptLines = dead.size ? ls.filter((raw) => {
            const t = raw.trim();
            const d0 = isWgsl ? /^(?:var|const) (\w+) : [^=;]+;$/.exec(t) : null;
            if (d0) return !dead.has(d0[1]!);
            const asgn = isWgsl ? /^(?:(var|const) )?(\w+)(?: : [^=]+)? = (.*);$/.exec(t) : /^(?:(?:Surface|Material|TreeSample|Weights|Facets) )?(_S\d+) = (.*);$/.exec(t);
            return !(asgn && dead.has(isWgsl ? asgn[2]! : asgn[1]!));
        }) : ls;
        let next = keptLines.join("\n");
        if (isWgsl) next = next.replace(/^([ \t]*)else\n\1\{\n(?:\n)?\1\}\n/gm, "").replace(/^([ \t]*)if\(([^\n]+)\)\n\1\{\n(?:\n)?\1\}\n(?!\1else\b)/gm, (m, _, c) => isPure(c) ? "" : m);
        if (next === printed) break;
        printed = next;
    }
    const returned = new Set(Array.from(printed.matchAll(/^\s*return (.*);$/gm), ([, value]) => value!)), [only] = returned;
    if (returned.size === 1 && /^(true|false)$/.test(only!) && !writers.has(name) && !/ptr</.test(text)) calls.set(name, only!);
    return source.slice(0, open) + "{\n" + printed + "\n}";
};

// The host's text for a scene's constants: of the lines between #if NAME and #endif those before #else where the constant holds, else
// those after it, so that a scene without it keeps its text
export const given = (text: string, constants: Record<string, number | boolean>): string =>
    text.replace(/^#if ([\w |]+)\n([^]*?)(?:#else\n([^]*?))?#endif\n/gm, (_, expr, held, not = "") =>
        expr.split("||").some((name: string) => constants[name.trim()]) ? held : not);

// The program of the entry points for a scene's constants, FlexKernels' text between the host's: FlexKernels' branches they rule out
// go, and then the functions no entry point reaches, which a driver would compile for seconds although it never runs them
export const foldProgram = (before: string, kernels: string, after: string, constants: Record<string, number | boolean>, entries: Array<string>): string => {
    const known: Known = new Map(Object.entries(constants).map(([name, value]) => [name, String(Boolean(value))])), calls: Known = new Map();
    const writers = new Set(Array.from((before + kernels + after).matchAll(/^\w+ (\w+)\([^{;)]*\b(?:in)?out /gm), ([, name]) => name!));
    // Functions by number, as GLSL gives several one name
    const functions: Array<string> = [], named = new Map<string, Array<number>>(), reached = new Set<number>();
    const outside = (text: string, folded: boolean) => text.replace(FUNCTION, (source, name) => {
        named.set(name, [...named.get(name) ?? [], functions.length]);
        return `\u0000${functions.push(folded ? foldFunction(name, source, known, calls, writers) : source) - 1}\u0000`;
    });
    const program = outside(given(before, constants), false) + outside(kernels, true) + outside(given(after, constants), false);
    const visit = (name: string) => {
        for (const index of named.get(name) ?? []) if (!reached.has(index)) {
            reached.add(index);
            for (const [word] of functions[index]!.matchAll(NAME)) visit(word);
        }
    };
    entries.forEach(visit);
    return program.replace(/\u0000(\d+)\u0000/g, (_, index) => reached.has(Number(index)) ? functions[index]! : "");
};

// The path tracer's program of some of its entry points for a scene's constants
export type PathTracerShader = (constants: Record<string, number>, entries: Array<string>) => string;
