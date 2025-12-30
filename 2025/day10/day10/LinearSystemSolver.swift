//
//  LinearSystemSolver.swift
//  day10
//
//  Created by Константин Павловский on 11.12.2025.
//

import Accelerate

func solveLinearSystemAccelerate(matrix: [[Int]], target: [Int]) -> [Float]? {
    let m = matrix.count       // Number of rows (equations)
    let n = matrix[0].count    // Number of columns (variables)
    let nrhs = 1               // Number of Right Hand Sides (just one target vector)
    
    // 1. Convert Matrix to Column-Major Float Array
    // Swift is Row-Major [[row1], [row2]]. LAPACK needs [col1, col2].
    var a = [Float](repeating: 0, count: m * n)
    for r in 0..<m {
        for c in 0..<n {
            // Formula for Column-Major index: r + c * m
            a[r + c * m] = Float(matrix[r][c])
        }
    }
    
    // 2. Prepare Target Vector (b)
    // LAPACK requires 'b' to be size max(m, n) because the solution x replaces b.
    // Since it's underdetermined, n > m, so we pad with zeros.
    var b = [Float](repeating: 0, count: max(m, n))
    for i in 0..<m {
        b[i] = Float(target[i])
    }
    
    // 3. Setup LAPACK Parameters
    // 'N' means No Transpose.
    // However, since we manually flattened to Column-Major, 'N' is correct for Ax=b.
    var trans: Int8 = 78 // ASCII for 'N'
    
    // Integers must be passed as pointers to Int32 for LAPACK compatibility
    var mm = Int32(m)
    var nn = Int32(n)
    var nnrhs = Int32(nrhs)
    var lda = Int32(m)       // Leading dimension of A (rows)
    var ldb = Int32(max(m, n)) // Leading dimension of B
    var info: Int32 = 0
    
    // 4. Workspace Query
    // We first call sgels with lwork = -1 to ask LAPACK "How much memory do you need?"
    var workQuery = [Float](repeating: 0, count: 1)
    var lworkQuery: Int32 = -1
    
    sgels_(&trans, &mm, &nn, &nnrhs, &a, &lda, &b, &ldb, &workQuery, &lworkQuery, &info)
    
    if info != 0 {
        print("Error during workspace query")
        return nil
    }
    
    // 5. Actual Calculation
    // Allocate the workspace size returned by the query
    var lwork = Int32(workQuery[0])
    var work = [Float](repeating: 0, count: Int(lwork))
    
    sgels_(&trans, &mm, &nn, &nnrhs, &a, &lda, &b, &ldb, &work, &lwork, &info)
    
    if info != 0 {
        print("Backwards substitution failed or matrix singular. Error: \(info)")
        return nil
    }
    
    // The first 'n' elements of 'b' now contain the solution 'x'
    return Array(b[0..<n])
}
