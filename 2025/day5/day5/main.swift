//
//  main.swift
//  day5
//
//  Created by Константин Павловский on 05.12.2025.
//

import Foundation

let (freshInitial, ingredients) = readInput(forTest: false)

var fresh = simplifyLists(freshInitial)

let freshCount = ingredients.count { (ingredient) in
    isIngredient(ingredient, inList: fresh)
}

print("Part 1: \(freshCount)")

let totalFreshCount = fresh.reduce(0) { (count, range) in
    count + (range.upperBound - range.lowerBound + 1)
}

print("Part 2: \(totalFreshCount)")

func simplifyLists(_ list: [ClosedRange<Int>]) -> [ClosedRange<Int>] {
    // sort ranges
    let tmp = list.sorted {
        (l, r) in
        if l.startIndex < r.startIndex { return true }
        else if l.startIndex > r.startIndex { return false }
        else { return l.endIndex < r.endIndex }
    }
    
    // merge ranges that are intersecting with each other
    var result: [ClosedRange<Int>] = [tmp.first!]
    for i in 1..<tmp.count {
        let curr = tmp[i]
        let prev = result.last!
        
        
        if prev.overlaps(curr) {
            // intersection - extend the last range in the result list
            result.removeLast()
            result.append(prev.lowerBound...max(prev.upperBound, curr.upperBound))
        }
        else {
            // no intersection - add new range to the result list
            result.append(curr)
        }
    }
    
    
    return result
}

func isIngredient(_ ingredient: Int, inList list: [ClosedRange<Int>]) -> Bool {
    return list.contains { $0.contains(ingredient) }
}

func readInputFile(_ isTest: Bool) -> String
{
    let dir = FileManager.default.currentDirectoryPath
    let fileName = "input\(isTest ? "_test" : "").txt"
    let inputFileUrl = URL(fileURLWithPath: dir).appendingPathComponent(fileName)
    return (try? String(contentsOf: inputFileUrl, encoding: .utf8)) ?? ""
}

func readInput(forTest isTest: Bool = false) -> (fresh: [ClosedRange<Int>], ingredients: [Int])
{
    let text = readInputFile(isTest)
    let parts = text.split(separator: "\n\n")
    let freshIngredients = parts[0]
        .split(separator: "\n")
        .map {
            (line) in
            let range = line.split(separator: "-").map { Int($0)! }
            return range[0]...range[1]
        }
        
    let allIngredients = parts[1]
        .split(separator: "\n")
        .map { Int($0)! }
    
    return (freshIngredients, allIngredients)
}
