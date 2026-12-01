import Foundation

// the code here will perform more C-like in terms of memory access to see 
// if similar performacne can be achieved and what factors contribute to said performance
func matrix_multiplication_ptr(_ input1: UnsafeMutablePointer<Double>?, _ input2: UnsafeMutablePointer<Double>?, _ output: UnsafeMutablePointer<Double>?, _  outer1: Int32, _ outer2: Int32, _ inner: Int32) {
    guard let input1, let input2, let output else {
        return
    }
    // input1 is outer1 x inner
    // input2 is inner x outer2
    // output is outer1 x outer2
    for r1 in 0..<outer1 {
        for c2 in 0..<outer2 {
            var sum: Double = 0;
            for c1 in 0..<inner {
                let oneIndex: Int = Int(r1 * inner + c1)
                let twoIndex: Int = Int(c1 * outer2 + c2)
                sum += input1[oneIndex] * input2[twoIndex];
            }
             let outputIndex = Int(r1 * outer2 + c2)
            output[outputIndex] = sum
        }
    }
}
