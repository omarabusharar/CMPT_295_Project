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
   static func create_matrix_2d(width: Int32, height: Int32) -> Array<Array<Double>> {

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

   static func create_matrix_1d(width: Int32, height: Int32) -> Array<Double> {
        let size: Int = Int(width * height)
        var output: Array<Double> = Array<Double>(repeating: 0.0, count: size)
        for row in 0..<height {
            for col in 0..<width {
                output[Int(row * width + col)] = Double(row * col) / 10.0
            }
        }
        return output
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
   static func time_it_core(_ name: String, function: () -> Void, _ use_ns: Bool = false) -> Double {
        let start = clock_gettime_nsec_np(CLOCK_UPTIME_RAW)
        function()
        let end = clock_gettime_nsec_np(CLOCK_UPTIME_RAW)
        let time_ns: Double = (Double) (end - start)   
        let time_s: Double = time_ns * (1e-9) // in seconds
        if use_ns {
            print("\(name) done in \(String(format: "%.4f", time_ns)) nanoseconds.")
        } else {
             print("\(name) done in \(String(format: "%.4f", time_s)) seconds.")
        }

        return time_s
   } 


    // outputs matrix if needed as well as time in seconds
    static func time_it_swift_2d(_ name: String, _ function: (Array<Array<Double>>, Array<Array<Double>>) -> Array<Array<Double>>, _ array1: Array<Array<Double>>, _ array2: Array<Array<Double>>, _ use_ns: Bool = false) -> (name: String, output: Array<Array<Double>>, time: Double) {   
        var output: [[Double]] = [[]]

        let time_s = time_it_core(name, function: {
            output = function(array1, array2)
        }, use_ns)
        return (name, output, time_s)
    }

    static func time_it_swift_1d(_ name: String, _ function: (Array<Double>, Array<Double>, Int32, Int32, Int32) -> Array<Double>,_ array1:Array<Double>, _ array2: Array<Double>, outer1: Int32, outer2: Int32, inner: Int32, _ use_ns: Bool = false) -> (name: String, output: Array<Double>, time: Double) {
        var output: Array<Double> = []

        let time_s = time_it_core(name, function: {
           output = function(array1, array2, outer1, outer2, inner)
        }, use_ns) 
        return (name, output, time_s)
    }

    static func time_it_asmc(_ name: String, _ function: (UnsafeMutablePointer<Double>?, UnsafeMutablePointer<Double>?, UnsafeMutablePointer<Double>?, Int32, Int32, Int32) -> Void,_ array1: UnsafeMutablePointer<Double>, _ array2: UnsafeMutablePointer<Double>, outer1: Int32, outer2: Int32, inner: Int32, _ use_ns: Bool = false) -> (name: String, output: UnsafeMutablePointer<Double>, time: Double) {
        let output: UnsafeMutablePointer<Double> = .allocate(capacity: Int(outer1) * Int(outer2));

        let time_s = time_it_core(name, function: {
            function(array1, array2, output, outer1, outer2, inner)
        }, use_ns) 
        return (name, output, time_s)
    }

    // will return L1d, L2, L3, (size in bytes)
    static func get_caches() -> [(name: String, size: Int)]? {
         var L1: Int = 0
         var L2: Int = 0
         var L3: Int = 0
         var len = MemoryLayout<Int>.size

        
         var result = sysctlbyname("hw.l1dcachesize", &L1, &len, nil, 0)
         guard result == 0 else {
            return nil
         }
         result = sysctlbyname("hw.l2cachesize", &L2, &len, nil, 0)
          guard result == 0 else {
            return nil
         }
         result = sysctlbyname("hw.l3cachesize", &L3, &len, nil, 0)
         guard result == 0 else {
            return nil
         }
        
         return [("L1d", L1), ("L2", L2), ("L3", L3), ("RAM", L3 * 2)]
    }

    static func warm_up() {
        print("Warming Up...")
        for index in 0..<3 {
            warm_up_randomizer(length: 3)
            // i find that running it 3 times kicks CPU into the woken up state (albeit slow on my computer but thats a 6th gen intel)
            print("Round \(index + 1)")
        }
    }

    // when length == nil all are ran through, if set to 
    static func warm_up_randomizer(length: Int? = nil, outer: Int32 = 600, inner: Int32 = 800) {
        var avaliableCases: [FunctionType] =  FunctionType.allCases
        var experiencedCases: [FunctionType] = []

        var condition: Bool {
            if let length {
                return experiencedCases.count < length
            }
            return avaliableCases.count != 0
        }


        let warm1_1d = create_matrix_1d(width: outer, height: inner)
        let warm2_1d = create_matrix_1d(width: inner, height: outer)
        let warm1_2d = create_matrix_2d(width: outer, height: inner)
        let warm2_2d = create_matrix_2d(width: inner, height: outer)
        let warm1_ptr = create_matrix_asmc(width: outer, height: inner)
        let warm2_ptr = create_matrix_asmc(width: inner, height: outer)
        // in this case we dont really care about output so its fine if it gets overwritten
        let output: UnsafeMutablePointer<Double> = .allocate(capacity: Int(outer * outer));
        while condition {
            let type: FunctionType = avaliableCases.randomElement() ?? .swift_2d

            avaliableCases.removeAll(where: {
                $0 == type
            })
            experiencedCases.append(type)
            switch type { 
                case .asm_basic: 
                    matrix_multiplication_asm_basic(warm1_ptr, warm2_ptr, output, outer, outer, inner)
                case .asm_simd:
                    matrix_multiplication_asm_simd(warm1_ptr, warm2_ptr, output, outer, outer, inner)
                case .c_mine: 
                    matrix_multiplication_c(warm1_ptr, warm2_ptr, output, outer, outer, inner)
                case .c_rosetta:
                    matrix_multiplication_c_rc(outer, inner, outer, warm1_ptr, warm2_ptr, output)
                case .swift_1d:
                    _ = matrix_multiplication_flat(warm1_1d, warm2_1d, outer1: outer, outer2: outer, inner: inner)
                case .swift_2d: 
                    _ = matrix_multiplication(warm1_2d, warm2_2d)
                case .swift_ptr: 
                    matrix_multiplication_ptr(warm1_ptr, warm2_ptr, output, outer1: outer, outer2: outer, inner: inner)
                case .swift_rosetta: 
                   _ = matrix_multiplication_rc(warm1_2d, warm2_2d)
            }
        }
       
        free(warm1_ptr)
        free(warm2_ptr)
        free(output)
    }

    static func time_tests(outer1: Int32, outer2: Int32, inner: Int32, cacheName: String? = nil) {
        // Swift implementations use 2D Array
        let array_2d_1 = create_matrix_2d(width: inner, height: outer1)
        let array_2d_2 = create_matrix_2d(width: outer2, height: inner)
        let array_1d_1 = create_matrix_1d(width: inner, height: outer1)
        let array_1d_2 = create_matrix_1d(width: outer2, height: inner)
        // Assembly and C implementations use a flat array
        let array_ptr_1: UnsafeMutablePointer<Double> = create_matrix_asmc(width: inner, height: outer1)
        let array_ptr_2: UnsafeMutablePointer<Double> = create_matrix_asmc(width: outer2, height: inner)
        
        print("\(cacheName == nil ? "" : "\(cacheName!) - ")(\(outer1) x \(inner)) x (\(inner) x \(outer2))")
        let use_ns: Bool = (cacheName == "L2" || cacheName == "L1d")
        let swift_2d = time_it_swift_2d("2D Swift", matrix_multiplication, array_2d_1, array_2d_2, use_ns)
        let swift_1d = time_it_swift_1d("1D Swift", matrix_multiplication_flat, array_1d_1, array_1d_2, outer1: outer1, outer2: outer2, inner: inner, use_ns)
        let swift_ptr = time_it_asmc("Pointer Swift", matrix_multiplication_ptr, array_ptr_1, array_ptr_2, outer1: outer1, outer2: outer2, inner: inner, use_ns)
        let swift_rc = time_it_swift_2d("Rosetta Code Swift", matrix_multiplication_rc, array_2d_1, array_2d_2, use_ns)
        let c_mine = time_it_asmc("Mine C", matrix_multiplication_c, array_ptr_1, array_ptr_2, outer1: outer1, outer2: outer2, inner: inner, use_ns)
       
        // rosetta code c implementation uses unique order so it needs its own special timing
        let rcc_output: UnsafeMutablePointer<Double> = .allocate(capacity: Int(outer1) * Int(outer2));
        let rcc_time = time_it_core("Rosetta Code C", function: {
            matrix_multiplication_c_rc(outer1, inner, outer2, array_ptr_1, array_ptr_2, rcc_output)
        }, use_ns)
 
        let asm_basic = time_it_asmc("Basic Assembly", matrix_multiplication_asm_basic, array_ptr_1, array_ptr_2, outer1: outer1, outer2: outer2, inner: inner, use_ns)
        let asm_simd = time_it_asmc("SIMD Assembly", matrix_multiplication_asm_simd, array_ptr_1, array_ptr_2, outer1: outer1, outer2: outer2, inner: inner, use_ns)
       
        if verifcation(matrices_2d: [swift_2d, swift_rc], matrices_1d: [swift_1d], matrices_ptr: [swift_ptr, c_mine, asm_basic, asm_simd, (name: "Rosetta Code C", output: rcc_output, time: rcc_time)]) {
            print("All matrices verified equal.")
        }
        free(array_ptr_1)
        free(array_ptr_2)
        return
    }

    // returns true of all pass
    static func verifcation(matrices_2d: [(name: String, output: [[Double]], time: Double)], matrices_1d: [(name: String, output: [Double], time: Double)], matrices_ptr: [(name: String, output: UnsafeMutablePointer<Double>, time: Double)]) -> Bool {
        guard matrices_2d.isEmpty == false, matrices_2d.first!.output.isEmpty == false  else {
            print("Verification: Swift Arrays are empty")
            return false
        }
       let rows = matrices_2d.first!.output.count // rows
       let cols = matrices_2d.first!.output[0].count // rows
       for i in 0..<rows {
            for j in 0..<cols {
                // get values from swift array first
                var array: [(name: String, number: Double)] = matrices_2d.map({
                    (name: $0.name, number: $0.output[i][j])
                })

                for matrix in matrices_ptr {
                    array.append((name: matrix.name, number: matrix.output[i * cols + j]))
                }

                for matrix in matrices_1d {
                    array.append((name: matrix.name, number: matrix.output[i * cols + j]))
                }

                if let mismatch = array.first(where: { $0.number != array.first!.number }) {
                    print("Mismatch found: \(mismatch.name) at row \(i), col \(j) equals \(mismatch.number) not \(array.first?.number ?? 0) like \(array.first?.name ?? "nil")")
                    return false
                }

             
                

            }
       }

       return true
    }

    static func main() {
        let args = CommandLine.arguments
        let argCount = CommandLine.arguments.count

        guard argCount == 4 || argCount == 1 else {
            print("Invalid amount of arguments. Use no arguments to test each cache level or  Usage: \(args[0]) <matrix 1 height> <matrix 2 width> <shared matrix dimension (m1 width / m2 height)>")
            return
        }

        // if args are not specified, a test for all cache levels is ran
        if argCount == 1 {
            guard let caches = get_caches() else {
                print("Error: Unable to obtain caches")
                return 
            }

            // swift can be very slow with large loops unoptimized, so i skip warm_up when debugging
            #if !DEBUG
            warm_up()
            #endif

            var num_elements_prev: Int32 = 0
            for cache in caches {
                let doubleStride = Double(MemoryLayout<Double>.stride)
                let scaledCache = Double(cache.size) * 0.8
                let num_elements: Int32 = num_elements_prev + Int32((scaledCache / doubleStride)) // aim for 80% of cache to ensure its inside it
                num_elements_prev = num_elements
                let base = sqrt(Double(num_elements) / 3.0)
                let outer1 = max(1, Int32((base * 1.5).rounded()))

                let rawOuter2 = max(4, Int32((base / 1.5).rounded()))
                let outer2 = (rawOuter2 / 4) * 4

                let remainingElements = max(0, num_elements - outer1 * outer2)
                let inner = max(1, remainingElements / (outer1 + outer2))

                time_tests(outer1: outer1, outer2: outer2, inner: inner, cacheName: cache.name)
            }


        } else {
            // I make it check Int32 here to avoid overflow + maintain consistency with the default of C implementations
            guard argCount == 4, let outer1: Int32 = Int32(args[1]), let outer2: Int32 = Int32(args[2]), let inner: Int32 = Int32(args[3]) else {
                print("Invalid arguments. Usage: \(args[0]) <matrix 1 height> <matrix 2 width> <shared matrix dimension (m1 width / m2 height)>")
                return
            }

            #if !DEBUG
            warm_up()
            #endif
            time_tests(outer1: outer1, outer2: outer2, inner: inner)

        }  
    }
}
