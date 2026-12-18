import { lines } from "../lib/input.ts";
import { run } from "../lib/run.ts";

function part1(input: string) {
  return lines(input).length;
}

function part2(input: string) {
  return "TODO";
}

await run({ dir: import.meta.dir, part1, part2 });
