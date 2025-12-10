//
//  main.swift
//  day6
//
//  Created by Константин Павловский on 06.12.2025.
//

import Foundation

let problems = readInput(forTest: false)

let part1 = problems.reduce(0) { (result, problem) in
    return result + problem.solve()
}

print("Part 1: \(part1)")

let newProblems = readInput2(forTest: false)
//print(newProblems)

let part2 = newProblems.reduce(0) { (result, problem) in
    return result + problem.solve()
}

print("Part 2: \(part2)")

enum Problem {
    case addition(numbers: [Int])
    case multiplication(numbers: [Int])
    
    func solve() -> Int {
        switch self {
        case .addition(numbers: let numbers):
            return numbers.reduce(0, +)
        case .multiplication(numbers: let numbers):
            return numbers.reduce(1, *)
        }
    }
}

func readInput(forTest isTest: Bool = false) -> [Problem] {
    let text = readInputFile(isTest)
    let rows = text.split(separator: "\n").map(String.init).map {
        $0.split(separator: " ").map {
            $0.trimmingCharacters(in: .whitespaces)
        }
    }
    // Transpose
    var problems: [Problem] = []
    for j in 0..<rows[0].count {
        var numbers: [Int] = []
        for i in 0..<rows.count {
            if i == rows.count - 1 {
                let problem = switch rows[i][j] {
                case "+": Problem.addition(numbers: numbers)
                case "*": Problem.multiplication(numbers: numbers)
                default: Problem.addition(numbers: [])
                }
                problems.append(problem)
            }
            else {
                numbers.append(Int(rows[i][j])!)
            }
        }
    }
    return problems
}

func readInput2(forTest isTest: Bool = false) -> [Problem] {
    let text = readInputFile(isTest)
    
    let rows = text.split(separator: "\n").map(String.init).map {
        $0.split(separator: "").map(String.init)
    }
    let colLength = rows.count
    let rowLength = rows.max(by: { $0.count < $1.count })!.count
    
    // Turn into problems:
    // read column by column from right to left
    // if I end up with an operation - assemblem the problem and go to next column (skipping 1)
    var problems: [Problem] = []
    var numbers: [Int] = []
    var isEmptyCol = false
    for j in stride(from: rowLength - 1, through: 0, by: -1) {
        if isEmptyCol {
            isEmptyCol = false
            continue
        }
        var currNumber: Int = 0
        for i in 0..<colLength {
            if i == colLength - 1 {
                // The number is finished
                numbers.append(currNumber)
                
                if rows[i].count > j && rows[i][j] != " " {
                    // Operation character encountered
                    let problem = switch rows[i][j] {
                    case "+": Problem.addition(numbers: numbers)
                    case "*": Problem.multiplication(numbers: numbers)
                    default: Problem.addition(numbers: [])
                    }
                    problems.append(problem)
                    numbers = []
                    // Skip the next column
                    isEmptyCol = true
                }
            }
            else if rows[i].count > j && rows[i][j] != " " {
                // Read the digit
                currNumber = currNumber * 10 + Int(String(rows[i][j]))!
            }
        }
    }
    return problems
}

func readInputFile(_ isTest: Bool) -> String {
    let dir = FileManager.default.currentDirectoryPath
    let fileName = "input\(isTest ? "_test" : "").txt"
    let inputFileUrl = URL(fileURLWithPath: dir).appendingPathComponent(
        fileName
    )
    return (try? String(contentsOf: inputFileUrl, encoding: .utf8)) ?? ""
}

