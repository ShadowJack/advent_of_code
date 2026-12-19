import gleam/dict
import gleam/int
import gleam/io
import gleam/list
import gleam/result
import gleam/set
import gleam/string
import simplifile

const day = "22"

const is_test = True

pub fn main() {
  let input = read_input()
  io.println("Part 1")
  let _ = part1(input) |> io.debug()
  io.println("Part 2")
  let _ = part2(input) |> io.debug()
}

fn read_input() {
  simplifile.read(
    "./src/day"
    <> day
    <> {
      case is_test {
        True -> "/test_"
        False -> "/"
      }
    }
    <> "input.txt",
  )
  |> result.unwrap("")
  |> string.split("\n")
  |> list.filter(fn(s) { s != "" })
  |> list.filter_map(int.parse)
}

fn part1(input) {
  input
  |> list.fold(0, fn(acc, x) { acc + generate(x, 2000) })
}

fn part2(input) {
  let caches =
    list.map(input, fn(seed) {
      let seq = generate_list(2000, [seed])
      list.range(4, 2000)
      |> list.fold(dict.new(), fn(acc, idx) {
        let assert [a, b, c, d, e] = list.drop(seq, idx - 4) |> list.take(5)
        let diffs = #(b - a, c - b, d - c, e - d)
        case dict.has_key(acc, diffs) {
          True -> acc
          False -> dict.insert(acc, diffs, e)
        }
      })
    })
  // find the best diff for all caches
  list.fold(caches, set.new(), fn(acc, cache) {
    dict.keys(cache) |> list.fold(acc, set.insert)
  })
  |> set.fold(0, fn(acc, diffs) {
    let curr_diff_val =
      list.fold(caches, 0, fn(acc, cache) {
        case dict.get(cache, diffs) {
          Ok(val) -> acc + val
          Error(_) -> acc
        }
      })
    case curr_diff_val > acc {
      True -> curr_diff_val
      False -> acc
    }
  })
}

fn generate(seed, n) {
  case n {
    0 -> seed
    _ -> {
      let step1 =
        seed
        |> int.bitwise_shift_left(6)
        |> int.bitwise_exclusive_or(seed)
        |> int.bitwise_and(0xFFFFFF)
      let step2 =
        step1
        |> int.bitwise_shift_right(5)
        |> int.bitwise_exclusive_or(step1)
        |> int.bitwise_and(0xFFFFFF)
      let step3 =
        step2
        |> int.bitwise_shift_left(11)
        |> int.bitwise_exclusive_or(step2)
        |> int.bitwise_and(0xFFFFFF)
      generate(step3, n - 1)
    }
  }
}

fn generate_list(n, acc) {
  case n {
    0 -> acc |> list.reverse() |> list.map(fn(x) { x % 10 })
    _ -> {
      let assert [seed, ..] = acc
      let step1 =
        seed
        |> int.bitwise_shift_left(6)
        |> int.bitwise_exclusive_or(seed)
        |> int.bitwise_and(0xFFFFFF)
      let step2 =
        step1
        |> int.bitwise_shift_right(5)
        |> int.bitwise_exclusive_or(step1)
        |> int.bitwise_and(0xFFFFFF)
      let step3 =
        step2
        |> int.bitwise_shift_left(11)
        |> int.bitwise_exclusive_or(step2)
        |> int.bitwise_and(0xFFFFFF)
      generate_list(n - 1, [step3, ..acc])
    }
  }
}
