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

@(default_calling_convention = "c")
foreign lib {
    skd_opt_dce :: proc(module: ^SKDIRModule, removed: ^SKDLength, ctx: ^SKDContext) ---
    skd_opt_globaldce :: proc(module: ^SKDIRModule, removed: ^SKDLength, ctx: ^SKDContext) ---
    skd_opt_cse :: proc(module: ^SKDIRModule, replaced: ^SKDLength, ctx: ^SKDContext) ---
    skd_opt_fold :: proc(module: ^SKDIRModule, changed: ^SKDLength, ctx: ^SKDContext) ---
    skd_opt_algebra :: proc(module: ^SKDIRModule, changed: ^SKDLength, ctx: ^SKDContext) ---
    skd_opt_bits :: proc(module: ^SKDIRModule, changed: ^SKDLength, ctx: ^SKDContext) ---
    skd_opt_mem :: proc(module: ^SKDIRModule, flags: SKDOptFlags, stats: ^SKDOptStats, ctx: ^SKDContext) ---
    skd_opt_mem2reg :: proc(module: ^SKDIRModule, promoted: ^SKDLength, ctx: ^SKDContext) ---
    skd_opt_sroa :: proc(module: ^SKDIRModule, split: ^SKDLength, ctx: ^SKDContext) ---
    skd_opt_inline :: proc(module: ^SKDIRModule, inlined: ^SKDLength, ctx: ^SKDContext) ---
    skd_opt_inline_always :: proc(module: ^SKDIRModule, inlined: ^SKDLength, ctx: ^SKDContext) ---
    skd_opt_ifconv :: proc(module: ^SKDIRModule, converted: ^SKDLength, ctx: ^SKDContext) ---
    skd_opt_invert :: proc(module: ^SKDIRModule, inverted: ^SKDLength, ctx: ^SKDContext) ---
}
