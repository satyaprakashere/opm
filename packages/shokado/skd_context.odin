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

SKDExecute :: #type proc "c" (arg0: ^SKDStack, arg1: rawptr)

SKDStack :: struct {
    ctx: ^SKDContext,
    arena: ^SKDArena,
}

SKDSpan :: struct {
    name: SKDString,
    begin: SKDUint64,
    end: SKDUint64,
}

SKDContext :: struct {
    version: SKDVersion,
    system: ^SKDSystem,
    reporter: ^SKDReporter,
    except: ^SKDExceptHandling,
    env: ^SKDExcept,
    spans: ^SKDSpan,
    open: ^SKDUint32,
    acquired: ^SKDArena,
    free: ^SKDArena,
    message: SKDBufferStream,
    raised: SKDStatus,
    oom: SKDBool,
    seed: SKDHashSeed,
    seeds: SKDUint64,
}

@(default_calling_convention = "c")
foreign lib {
    skd_context_init :: proc(ctx: ^SKDContext, system: ^SKDSystem, reporter: ^SKDReporter) -> SKDBool ---
    skd_report_ :: proc(ctx: ^SKDContext, diag: SKDDiagnostic, format: SKDString, args: ^SKDAny, count: SKDLength) ---
    skd_context_execute :: proc(ctx: ^SKDContext, fn: SKDExecute, udata: rawptr) -> SKDStatus ---
    skd_raise :: proc(ctx: ^SKDContext, status: SKDStatus) -> SKDBool ---
    skd_profile_begin :: proc(ctx: ^SKDContext, name: SKDString) ---
    skd_profile_end :: proc(ctx: ^SKDContext, status: SKDStatus) -> SKDStatus ---
    skd_profile_write :: proc(ctx: ^SKDContext, stream: ^SKDStream) ---
    skd_context_fini :: proc(ctx: ^SKDContext) -> SKDBool ---
    skd_acquire_scratch :: proc(ctx: ^SKDContext) -> ^SKDArena ---
    skd_acquire_seed :: proc(ctx: ^SKDContext) -> SKDHashSeed ---
    skd_release_scratch :: proc(ctx: ^SKDContext, scratch: ^SKDArena) ---
    skd_acquire_scratch_vec_ :: proc(ctx: ^SKDContext, elem_size: SKDLength, capacity: SKDLength) -> rawptr ---
    skd_release_scratch_vec_ :: proc(ctx: ^SKDContext, vec: rawptr) ---
    skd_acquire_scratch_table :: proc(ctx: ^SKDContext) -> SKDTable ---
    skd_release_scratch_table :: proc(ctx: ^SKDContext, table: ^SKDTable) ---
    skd_acquire_scratch_map_ :: proc(ctx: ^SKDContext, table: ^SKDTable, keys: rawptr, key_size: SKDLength, values: rawptr, value_size: SKDLength, capacity: SKDLength) ---
    skd_acquire_scratch_bitset :: proc(ctx: ^SKDContext, size: SKDLength) -> SKDBitset ---
    skd_release_scratch_bitset :: proc(ctx: ^SKDContext, bitset: ^SKDBitset) ---
    skd_acquire_scratch_stream :: proc(ctx: ^SKDContext, stream: ^SKDBufferStream) -> ^SKDStream ---
    skd_release_scratch_stream :: proc(ctx: ^SKDContext, stream: ^SKDBufferStream) ---
}
