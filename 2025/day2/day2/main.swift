//
//  main.swift
//  day2
//
//  Created by Константин Павловский on 02.12.2025.
//

import Foundation

// MARK: Part 1

let inputData = readInput(forTest: false)
let part1 = inputData.reduce(into: 0) {
    (result, rng) in result += rng
        .findCorruptedIds(isCorrupted1)
        .reduce(0){ $0 + $1 }
}

print("Part 1: \(part1)")

// MARK: Part 2
let part2 = inputData.reduce(into: 0) {
    (result, rng) in result += rng.findCorruptedIds(isCorrupted2).reduce(0){ $0 + $1 }
}

print("Part 2: \(part2)")

// MARK: - structs

struct IdRange {
    var start: UInt64
    var end: UInt64
    
    init(from input: String) {
        let vals = input.trimmingCharacters(in: .whitespacesAndNewlines).split(separator: "-").map { UInt64($0)! }
        self.start = vals[0]
        self.end = vals[1]
    }
    
    func findCorruptedIds(_ isCorruptedFunc: (UInt64) -> Bool) -> [UInt64] {
        var result: [UInt64] = []
        
        for id in start...end {
            if isCorruptedFunc(id) {
                result.append(id)
            }
        }
        //print("Result: \(result)")
        
        return result
    }
    
    
}

func isCorrupted1(_ id: UInt64) -> Bool {
    let str = String(id)
    let length = str.count
    if length % 2 != 0 {
        return false
    }
    let divider = UInt64(pow(10.0, Double(length / 2)))
    let left = id / divider
    let right = id % divider
    return left == right
}

func isCorrupted2(_ id: UInt64) -> Bool {
    
    let str = String(id)
    let length = str.count
    if length == 1 { return false }
    
    let maxPartSize = length / 2 + 1
    
    for partSize in 1..<maxPartSize {
        if length % partSize != 0 { continue }
        let parts = id.chunk(chunkSize: partSize, chunks: length / partSize)
        if parts.count == 1 {
            return true
        }
    }
    return false
}

// MARK: - helpers



public func readInputFile(_ isTest: Bool) -> String
{
    let dir = FileManager.default.currentDirectoryPath
    let fileName = "input\(isTest ? "_test" : "").txt"
    let inputFileUrl = URL(fileURLWithPath: dir).appendingPathComponent(fileName)
    return (try? String(contentsOf: inputFileUrl, encoding: .utf8)) ?? ""
}

func readInput(forTest isTest: Bool) -> [IdRange] {
    let str = readInputFile(isTest)
    
    return str.split(separator: ",").map { IdRange(from: String($0)) }
}

extension UInt64 {
    func chunk(chunkSize: Int, chunks: Int) -> Set<UInt64> {
        let divider = UInt64(pow(10.0, Double(chunkSize)))
        
        var result = Set<UInt64>()
        var current: UInt64 = self
        for _ in 0..<chunks {
            result.insert(current % divider)
            current /= divider
        }
        
        return result
    }
}
