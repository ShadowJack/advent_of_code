import { run } from "../lib/run.ts";

const allColors = ["r", "o", "y", "g", "b", "v"];
const colorIndices = new Map(
  Object.entries({ r: 0, o: 1, y: 2, g: 3, b: 4, v: 5 }),
);

function part1(input: string) {
  let instructions = input.split("");
  let allColors = ["r", "o", "y", "g", "b", "v"];
  let i = 0;
  let pathLen = 0;

  // Follow the instructions
  instructions.forEach((nextCol) => {
    do {
      i++;
      pathLen++;
      if (i >= allColors.length) {
        i = 0;
      }
    } while (allColors[i] != nextCol);
  });
  return pathLen;
}

function part2(input: string) {
  let instructions = input
    .split("")
    .reduce(
      (map, instruction) =>
        map.set(instruction, (map.get(instruction) ?? 0) + 1),
      new Map<string, number>(),
    );
  let pathLen = 0;
  let currColor = "r";

  // Rearrange the instructions and calc the longest possible path
  while (instructions.size > 0) {
    // Find the next best instruction
    let [nextColor, passed] = getNextInstruction(currColor, instructions);
    //console.log(nextColor, passed);

    pathLen += passed;
    // Remove instruction
    instructions.set(nextColor, (instructions.get(nextColor) ?? 1) - 1);
    if (instructions.get(nextColor) == 0) {
      instructions.delete(nextColor);
    }

    currColor = nextColor;
  }

  return pathLen;
}

function getNextInstruction(
  currColor: string,
  instructions: Map<string, number>,
): [string, number] {
  // Check each instruction and choose the best one based on distance from current position to the next color
  let nextColor = Array.from(instructions.keys()).sort(
    (a, b) => pathTo(currColor, b) - pathTo(currColor, a),
  )[0];
  let passed = pathTo(currColor, nextColor);
  return [nextColor, passed];
}

function pathTo(currColor: string, nextColor: string): number {
  let i = colorIndices.get(currColor) ?? 0;
  let j = colorIndices.get(nextColor) ?? 0;
  if (j > i) {
    return j - i;
  } else {
    return 6 - i + j;
  }
}

await run({ dir: import.meta.dir, part1, part2 });
