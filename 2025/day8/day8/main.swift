//
//  main.swift
//  day8
//
//  Created by Константин Павловский on 08.12.2025.
//

import Foundation

let isTest = false

let input = readInput(forTest: isTest)

let limit = isTest ? 10 : 1000;

let circuits = connect(input, limit)
let top3 = circuits.sorted(by: { $0.count >= $1.count }).prefix(3)
let part1 = top3[0].count * top3[1].count * top3[2].count

print("Part 1: \(part1)")

let (p1, p2) = connect(input)
let part2 = p1.x * p2.x

print("Part 2: \(part2)")


func connect(_ points: [Coord], _ limit: Int) -> [Set<Coord>] {
    var pairs: [(Coord, Coord)] = []
    for i in 0..<points.count {
        for j in i+1..<points.count {
            pairs.append((points[i], points[j]))
        }
    }
    
    pairs.sort { (lhs, rhs) in lhs.0.distance(to: lhs.1) <= rhs.0.distance(to: rhs.1) }
    
    var circuits: Set<Set<Coord>> = []
    for i in 0..<limit {
        // get the next closest pair and merge their circuits
        let pair = pairs[i]
        var foundCircuits = circuits.filter { $0.contains(pair.0) || $0.contains(pair.1) }
        switch foundCircuits.count {
        case 2:
            // merge two circuits
            let first = foundCircuits.popFirst()!
            let second = foundCircuits.popFirst()!
            circuits.remove(first)
            circuits.remove(second)
            circuits.insert(first.union(second))
        case 1:
            // add point to the existing circuit
            var circ = foundCircuits.popFirst()!
            circuits.remove(circ)
            circ.insert(pair.0)
            circ.insert(pair.1)
            circuits.insert(circ)
        default:
            // create new circuit
            circuits.insert(Set([pair.0, pair.1]))
        }
    }
    
    return Array<Set<Coord>>(circuits)
}

/// Connect into a single cirquit
/// returns the last two points that were connected until the circuit got built
func connect(_ points: [Coord]) -> (Coord, Coord) {
    var pairs: [(Coord, Coord)] = []
    for i in 0..<points.count {
        for j in i+1..<points.count {
            pairs.append((points[i], points[j]))
        }
    }
    pairs.sort { (lhs, rhs) in lhs.0.distance(to: lhs.1) <= rhs.0.distance(to: rhs.1) }
    
    var circuits: Set<Set<Coord>> = []
    for i in 0..<pairs.count {
        // get the next closest pair and merge their circuits
        let pair = pairs[i]
        var foundCircuits = circuits.filter { $0.contains(pair.0) || $0.contains(pair.1) }
        switch foundCircuits.count {
        case 2:
            // merge two circuits
            let first = foundCircuits.popFirst()!
            let second = foundCircuits.popFirst()!
            circuits.remove(first)
            circuits.remove(second)
            circuits.insert(first.union(second))
        case 1:
            // add point to the existing circuit
            var circ = foundCircuits.popFirst()!
            circuits.remove(circ)
            circ.insert(pair.0)
            circ.insert(pair.1)
            circuits.insert(circ)
        default:
            // create new circuit
            circuits.insert(Set([pair.0, pair.1]))
        }
        // if a single circuit is formed - return
        if circuits.count == 1 && circuits.first!.count == points.count {
            return pair
        }
    }
    
    return (points[0], points[1])
}

struct Coord: Hashable {
    var x: Int
    var y: Int
    var z: Int
    
    init(from str: String) {
        let nums = str
            .split(separator: ",")
            .map { Int(String($0)) }
        self.x = nums[0]!
        self.y = nums[1]!
        self.z = nums[2]!
    }
    
    func distance(to other: Coord) -> Float {
        return sqrtf(pow(Float(x - other.x), 2) + pow(Float(y - other.y), 2) + pow(Float(z - other.z), 2))
    }
}

func readInput(forTest isTest: Bool) -> [Coord] {
    let inputString = readInputFile(isTest)
    return inputString
        .split(separator: "\n")
        .map {
            Coord(from: String($0))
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
