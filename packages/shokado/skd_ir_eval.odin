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

SKDIREvalFlag :: enum c.int {
    SKD_IR_EVAL_PORTABLE = 0,
}

SKDIREvalResult :: enum c.int {
    SKD_IR_EVAL_OK = 0,
    SKD_IR_EVAL_UNSUPPORTED = 1,
    SKD_IR_EVAL_UNDEFINED = 2,
}

SKDIREvalFlags :: distinct SKDUint32

SKDIREval :: struct {
    module: ^SKDIRModule,
    function: ^SKDIRFunction,
    fast: SKDUint32,
    flags: SKDIREvalFlags,
}

@(default_calling_convention = "c")
foreign lib {
    skd_ir_evaluates :: proc(opcode: SKDUint32) -> SKDBool ---
    skd_ir_eval_canonicalize :: proc(eval: ^SKDIREval, type: ^SKDType, lane: SKDUint64) -> SKDUint64 ---
    skd_ir_eval_opcode :: proc(eval: ^SKDIREval, opcode: SKDIROpcode, type: ^SKDType, operands: ^SKDConst, count: SKDLength, out: ^SKDUint64, reason: ^SKDString) -> SKDIREvalResult ---
    skd_ir_eval :: proc(eval: ^SKDIREval, inst: ^SKDIRInst, operands: ^SKDConst, out: ^SKDUint64, view: ^SKDConst, reason: ^SKDString) -> SKDIREvalResult ---
    skd_ir_eval_operand :: proc(module: ^SKDIRModule, function: ^SKDIRFunction, constants: ^SKDConst, inst: ^SKDIRInst, index: SKDLength, storage: ^SKDUint64) -> SKDConst ---
    skd_ir_eval_value :: proc(ctx: ^SKDContext, eval: ^SKDIREval, constants: ^SKDConst, inst: ^SKDIRInst, allocator: ^SKDAllocator, reason: ^SKDString) -> SKDIREvalResult ---
    skd_ir_eval_literal :: proc(eval: ^SKDIREval, type: ^SKDType, lane: SKDUint64) -> SKDIROperand ---
    skd_ir_eval_fold :: proc(module: ^SKDIRModule, function: ^SKDIRFunction, inst: ^SKDIRInst, folded: ^SKDIROperand) -> SKDBool ---
}
