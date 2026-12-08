package main

import "core:c/libc"
import "core:fmt"
import skd ".."

main :: proc() {
	// Query status string from libshokado.a
	ok_str := skd.from_skd_string(skd.skd_status_string(.SKD_STATUS_OK))
	err_str := skd.from_skd_string(skd.skd_status_string(.SKD_STATUS_OOM))
	fmt.printfln("Shokado SKD_STATUS_OK: %s", ok_str)
	fmt.printfln("Shokado SKD_STATUS_OOM: %s", err_str)

	// Initialize an arena backed by libc malloc/realloc/free
	allocator := skd.SKDAllocator{
		alloc = proc "c" (udata: rawptr, size: skd.SKDLength, alignment: skd.SKDLength) -> rawptr {
			return libc.malloc(uint(size))
		},
		realloc = proc "c" (udata: rawptr, data: rawptr, old_size: skd.SKDLength, new_size: skd.SKDLength, alignment: skd.SKDLength) -> rawptr {
			return libc.realloc(data, uint(new_size))
		},
		free = proc "c" (udata: rawptr, data: rawptr, size: skd.SKDLength, alignment: skd.SKDLength) {
			libc.free(data)
		},
	}

	arena: skd.SKDArena
	skd.skd_arena_init(&arena, &allocator, 4096)
	defer skd.skd_arena_fini(&arena)

	ptr := skd.skd_arena_alloc(&arena, 64, 16)
	fmt.printfln("Allocated 64 bytes from Shokado arena: %p", ptr)

	// Initialize and finalize SKDContext
	random := skd.SKDRandom{
		fill = proc "c" (udata: rawptr, data: rawptr, length: skd.SKDLength) -> skd.SKDBool {
			bytes := ([^]u8)(data)[:length]
			for idx in 0..<len(bytes) {
				bytes[idx] = u8(idx + 1)
			}
			return true
		},
	}
	system := skd.SKDSystem{
		allocator = &allocator,
		random    = &random,
	}
	reporter := skd.SKDReporter{}
	ctx: skd.SKDContext
	init_ok := skd.skd_context_init(&ctx, &system, &reporter)
	fmt.printfln("skd_context_init: %v (version: %d.%d.%d)",
		bool(init_ok), ctx.version.major, ctx.version.minor, ctx.version.patch)
	fini_ok := skd.skd_context_fini(&ctx)
	fmt.printfln("skd_context_fini: %v", bool(fini_ok))
}
