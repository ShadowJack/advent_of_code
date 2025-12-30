//
//  main.swift
//  day11
//
//  Created by Константин Павловский on 12.12.2025.
//

import Foundation
import SwiftGraph
import Surge

let graph = readInput(forTest: false)
//print(graph)

let part1 = countAllPaths(graph, from: "you", to: "out")
print("Part 1: \(part1)")


// Count paths svr -> dac -> fft -> out
let svrToDac = countAllPaths(graph, from: "svr", to: "dac")
print("Svr to Dac: \(svrToDac)")
let dacToFft = countAllPaths(graph, from: "dac", to: "fft")
print("Dac to Fft: \(dacToFft)")
let fftToOut = countAllPaths(graph, from: "fft", to: "out")
print("Fft to Out: \(fftToOut)")

// Count paths svr -> fft -> dac -> out
let svrToFft = countAllPaths(graph, from: "svr", to: "fft")
print("Svr to Fft: \(svrToFft)")
let fftToDac = countAllPaths(graph, from: "fft", to: "dac")
print("Fft to Dac: \(fftToDac)")
let dacToOut = countAllPaths(graph, from: "dac", to: "out")
print("Dac to Out: \(dacToOut)")

let part2 = svrToDac * dacToFft * fftToOut + svrToFft * fftToDac * dacToOut
print("Part 2: \(part2)")

func toAdjacencyMatrix(_ graph: UnweightedGraph<String>) -> Matrix<Double> {
    var matrix = Matrix(Array(repeating: Array(repeating: 0, count: graph.vertices.count), count: graph.vertices.count))
    for v in graph {
        let vIdx = graph.indexOfVertex(v)!
        for neib in graph.neighborsForIndex(vIdx) {
            let neibIdx = graph.indexOfVertex(neib)!
            matrix[vIdx, neibIdx] = 1
        }
    }
    return matrix
}

func countAllPaths(_ graph: UnweightedGraph<String>, from fromStr: String, to toStr: String) -> Int {
    let matrix = toAdjacencyMatrix(graph)
    let from = graph.indexOfVertex(fromStr)!
    let to = graph.indexOfVertex(toStr)!
    var counter = Int(matrix[from, to])
    // Multiply the matrix by adj-matrix at each step and
    // increase the counter by the number of paths found
    var currMatrix = Matrix(matrix)
    for _ in 0..<matrix.rows {
        currMatrix = currMatrix * matrix
        if (currMatrix.allSatisfy { $0.allSatisfy { $0 == 0 } }) {
            // There are no more paths in this matrix
            return counter
        }
        counter += Int(currMatrix[from, to])
    }
    
    return counter
}

func multiply(_ a: [[Int]], _ b: [[Int]]) -> [[Int]] {
    var result: [[Int]] = Array(repeating: Array(repeating: 0, count: b[0].count), count: a.count)
    for i in 0..<a.count {
        for j in 0..<b[0].count {
            for ord in 0..<a[0].count {
                result[i][j] = a[i][ord] * b[ord][j]
            }
        }
    }
    return result
}



func readInput(forTest isTest: Bool) -> UnweightedGraph<String> {
    let inputString = readInputFile(isTest)
    let graph = UnweightedGraph<String>()
    inputString
        .split(separator: "\n")
        .forEach {
            (line) in
            let parts = line.split(separator: ":").map { $0.trimmingCharacters(in: .whitespaces) }
            let from = String(parts[0])
            if graph.vertices.contains(from) == false {
                let _ = graph.addVertex(from)
            }
            let to = parts[1].split(separator: " ").map { String($0) }
            for t in to {
                if graph.vertices.contains(t) == false {
                    let _ = graph.addVertex(t)
                }
                graph.addEdge(from: from, to: t, directed: true)
            }
        }
    return graph
}

func readInputFile(_ isTest: Bool) -> String {
    let dir = FileManager.default.currentDirectoryPath
    let fileName = "input\(isTest ? "_test" : "").txt"
    let inputFileUrl = URL(fileURLWithPath: dir).appendingPathComponent(
        fileName
    )
    return (try? String(contentsOf: inputFileUrl, encoding: .utf8)) ?? ""
}
