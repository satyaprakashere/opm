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

SKDTag :: enum c.int {
    SKD_TAG_S8 = 0,
    SKD_TAG_S16 = 1,
    SKD_TAG_S32 = 2,
    SKD_TAG_S64 = 3,
    SKD_TAG_U8 = 4,
    SKD_TAG_U16 = 5,
    SKD_TAG_U32 = 6,
    SKD_TAG_U64 = 7,
    SKD_TAG_F32 = 8,
    SKD_TAG_F64 = 9,
    SKD_TAG_BOOL = 10,
    SKD_TAG_STRING = 11,
    SKD_TAG_POINTER = 12,
    SKD_TAG_TYPE = 13,
    SKD_TAG_ARG = 14,
}

SKDAny :: struct {
    data: rawptr,
    tag: SKDTag,
}

@(default_calling_convention = "c")
foreign lib {
    skd_fmt_ :: proc(stream: ^SKDStream, format: SKDString, args: ^SKDAny, count: SKDLength) -> SKDBool ---
}
