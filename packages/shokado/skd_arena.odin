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

SKDArena :: struct {
    allocator: SKDAllocator,
    backing: ^SKDAllocator,
    chunk: ^SKDArenaChunk,
    chunk_size: SKDLength,
    last: ^SKDUint8,
    next: ^SKDArena,
    prev: ^SKDArena,
}

@(default_calling_convention = "c")
foreign lib {
    skd_arena_init :: proc(arena: ^SKDArena, backing: ^SKDAllocator, chunk_size: SKDLength) ---
    skd_arena_alloc :: proc(arena: ^SKDArena, size: SKDLength, alignment: SKDLength) -> rawptr ---
    skd_arena_realloc :: proc(arena: ^SKDArena, data: rawptr, old_size: SKDLength, new_size: SKDLength, alignment: SKDLength) -> rawptr ---
    skd_arena_free :: proc(arena: ^SKDArena, data: rawptr) ---
    skd_arena_reset :: proc(arena: ^SKDArena) ---
    skd_arena_fini :: proc(arena: ^SKDArena) ---
}
