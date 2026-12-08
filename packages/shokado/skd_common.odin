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

SKDStatus :: enum c.int {
    SKD_STATUS_OK = 0,
    SKD_STATUS_OOM = 1,
    SKD_STATUS_IO = 2,
    SKD_STATUS_EOS = 3,
    SKD_STATUS_NOT_FOUND = 4,
    SKD_STATUS_INVALID = 5,
    SKD_STATUS_UNSUPPORTED = 6,
    SKD_STATUS_UNIMPLEMENTED = 7,
    SKD_STATUS_LEX = 8,
    SKD_STATUS_PARSE = 9,
    SKD_STATUS_SEMA = 10,
    SKD_STATUS_LINK = 11,
    SKD_STATUS_GEN = 12,
}

SKDDiagnosticKind :: enum c.int {
    SKD_DIAGNOSTIC_ERROR = 0,
    SKD_DIAGNOSTIC_WARNING = 1,
    SKD_DIAGNOSTIC_REMARK = 2,
    SKD_DIAGNOSTIC_HELP = 3,
    SKD_DIAGNOSTIC_NOTE = 4,
}

SKDSint8 :: distinct i8

SKDSint16 :: distinct c.short

SKDSint32 :: distinct c.int

SKDSint64 :: distinct i64

SKDUint8 :: distinct u8

SKDUint16 :: distinct c.ushort

SKDUint32 :: distinct c.uint

SKDUint64 :: distinct u64

SKDFloat32 :: distinct f32

SKDFloat64 :: distinct f64

SKDLength :: distinct c.ulong

SKDOffset :: distinct SKDUint64

SKDAddress :: distinct c.ulong

SKDBool :: distinct bool

SKDLocation :: distinct SKDUint32

SKDBitsetWord :: distinct SKDUint64


SKDCompare :: #type proc "c" (arg0: rawptr, arg1: rawptr, arg2: rawptr) -> SKDSint32

SKDFloat8 :: struct {
    bits: SKDUint8,
}

SKDFloat16 :: struct {
    bits: SKDUint16,
}

SKDWord8 :: struct #raw_union {
    u: SKDUint8,
    i: SKDSint8,
    f: SKDFloat8,
}

SKDWord16 :: struct #raw_union {
    u: SKDUint16,
    i: SKDSint16,
    f: SKDFloat16,
}

SKDWord32 :: struct #raw_union {
    u: SKDUint32,
    i: SKDSint32,
    f: SKDFloat32,
}

SKDWord64 :: struct #raw_union {
    u: SKDUint64,
    i: SKDSint64,
    f: SKDFloat64,
}

SKDUint128 :: struct {
    lo: SKDUint64,
    hi: SKDUint64,
}

SKDDiagnostic :: struct {
    kind: SKDDiagnosticKind,
    status: SKDStatus,
    file: SKDString,
    offset: SKDOffset,
    line: SKDUint32,
    column: SKDUint32,
    message: SKDString,
}

SKDLines :: struct {
    starts: SKDLocations,
    length: SKDLength,
}

SKDVecHeader :: struct {
    allocator: ^SKDAllocator,
    length: SKDLength,
    capacity: SKDLength,
}

SKDBitset :: struct {
    allocator: ^SKDAllocator,
    words: ^SKDBitsetWord,
    size: SKDLength,
}

SKDFloatFormat :: struct {
    precision: SKDSint32,
    minimum: SKDSint32,
    maximum: SKDSint32,
}

SKDVersion :: struct {
    major: SKDUint8,
    minor: SKDUint8,
    patch: SKDUint8,
}

@(default_calling_convention = "c")
foreign lib {
    skd_string_make :: proc(data: ^SKDUint8, length: SKDLength) -> SKDString ---
    skd_char_is_alpha :: proc(c: SKDUint8) -> SKDBool ---
    skd_char_is_digit :: proc(c: SKDUint8) -> SKDBool ---
    skd_char_is_alnum :: proc(c: SKDUint8) -> SKDBool ---
    skd_char_is_space :: proc(c: SKDUint8) -> SKDBool ---
    skd_char_is_break :: proc(c: SKDUint8) -> SKDBool ---
    skd_char_radix :: proc(c: SKDUint8) -> SKDUint32 ---
    skd_char_digit :: proc(c: SKDUint8) -> SKDUint32 ---
    skd_vec_slice :: proc(vec: rawptr) -> SKDElements ---
    skd_status_string :: proc(status: SKDStatus) -> SKDString ---
    skd_diagnostic_kind_name :: proc(kind: SKDDiagnosticKind) -> SKDString ---
    skd_memory_copy :: proc(destination: rawptr, source: rawptr, length: SKDLength) ---
    skd_memory_fill :: proc(destination: rawptr, value: SKDUint8, length: SKDLength) ---
    skd_memory_compare :: proc(a: rawptr, b: rawptr, length: SKDLength) -> SKDSint32 ---
    skd_string_slice :: proc(string: SKDString, offset: SKDLength, length: SKDLength) -> SKDString ---
    skd_string_drop :: proc(string: SKDString, count: SKDLength) -> SKDString ---
    skd_string_at :: proc(string: SKDString, index: SKDLength) -> SKDUint8 ---
    skd_string_equal :: proc(lhs: SKDString, rhs: SKDString) -> SKDBool ---
    skd_string_begins :: proc(string: SKDString, prefix: SKDString) -> SKDBool ---
    skd_string_ends :: proc(string: SKDString, suffix: SKDString) -> SKDBool ---
    skd_string_fold_equal :: proc(lhs: SKDString, rhs: SKDString) -> SKDBool ---
    skd_string_search :: proc(strings: ^SKDString, count: SKDLength, stride: SKDLength, name: SKDString) -> SKDLength ---
    skd_string_qualify :: proc(ctx: ^SKDContext, allocator: ^SKDAllocator, module: SKDString, name: SKDString, qualified: ^SKDString) -> SKDBool ---
    skd_string_find :: proc(string: SKDString, needle: SKDString, index: ^SKDLength) -> SKDBool ---
    skd_string_until :: proc(string: SKDString, set: SKDString) -> SKDLength ---
    skd_string_index :: proc(string: SKDString, c: SKDUint8) -> SKDLength ---
    skd_char_lane :: proc(c: SKDUint8) -> SKDLength ---
    skd_lines_init :: proc(ctx: ^SKDContext, lines: ^SKDLines, allocator: ^SKDAllocator, source: SKDString) -> SKDBool ---
    skd_lines_find :: proc(lines: ^SKDLines, offset: SKDLength, line: ^SKDUint32, column: ^SKDUint32) ---
    skd_diagnostic_make :: proc(status: SKDStatus, file: SKDString, lines: ^SKDLines, offset: SKDOffset) -> SKDDiagnostic ---
    skd_diagnostic_bare :: proc(status: SKDStatus) -> SKDDiagnostic ---
    skd_diagnostic_locate_none :: proc(udata: rawptr, at: SKDLocation) -> SKDDiagnostic ---
    skd_sort :: proc(data: rawptr, spare: rawptr, count: SKDLength, size: SKDLength, compare: SKDCompare, udata: rawptr) ---
    skd_vec_new_ :: proc(ctx: ^SKDContext, vec: rawptr, allocator: ^SKDAllocator, elem_size: SKDLength, capacity: SKDLength) -> SKDBool ---
    skd_vec_reserve_ :: proc(ctx: ^SKDContext, vec: rawptr, elem_size: SKDLength, capacity: SKDLength) -> SKDBool ---
    skd_vec_resize_ :: proc(ctx: ^SKDContext, vec: rawptr, elem_size: SKDLength, length: SKDLength) -> SKDBool ---
    skd_vec_delete_ :: proc(vec: rawptr, elem_size: SKDLength) ---
    skd_vec_clone_ :: proc(ctx: ^SKDContext, vec: rawptr, allocator: ^SKDAllocator, elem_size: SKDLength, source: rawptr, length: SKDLength) -> SKDBool ---
    skd_slice_new_ :: proc(ctx: ^SKDContext, data: rawptr, length: ^SKDLength, allocator: ^SKDAllocator, source: rawptr, elem_size: SKDLength, count: SKDLength) -> SKDBool ---
    skd_slice_append_ :: proc(ctx: ^SKDContext, data: rawptr, length: ^SKDLength, allocator: ^SKDAllocator, source: rawptr, elem_size: SKDLength, count: SKDLength) -> SKDBool ---
    skd_bitset_init :: proc(ctx: ^SKDContext, bitset: ^SKDBitset, allocator: ^SKDAllocator, size: SKDLength) -> SKDBool ---
    skd_bitset_fini :: proc(bitset: ^SKDBitset) ---
    skd_bitset_resize :: proc(ctx: ^SKDContext, bitset: ^SKDBitset, size: SKDLength) -> SKDBool ---
    skd_bitset_mark_range :: proc(bitset: ^SKDBitset, first: SKDLength, count: SKDLength) ---
    skd_bitset_clear_range :: proc(bitset: ^SKDBitset, first: SKDLength, count: SKDLength) ---
    skd_bitset_copy_range :: proc(bitset: ^SKDBitset, to: SKDLength, from: SKDLength, count: SKDLength) ---
    skd_bitset_test_range :: proc(bitset: ^SKDBitset, first: SKDLength, count: SKDLength) -> SKDBool ---
    skd_bitset_join :: proc(bitset: ^SKDBitset, other: ^SKDBitset) ---
    skd_bigint_set :: proc(big: ^SKDBigint, value: SKDUint64, shift: SKDLength) ---
    skd_bigint_mul :: proc(big: ^SKDBigint, factor: SKDUint32, carry: SKDUint32) -> ^SKDBigint ---
    skd_bigint_shift :: proc(big: ^SKDBigint, bits: SKDLength) ---
    skd_bigint_add :: proc(sum: ^SKDBigint, left: ^SKDBigint, right: ^SKDBigint) -> ^SKDBigint ---
    skd_bigint_sub :: proc(big: ^SKDBigint, right: ^SKDBigint) ---
    skd_bigint_compare :: proc(left: ^SKDBigint, right: ^SKDBigint) -> SKDSint32 ---
    skd_bigint_bits :: proc(big: ^SKDBigint) -> SKDSint32 ---
    skd_ctz :: proc(value: SKDUint64) -> SKDUint32 ---
    __builtin_ctzll :: proc(arg0: u64) -> c.int ---
    skd_popcount :: proc(value: SKDUint64) -> SKDUint32 ---
    __builtin_popcountll :: proc(arg0: u64) -> c.int ---
    skd_clz :: proc(value: SKDUint64) -> SKDUint32 ---
    __builtin_clzll :: proc(arg0: u64) -> c.int ---
    skd_brev :: proc(x: SKDUint64, bits: SKDUint32) -> SKDUint64 ---
    skd_bitset_length :: proc(bitset: ^SKDBitset) -> SKDLength ---
    skd_bitset_bit :: proc(idx: SKDLength) -> SKDBitsetWord ---
    skd_bitset_mark :: proc(bitset: ^SKDBitset, idx: SKDLength) ---
    skd_bitset_clear :: proc(bitset: ^SKDBitset, idx: SKDLength) ---
    skd_bitset_test :: proc(bitset: ^SKDBitset, idx: SKDLength) -> SKDBool ---
}
