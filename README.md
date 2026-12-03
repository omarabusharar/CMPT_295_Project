# CMPT 295 Mini Project
This project tests various implementations of matrix multiplication across cache levels and two RAM levels.

## Trace Note
Couldn't include the trace done with Xcode Instruments cause its 8 gigs. I measured CPU Counters, CPU Profiling, Allocations, stdio, to view any trends.

## Requirements
- macOS 12+ (13+ untested)
- Intel processor
- Swift 5.7.1+ (Swift 6 may warn about concurrency, untested)
- Xcode 14.2+ (for use of Instruments + swift build, Xcode CLI lacks ability to use Package.swift unless full Xcode is installed)

## Structure
The project uses a Package.swift format to have type and error checking while developing. C compiling settings are set in Package.swift to `-O3`.
I can ensure the project runs fine on macOS 12 on an Intel Mac. It should also run fine in subsequent versions but not tested. Doesn't support Apple Silicon due to use of assembly + lack of L3 cache in those systems.

## Build Commands
Has to be done in project directory.

To build at `-O`:
`swift build -c release`

To build at `-Ounchecked`:
`swift build -Xswiftc -Ounchecked -c release`

Executable would be located within project directory at `/.build/release/matrix_multiplication`


## Usage
Use no arguments to test each cache level + when contents are split about 50/50 into RAM / L3 and about 75/25 into RAM / L3:

`<executable path>`

To test specific matrix dimensions:

`<executable path> <matrix 1 height> <matrix 2 width> <shared matrix dimension (m1 width / m2 height)>`

Results are output in the working directory under test_results.

## Rosetta Code references
The Swift and C Rosetta Code implementations were used as references for the measurements in `Paper.pdf` and the CSV files. Their source is not included in this repository. See the [Swift implementation](https://rosettacode.org/wiki/Matrix_multiplication#Swift) and [C implementation](https://rosettacode.org/wiki/Matrix_multiplication#C) on Rosetta Code for the source pages and their licensing information.

The current benchmark executable only runs implementations by me which are in this repository.

## Licensing

- `Sources/` and `Package.swift` are licensed under the MIT License. [LICENSE](LICENSE).
- README, `Paper.pdf`, and all files under `paper_test_results/` are licensed under CC BY 4.0. [CC BY 4.0 notice](LICENSES/CC-BY-4.0.md).
- Code excerpts included in `Paper.pdf` are licensed under MIT.
- The linked Rosetta Code pages are third-party material and are not covered by these licenses.
