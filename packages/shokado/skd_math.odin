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

@(default_calling_convention = "c")
foreign lib {
    skd_f16_neg :: proc(a: SKDFloat16) -> SKDFloat16 ---
    skd_f16_eq :: proc(a: SKDFloat16, b: SKDFloat16) -> SKDBool ---
    skd_f16_lt :: proc(a: SKDFloat16, b: SKDFloat16) -> SKDBool ---
    skd_f16_lte :: proc(a: SKDFloat16, b: SKDFloat16) -> SKDBool ---
    skd_f16_gt :: proc(a: SKDFloat16, b: SKDFloat16) -> SKDBool ---
    skd_f16_neq :: proc(a: SKDFloat16, b: SKDFloat16) -> SKDBool ---
    skd_f16_gte :: proc(a: SKDFloat16, b: SKDFloat16) -> SKDBool ---
    skd_f16_add :: proc(a: SKDFloat16, b: SKDFloat16) -> SKDFloat16 ---
    skd_f16_sub :: proc(a: SKDFloat16, b: SKDFloat16) -> SKDFloat16 ---
    skd_f16_mul :: proc(a: SKDFloat16, b: SKDFloat16) -> SKDFloat16 ---
    skd_f16_div :: proc(a: SKDFloat16, b: SKDFloat16) -> SKDFloat16 ---
    skd_f32_from_f16 :: proc(bits: SKDUint16) -> SKDFloat32 ---
    skd_f16_from_f32 :: proc(x: SKDFloat32) -> SKDUint16 ---
    skd_f16_from_f64 :: proc(value: SKDFloat64) -> SKDUint16 ---
    skd_float_format :: proc(bits: SKDUint32) -> ^SKDFloatFormat ---
    skd_float_bias :: proc(bits: SKDUint32) -> SKDSint32 ---
    skd_float_least :: proc(bits: SKDUint32) -> SKDFloat32 ---
    skd_f64_sqrt :: proc(x: SKDFloat64) -> SKDFloat64 ---
    skd_f16_fma :: proc(a: SKDFloat16, b: SKDFloat16, c: SKDFloat16) -> SKDFloat16 ---
    skd_f32_sqrt :: proc(x: SKDFloat32) -> SKDFloat32 ---
    skd_f32_rsqrt :: proc(x: SKDFloat32) -> SKDFloat32 ---
    skd_f32_fma :: proc(x: SKDFloat32, y: SKDFloat32, z: SKDFloat32) -> SKDFloat32 ---
    skd_f32_sin :: proc(x: SKDFloat32) -> SKDFloat32 ---
    skd_f32_cos :: proc(x: SKDFloat32) -> SKDFloat32 ---
    skd_f32_tan :: proc(x: SKDFloat32) -> SKDFloat32 ---
    skd_f32_asin :: proc(x: SKDFloat32) -> SKDFloat32 ---
    skd_f32_acos :: proc(x: SKDFloat32) -> SKDFloat32 ---
    skd_f32_atan :: proc(x: SKDFloat32) -> SKDFloat32 ---
    skd_f32_atan2 :: proc(y: SKDFloat32, x: SKDFloat32) -> SKDFloat32 ---
    skd_f32_sinh :: proc(x: SKDFloat32) -> SKDFloat32 ---
    skd_f32_cosh :: proc(x: SKDFloat32) -> SKDFloat32 ---
    skd_f32_tanh :: proc(x: SKDFloat32) -> SKDFloat32 ---
    skd_f32_asinh :: proc(x: SKDFloat32) -> SKDFloat32 ---
    skd_f32_acosh :: proc(x: SKDFloat32) -> SKDFloat32 ---
    skd_f32_atanh :: proc(x: SKDFloat32) -> SKDFloat32 ---
    skd_f32_sinpi :: proc(x: SKDFloat32) -> SKDFloat32 ---
    skd_f32_cospi :: proc(x: SKDFloat32) -> SKDFloat32 ---
    skd_f32_tanpi :: proc(x: SKDFloat32) -> SKDFloat32 ---
    skd_f32_exp :: proc(x: SKDFloat32) -> SKDFloat32 ---
    skd_f32_exp2 :: proc(x: SKDFloat32) -> SKDFloat32 ---
    skd_f32_exp10 :: proc(x: SKDFloat32) -> SKDFloat32 ---
    skd_f32_log :: proc(x: SKDFloat32) -> SKDFloat32 ---
    skd_f32_log2 :: proc(x: SKDFloat32) -> SKDFloat32 ---
    skd_f32_log10 :: proc(x: SKDFloat32) -> SKDFloat32 ---
    skd_f32_pow :: proc(x: SKDFloat32, y: SKDFloat32) -> SKDFloat32 ---
}
