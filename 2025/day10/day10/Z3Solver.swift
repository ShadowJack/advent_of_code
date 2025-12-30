import SwiftZ3

class Z3LinearSolver {
    let matrix: [[Int]]
    let target: [Int]

    init(matrix: [[Int]], target: [Int]) {
        self.matrix = matrix
        self.target = target
    }

    func solve() -> [Int]? {
        let config = Z3Config()
        let context = Z3Context(configuration: config)

        let optimizer = context.makeOptimize()

        let rows = matrix.count
        let cols = matrix.first?.count ?? 0

        // 1. Define Variables using explicit 'IntSort'
        // This tells Swift that 'variables' contains Z3 ASTs representing Integers.
        var variables: [Z3Ast<IntSort>] = []
        var sumExpression: Z3Ast<IntSort>? = nil

        let zero = context.makeInteger(0)

        for i in 0..<cols {
            // Create a constant of type IntSort
            let x = context.makeConstant(name: "x_\(i)", sort: IntSort.self)
            variables.append(x)

            // Constraint: x >= 0
            optimizer.assert(x >= zero)

            // Build Sum Expression
            if let currentSum = sumExpression {
                sumExpression = context.makeAdd([currentSum, x])
            } else {
                sumExpression = x
            }
        }

        // 2. Apply Matrix Equations
        for r in 0..<rows {
            var rowTerms: [Z3Ast<IntSort>] = []

            for c in 0..<cols {
                let coeff = matrix[r][c]

                if coeff != 0 {
                    let x = variables[c]

                    if coeff == 1 {
                        rowTerms.append(x)
                    } else {
                        // Create a Z3 integer from the Swift Int coefficient
                        let coeffZ3 = context.makeInteger(Int32(coeff))
                        // Multiply
                        rowTerms.append(context.makeMul([coeffZ3, x]))
                    }
                }
            }

            if !rowTerms.isEmpty {
                // Sum the terms
                let rowSum = context.makeAdd(rowTerms)
                // Create target Z3 integer
                let b = context.makeInteger(Int32(target[r]))

                // Constraint: rowSum == b
                optimizer.assert(rowSum == b)
            } else if target[r] != 0 {
                // Impossible: 0 != target
                return nil
            }
        }

        // 3. Minimize Sum
        if let sumExpr = sumExpression {
            optimizer.minimize(sumExpr)
        }

        // 4. Solve
        if optimizer.check() == .satisfiable {
            let model = optimizer.getModel()
            var results: [Int] = []

            for x in variables {
                // Evaluate the variable in the model
                if let evaluated = model.eval(x, completion: true) {
                    // Extract the integer value
                    // Note: numeralInt returns Int32? in some versions, or Int? in others.
                    // We cast to Int to be safe.
                    let val = evaluated.numeralInt
                    results.append(Int(val))
                } else {
                    results.append(0)
                }
            }
            return results
        }

        return nil
    }
}
