import { lines } from "../lib/input.ts";
import { run } from "../lib/run.ts";

type Coords = [number, number];
type Operation = (field: number[][]) => void;

function part1(input: string) {
  let connections = readConnections(input);

  const fieldWidth = Math.sqrt(connections.size);

  // check if the connections are full
  //checkConnectionsAreFull(connections, fieldWidth);

  let field = buildField(fieldWidth, connections);

  return field[Math.trunc(fieldWidth / 2)][Math.trunc(fieldWidth / 2)];
}

function part2(input: string) {
  let connections = readConnections(input);

  const fieldWidth = Math.sqrt(connections.size);

  let field = buildField(fieldWidth, connections);

  // Detect correct orientation
  // according to these rules:

  let operations: Operation[] = [
    rotate,
    rotate,
    rotate,
    rotate,
    flip,
    rotate,
    rotate,
    rotate,
    rotate,
  ];
  for (let op of operations) {
    if (isCorrectOrientation(field)) break;

    op(field);
  }
  printField(field);

  let coords2026 = find2026Coords(field);
  return coords2026;
}

// rotate clockwise in place
// abc    gda
// def -> heb
// ghi    ifc
function rotate(field: number[][]): void {
  let temp = buildEmptyField(field.length);
  for (let i = 0; i < field.length; i++) {
    for (let j = 0; j < field.length; j++) {
      temp[j][field.length - 1 - i] = field[i][j];
    }
  }
  field = temp;
}

// flip vertically
// abc    ghi
// def -> def
// ghi    abc
function flip(field: number[][]): void {
  let temp = buildEmptyField(field.length);
  for (let i = 0; i < Math.trunc(field.length); i++) {
    temp[field.length - 1 - i] = field[i];
  }
  field = temp;
}

function isCorrectOrientation(field: number[][]): boolean {
  // - The light with ID 1 goes at coordinates 47,30.
  // - The light with ID 2 goes at coordinates 29,59.
  // - The light with ID 3 goes at coordinates 56,35.

  let [coord1, coord2, coord3] = findCoords(field);
  let dist12 = [coord2[0] - coord1[0], coord2[1] - coord1[1]]; // vector from 1 to 2
  let dist13 = [coord3[0] - coord1[0], coord3[1] - coord1[1]]; // vector from 1 to 3

  return (
    dist12[0] == 29 - 47 &&
    dist12[1] == 59 - 30 &&
    dist13[0] == 56 - 47 &&
    dist13[1] == 35 - 30
  );
}

function readConnections(input: string): Map<number, Set<number>> {
  let inputRows = lines(input);
  let connections = new Map<number, Set<number>>();
  inputRows.forEach((r) => {
    let splitted = r.split("-");
    let from = Number.parseInt(splitted[0]);
    let tos = splitted[1].split(",").map((str) => Number.parseInt(str));

    // Add connections from -> tos
    let fromConns = connections.get(from) ?? new Set<number>();
    tos.forEach((to) => {
      fromConns.add(to);
    });
    connections.set(from, fromConns);

    // Add connections to -> from
    tos.forEach((to) => {
      let conn = connections.get(to) ?? new Set<number>();
      conn.add(from);
      connections.set(to, conn);
    });
  });

  return connections;
}

function checkConnectionsAreFull(
  connections: Map<number, Set<number>>,
  fieldWidth: number,
): void {
  let maxConnections = 0;
  for (let i = fieldWidth; i > 1; i -= 2) {
    maxConnections += (i - 1) * 4 + (i - 2) * 4; // connections between the edge points + connections between edge points and internal points
  }
  let actualConnections = 0;
  connections.forEach((con) => (actualConnections += con.size));
  actualConnections /= 2;

  console.log(
    "Max connections:",
    maxConnections,
    "actual connections:",
    actualConnections,
  );
}

function buildField(
  width: number,
  connections: Map<number, Set<number>>,
): number[][] {
  let field: number[][] = buildEmptyField(width);

  // find corners and edges
  let corners = new Set<number>();
  let edges = new Set<number>();
  connections.forEach((conns, key) => {
    if (conns.size == 2) {
      corners.add(key);
    } else if (conns.size == 3) {
      edges.add(key);
    }
  });

  // Fill the field
  const [firstCorner] = corners;
  field[0][0] = firstCorner;
  //console.log("First corner", firstCorner);

  let prev = firstCorner;
  let [curr] = connections.get(firstCorner) ?? new Set<number>();
  for (let i = 1; curr != firstCorner; i++) {
    // upper edge excluding top-right corner
    if (i < width - 1) {
      field[0][i] = curr;
    }
    // right edge excluding bottom-right corner
    else if (i < width * 2 - 2) {
      field[i - width + 1][width - 1] = curr;
    }
    // lower edge excluding bottom-left
    else if (i < width * 3 - 3) {
      field[width - 1][width - 1 - (i - (width * 2 - 2))] = curr;
    }
    // left edge
    else {
      field[width - 1 - (i - (width * 3 - 3))][0] = curr;
    }
    let next =
      Array.from(connections.get(curr) ?? new Set<number>()).find(
        (val) => val != prev && (edges.has(val) || corners.has(val)),
      ) ?? 0;
    prev = curr;
    curr = next;
  }

  // Fill internal cells top to bottom
  for (let i = 0; i < width - 2; i++) {
    for (let j = 1; j < width - 1; j++) {
      let downValue =
        Array.from(connections.get(field[i][j]) ?? new Set<number>()).find(
          (val) =>
            field[i][j - 1] != val &&
            field[i][j + 1] != val &&
            (i == 0 || field[i - 1][j] != val),
        ) ?? 0;
      field[i + 1][j] = downValue;
    }
  }
  //printField(field);

  return field;
}

function buildEmptyField(width: number): number[][] {
  let result: number[][] = [];
  for (let i = 0; i < width; i++) {
    let row = new Array<number>(width);
    row.fill(0);
    result.push(row);
  }
  return result;
}

function printField(field: number[][]) {
  for (let i = 0; i < field.length; i++) {
    console.log(field[i].join(""));
  }
  console.log("\n");
}

function findCoords(field: number[][]): [Coords, Coords, Coords] {
  let coord1: Coords = [0, 0];
  let coord2: Coords = [0, 0];
  let coord3: Coords = [0, 0];
  for (let i = 0; i < field.length; i++) {
    for (let j = 0; j < field.length; j++) {
      if (field[i][j] == 1) {
        coord1 = [i, j];
      }
      if (field[i][j] == 2) {
        coord2 = [i, j];
      }
      if (field[i][j] == 3) {
        coord3 = [i, j];
      }
    }
  }

  return [coord1, coord2, coord3];
}

function find2026Coords(field: number[][]): Coords {
  // Assume orientation is correct so far
  let coord1: Coords = [0, 0];
  let coord2026: Coords = [0, 0];
  for (let i = 0; i < field.length; i++) {
    for (let j = 0; j < field.length; j++) {
      if (field[i][j] == 1) {
        coord1 = [i, j];
      }
      if (field[i][j] == 2026) {
        coord2026 = [i, j];
      }
    }
  }

  let dist1to2026 = [coord2026[0] - coord1[0], coord2026[1] - coord1[1]];
  // - The light with ID 1 goes at coordinates 47,30.
  return [47 + dist1to2026[0], 30 + dist1to2026[1]];
}

await run({ dir: import.meta.dir, part1, part2 });
