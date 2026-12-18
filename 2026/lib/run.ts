import { readInput } from "./input.ts";

type Solver = (input: string) => unknown | Promise<unknown>;

interface Day {
  /** Pass `import.meta.dir` from the day's index.ts */
  dir: string;
  part1: Solver;
  part2?: Solver;
}

/**
 * Runs both parts and prints answers with timing.
 * Flags: `--example` (or `-e`) uses example.txt instead of input.txt.
 */
export async function run({ dir, part1, part2 }: Day): Promise<void> {
  const useExample = process.argv.includes("--example") || process.argv.includes("-e");
  const file = useExample ? "example.txt" : "input.txt";
  const input = await readInput(dir, file);
  console.log(`Input: ${file}`);

  for (const [name, solver] of [["Part 1", part1], ["Part 2", part2]] as const) {
    if (!solver) continue;
    const start = performance.now();
    const answer = await solver(input);
    const ms = (performance.now() - start).toFixed(1);
    console.log(`${name}: ${answer}  (${ms}ms)`);
  }
}
