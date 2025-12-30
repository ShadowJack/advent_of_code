//
//  main.swift
//  day12
//
//  Created by Константин Павловский on 13.12.2025.
//

import Foundation

let regions = readInput(forTest: false)

let part1 = regions.filter { region in
    region.width * region.height >= region.shapesRequired.reduce(0, +) * 9
}

print("Part 1: \(part1.count)")

enum Tile : String {
    case empty = "."
    case filled = "#"
}

struct Shape {
    let tiles: [[Tile]]
    
    var variants: Set<[[Tile]]> {
        var result: Set<[[Tile]]> = Set([tiles])
        
        return result
    }
}

struct Region {
    let width: Int
    let height: Int
    let shapesRequired: [Int]
}

func readInput(forTest isTest: Bool) -> [Region] {
    let inputString = readInputFile(isTest)
    let parts = inputString.split(separator: "\n\n")
    return parts.last!.split(separator: "\n").map {
        (line) in
        let splitted = line.split(separator: ":")
        let dimensions = splitted[0].split(separator: "x").map { Int(String($0))! }
        let shapesRequired = splitted[1].split(separator: " ").map { Int(String($0))! }
        return Region(width: dimensions[0], height: dimensions[1], shapesRequired: shapesRequired)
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
