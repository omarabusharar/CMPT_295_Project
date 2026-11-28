
import Foundation
import Darwin

// this is testing code, i was thinking it would be akin to testing and timing in the lab being interchangable but for the matmul implementations, 
// i decided to test both in one program
@main
struct MyProgram {
 static func print_matrix(_ matrix: Array<Array<Double>>) {
        for row in matrix {
            let formattedRow = row.map { String($0) }.joined(separator: " ")
            print("[\(formattedRow)]")
        }
        
    }

   static func create_matrix(width: Int, height: Int, range: ClosedRange<Double> = 0.1...5.0) -> Array<Array<Double>> {
    guard width > 0, height > 0 else {
        return []
    }
    return (0..<height).map { _ in
        (0..<width).map { _ in
            Double.random(in: range)
        }
    }
   }

    static func time_it(_ name: String, _ function: (Array<Array<Double>>, Array<Array<Double>>) -> Array<Array<Double>>, _ array1: Array<Array<Double>>, _ array2: Array<Array<Double>>) -> (output: Array<Array<Double>>, time: Double) {
        let start = clock_gettime_nsec_np(CLOCK_UPTIME_RAW)
        let output = function(array1, array2)
        let end = clock_gettime_nsec_np(CLOCK_UPTIME_RAW)
        let time = (Double) (end - start) * (1e-9) // in seconds
        print("\(name) done in \(time) seconds.")
        return (output, time)
    }

    static func main() {
        let args = CommandLine.arguments
        let argCount = CommandLine.arguments.count
        // do some err handling w argCount later 


        guard argCount > 2, let width: Int = Int(args[1]), let height: Int = Int(args[2]) else {
            if argCount > 2 {
                print("Invalid arguments. Width and height must be provided as Integers. Usage: \(args[0]) <width> <height>")
            } else {
             print("Width and height must be provided. Usage: \(args[0]) <width> <height>")
            }
            return
        }
        let array1 = create_matrix(width: width, height: height)
        let array2 = create_matrix(width: height, height: width)
        print("Warming Up...")
        for index in 0..<3 {
            let warm1 = create_matrix(width: 200, height: 450)
            let warm2 = create_matrix(width: 450, height: 200)
            matrix_multiplication(warm1, warm2)
            matrixMult(warm1, warm2) // for some reason the reference implementaiton is heavy
            print("Round \(index + 1)")
        }
        print("")
        print("Matrix Muiltiplication Testing...")
        time_it("Handmade Function", matrix_multiplication, array1, array2)
        time_it("Rosetta Code", matrixMult, array1, array2)
        return
    }
}
