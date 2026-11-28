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

   // reduced the randomness to make testing across languages easier
   static func create_matrix(width: Int, height: Int) -> Array<Array<Double>> {
    guard width > 0, height > 0 else {
        return []
    }
    return (0..<height).map { _ in
        (0..<width).map { _ in
            Double(height * width) / 10.0
        }
    }
   }

    static func time_it(_ name: String, _ function: (Array<Array<Double>>, Array<Array<Double>>) -> Array<Array<Double>>, _ array1: Array<Array<Double>>, _ array2: Array<Array<Double>>) -> (output: Array<Array<Double>>, time: Double) {
        let start = clock_gettime_nsec_np(CLOCK_UPTIME_RAW)
        let output = function(array1, array2)
        let end = clock_gettime_nsec_np(CLOCK_UPTIME_RAW)
        let time = (Double) (end - start) * (1e-9) // in seconds
        print("\(name) done in \(String(format: "%.4f", time)) seconds.")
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
       
        print("Warming Up...")
        for index in 0..<3 {
            let warm1 = create_matrix(width: 200, height: 400)
            let warm2 = create_matrix(width: 400, height: 200)
            _ = matrixMult(warm1, warm2) 
            // the reference implementaiton is heavy compared to mine
            // i find that running it 3 times kicks CPU into the woken up state (albeit slow on my computer but thats a 6th gen intel)
            print("Round \(index + 1)")
        }
        print("\nMatrix Muiltiplication Testing...")
        let array1 = create_matrix(width: width, height: height)
        let array2 = create_matrix(width: height, height: width)
        print("(\(width) x \(height)) x (\(height) x \(width))")
        _ = time_it("Handmade Function", matrix_multiplication, array1, array2)
        _ = time_it("Rosetta Code", matrixMult, array1, array2)
        print("(\(height) x \(width)) x (\(width) x \(height))")
        _ = time_it("Handmade Function", matrix_multiplication, array2, array1)
        _ = time_it("Rosetta Code", matrixMult, array2, array1)

        return
    }
}
