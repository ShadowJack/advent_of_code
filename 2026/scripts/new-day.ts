// Usage: bun run new <day-number>   e.g. `bun run new 2`
import { join } from "node:path";

const n = Number(process.argv[2]);
if (!Number.isInteger(n) || n < 1) {
  console.error("Usage: bun run new <day-number>");
  process.exit(1);
}

const root = join(import.meta.dir, "..");
const dir = join(root, `day${n}`);

if (await Bun.file(join(dir, "index.ts")).exists()) {
  console.error(`day${n} already exists.`);
  process.exit(1);
}

await Bun.write(join(dir, "index.ts"), await Bun.file(join(root, "scripts/template.ts")).text());
await Bun.write(join(dir, "input.txt"), "");
await Bun.write(join(dir, "example.txt"), "");

const pkgPath = join(root, "package.json");
const pkg = await Bun.file(pkgPath).json();
pkg.scripts[`day${n}`] = `bun run day${n}/index.ts`;
await Bun.write(pkgPath, JSON.stringify(pkg, null, 2) + "\n");

console.log(`Created day${n}/ and added "npm run day${n}". Paste input into day${n}/input.txt.`);
