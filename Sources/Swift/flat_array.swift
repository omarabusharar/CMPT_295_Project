// flat array to serve as an in-between version

import Foundation

func matrix_multiplication_flat(_ input1: Array<Double>, _ input2: Array<Double>, outer1: Int32, outer2: Int32, inner: Int32) -> [Double] {

    // input1 is outer1 x inner
    // input2 is inner x outer2
    // output is outer1 x outer2
    let count: Int = Int(outer1 * outer2)
    var output = Array<Double>(repeating: 0.0, count: count)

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

    return output
}
