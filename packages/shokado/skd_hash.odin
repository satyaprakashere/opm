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

SKDHashKind :: enum c.int {
    SKD_HASH_MD5 = 0,
    SKD_HASH_SHA256 = 1,
    SKD_HASH_DXBC = 2,
}

SKDHashSeed :: struct {
    k0: SKDUint64,
    k1: SKDUint64,
}

SKDDigest :: struct {
    bytes: [32]SKDUint8,
}

SKDHashState :: struct {
    kind: SKDHashKind,
    state: [8]SKDUint32,
    block: [64]SKDUint8,
    length: SKDUint64,
}

@(default_calling_convention = "c")
foreign lib {
    skd_hash_begin :: proc(hash: ^SKDHashState, kind: SKDHashKind) ---
    skd_hash_update :: proc(hash: ^SKDHashState, data: rawptr, length: SKDLength) ---
    skd_hash_stream :: proc(hash: ^SKDHashState, stream: ^SKDStream, from: SKDOffset, to: SKDOffset) ---
    skd_hash_final :: proc(hash: ^SKDHashState) -> SKDDigest ---
    skd_hash_bytes :: proc(hash: SKDUint64, data: rawptr, length: SKDLength) -> SKDUint64 ---
    skd_hash_u8 :: proc(hash: SKDUint64, value: SKDUint8) -> SKDUint64 ---
    skd_hash_u16 :: proc(hash: SKDUint64, value: SKDUint16) -> SKDUint64 ---
    skd_hash_u32 :: proc(hash: SKDUint64, value: SKDUint32) -> SKDUint64 ---
    skd_hash_u64 :: proc(hash: SKDUint64, value: SKDUint64) -> SKDUint64 ---
    skd_hash_string :: proc(hash: SKDUint64, string: SKDString) -> SKDUint64 ---
    skd_hash_key :: proc(pointer: rawptr) -> SKDUint64 ---
    skd_hash_pointer :: proc(hash: SKDUint64, pointer: rawptr) -> SKDUint64 ---
}
