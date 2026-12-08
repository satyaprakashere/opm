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

SKDTableEqual :: #type proc "c" (arg0: rawptr, arg1: SKDUint32, arg2: rawptr) -> SKDBool

SKDTableSlot :: struct {
    hash: SKDUint64,
    value: SKDUint32,
    spread: SKDUint32,
}

SKDTable :: struct {
    allocator: ^SKDAllocator,
    slots: ^SKDTableSlot,
    capacity: SKDLength,
    count: SKDLength,
    seed: SKDHashSeed,
}

@(default_calling_convention = "c")
foreign lib {
    skd_table_spread :: proc(seed: SKDHashSeed, hash: SKDUint64) -> SKDLength ---
    skd_table_init :: proc(table: ^SKDTable, allocator: ^SKDAllocator, seed: SKDHashSeed) ---
    skd_table_insert :: proc(ctx: ^SKDContext, table: ^SKDTable, hash: SKDUint64, index: SKDUint32) -> SKDBool ---
    skd_table_replace :: proc(table: ^SKDTable, cursor: SKDLength, index: SKDUint32) ---
    skd_table_clear :: proc(table: ^SKDTable) ---
    skd_table_fini :: proc(table: ^SKDTable) ---
    skd_table_next :: proc(table: ^SKDTable, hash: SKDUint64, equal: SKDTableEqual, udata: rawptr, key: rawptr, cursor: ^SKDLength, index: ^SKDUint32) -> SKDBool ---
    skd_table_find :: proc(table: ^SKDTable, hash: SKDUint64, equal: SKDTableEqual, udata: rawptr, key: rawptr, index: ^SKDUint32) -> SKDBool ---
    skd_table_find_key :: proc(table: ^SKDTable, hash: SKDUint64, index: ^SKDUint32) -> SKDBool ---
    skd_table_append :: proc(ctx: ^SKDContext, pushed: SKDBool, table: ^SKDTable, hash: SKDUint64, keys: rawptr) -> SKDBool ---
    skd_string_table_hash :: proc(key: SKDString) -> SKDUint64 ---
    skd_string_table_compare :: proc(keys: rawptr, index: SKDUint32, key: rawptr) -> SKDBool ---
    skd_pointer_table_hash :: proc(key: rawptr) -> SKDUint64 ---
    skd_u64_table_hash :: proc(key: SKDUint64) -> SKDUint64 ---
}
