// Generated from shokado C headers via OPM
package shokado

import "core:c"

when ODIN_OS == .Windows {
	when #exists("lib/windows/shokado.lib") {
		foreign import lib "lib/windows/shokado.lib"
	} else {
		foreign import lib "system:shokado"
	}
} else when ODIN_OS == .Darwin {
	when #exists("lib/darwin/libshokado.a") {
		foreign import lib "lib/darwin/libshokado.a"
	} else {
		foreign import lib "system:shokado"
	}
} else {
	when #exists("lib/libshokado.a") {
		foreign import lib "lib/libshokado.a"
	} else {
		foreign import lib "system:shokado"
	}
}

SKDOptBit :: enum c.int {
    SKD_OPT_BIT_DCE = 0,
    SKD_OPT_BIT_DSE = 1,
    SKD_OPT_BIT_RLE = 2,
    SKD_OPT_BIT_CSE = 3,
    SKD_OPT_BIT_MEM2REG = 4,
    SKD_OPT_BIT_FOLD = 5,
    SKD_OPT_BIT_ALGEBRA = 6,
    SKD_OPT_BIT_INLINE = 7,
    SKD_OPT_BIT_SROA = 8,
    SKD_OPT_BIT_NARROW = 9,
    SKD_OPT_BIT_IFCONV = 10,
    SKD_OPT_BIT_INVERT = 11,
    SKD_OPT_BIT_BITS = 12,
    SKD_OPT_PASSES = 13,
}

SKDOptFlag :: enum c.int {
    SKD_OPT_DCE = 0,
    SKD_OPT_DSE = 1,
    SKD_OPT_RLE = 2,
    SKD_OPT_CSE = 3,
    SKD_OPT_MEM2REG = 4,
    SKD_OPT_FOLD = 5,
    SKD_OPT_ALGEBRA = 6,
    SKD_OPT_INLINE = 7,
    SKD_OPT_SROA = 8,
    SKD_OPT_NARROW = 9,
    SKD_OPT_IFCONV = 10,
    SKD_OPT_INVERT = 11,
    SKD_OPT_BITS = 12,
    SKD_OPT_ALL = 13,
}

SKDOptFlags :: distinct SKDUint32

SKDOptStats :: struct {
    dce: SKDLength,
    dse: SKDLength,
    rle: SKDLength,
    cse: SKDLength,
    mem2reg: SKDLength,
    fold: SKDLength,
    algebra: SKDLength,
    inlined: SKDLength,
    sroa: SKDLength,
    narrow: SKDLength,
    ifconv: SKDLength,
    invert: SKDLength,
    bits: SKDLength,
}

SKDOptOptions :: struct {
    flags: SKDOptFlags,
}

@(default_calling_convention = "c")
foreign lib {
    skd_opt_default_options :: proc() -> SKDOptOptions ---
    skd_opt_name :: proc(pass: SKDUint32) -> SKDString ---
    skd_opt :: proc(options: ^SKDOptOptions, module: ^SKDIRModule, stats: ^SKDOptStats, ctx: ^SKDContext) -> SKDStatus ---
}
