//
//  main.swift
//  day1
//
//  Created by Константин Павловский on 30.11.2025.
//

import Foundation


let input = readInput(forTest: true)

// MARK: - part 1
var position = 50
var countZeroes = 0
for instruction in input {
    switch instruction {
    case .left(let num):
        position -= (num % 100)
        if position < 0 {
            position += 100
        }
    case .right(let num):
        position += (num % 100)
        if position >= 100 {
            position -= 100
        }
    }
    
    if position == 0 {
        countZeroes += 1
    }
}

print("Part 1:", countZeroes)

// MARK: - part 2
position = 50
countZeroes = 0
for instruction in input {
    switch instruction {
    case .left(let num):
        countZeroes += (num / 100)
        let prevPos = position
        position -= (num % 100)
        if position == 0 {
            countZeroes += 1
        }
        if position < 0 {
            position += 100
            if prevPos != 0 {
                countZeroes += 1
            }
        }
    case .right(let num):
        countZeroes += (num / 100)
        position += (num % 100)
        if position >= 100 {
            position -= 100
            countZeroes += 1
        }
    }
    
}

print("Part 2:", countZeroes)


// MARK: - helpers

enum Instruction {
    case left(Int), right(Int)
    
    init(fromString input: String) {
        
        let num = Int(input.dropFirst())!
        self = switch input.first! {
        case "L":
            .left(num)
        case "R":
            .right(num)
        default:
            .left(0)
        }
    }
}

public func readInputFile(_ isTest: Bool) -> String
{
    let dir = FileManager.default.currentDirectoryPath
    let fileName = "input\(isTest ? "_test" : "").txt"
    let inputFileUrl = URL(fileURLWithPath: dir).appendingPathComponent(fileName)
    return (try? String(contentsOf: inputFileUrl, encoding: .utf8)) ?? ""
}

func readInput(forTest isTest: Bool = false) -> [Instruction]
{
    let text = readInputFile(isTest)
    return text.split(separator: "\n")
        .map { Instruction(fromString: String($0)) }
    
}
