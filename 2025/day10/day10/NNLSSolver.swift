import Accelerate

class NNLSSolver {
    let m: Int // Rows
    let n: Int // Cols
    let flatA: [Float] // Column-Major Matrix
    let b: [Float]
    
    init(matrix: [[Int]], target: [Int]) {
        self.m = matrix.count
        self.n = matrix.first?.count ?? 0
        
        // Convert matrix to Float and Column-Major order (required for BLAS)
        var tempA = [Float](repeating: 0, count: m * n)
        for r in 0..<m {
            for c in 0..<n {
                tempA[r + c * m] = Float(matrix[r][c])
            }
        }
        self.flatA = tempA
        self.b = target.map { Float($0) }
    }
    
    func solve(steps: Int = 2000, learningRate: Float = 0.05, sparsity: Float = 0.01) -> [Int] {
        var x = [Float](repeating: 0, count: n)
        
        // Pre-allocate arrays
        var Ax = [Float](repeating: 0, count: m)
        var error = [Float](repeating: 0, count: m)
        var gradient = [Float](repeating: 0, count: n)
        
        // BLAS Constants
        var alpha: Float = 1.0
        var beta: Float = 0.0
        var mm = Int32(m)
        var nn = Int32(n)
        var inc = Int32(1)
        
        for _ in 0..<steps {
            
            // 1. Calculate Ax = A * x
            // We use cblas_sgemv because it handles matrix-vector mult very fast
            cblas_sgemv(
                CblasColMajor,
                CblasNoTrans,
                mm,
                nn,
                alpha,
                flatA,
                mm,
                &x,
                inc,
                beta,
                &Ax,
                inc
            )
            
            // 2. Calculate Error = Ax - b
            // FIX: Using modern vDSP.subtract
            vDSP.subtract(Ax, b, result: &error)
            
            // 3. Calculate Gradient = A^T * error
            // We transpose A on the fly using CblasTrans
            cblas_sgemv(
                CblasColMajor,
                CblasTrans,
                mm,
                nn,
                alpha,
                flatA,
                mm,
                error,
                inc,
                beta,
                &gradient,
                inc
            )
            
            // 4. Update X manually to handle Sparsity and Non-Negativity
            // (We could use vDSP here too, but the projection logic 'if < 0' needs a loop anyway)
            for i in 0..<n {
                // Gradient Descent Step: x = x - lr * (gradient + sparsity_penalty)
                let delta = learningRate * (gradient[i] + sparsity)
                x[i] = x[i] - delta
                
                // PROJECTION: Enforce x >= 0
                if x[i] < 0 { x[i] = 0 }
            }
        }
        
        // Round to nearest integer
        return x.map { Int($0.rounded()) }
    }
}
