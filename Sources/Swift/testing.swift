import Foundation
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
   static func time_it_core(_ type: FunctionType, function: () -> Void, _ use_ns: Bool = false) -> TimeResult {
        var start = timespec()
        var end = timespec()
        clock_gettime(CLOCK_MONOTONIC, &start)
        function()
        clock_gettime(CLOCK_MONOTONIC, &end)
        let start_ns = Double(start.tv_sec) * 1e9 + Double(start.tv_nsec)
        let end_ns = Double(end.tv_sec) * 1e9 + Double(end.tv_nsec)
        let time_ns: Double = (Double) (end_ns - start_ns)   
        let time_s: Double = time_ns * (1e-9) // in seconds
        if use_ns {
            print("\(type) done in \(String(format: "%.4f", time_ns)) nanoseconds.")
        } else {
             print("\(type) done in \(String(format: "%.4f", time_s)) seconds.")
        }
        let result = TimeResult(type: type, time: time_s, cache_level: "", width: 0, height: 0)
        return result
   } 


    // outputs matrix if needed as well as time in seconds
    static func time_it_swift_2d(_ type: FunctionType, _ function: (Array<Array<Double>>, Array<Array<Double>>) -> Array<Array<Double>>, _ array1: Array<Array<Double>>, _ array2: Array<Array<Double>>, _ use_ns: Bool = false) -> (result: TimeResult, matrix: [[Double]]) {   
        var output: [[Double]] = [[]]

        var result = time_it_core(type, function: {
            output = function(array1, array2)
        }, use_ns)
        result.width = array2[0].count
        result.height = array1.count
        return (result, output)
    }

    static func time_it_swift_1d(_ type: FunctionType, _ function: (Array<Double>, Array<Double>, Int32, Int32, Int32) -> Array<Double>,_ array1:Array<Double>, _ array2: Array<Double>, outer1: Int32, outer2: Int32, inner: Int32, _ use_ns: Bool = false) -> (result: TimeResult, matrix: [Double]) {
        var output: Array<Double> = []

        var result = time_it_core(type, function: {
           output = function(array1, array2, outer1, outer2, inner)
        }, use_ns) 
        result.width = Int(outer2)
        result.height = Int(outer1)
        return (result, output)
    }

    static func time_it_asmc(_ type: FunctionType, _ function: (UnsafeMutablePointer<Double>?, UnsafeMutablePointer<Double>?, UnsafeMutablePointer<Double>?, Int32, Int32, Int32) -> Void,_ array1: UnsafeMutablePointer<Double>, _ array2: UnsafeMutablePointer<Double>, outer1: Int32, outer2: Int32, inner: Int32, _ use_ns: Bool = false) -> (result: TimeResult, matrix: UnsafeMutablePointer<Double>) {
        let output: UnsafeMutablePointer<Double> = .allocate(capacity: Int(outer1) * Int(outer2));

        var result = time_it_core(type, function: {
            function(array1, array2, output, outer1, outer2, inner)
        }, use_ns) 
        result.width = Int(outer2)
        result.height = Int(outer1)
        return (result, output)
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
        
         return [("L1d", L1), ("L2", L2), ("L3", L3), ("~50% in RAM", L3 * 2), ("~75% in RAM", L3 * 4)]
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
                    matrix_multiplication_ptr(warm1_ptr, warm2_ptr, output, outer, outer, inner)
                case .swift_rosetta: 
                   _ = matrix_multiplication_rc(warm1_2d, warm2_2d)
            }
        }
       
        free(warm1_ptr)
        free(warm2_ptr)
        free(output)
    }

    static func time_tests(outer1: Int32, outer2: Int32, inner: Int32, cacheName: String? = nil, date: Date = .now) {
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
        let swift_2d = time_it_swift_2d(.swift_2d, matrix_multiplication, array_2d_1, array_2d_2, use_ns)
        let swift_1d = time_it_swift_1d(.swift_1d, matrix_multiplication_flat, array_1d_1, array_1d_2, outer1: outer1, outer2: outer2, inner: inner, use_ns)
        let swift_ptr = time_it_asmc(.swift_ptr, matrix_multiplication_ptr, array_ptr_1, array_ptr_2, outer1: outer1, outer2: outer2, inner: inner, use_ns)
        let swift_rc = time_it_swift_2d(.swift_rosetta, matrix_multiplication_rc, array_2d_1, array_2d_2, use_ns)
        let c_mine = time_it_asmc(.c_mine, matrix_multiplication_c, array_ptr_1, array_ptr_2, outer1: outer1, outer2: outer2, inner: inner, use_ns)
       
        // rosetta code c implementation uses unique order so it needs its own special timing
        let rcc_output: UnsafeMutablePointer<Double> = .allocate(capacity: Int(outer1) * Int(outer2));
        var rcc_time = time_it_core(.c_rosetta, function: {
            matrix_multiplication_c_rc(outer1, inner, outer2, array_ptr_1, array_ptr_2, rcc_output)
        }, use_ns)
        rcc_time.width = Int(outer1)
        rcc_time.height = Int(outer2)
 
        let asm_basic = time_it_asmc(FunctionType.asm_basic, matrix_multiplication_asm_basic, array_ptr_1, array_ptr_2, outer1: outer1, outer2: outer2, inner: inner, use_ns)
        let asm_simd = time_it_asmc(.asm_simd, matrix_multiplication_asm_simd, array_ptr_1, array_ptr_2, outer1: outer1, outer2: outer2, inner: inner, use_ns)
       
        if verifcation(matrices_2d: [swift_2d, swift_rc], matrices_1d: [swift_1d], matrices_ptr: [swift_ptr, c_mine, asm_basic, asm_simd, (result: rcc_time, matrix: rcc_output)]) {
            print("All matrices verified equal.")
        }

        free(array_ptr_1)
        free(array_ptr_2)

        let results: [TimeResult] = [
            swift_2d.result,
            swift_1d.result,
            swift_ptr.result,
            swift_rc.result,
            c_mine.result,
            rcc_time,
            asm_basic.result,
            asm_simd.result
        ]
        export_csv(results: results, cacheName: cacheName, date: date)

    }

    // returns true of all pass
    static func verifcation(matrices_2d: [(result: TimeResult, matrix: [[Double]])], matrices_1d: [(result: TimeResult, matrix: [Double])], matrices_ptr: [(result: TimeResult,  matrix: UnsafeMutablePointer<Double>)]) -> Bool {
        guard matrices_2d.isEmpty == false, matrices_2d.first!.matrix.isEmpty == false  else {
            print("Verification: Swift Arrays are empty")
            return false
        }
       let rows = matrices_2d.first!.matrix.count // rows
       let cols = matrices_2d.first!.matrix[0].count // rows
       for i in 0..<rows {
            for j in 0..<cols {
                // get values from swift array first
                var array: [(name: String, number: Double)] = matrices_2d.map({
                    (name: $0.result.type.rawValue, number: $0.matrix[i][j])
                })

                for (result, matrix) in matrices_ptr {
                    array.append((name: result.type.rawValue, number: matrix[i * cols + j]))
                }

                for (result, matrix) in matrices_1d {
                    array.append((name: result.type.rawValue, number: matrix[i * cols + j]))
                }

                if let mismatch = array.first(where: { $0.number != array.first!.number }) {
                    print("Mismatch found: \(mismatch.name) at row \(i), col \(j) equals \(mismatch.number) not \(array.first?.number ?? 0) like \(array.first?.name ?? "nil")")
                    return false
                }
            }
       }
       return true
    }

    // want to export this to a table to do plots and stuff
    static func export_csv(results: [TimeResult], cacheName: String? = nil, date: Date = .now) {
        guard !results.isEmpty else {
            return
        }
    
        let date = date.formatted(date: .numeric, time: .shortened).replacingOccurrences(of: ", ", with: " ").replacingOccurrences(of: ":", with: "_").replacingOccurrences(of: "-", with: "_")
        var csv_data: String = ""
        let directoryURL = URL(fileURLWithPath: "test_results/", isDirectory: true)
        do {
                try FileManager.default.createDirectory(at: directoryURL, withIntermediateDirectories: true, attributes: nil)
        } catch {
                print("Failed to create directory: \(error.localizedDescription)")
        }
        for result in results {
            let output: String = "\n\(result.type.rawValue),\(String(result.time)),\(result.width) x \(result.height), \((cacheName ?? "nil"))"
            csv_data.append(output)
        }
           
            
            var fileURL: URL = directoryURL
            if cacheName != nil {
                fileURL.appendPathComponent("\(date)_cache_results.csv") // initially had it broken by cache lvl to seperate files but easier to keep it all in one
            } else {
                let width = results[0].width
                let height = results[0].height
                fileURL.appendPathComponent("\(date) \(width) by \(height).csv")
            }
           do {
            if  FileManager.default.fileExists(atPath: fileURL.path) {
                // append to existing file
                let fileHandle = try FileHandle(forWritingTo: fileURL)
                try fileHandle.seekToEnd()
                let encoded_data = csv_data.data(using: .utf8)

                if let encoded_data {
                     try fileHandle.write(contentsOf: encoded_data)
                }
               
            } else {
                csv_data = "Name, Time (s), Result Width x Height, Cache Level" + csv_data
                try csv_data.write(to: fileURL, atomically: false, encoding: .utf8) 
            }
            } catch {
                print("Error: Unable to Export to File (\(error))")
            }

    }

    static func main() {
        let args = CommandLine.arguments
        let argCount = CommandLine.arguments.count

        guard argCount == 4 || argCount == 1 else {
            print("Invalid amount of arguments. Use no arguments to test each cache level or  Usage: \(args[0]) <matrix 1 height> <matrix 2 width> <shared matrix dimension (m1 width / m2 height)>")
            return
        }
        let date = Date.now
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

                time_tests(outer1: outer1, outer2: outer2, inner: inner, cacheName: cache.name, date: date)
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
            time_tests(outer1: outer1, outer2: outer2, inner: inner, date: date)

        }  
    }
}
