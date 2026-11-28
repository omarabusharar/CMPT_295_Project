import Foundation


func matrix_multiplication(_ input1: Array<Array<Double>>, _ input2: Array<Array<Double>>) -> Array<Array<Double>> {
        let input1Height = input1.count
        let input2Height = input2.count

        // ensure heights are safe to access
        guard input1Height > 0, input2Height > 0 else {
            return [[]]
        }
       
        let input1Width = input1[0].count
        let resultHeight = input1Height
        let resultWidth = input2[0].count

        // check if matmul is possible / has valid dimensions
        guard input1Width > 0, resultWidth > 0, input1Width == input2Height else {
            print("triggered")
            print("Array 1: \(input1[0].count) x \(input1.count)")
            print("Array 2: \(input2[0].count) x \(input2.count)")
            return [[]]
        }

        var output: Array<Array<Double>> = Array(repeating: Array(repeating: 0.0, count: resultWidth), count: resultHeight)

         for row in 0..<resultHeight {
           for col2 in 0..<resultWidth {
                var sum: Double = 0;
                for col in 0..<input2Height {
                        let result: Double = input1[row][col] * input2[col][col2]
                        sum += result
                }
                output[row][col2] = sum;
           }

        }


        return output
    }

