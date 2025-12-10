//
//  main.swift
//  day7
//
//  Created by Константин Павловский on 07.12.2025.
//

import Foundation

let input = readInput(forTest: true)

let part1 = countSplits(input)

print("Part 1: \(part1)")

let part2 = countTimelines(input)

print("Part 2: \(part2)")

enum Tile: String {
    case empty = "."
    case splitter = "^"
    case source = "S"
}

func countSplits(_ map: [[Tile]]) -> Int {
    
    let source = map[0].firstIndex(of: .source)!
    var result = 0
    var beams:Set<Int> = [Int(source)]
    
    for row in map {
        var nextBeams: Set<Int> = []
        for b in beams {
            switch row[b] {
            case .splitter:
                result += 1
                if b > 0 {
                    nextBeams.insert(b - 1)
                }
                if b < row.count - 1 {
                    nextBeams.insert(b + 1)
                }
            case .source:
                nextBeams.insert(b)
            case .empty:
                nextBeams.insert(b)
                
            }
        }
        beams = nextBeams
    }
    
    return result
}

func countTimelines(_ map: [[Tile]]) -> Int {
    
    let source = map[0].firstIndex(of: .source)!
    var beams: Dictionary<Int, Int> = [Int(source): 1]
    
    for row in map {
        var nextBeams: Dictionary<Int, Int> = [:]
        for (col, incomingPaths) in beams {
            switch row[col] {
            case .splitter:
                if col > 0 {
                    if nextBeams[col - 1] != nil
                    {
                        nextBeams[col - 1]! += incomingPaths
                    }
                    else {
                        nextBeams[col - 1] = incomingPaths
                    }
                }
                if col < row.count - 1 {
                    if nextBeams[col + 1] != nil
                    {
                        nextBeams[col + 1]! += incomingPaths
                    }
                    else {
                        nextBeams[col + 1] = incomingPaths
                    }
                }
            case .source:
                nextBeams[col] = incomingPaths
            case .empty:
                if nextBeams[col] != nil {
                    nextBeams[col]! += incomingPaths
                }
                else {
                    nextBeams[col] = incomingPaths
                }
            }
        }
        beams = nextBeams
        printBeams(beams, row.count)
    }
    
    return beams.reduce(0) { $0 + $1.value }
}

func printBeams(_ beams: Dictionary<Int, Int>, _ length: Int) {
    var output = ""
    for i in 0..<length {
        if let c = beams[i] {
            output += "\(c)"
        }
        else {
            output += "."
        }
    }
    print(output)
}

func readInput(forTest isTest: Bool) -> [[Tile]] {
    let inputString = readInputFile(isTest)
    return inputString
        .split(separator: "\n")
        .map {
            $0.split(separator: "").map {
                Tile(rawValue: String($0))!
            }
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
