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

SKDStreamRead :: #type proc "c" (arg0: ^SKDStream, arg1: SKDOffset, arg2: rawptr, arg3: SKDUint64, arg4: ^SKDUint64) -> SKDStatus

SKDStreamWrite :: #type proc "c" (arg0: ^SKDStream, arg1: SKDOffset, arg2: rawptr, arg3: SKDUint64) -> SKDStatus

SKDStreamDisplay :: #type proc "c" (arg0: ^SKDStream, arg1: rawptr, arg2: SKDUint32)

SKDStream :: struct {
    read: SKDStreamRead,
    write: SKDStreamWrite,
    display: SKDStreamDisplay,
    status: SKDStatus,
    offset: SKDOffset,
}

SKDMemoryStream :: struct {
    stream: SKDStream,
    memory: SKDString,
}

SKDFileStream :: struct {
    stream: SKDStream,
    filesystem: ^SKDFilesystem,
    file: ^SKDFile,
}

SKDBufferStream :: struct {
    stream: SKDStream,
    ctx: ^SKDContext,
    allocator: ^SKDAllocator,
    heap: ^SKDUint8,
    length: SKDLength,
    capacity: SKDLength,
    storage: [4096]SKDUint8,
}

@(default_calling_convention = "c")
foreign lib {
    skd_stream_status :: proc(stream: ^SKDStream) -> SKDStatus ---
    skd_stream_tell :: proc(stream: ^SKDStream) -> SKDOffset ---
    skd_stream_init :: proc(stream: ^SKDStream, read: SKDStreamRead, write: SKDStreamWrite) ---
    skd_stream_display :: proc(stream: ^SKDStream, data: rawptr, tag: SKDUint32) ---
    skd_stream_seek :: proc(stream: ^SKDStream, offset: SKDOffset) ---
    skd_stream_read_at :: proc(stream: ^SKDStream, offset: SKDOffset, data: rawptr, length: SKDUint64) -> SKDUint64 ---
    skd_stream_write_at :: proc(stream: ^SKDStream, offset: SKDOffset, data: rawptr, length: SKDUint64) ---
    skd_stream_read :: proc(stream: ^SKDStream, data: rawptr, length: SKDUint64) -> SKDUint64 ---
    skd_stream_read_exact_at :: proc(stream: ^SKDStream, offset: SKDOffset, data: rawptr, length: SKDUint64) ---
    skd_stream_read_exact :: proc(stream: ^SKDStream, data: rawptr, length: SKDUint64) ---
    skd_stream_read_u32 :: proc(stream: ^SKDStream) -> SKDUint32 ---
    skd_stream_read_u64 :: proc(stream: ^SKDStream) -> SKDUint64 ---
    skd_stream_write :: proc(stream: ^SKDStream, data: rawptr, length: SKDUint64) ---
    skd_stream_write_u8 :: proc(stream: ^SKDStream, value: SKDUint8) ---
    skd_stream_write_u16 :: proc(stream: ^SKDStream, value: SKDUint16) ---
    skd_stream_write_u32 :: proc(stream: ^SKDStream, value: SKDUint32) ---
    skd_stream_write_u64 :: proc(stream: ^SKDStream, value: SKDUint64) ---
    skd_stream_align :: proc(stream: ^SKDStream, start: SKDOffset, alignment: SKDUint64) ---
    skd_stream_print :: proc(stream: ^SKDStream, string: SKDString) ---
    skd_stream_print_char :: proc(stream: ^SKDStream, value: SKDUint8) ---
    skd_stream_print_u64 :: proc(stream: ^SKDStream, value: SKDUint64) ---
    skd_stream_print_s64 :: proc(stream: ^SKDStream, value: SKDSint64) ---
    skd_stream_print_base :: proc(stream: ^SKDStream, value: SKDUint64, base: SKDUint32, digits: SKDUint32) ---
    skd_stream_print_repeat :: proc(stream: ^SKDStream, c: SKDUint8, count: SKDLength) ---
    skd_stream_print_quoted :: proc(stream: ^SKDStream, text: SKDString) -> ^SKDStream ---
    skd_memory_stream_init :: proc(memory_stream: ^SKDMemoryStream, memory: SKDString) -> ^SKDStream ---
    skd_memory_stream_text :: proc(memory_stream: ^SKDMemoryStream) -> SKDString ---
    skd_file_stream_init :: proc(file_stream: ^SKDFileStream, filesystem: ^SKDFilesystem, file: ^SKDFile) -> ^SKDStream ---
    skd_buffer_stream_init :: proc(buffer_stream: ^SKDBufferStream, ctx: ^SKDContext, allocator: ^SKDAllocator) -> ^SKDStream ---
    skd_buffer_stream_result :: proc(buffer_stream: ^SKDBufferStream, result: ^SKDString) -> SKDStatus ---
    skd_buffer_stream_reset :: proc(buffer_stream: ^SKDBufferStream) ---
    skd_buffer_stream_fini :: proc(buffer_stream: ^SKDBufferStream) ---
}
