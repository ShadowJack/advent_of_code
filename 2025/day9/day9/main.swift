//
//  main.swift
//  day9
//
//  Created by Константин Павловский on 09.12.2025.
//

import Foundation

let input = readInput(forTest: false)

let part1 = getMaxRectangle(input).area

print("Part 1: \(part1)")

let part2 = getMaxRGRectangle(input).area

print("Part 2: \(part2)")

func getMaxRectangle(_ coords: [Coord]) -> Rect {
    let rects = buildRects(coords)

    return rects.max(by: { $0.area < $1.area })!
}

func buildRects(_ coords: [Coord]) -> [Rect] {
    var pairs: [(Coord, Coord)] = []
    for i in 0..<coords.count {
        for j in i + 1..<coords.count {
            pairs.append((coords[i], coords[j]))
        }
    }

    return
        pairs
        .map {
            point1,
            point2 in
            Rect(
                topLeft: Coord(
                    x: min(point1.x, point2.x),
                    y: min(point1.y, point2.y)
                ),
                bottomRight: Coord(
                    x: max(point1.x, point2.x),
                    y: max(point1.y, point2.y)
                ),
            )
        }
}

func getMaxRGRectangle(_ coords: [Coord]) -> Rect {
    let loop = buildLoop(coords)

    let rects = buildRects(coords).filter { $0.isInside(loop) }

    return rects.max(by: { $0.area < $1.area })!
}

func buildLoop(_ coords: [Coord]) -> [Line] {
    var lines: [Line] = []
    for i in 1..<coords.count {
        lines.append(Line(start: coords[i-1], end: coords[i]))
    }
    lines.append(Line(start: coords[coords.count-1], end: coords[0]))
    return lines
}

struct Coord {
    let x: Int
    let y: Int

    init(x: Int, y: Int) {
        self.x = x
        self.y = y
    }

    init(from str: String) {
        self.x = Int(str.split(separator: ",")[0])!
        self.y = Int(str.split(separator: ",")[1])!
    }
}

struct Line {
    let start: Coord
    let end: Coord
    
    var isVertical: Bool {
        start.x == end.x
    }
    
    
    func crosses(_ rect: Rect) -> Bool {
        if self.isVertical {
            // x outside of bounds
            if self.start.x <= rect.topLeft.x || self.end.x >= rect.bottomRight.x {
                return false
            }
            // x inside - check if both points are above or below
            else if self.start.y <= rect.topLeft.y && self.end.y <= rect.topLeft.y {
                return false
            }
            else if self.start.y >= rect.bottomRight.y && self.end.y >= rect.bottomRight.y {
                return false
            }
            else {
                return true
            }
        }
        else {
            // y outside of bounds
            if self.start.y <= rect.topLeft.y || self.end.y >= rect.bottomRight.y {
                return false
            }
            // y inside - check if both points are left or right
            else if self.start.x <= rect.topLeft.x && self.end.x <= rect.topLeft.x {
                return false
            }
            else if self.start.x >= rect.bottomRight.x && self.end.x >= rect.bottomRight.x {
                return false
            }
            else {
                return true
            }
        }
    }
}

struct Rect {
    let topLeft: Coord
    let bottomRight: Coord

    var area: Int {
        (bottomRight.x - topLeft.x + 1) * (bottomRight.y - topLeft.y + 1)
    }

    func isInside(_ loop: [Line]) -> Bool {

        return loop.allSatisfy { line in
            // Make sure there are no intersections with the borders of the loop
            // TODO: and that the center of the rectangle is inside the loop
            !line.crosses(self)
        }
    }
}

func readInput(forTest isTest: Bool) -> [Coord] {
    let inputString = readInputFile(isTest)
    return
        inputString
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
