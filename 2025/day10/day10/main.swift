//
//  main.swift
//  day10
//
//  Created by Константин Павловский on 10.12.2025.
//

import Accelerate
import Foundation

let input = readInput(forTest: false)

let result1 =
    input
    .reduce(0) {
        $0 + $1.findLightsProgram().count
    }

print("Part 1: \(result1)")

let result2 =
    input
    .reduce(0) {
        $0 + $1.findJoltajesProgram().reduce(0, +)
    }

print("Part 2: \(result2)")

struct Machine {
    let lights: UInt16
    let lightsOperations: [UInt16]
    let joltajeOperations: [[Int]]
    let joltajes: [Int]

    var joltajeOperationsMatrix: [[Int]] {
        // represent each op as a column of zeroes and ones
        // join all columns into a matrix
        let columns = joltajeOperations.map {
            (opIndexes) in
            stride(from: 0, to: self.joltajes.count, by: 1)
                .map {
                    if opIndexes.contains($0) { 1 } else { 0 }
                }
        }
        var rows: [[Int]] = []
        for i in 0..<columns[0].count {
            rows.append(columns.map { $0[i] })
        }
        return rows
    }

    private static let regex = /^\[(.*)\] (.*) {(.*)}$/

    init(from str: String) {
        let regexResult = try! Machine.regex.wholeMatch(in: str)
        self.lights = String(regexResult!.output.1)
            .enumerated()
            .map {
                (tuple) in
                switch tuple.1 {
                case ".": (tuple.0, 0)
                case "#": (tuple.0, 1)
                default: (tuple.0, 0)
                }
            }
            .reduce(0) {
                (sum: UInt16, tuple: (Int, UInt16)) in
                sum + tuple.1 << tuple.0
            }

        self.lightsOperations = String(regexResult!.output.2)
            .split(separator: " ")
            .map {
                (operationStr: String.SubSequence) in
                operationStr
                    .trimmingCharacters(in: .punctuationCharacters)
                    .split(separator: ",")
                    .reduce(UInt16(0)) {
                        (acc, idx) in
                        acc + 1 << Int(idx)!
                    }
            }

        self.joltajeOperations = String(regexResult!.output.2)
            .split(separator: " ")
            .map {
                (operationStr: String.SubSequence) in
                operationStr
                    .trimmingCharacters(in: .punctuationCharacters)
                    .split(separator: ",")
                    .map { Int($0)! }
            }

        self.joltajes = String(regexResult!.output.3)
            .split(separator: ",")
            .map { Int($0)! }
    }

    /// Find a shortest sequence of operations that lead to the `self.lights` position
    func findLightsProgram() -> [UInt16] {
        var queue: [(UInt16, [UInt16])] = [(0, [])]
        var visited: Set<UInt16> = []

        while queue.count > 0 {
            let (currentState, takenOperations) = queue.removeFirst()

            if currentState == self.lights {
                return takenOperations
            }

            let neighbs = self.lightsOperations
                .map { (currentState ^ $0, $0) }
                .filter { !visited.contains($0.0) }
            if let foundLights = neighbs.first(where: { $0.0 == self.lights }) {
                // Exit early if we found that the next layer
                // will have our lights combination
                return takenOperations + [foundLights.1]
            }
            neighbs.forEach {
                visited.insert($0.0)
                queue.append(($0.0, takenOperations + [$0.1]))
            }
        }

        return []
    }

    /// Find a shortest sequence of operations that lead to the `self.joltajes` position
    /// Returns indexes of the joltage operations applied
    func findJoltajesProgram() -> [Int] {
        // Represent the coefficient matrix A and the constant vector B
//        let result = NNLSSolver(
//            matrix: self.joltajeOperationsMatrix,
//            target: self.joltajes
//        )
//        .solve(
//            steps: 20000,
//            learningRate: 0.0001,
//            sparsity: 0.1
//        )
        let result = Z3LinearSolver(
            matrix: self.joltajeOperationsMatrix,
            target: self.joltajes
        ).solve()!
        //14761 < x < 15230
        //print(result)
        return result
    }
}

func readInput(forTest isTest: Bool) -> [Machine] {
    let inputString = readInputFile(isTest)
    return
        inputString
        .split(separator: "\n")
        .map {
            (line) in Machine(from: String(line))

        }
}

func readInputFile(_ isTest: Bool) -> String {
    let dir = FileManager.default.currentDirectoryPath
    let fileName = "input\(isTest ? "_test" : "").txt"
    let inputFileUrl = URL(fileURLWithPath: dir).appendingPathComponent(
        fileName
    )
    return (try? String(contentsOf: inputFileUrl, encoding: .utf8)) ?? ""
}

// (3) (1,3) (2) (2,3) (0,2) (0,1) {3,5,4,7}
// [0,0,0,1] * a + [0,1,0,1] * b + [0,0,1,1] * c + [1,0,1,0] * d + [1,1,0,0] * e = [3,5,4,7]
//
// [0 0 0 1 1]   [a]   [3]
// [0 1 0 0 1] * [b] = [5]
// [0 0 1 1 0]   [c]   [4]
// [1 1 1 0 0]   [d]   [7]
//               [e]

