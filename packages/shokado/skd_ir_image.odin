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
    skd_ir_image_write :: proc(module: ^SKDIRModule, stream: ^SKDStream, ctx: ^SKDContext) -> SKDStatus ---
    skd_ir_image_read :: proc(module: ^SKDIRModule, bytes: SKDString, ctx: ^SKDContext) -> SKDStatus ---
}
