import Foundation
import Darwin
import C_ASM

// this is testing code, i was thinking it would be akin to testing and timing in the lab being interchangable but for the matmul implementations, 
// i decided to test both in one program
@main
struct MyProgram {
 static func print_matrix_swift(_ matrix: Array<Array<Double>>) {
        for row in matrix {
            let formattedRow = row.map { String($0) }.joined(separator: " ")
            print("[\(formattedRow)]")
        }
        
    }

   // reduced the randomness to make testing across languages easier
   static func create_matrix_swift(width: Int32, height: Int32) -> Array<Array<Double>> {

    guard width > 0, height > 0 else {
        return []
    }
    let widthInt = Int(width)
    let heightInt = Int(height)

    var array: [[Double]] = .init(repeating: .init(repeating: 0, count: widthInt), count: heightInt)
    for row in 0..<heightInt {
        for col in 0..<widthInt {
            array[row][col] = Double(row * col) / 10.0
        }
    }

    return array
   }


   static func create_matrix_asmc(width: Int32, height: Int32) -> UnsafeMutablePointer<Double> {
        let size: Int = Int(width * height)
        let pointer: UnsafeMutablePointer<Double> = .allocate(capacity: size)
         for row in 0..<height {
            for col in 0..<width {
                pointer[Int(row * width + col)] = Double(row * col) / 10.0
            }
        }
        return pointer
   }

   // returns time in seconds
   static func time_it_core(_ name: String, function: () -> Void) -> Double {
        let start = clock_gettime_nsec_np(CLOCK_UPTIME_RAW)
        function()
        let end = clock_gettime_nsec_np(CLOCK_UPTIME_RAW)
        let time_ns: Double = (Double) (end - start)   
        let time_s: Double = time_ns * (1e-9) // in seconds
        if time_s < 0.0001 {
            print("\(name) done in \(String(format: "%8f", time_ns)) nanoseconds.")
        } else {
             print("\(name) done in \(String(format: "%.4f", time_s)) seconds.")
        }

        return time_s
   } 

    // outputs matrix if needed as well as time in seconds
    static func time_it_swift(_ name: String, _ function: (Array<Array<Double>>, Array<Array<Double>>) -> Array<Array<Double>>, _ array1: Array<Array<Double>>, _ array2: Array<Array<Double>>) -> (output: Array<Array<Double>>, time: Double) {   
        var output: [[Double]] = [[]]

        let time_s = time_it_core(name, function: {
            output = function(array1, array2)
        })
       
        return (output, time_s)
    }

    static func time_it_asmc(_ name: String, _ function: (UnsafeMutablePointer<Double>?, UnsafeMutablePointer<Double>?, UnsafeMutablePointer<Double>?, Int32, Int32, Int32) -> Void,_ array1: UnsafeMutablePointer<Double>, _ array2: UnsafeMutablePointer<Double>, outer1: Int32, outer2: Int32, inner: Int32) -> UnsafeMutablePointer<Double> {
        let output: UnsafeMutablePointer<Double> = .allocate(capacity: Int(outer1) * Int(outer2));

        let time_s = time_it_core(name, function: {
            matrix_multiplication_c(array1, array2, output, outer1, outer2, inner)
        }) 
        return output
    }

    

    static func main() {
        let args = CommandLine.arguments
        let argCount = CommandLine.arguments.count
        // do some err handling w argCount later 


        guard argCount > 3, let outer1: Int32 = Int32(args[1]), let outer2: Int32 = Int32(args[2]), let inner: Int32 = Int32(args[3]) else {
            print("Invalid arguments. Usage: \(args[0]) <matrix 1 height> <matrix 2 width> <shared matrix dimension (m1 width / m2 height)>")
            return
        }
       
        print("Warming Up...")
        for index in 0..<3 {
            let warm1 = create_matrix_swift(width: 3200, height: 800)
            let warm2 = create_matrix_swift(width: 800, height: 3200)
            _ = matrixMult(warm1, warm2) 
            
            // the reference implementaiton is heavy compared to mine
            // i find that running it 3 times kicks CPU into the woken up state (albeit slow on my computer but thats a 6th gen intel)
            print("Round \(index + 1)")
        }
        print("\nMatrix Muiltiplication Testing...")
        // Swift implementations use 2D Array
        let swift_array1 = create_matrix_swift(width: outer1, height: inner)
        let swift_array2 = create_matrix_swift(width: inner, height: outer2)

        // Assembly and C implementations use a flat array
        let ptr_array1: UnsafeMutablePointer<Double> = create_matrix_asmc(width: outer1, height: inner)
        let ptr_array2: UnsafeMutablePointer<Double> = create_matrix_asmc(width: inner, height: outer2)

        print("(\(outer1) x \(inner)) x (\(inner) x \(outer2))")
        _ = time_it_swift("Mine Swift", matrix_multiplication, swift_array1, swift_array2)
        _ = time_it_swift("Mine Swift", matrix_multiplication, swift_array1, swift_array2)
        _ = time_it_swift("Rosetta Code Swift", matrixMult, swift_array1, swift_array2)
        _ = time_it_asmc("Mine C", matrix_multiplication_c, ptr_array1, ptr_array2, outer1: outer1, outer2: outer2, inner: inner)
       
        // rosetta code c implementation uses unique order so it needs its own special timing
        let rcc_output: UnsafeMutablePointer<Double> = .allocate(capacity: Int(outer1) * Int(outer2));
        time_it_core("Rosetta Code C", function: {
            matrix_multiplication_c_rc(outer1, outer2, inner, ptr_array1, ptr_array2, rcc_output)
        })
       
        _ = time_it_asmc("Mine Basic Assembly", matrix_multiplication_asm_basic, ptr_array1, ptr_array2, outer1: outer1, outer2: outer2, inner: inner)
        _ = time_it_asmc("Mine SIMD", matrix_multiplication_asm_simd, ptr_array1, ptr_array2, outer1: outer1, outer2: outer2, inner: inner)
        return
    }
}
