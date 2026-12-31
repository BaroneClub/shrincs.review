import { readdirSync, readFileSync, statSync } from "node:fs";
import { join } from "node:path";

const root = "/tmp/bc-java-p521";
const commit = "bf18de6ecbe984779609e940abcda8617a58854f";
const testDir = join(root, "core/src/test/java/org/bouncycastle/math/ec/custom/sec/test");
const expectedFiles = [
  "SecP128R1FieldTest.java",
  "SecP256R1FieldTest.java",
  "SecP384R1FieldTest.java",
];

const files = readdirSync(testDir).filter((name) => name.endsWith(".java")).sort();
if (JSON.stringify(files) !== JSON.stringify(expectedFiles)) {
  throw new Error(`unexpected field test inventory: ${JSON.stringify(files)}`);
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
const directHelperHits = javaTests.filter((path) =>
  readFileSync(path, "utf8").includes("SecP521R1Field.isZero"));
const testClassHits = javaTests.filter((path) =>
  readFileSync(path, "utf8").includes("SecP521R1FieldTest"));
if (directHelperHits.length !== 0 || testClassHits.length !== 0) {
  throw new Error(`unexpected references: ${[...directHelperHits, ...testClassHits]}`);
}

const P = [...Array(16).fill(0xFFFFFFFF), 0x1FF];
const canonicalZero = Array(17).fill(0);
function equalToZero(words) {
  let d = 0;
  for (const word of words) d |= word;
  return d === 0 ? 1 : 0;
}
const modulusResult = equalToZero(P);
const canonicalResult = equalToZero(canonicalZero);
if (modulusResult !== 0 || canonicalResult !== 1) throw new Error("word model failed");

console.log(`commit: ${commit}`);
console.log(`field test files: ${files.join(", ")}`);
console.log(`SecP521R1FieldTest.java present: ${files.includes("SecP521R1FieldTest.java")}`);
console.log(`direct SecP521R1Field.isZero references in test Java: ${directHelperHits.length}`);
console.log(`SecP521R1FieldTest references in test Java: ${testClassHits.length}`);
console.log(`isZero(P): ${modulusResult}`);
console.log(`isZero(new int[17]): ${canonicalResult}`);
console.log("Java sources were read but not executed; the result uses the Nat.equalToZero word model.");
