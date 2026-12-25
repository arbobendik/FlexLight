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

// The literal an expression of constants alone comes to, a truth or a number, undefined of any other
const literal = (expression: string, known: Map<string, string>): string | undefined => {
    let e = expression.replace(/\b[A-Za-z_]\w*\b/g, (name) => known.get(name) ?? name).replace(/\s+/g, "").replace(/\b(?:[ui]32|u?int)\((\d+)U?\)/g, "$1");
    for (let before = ""; before !== e;) {
        before = e;
        e = e.replace(/(?<!\w)\((true|false)\)/g, "$1").replace(new RegExp(`(?<!\\w)\\((${NUMBER})\\)`, "g"), "$1").replace(/!true/g, "false").replace(/!false/g, "true");
        e = e.replace(/select\(([^(),]+),([^(),]+),(true|false)\)/g, (_, a, b, c) => c === "true" ? b : a);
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

const continues = (body: Array<Statement>): boolean => body.some((s) => typeof s === "string" ? s === "continue;"
    : !/^(?:loop|for\b|while\b)/.test(s.head) && (continues(s.body) || continues(s.other ?? [])));

// Follows a body with the literals its variables hold, leaving out the branches they rule out. Returns what holds at its end,
// nothing where that is never reached; ways out of the innermost loop go to breaks
const fold = (body: Array<Statement>, before: Known, breaks: Array<Known>, calls: Known, writers: Set<string>): { body: Array<Statement>, after?: Known } => {
    const kept: Array<Statement> = [], known = new Map(before);
    const filled = (text: string) => text.replace(NAME, (name) => known.get(name)?.replace(/^-.*/, "($&)") ?? name);
    const value = (text: string) => literal(calls.size ? text.replace(/\b(\w+)\((?:[^()]|\((?:[^()]|\([^()]*\))*\))*\)/g, (call, name) => calls.get(name) ?? call) : text, known);
    for (const s of body) {
        if (typeof s === "string") {
            if (JUMP.test(s)) {
                if (s === "break;") breaks.push(known);
                return { body: [...kept, /^return\b/.test(s) ? filled(s) : s] };
            }
            const set = SET.exec(s), names = written([s], writers), v = set ? value(set[4]!) : undefined;
            // One that hands an address or a parameter to write stays as it is
            if (!set || names.some((name) => name !== set[2])) {
                kept.push(s);
                for (const name of names) known.delete(name);
                continue;
            }
            const text = v === "true" || v === "false" ? v : filled(set[4]!);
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
            kept.push({ head: s.head, body: block.body });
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
const FIELDS: Array<[string, string, string, string]> = [["COAT", "CoatFrame", "ior", "0.0"], ["COAT", "Weights", "p_coat", "0.0"], ["SHEEN", "SheenRow", "on", "false"], ["SHEEN", "SheenProfile", "on", "false"], ["SHEEN", "Weights", "p_sheen_velvet", "0.0"], ["TRANSLUCENT", "Weights", "translucent_share", "0.0"], ["ANISOTROPY", "AnisotropicFrame", "alphas.x", "0.0"], ["ANISOTROPY", "AnisotropicFrame", "alphas.y", "0.0"]];

// calls: the functions that return one literal whatever they are given, which this one joins if it does
const foldFunction = (name: string, text: string, given: Known, calls: Known, writers: Set<string>): string => {
    let source = text;
    for (const [constant, type, field, held] of FIELDS) if (given.get(constant) === "false")
        for (const [, wgsl, glsl] of text.matchAll(new RegExp(`\\b(\\w+) : ${type}\\b|\\b${type} (\\w+)\\b(?!\\()`, "g")))
            source = source.replace(new RegExp(`\\b${wgsl ?? glsl}\\.${field}\\b(?! = )`, "g"), held);
    const open = source.indexOf("{\n"), lines = source.slice(open + 2, -1).split("\n").map((l) => l.trim()).filter(Boolean);
    let printed = print(fold(parse(lines, { line: 0 }), given, [], calls, writers).body);
    const counts = new Map<string, number>();
    for (const [word] of printed.matchAll(/\b_S\d+\b/g)) counts.set(word, (counts.get(word) ?? 0) + 1);
    printed = printed.replace(/^\s*(?:var (_S\d+) : (?:Surface|Material|TreeSample|Weights|Facets)|(?:Surface|Material|TreeSample|Weights|Facets) (_S\d+)) = \w+;\n?/gm, (line, a, b) => counts.get(a ?? b) === 1 ? "" : line);
    const returned = new Set(Array.from(printed.matchAll(/^\s*return (.*);$/gm), ([, value]) => value!)), [only] = returned;
    if (returned.size === 1 && /^(true|false)$/.test(only!) && !writers.has(name) && !/ptr</.test(text)) calls.set(name, only!);
    return source.slice(0, open) + "{\n" + printed + "\n}";
};

// The program of the entry points for a scene's constants, FlexKernels' text between the host's: FlexKernels' branches they rule out
// go, and then the functions no entry point reaches, which a driver would compile for seconds although it never runs them
export const foldProgram = (before: string, kernels: string, after: string, constants: Record<string, number | boolean>, entries: Array<string>): string => {
    const given: Known = new Map(Object.entries(constants).map(([name, value]) => [name, String(Boolean(value))])), calls: Known = new Map();
    const writers = new Set(Array.from((before + kernels + after).matchAll(/^\w+ (\w+)\([^{;)]*\b(?:in)?out /gm), ([, name]) => name!));
    // Functions by number, as GLSL gives several one name
    const functions: Array<string> = [], named = new Map<string, Array<number>>(), reached = new Set<number>();
    const outside = (text: string, folded: boolean) => text.replace(FUNCTION, (source, name) => {
        named.set(name, [...named.get(name) ?? [], functions.length]);
        return `\u0000${functions.push(folded ? foldFunction(name, source, given, calls, writers) : source) - 1}\u0000`;
    });
    const program = outside(before, false) + outside(kernels, true) + outside(after, false);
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
