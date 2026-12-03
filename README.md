# CMPT 295 Mini Project
This project tests various implementations of matrix multiplication across cache levels and two RAM levels.

## Trace Note
Couldn't include the trace done with Xcode Instruments cause its 8 gigs. I measured CPU Counters, CPU Profiling, Allocations, stdio, to view any trends.

## Requirements
- macOS 12 to 26 (not tested on anything besides macOS 12)
- Intel processor
- Swift 5.7.1 (any version of Swift 5, 5.7.1+ should be fine. Unsure about Swift 6 cause of its checks)
- Xcode 14.2+

## Structure
The project uses a Package.swift format to have type and error checking while developing. C compiling settings are set in Package.swift to `-O3`.
I can ensure the project runs fine on macOS 12 on an Intel Mac.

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