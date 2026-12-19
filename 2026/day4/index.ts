import { lines } from "../lib/input.ts";
import { run } from "../lib/run.ts";

function part1(input: string) {
  return lines(input).reduce((sum, line) => sum + calcPrice(line), 0);
}

function part2(input: string) {
  return calcPrice(input.replace(/[\r\n]+/g, ""));
}

function calcPrice(line: string): number {
  // for every instructions length check if a barcode has
  // a subsequence of this length repeating up until the end
  // with the same known characters placed at the same place
  // or they don't intersect at all
  for (let len = 1; len <= line.length; len++) {
    if (canBePrinted(line, len)) {
      return len;
    }
  }
  return line.length;
}

function canBePrinted(line: string, subLen: number): boolean {
  let extensionLen =
    line.length % subLen == 0 ? 0 : subLen - (line.length % subLen);
  let extended = line.padEnd(line.length + extensionLen, "?");
  for (let j = 0; j < subLen; j++) {
    let character = "?";
    for (let i = 0; i < extended.length / subLen; i++) {
      let testChar = extended[i * subLen + j];
      if (character == "?") {
        character = testChar;
      } else if (testChar != character && testChar != "?") {
        return false;
      }
    }
  }
  return true;
}

await run({ dir: import.meta.dir, part1, part2 });
