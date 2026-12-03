enum FunctionType: String, CaseIterable {
        case swift_1d = "1D Swift"
        case swift_2d = "2D Swift"
        case swift_ptr = "Pointer Swift"
    
        case c_mine = "Mine C"

        case asm_basic = "Basic Assembly"
        case asm_simd = "SIMD Assembly"
}

struct TimeResult {
        var type: FunctionType
        var time: Double // should be in s
        var cache_level: String
        var width: Int
        var height: Int
}
