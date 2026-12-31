import { readdirSync, readFileSync, statSync } from "node:fs";
import { join } from "node:path";

const root = "/tmp/bc-java-p521";
const source = readFileSync(join(root, "core/src/main/java/org/bouncycastle/math/ec/custom/sec/SecP521R1Field.java"), "utf8");
if (!source.includes("while (0 == Nat.lessThan(17, z, P));") || !source.includes("while (0 != isZero(z));")) {
  throw new Error("expected random and randomMult loop forms were not found");
}

function walk(directory) {
  const result = [];
  for (const name of readdirSync(directory)) {
    const path = join(directory, name);
    if (statSync(path).isDirectory()) result.push(...walk(path));
    else if (path.endsWith(".java")) result.push(path);
  }
  return result;
}

const javaTests = walk(join(root, "core/src/test/java"));
const randomMultHits = javaTests.filter((path) => readFileSync(path, "utf8").includes("SecP521R1Field.randomMult"));
const fieldTestFiles = readdirSync(join(root, "core/src/test/java/org/bouncycastle/math/ec/custom/sec/test"))
  .filter((name) => name.endsWith(".java")).sort();

const P16 = 0x1FF;
const P = [...Array(16).fill(0xFFFFFFFF), P16];
function isZero(words) {
  let d = 0;
  for (const word of words) d |= word;
  return d === 0 ? 1 : 0;
}
function lessThan(x, y) {
  for (let i = x.length - 1; i >= 0; --i) {
    const xi = x[i] >>> 0;
    const yi = y[i] >>> 0;
    if (xi !== yi) return xi < yi ? 1 : 0;
  }
  return 0;
}
class ControlledRandom {
  constructor() { this.calls = 0; }
  nextBytes(output) {
    const value = this.calls++;
    for (let i = 0; i < output.length; ++i) output[i] = value;
  }
}
function random(rng, z) {
  const bb = new Array(17 * 4);
  do {
    rng.nextBytes(bb);
    for (let i = 0; i < 17; ++i) {
      z[i] = (bb[4 * i] | (bb[4 * i + 1] << 8) | (bb[4 * i + 2] << 16) | (bb[4 * i + 3] << 24)) >>> 0;
    }
    z[16] &= P16;
  } while (lessThan(z, P) === 0);
}
function randomMult(rng, z) {
  do random(rng, z);
  while (isZero(z) !== 0);
}

const rng = new ControlledRandom();
const z = Array(17).fill(0);
randomMult(rng, z);
if (rng.calls !== 2 || isZero(z) !== 0) throw new Error("zero retry model failed");

console.log("SecP521R1Field.randomMult references in test Java:", randomMultHits.length);
console.log("custom field test files:", fieldTestFiles.join(", "));
console.log("controlled random calls:", rng.calls);
console.log("final output is nonzero:", isZero(z) === 0);
console.log("The model uses 68 zero bytes first and 68 0x01 bytes second; no upstream Java was executed.");
