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

SKDFileMode :: enum c.int {
    SKD_FILE_MODE_READ = 0,
    SKD_FILE_MODE_WRITE = 1,
}

SKDAllocator :: struct {
    alloc: proc "c" (udata: rawptr, size: SKDLength, alignment: SKDLength) -> rawptr,
    realloc: proc "c" (udata: rawptr, data: rawptr, old_size: SKDLength, new_size: SKDLength, alignment: SKDLength) -> rawptr,
    free: proc "c" (udata: rawptr, data: rawptr, size: SKDLength, alignment: SKDLength),
    udata: rawptr,
}

SKDFilesystem :: struct {
    open: proc "c" (udata: rawptr, path: SKDString, mode: SKDFileMode, file: ^^SKDFile) -> SKDStatus,
    close: proc "c" (udata: rawptr, file: ^SKDFile) -> SKDStatus,
    query: proc "c" (udata: rawptr, file: ^SKDFile, size: ^SKDUint64) -> SKDBool,
    read: proc "c" (udata: rawptr, file: ^SKDFile, offset: SKDOffset, data: rawptr, size: SKDUint64, bytes: ^SKDUint64) -> SKDStatus,
    write: proc "c" (udata: rawptr, file: ^SKDFile, offset: SKDOffset, data: rawptr, size: SKDUint64, bytes: ^SKDUint64) -> SKDStatus,
    abspath: proc "c" (udata: rawptr, path: SKDString, allocator: ^SKDAllocator, out: ^SKDString) -> SKDStatus,
    udata: rawptr,
}

SKDClock :: struct {
    now: proc "c" (udata: rawptr) -> SKDUint64,
    udata: rawptr,
}

SKDRandom :: struct {
    fill: proc "c" (udata: rawptr, data: rawptr, length: SKDLength) -> SKDBool,
    udata: rawptr,
}

SKDSystem :: struct {
    filesystem: ^SKDFilesystem,
    allocator: ^SKDAllocator,
    random: ^SKDRandom,
    clock: ^SKDClock,
    except: ^SKDExceptHandling,
}

SKDReporter :: struct {
    display: proc "c" (udata: rawptr, diag: ^SKDDiagnostic),
    udata: rawptr,
}

@(default_calling_convention = "c")
foreign lib {
    skd_alloc :: proc(ctx: ^SKDContext, allocator: ^SKDAllocator, size: SKDLength, alignment: SKDLength, zero: SKDBool) -> rawptr ---
    skd_alloc_array :: proc(ctx: ^SKDContext, allocator: ^SKDAllocator, size: SKDLength, count: SKDLength, alignment: SKDLength, zero: SKDBool) -> rawptr ---
    skd_realloc :: proc(ctx: ^SKDContext, allocator: ^SKDAllocator, data: rawptr, old_size: SKDLength, new_size: SKDLength, alignment: SKDLength) -> rawptr ---
    skd_alloc_fail :: proc(ctx: ^SKDContext) -> rawptr ---
    skd_free :: proc(allocator: ^SKDAllocator, data: rawptr, size: SKDLength, alignment: SKDLength) ---
    skd_file_open :: proc(filesystem: ^SKDFilesystem, path: SKDString, mode: SKDFileMode, file: ^^SKDFile) -> SKDStatus ---
    skd_file_close :: proc(filesystem: ^SKDFilesystem, file: ^SKDFile) -> SKDStatus ---
    skd_file_query :: proc(filesystem: ^SKDFilesystem, file: ^SKDFile, length: ^SKDUint64) -> SKDBool ---
    skd_file_read :: proc(filesystem: ^SKDFilesystem, file: ^SKDFile, offset: SKDOffset, data: rawptr, length: SKDUint64, transferred: ^SKDUint64) -> SKDStatus ---
    skd_file_write :: proc(filesystem: ^SKDFilesystem, file: ^SKDFile, offset: SKDOffset, data: rawptr, length: SKDUint64, transferred: ^SKDUint64) -> SKDStatus ---
    skd_file_load :: proc(ctx: ^SKDContext, filesystem: ^SKDFilesystem, path: SKDString, allocator: ^SKDAllocator, contents: ^SKDString) -> SKDStatus ---
    skd_file_abspath :: proc(filesystem: ^SKDFilesystem, path: SKDString, allocator: ^SKDAllocator, result: ^SKDString) -> SKDStatus ---
}
