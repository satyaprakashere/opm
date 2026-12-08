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

SKDOperator :: enum c.int {
    SKD_OPERATOR_NONE = 0,
    SKD_OPERATOR_ADD = 1,
    SKD_OPERATOR_SUB = 2,
    SKD_OPERATOR_MUL = 3,
    SKD_OPERATOR_DIV = 4,
    SKD_OPERATOR_MOD = 5,
    SKD_OPERATOR_POW = 6,
    SKD_OPERATOR_BAND = 7,
    SKD_OPERATOR_BOR = 8,
    SKD_OPERATOR_BXOR = 9,
    SKD_OPERATOR_BNOT = 10,
    SKD_OPERATOR_LSHIFT = 11,
    SKD_OPERATOR_RSHIFT = 12,
    SKD_OPERATOR_LAND = 13,
    SKD_OPERATOR_LOR = 14,
    SKD_OPERATOR_LNOT = 15,
    SKD_OPERATOR_EQ = 16,
    SKD_OPERATOR_NE = 17,
    SKD_OPERATOR_LT = 18,
    SKD_OPERATOR_LEQ = 19,
    SKD_OPERATOR_GT = 20,
    SKD_OPERATOR_GEQ = 21,
    SKD_OPERATOR_ANY = 22,
    SKD_OPERATOR_ALL = 23,
    SKD_OPERATOR_AT = 24,
}

SKDOperatorRow :: struct {
    name: SKDString,
    kinds: SKDUint8,
    enums: SKDBool,
    matrices: SKDBool,
}

SKDConst :: struct {
    type: ^SKDType,
    values: SKDLanes,
}

@(default_calling_convention = "c")
foreign lib {
    skd_operator_row :: proc(op: SKDOperator) -> ^SKDOperatorRow ---
    skd_const_parse_integer :: proc(text: SKDString, radix: SKDUint32, value: ^SKDUint64) -> SKDBool ---
    skd_const_parse :: proc(text: SKDString, radix: SKDUint32, type: ^SKDType, bits: ^SKDUint64) -> SKDBool ---
    skd_const_truncate :: proc(text: SKDString, negate: SKDBool, magnitude: ^SKDUint64) -> SKDBool ---
    skd_const_offset :: proc(type: ^SKDType, index: SKDLength) -> SKDLength ---
    skd_const_floating :: proc(param: ^SKDType) -> SKDBool ---
    skd_const_bounded :: proc(type: ^SKDType) -> SKDBool ---
    skd_const_count :: proc(type: ^SKDType) -> SKDLength ---
    skd_const_lane :: proc(constant: ^SKDConst, index: SKDLength) -> SKDUint64 ---
    skd_const_init :: proc(ctx: ^SKDContext, constant: ^SKDConst, allocator: ^SKDAllocator, type: ^SKDType) -> SKDBool ---
    skd_const_copy :: proc(out: ^SKDConst, offset: SKDLength, _in: ^SKDConst) -> SKDLength ---
    skd_const_normalize :: proc(type: ^SKDType, value: SKDUint64) -> SKDUint64 ---
    skd_const_round :: proc(type: ^SKDType, lane: SKDUint64) -> SKDUint64 ---
    skd_const_real :: proc(type: ^SKDType, value: SKDFloat64) -> SKDUint64 ---
    skd_const_number :: proc(type: ^SKDType, number: SKDSint64) -> SKDUint64 ---
    skd_const_instantiate :: proc(generic: SKDUint64, param: ^SKDType, type: ^SKDType) -> SKDUint64 ---
    skd_const_lookup :: proc(ctx: ^SKDContext, allocator: ^SKDAllocator, table: ^SKDConst, key: ^SKDConst, result: ^SKDConst, error: ^SKDString) -> SKDStatus ---
    skd_const_swizzle :: proc(ctx: ^SKDContext, allocator: ^SKDAllocator, base: ^SKDConst, components: SKDString, type: ^SKDType, result: ^SKDConst) -> SKDBool ---
    skd_const_pack :: proc(single: SKDUint64, half: SKDUint64) -> SKDUint64 ---
    skd_const_encode :: proc(scalar: SKDScalarType, value: SKDUint64) -> SKDUint64 ---
    skd_const_decode :: proc(scalar: SKDScalarType, bits: SKDUint64) -> SKDUint64 ---
    skd_const_store :: proc(type: ^SKDType, at: ^SKDUint8, lanes: ^SKDUint64, i: ^SKDLength) ---
    skd_const_load :: proc(type: ^SKDType, at: ^SKDUint8, lanes: ^SKDUint64, i: ^SKDLength) ---
    skd_const_store_bits :: proc(at: rawptr, bytes: SKDUint32, bits: SKDUint64) ---
    skd_const_load_bits :: proc(at: rawptr, bytes: SKDUint32) -> SKDUint64 ---
}
