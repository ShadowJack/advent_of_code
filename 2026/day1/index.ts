import { ints } from "../lib/input.ts";
import { run } from "../lib/run.ts";

function part1(input: string) {
  return take3(input, "desc");
}

function part2(input: string) {
  return take3(input, "asc");
}

function take3(input: string, order: "asc" | "desc") {
  let list = ints(input);
  let dict = list.reduce((result, n) => {
    let currCount = result.get(n) ?? 0;
    result.set(n, currCount + 1);
    return result;
  }, new Map<number, number>());
  let comparator =
    order === "asc"
      ? (a: [number, number], b: [number, number]) => a[1] - b[1]
      : (a: [number, number], b: [number, number]) => b[1] - a[1];
  let top3 = Array.from(dict.entries())
    .sort(comparator)
    .slice(0, 3)
    .map(([num, _count]) => num);
  return top3.reduce((mult, n) => mult * n, 1);
}

await run({ dir: import.meta.dir, part1, part2 });
