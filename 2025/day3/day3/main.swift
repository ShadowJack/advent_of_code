//
//  main.swift
//  day3
//
//  Created by Константин Павловский on 03.12.2025.
//

import Foundation

let input = readInput(forTest: false)

// MARK: Part 1
let result1 = input.reduce(into: 0) {
    (acc, row) in
    acc += findMaxJoltage2(row)
}
print("Part 1: \(result1)")

// MARK: Part 2
let result2 = input.reduce(into: UInt64(0)) {
    (acc, row) in
    //print(row)
    acc += findMaxJoltage12(row)
}
print("Part 2: \(result2)")

let resultRecursive = input.reduce(into: UInt64(0)) {
    (acc, row) in
    //print(row)
    acc += findMaxJoltageSimple(row)
}
print("Part 2 (by Yulia): \(result2)")

// MARK: - Logic

func findMaxJoltage2(_ row: [UInt8]) -> UInt {
    var absoluteMax: UInt = 0
    var localMax: UInt8? = nil
    for x in row.reversed() {
        if localMax == nil {
            localMax = x
            continue
        }

        let candidate = UInt(x) * 10 + UInt(localMax!)
        if candidate > absoluteMax {
            absoluteMax = candidate
        }

        if x > localMax! {
            localMax = x
        }
    }

    return absoluteMax
}

// MARK: Part 2 Logic

func findMaxJoltage12(_ row: [UInt8]) -> UInt64 {
    if row.count == 0 { return 0 }
    
    var maxJoltage: [UInt8] = row.suffix(12)
    for i in stride(from: row.count - 12 - 1, through: 0, by: -1) {
        if row[i] >= maxJoltage.first! {
            let withRemovedDigit = generateCandidates(maxJoltage).max()!
            maxJoltage = [row[i]] + toSequence(withRemovedDigit)
        }
    }
    //print("Input: \(toNumber(row)), joltage: \(toNumber(maxJoltage))")
    return toNumber(maxJoltage)
}

func generateCandidates(_ row: [UInt8]) -> [UInt64] {
    var result: [UInt64] = []
    for i in 0..<row.count {
        var newRow = row
        newRow.remove(at: i)
        result.append(toNumber(newRow))
    }
    return result
}

// MARK: - alternative part 2

func findMaxJoltageSimple(_ row: [UInt8]) -> UInt64 {
    var result: [UInt8] = []
    var row = row
    for i in 1...12 {
        // Find first max digit from left to right
        let (idx, maxDigit) = row
            .prefix(row.count - (12 - i))
            .enumerated()
            .max {
                (l, r) in
                if l.1 < r.1 {
                    return true
                }
                else if l.1 > r.1 {
                    return false
                }
                else {
                    return l.0 < r.0
                }
            }!
            
        result.append(maxDigit)
        row = Array(row.suffix(from: idx + 1))
    }
    
    return toNumber(result)
}

func toNumber(_ digits: [UInt8]) -> UInt64 {
    return UInt64(digits.map{ String($0) }.joined(separator: ""))!
}

func toSequence(_ number: UInt64) -> [UInt8] {
    return String(number).split(separator: "").map { UInt8($0)!}
}

func firstDigit(_ number: UInt64) -> UInt8 {
    let str = String(String(number).first!)
    return UInt8(str)!
}

func readInputFile(forTest isTest: Bool) -> String {
    let dir = FileManager.default.currentDirectoryPath
    let fileName = "input\(isTest ? "_test" : "").txt"
    let inputFileUrl = URL(fileURLWithPath: dir).appendingPathComponent(
        fileName
    )
    return (try? String(contentsOf: inputFileUrl, encoding: .utf8)) ?? ""
}

func readInput(forTest isTest: Bool = false) -> [[UInt8]] {
    let text = readInputFile(forTest: isTest)
    return text.split(separator: "\n")
        .map {
            String($0).split(separator: "").map { UInt8.init($0)! }
        }

}
