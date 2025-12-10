//
//  main.swift
//  day4
//
//  Created by Константин Павловский on 04.12.2025.
//

import Foundation

// MARK: Part 1

let input = readInput(forTest: false)
let easyCount = countEasyRolls(input)

print("Part 1: \(easyCount)")

// MARK: Part 2

let removedCount = removeAllRolls(input)

print("Part 2: \(removedCount)")

func countEasyRolls(_ input: [[Bool]]) -> Int {
    var result: Int = 0
    for (i, row) in input.enumerated() {
        for (j, _) in row.enumerated() {
            if !input[i][j] { continue }
            let neibsCount = getNeighborsCount(input, i, j)
            if neibsCount < 4 {
                result += 1
            }
        }
    }

    return result
}

func removeAllRolls(_ input: [[Bool]]) -> Int {
    var input = input
    var removedTotal = 0
    var removedInCycle = 0
    repeat {
        (input, removedInCycle) = removeEasy(input)
        removedTotal += removedInCycle
    } while removedInCycle > 0

    return removedTotal
}

func removeEasy(_ input: [[Bool]]) -> ([[Bool]], Int) {
    var result: Int = 0
    var input = input
    for i in 0..<input.count {
        for j in 0..<input[0].count {
            if !input[i][j] { continue }

            let neibsCount = getNeighborsCount(input, i, j)
            if neibsCount < 4 {
                result += 1
                input[i][j] = false
            }
        }
    }

    return (input, result)
}

func getNeighborsCount(_ input: [[Bool]], _ i: Int, _ j: Int) -> Int {
    return [
        (i - 1, j - 1),  // top left
        (i - 1, j),  // top
        (i - 1, j + 1),  // top right
        (i, j - 1),  // left
        (i, j + 1),  // right
        (i + 1, j - 1),  // bottom left
        (i + 1, j),  // bottom
        (i + 1, j + 1),  // bottom right
    ]
    .filter {
        (i, j) in i >= 0 && i < input.count && j >= 0 && j < input[0].count
    }
    .count(where: {
        (i, j) in input[i][j]
    })
}

// MARK: Helpers

func readInputFile(forTest isTest: Bool) -> String {
    let dir = FileManager.default.currentDirectoryPath
    let fileName = "input\(isTest ? "_test" : "").txt"
    let inputFileUrl = URL(fileURLWithPath: dir).appendingPathComponent(
        fileName
    )
    return (try? String(contentsOf: inputFileUrl, encoding: .utf8)) ?? ""
}

func readInput(forTest isTest: Bool = false) -> [[Bool]] {
    let text = readInputFile(forTest: isTest)
    return text.split(separator: "\n")
        .map {
            String($0).split(separator: "").map {
                switch $0 {
                case ".": return false
                case "@": return true
                default: return false
                }
            }
        }

}
