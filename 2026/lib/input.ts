import { join } from "node:path";

/**
 * Read a file that sits next to the calling day's script.
 * Usage: `await readInput(import.meta.dir)` or `await readInput(import.meta.dir, "example.txt")`
 */
export async function readInput(dir: string, file = "input.txt"): Promise<string> {
  const f = Bun.file(join(dir, file));
  if (!(await f.exists())) {
    throw new Error(`Missing ${file} in ${dir} — paste your puzzle input there.`);
  }
  return (await f.text()).replace(/\r\n/g, "\n").trimEnd();
}

export const lines = (text: string): string[] => text.split("\n");

/** Blocks separated by blank lines. */
export const blocks = (text: string): string[] => text.split(/\n\s*\n/);

/** Every integer (incl. negatives) found anywhere in the text. */
export const ints = (text: string): number[] => (text.match(/-?\d+/g) ?? []).map(Number);

/** Grid of characters. */
export const grid = (text: string): string[][] => lines(text).map((l) => [...l]);
