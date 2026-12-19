import { grid } from "../lib/input.ts";
import { run } from "../lib/run.ts";

function part1(input: string) {
  let field = grid(input);
  let result = 0;
  // for each point try to find all the squares starting from it
  for (let i = 0; i < field.length; i++) {
    for (let j = 0; j < field[0].length; j++) {
      result += countSquares(field, i, j);
    }
  }
  return result;
}

function part2(input: string) {
  let field = grid(input);
  let result = 0;
  // for each point try to find all the squares starting from it
  for (let i = 0; i < field.length; i++) {
    for (let j = 0; j < field[0].length; j++) {
      result += countSquaresWithRotation(field, i, j);
    }
  }
  return result;
}

function countSquares(field: string[][], i: number, j: number): number {
  if (field[i][j] != "#") {
    return 0;
  }

  let count = 0;
  for (let width = 1; width < field.length - Math.max(i, j); width++) {
    if (
      field[i][j + width] == "#" &&
      field[i + width][j] == "#" &&
      field[i + width][j + width] == "#"
    ) {
      count++;
    }
  }

  return count;
}

function countSquaresWithRotation(
  field: string[][],
  i: number,
  j: number,
): number {
  if (field[i][j] != "#") {
    return 0;
  }

  let count = 0;
  // TODO: check all points to the right and down if they are trees
  for (let right = 1; right < field.length - Math.max(i, j); right++) {
    for (let down = 0; down < field.length - i; down++) {
      if (
        i + down < field.length &&
        j + right < field.length &&
        field[i + down][j + right] == "#" &&
        i + down + right < field.length &&
        j + right - down < field.length &&
        field[i + down + right][j + right - down] == "#" &&
        i + right < field.length &&
        j - down < field.length &&
        field[i + right][j - down] == "#"
      ) {
        count++;
      }
    }
  }

  return count;
}

await run({ dir: import.meta.dir, part1, part2 });
