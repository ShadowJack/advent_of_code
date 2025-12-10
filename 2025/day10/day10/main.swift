//
//  main.swift
//  day10
//
//  Created by Константин Павловский on 10.12.2025.
//

import Foundation

let input = readInput(forTest: true)

let result1 = input
    .reduce(0) {
        $0 + $1.findLightsProgram().count
    }

print ("Part 1: \(result1)")

let result2 = input
    .reduce(0) {
        $0 + $1.findJoltajesProgram().count
    }

print ("Part 2: \(result2)")

struct Machine {
    let lights: UInt16
    let lightsOperations: [UInt16]
    let joltajeOperations: [[Int]]
    let joltajes: [UInt16]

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
            .map { UInt16($0)! }
    }
    
    /// Find a shortest sequence of operations that lead to the `self.lights` position
    func findLightsProgram() -> [UInt16] {
        var queue: [(UInt16, [UInt16])] = [(0, [])]
        var visited: Set<UInt16> = []
        
        while queue.count > 0 {
            let (currentState, takenOperations) = queue.removeFirst()
            
            if (currentState == self.lights) {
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
        var queue: [([UInt16], [Int])] = [(Array(repeating: 0, count: self.joltajes.count), [])]
        
        while queue.count > 0 {
            let (currentState, takenOperations) = queue.removeFirst()
            
            if (currentState == self.joltajes) {
                return takenOperations
            }
            
            let neighbs = self
                .joltajeOperations
                .enumerated()
                .map {
                    (opWithIdx) in
                    var newState = currentState
                    for i in opWithIdx.element {
                        newState[i] += 1
                    }
                    return (newState, opWithIdx.offset)
                }
                .filter {
                    (neib: ([UInt16], Int)) in
                    // Check that we haven't moved more than necessary in any digit
                    neib.0.enumerated().allSatisfy {
                        $0.element <= self.joltajes[$0.offset]
                    }
                }
            if let foundJoltages = neighbs.first( where: { $0.0 == self.joltajes }) {
                // Exit early if we found that the next layer
                // will have our joltajes combination
                return takenOperations + [foundJoltages.1]
            }
            neighbs.forEach {
                queue.append(($0.0, takenOperations + [$0.1]))
            }
        }
        
        return []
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
