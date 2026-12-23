import { run } from "../lib/run.ts";

type OpName = string;
type Operation = {
  apply: (num: number) => number;
  name: OpName;
};

function part1(input: string) {
  let buttons = input.split(" ");
  let operations = buttons.map(parseOperation);

  // BFS for the depth of 3
  let result = 0;
  let queue: [number, OpName[]][] = [[0, []]];
  let visited = new Map<number, OpName[]>();
  visited.set(0, []);

  while (queue.length > 0) {
    let [val, prevOps] = queue.shift() ?? [0, []];
    operations.forEach((op) => {
      let nextVal = op.apply(val);
      if (!visited.has(nextVal)) {
        visited.set(nextVal, [...prevOps, op.name]);
        result += nextVal;
        if (prevOps.length < 2) {
          queue.push([nextVal, [...prevOps, op.name]]);
        }
      }
    });
  }

  //Array.from(visited)
  //  .sort((a, b) => a[0] - b[0])
  //  .forEach(([num, ops]) => console.log(`${num}: ${ops}`));

  return result;
}

function part2(input: string) {
  let buttons = input.split(" ");
  let operations = buttons.map(parseOperation);

  // BFS
  let result = 0;
  let queue: [number, OpName[]][] = [[0, []]];
  let visited = new Map<number, OpName[]>();
  visited.set(0, []);

  while (queue.length > 0) {
    let [val, prevOps] = queue.shift() ?? [0, []];
    operations.forEach((op) => {
      let nextVal = op.apply(val);
      if (!visited.has(nextVal) && nextVal < 10000) {
        result += nextVal;
        visited.set(nextVal, [...prevOps, op.name]);
        queue.push([nextVal, [...prevOps, op.name]]);
      }
    });
  }

  return result;
}

function parseOperation(str: string): Operation {
  // oct
  if (str == "[oct]") {
    return oct;
  }
  // backspace
  if (str == "[bksp]") {
    return bksp;
  }
  // [A]
  if (str.length == 3) {
    let a = Number.parseInt(str[1]);
    return appender(a);
  }
  // [*A]
  if (str[1] == "*") {
    let a = Number.parseInt(str[2]);
    return multiplier(a);
  }
  // [/A]
  if (str[1] == "/") {
    let a = Number.parseInt(str[2]);
    return divider(a);
  }
  // [A->B]
  let a = Number.parseInt(str[1]);
  let b = Number.parseInt(str[4]);
  return replacer(a, b);
}

// Convert number from decimal to octal
const oct = {
  apply: (num: number) => Number.parseInt(num.toString(8)),
  name: "[oct]",
};

const bksp = { apply: (num: number) => Math.trunc(num / 10), name: "[bksp]" };

function appender(digit: number): Operation {
  return {
    apply: (num: number) => {
      if (num == 0) return digit;
      return num * 10 + digit;
    },
    name: `[${digit}]`,
  };
}

function multiplier(digit: number): Operation {
  return { apply: (num: number) => num * digit, name: `[*${digit}]` };
}

function divider(digit: number): Operation {
  return {
    apply: (num: number) => Math.trunc(num / digit),
    name: `[/${digit}]`,
  };
}

function replacer(a: number, b: number): Operation {
  return {
    apply: (num: number) =>
      Number.parseInt(
        num.toString().replace(new RegExp(a.toString(), "g"), b.toString()),
      ),
    name: `[${a}->${b}]`,
  };
}

await run({ dir: import.meta.dir, part1, part2 });
