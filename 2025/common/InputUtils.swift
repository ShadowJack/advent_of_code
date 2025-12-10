// Common.swift
// A shared utility in the static library
import Foundation

public struct InputUtils {
    /// A public function that can be called from other projects.
    
    public static func readInputFile(_ isTest: Bool) -> String
    {
        let dir = FileManager.default.currentDirectoryPath
        let fileName = "input\(isTest ? "_test" : "").txt"
        let inputFileUrl = URL(fileURLWithPath: dir).appendingPathComponent(fileName)
        return (try? String(contentsOf: inputFileUrl, encoding: .utf8)) ?? ""
    }
}
