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

SKDExcept :: struct {
    words: [32]rawptr,
}

SKDExceptHandling :: struct {
    execute: proc "c" (env: ^SKDExcept, fn: proc "c" (udata: rawptr), udata: rawptr) -> SKDBool,
    raise: proc "c" (env: ^SKDExcept),
}

@(default_calling_convention = "c")
foreign lib {
    skd_except_execute :: proc(ctx: ^SKDContext, env: ^SKDExcept, fn: proc "c" (udata: rawptr), udata: rawptr) -> SKDBool ---
    skd_except_raise :: proc(ctx: ^SKDContext, env: ^SKDExcept) ---
    skd_except_builtin :: proc() -> ^SKDExceptHandling ---
}
