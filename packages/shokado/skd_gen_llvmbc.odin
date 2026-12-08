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

SKDLLVMBCVersion :: enum c.int {
    SKD_LLVMBC_LLVM37 = 0,
    SKD_LLVMBC_LLVM13 = 1,
}

SKDLLVMBCAttribute :: enum c.int {
    SKD_LLVMBC_NONE = 0,
    SKD_LLVMBC_NOUNWIND = 1,
    SKD_LLVMBC_READNONE = 2,
    SKD_LLVMBC_READONLY = 3,
    SKD_LLVMBC_WILLRETURN = 4,
    SKD_LLVMBC_ARGMEMONLY = 5,
    SKD_LLVMBC_CONVERGENT = 6,
    SKD_LLVMBC_NODUPLICATE = 7,
    SKD_LLVMBC_NOINLINE = 8,
    SKD_LLVMBC_ALWAYSINLINE = 9,
}

SKDLLVMBCAtomic :: enum c.int {
    SKD_LLVMBC_ATOMIC_XCHG = 0,
    SKD_LLVMBC_ATOMIC_ADD = 1,
    SKD_LLVMBC_ATOMIC_SUB = 2,
    SKD_LLVMBC_ATOMIC_AND = 3,
    SKD_LLVMBC_ATOMIC_NAND = 4,
    SKD_LLVMBC_ATOMIC_OR = 5,
    SKD_LLVMBC_ATOMIC_XOR = 6,
    SKD_LLVMBC_ATOMIC_MAX = 7,
    SKD_LLVMBC_ATOMIC_MIN = 8,
    SKD_LLVMBC_ATOMIC_UMAX = 9,
    SKD_LLVMBC_ATOMIC_UMIN = 10,
}

SKDLLVMBCCast :: enum c.int {
    SKD_LLVMBC_TRUNC = 0,
    SKD_LLVMBC_ZEXT = 1,
    SKD_LLVMBC_SEXT = 2,
    SKD_LLVMBC_FPTOUI = 3,
    SKD_LLVMBC_FPTOSI = 4,
    SKD_LLVMBC_UITOFP = 5,
    SKD_LLVMBC_SITOFP = 6,
    SKD_LLVMBC_FPTRUNC = 7,
    SKD_LLVMBC_FPEXT = 8,
    SKD_LLVMBC_PTRTOINT = 9,
    SKD_LLVMBC_INTTOPTR = 10,
    SKD_LLVMBC_BITCAST = 11,
}

SKDLLVMBCFlag :: enum c.int {
    SKD_LLVMBC_SPLIT_AGGREGATES = 0,
    SKD_LLVMBC_ZERO_UNDEF = 1,
    SKD_LLVMBC_HIDDEN_CONTEXTS = 2,
    SKD_LLVMBC_HIDDEN_GLOBALS = 3,
}

SKDLLVMBCPrepare :: #type proc "c" (arg0: rawptr, arg1: ^SKDIRFunction)

SKDLLVMBCLowerArgument :: #type proc "c" (arg0: rawptr, arg1: SKDIRBinding, arg2: ^SKDType, arg3: SKDIRValue) -> SKDUint64

SKDLLVMBCBind :: #type proc "c" (arg0: rawptr, arg1: SKDUint32, arg2: ^SKDType, arg3: SKDIRValue) -> SKDUint64

SKDLLVMBCLowerReturn :: #type proc "c" (arg0: rawptr, arg1: ^SKDIRInst) -> SKDUint64

SKDLLVMBCTranslate :: #type proc "c" (arg0: rawptr, arg1: ^SKDIRInst) -> SKDUint64

SKDLLVMBCLowerResource :: #type proc "c" (arg0: rawptr, arg1: ^SKDType) -> SKDUint32

SKDLLVMBCLowerBuffer :: #type proc "c" (arg0: rawptr, arg1: ^SKDLLVMBCAddress, arg2: SKDUint64, arg3: SKDScalarType, arg4: SKDUint32, arg5: SKDUint64) -> SKDUint64

SKDLLVMBCRun :: #type proc "c" (arg0: rawptr, arg1: ^SKDLLVMBCGen, arg2: ^SKDIRFunction)

SKDLLVMBCAddress :: struct {
    base: SKDUint64,
    offset: SKDUint64,
    _dynamic: SKDUint64,
    align: SKDUint64,
    global: SKDUint32,
}

SKDLLVMBCTarget :: struct {
    name: SKDString,
    version: SKDLLVMBCVersion,
    index_bits: SKDUint32,
    address_spaces: ^SKDUint8,
    flags: SKDUint64,
    prepare: SKDLLVMBCPrepare,
    lower_argument: SKDLLVMBCLowerArgument,
    bind: SKDLLVMBCBind,
    lower_return: SKDLLVMBCLowerReturn,
    translate: SKDLLVMBCTranslate,
    lower_resource: SKDLLVMBCLowerResource,
    lower_buffer: SKDLLVMBCLowerBuffer,
}

@(default_calling_convention = "c")
foreign lib {
    skd_llvmbc_generate :: proc(base: SKDGenerator, target: ^SKDLLVMBCTarget, run: SKDLLVMBCRun, udata: rawptr) ---
    skd_llvmbc_translate :: proc(gen: ^SKDLLVMBCGen, result: SKDUint32) ---
    skd_llvmbc_lower :: proc(gen: ^SKDLLVMBCGen, type: ^SKDType) -> SKDUint32 ---
    skd_llvmbc_void :: proc(gen: ^SKDLLVMBCGen) -> SKDUint32 ---
    skd_llvmbc_function :: proc(gen: ^SKDLLVMBCGen) -> ^SKDIRFunction ---
    skd_llvmbc_declares :: proc(gen: ^SKDLLVMBCGen, global: SKDUint32) -> SKDBool ---
    skd_llvmbc_address :: proc(gen: ^SKDLLVMBCGen, inst: ^SKDIRInst, index: SKDLength) -> ^SKDLLVMBCAddress ---
    skd_llvmbc_index_add :: proc(gen: ^SKDLLVMBCGen, _dynamic: SKDUint64, constant: SKDUint64) -> SKDUint64 ---
    skd_llvmbc_buffer_pointer :: proc(gen: ^SKDLLVMBCGen, address: ^SKDLLVMBCAddress, offset: SKDUint64, type: SKDUint32) -> SKDUint64 ---
    skd_llvmbc_argument :: proc(gen: ^SKDLLVMBCGen, type: SKDUint32) -> SKDUint64 ---
    skd_llvmbc_value :: proc(gen: ^SKDLLVMBCGen, inst: ^SKDIRInst, index: SKDLength) -> SKDUint64 ---
    skd_llvmbc_splat :: proc(gen: ^SKDLLVMBCGen, ref: SKDUint64, type: SKDUint32, lanes: SKDUint32) -> SKDUint64 ---
    skd_llvmbc_spread :: proc(gen: ^SKDLLVMBCGen, inst: ^SKDIRInst, a: ^SKDUint64, b: ^SKDUint64) -> ^SKDType ---
    skd_llvmbc_operand_def :: proc(gen: ^SKDLLVMBCGen, inst: ^SKDIRInst, index: SKDLength) -> ^SKDIRInst ---
    skd_llvmbc_operand_type :: proc(gen: ^SKDLLVMBCGen, inst: ^SKDIRInst, index: SKDLength) -> ^SKDType ---
    skd_llvmbc_result_type :: proc(gen: ^SKDLLVMBCGen, inst: ^SKDIRInst) -> ^SKDType ---
    skd_llvmbc_extract_value :: proc(gen: ^SKDLLVMBCGen, type: SKDUint32, aggregate: SKDUint64, index: SKDUint64) -> SKDUint64 ---
    skd_llvmbc_insert_value :: proc(gen: ^SKDLLVMBCGen, aggregate: SKDUint64, part: SKDUint64, index: SKDUint64) -> SKDUint64 ---
    skd_llvmbc_ret :: proc(gen: ^SKDLLVMBCGen, value: SKDUint64) -> SKDUint64 ---
    skd_llvmbc_ret_void :: proc(gen: ^SKDLLVMBCGen) -> SKDUint64 ---
    skd_llvmbc_add :: proc(gen: ^SKDLLVMBCGen, ref: SKDUint64) ---
    skd_llvmbc_mark :: proc(gen: ^SKDLLVMBCGen) -> SKDLength ---
    skd_llvmbc_string_ :: proc(gen: ^SKDLLVMBCGen, text: SKDString) -> SKDUint64 ---
    skd_llvmbc_format_ :: proc(gen: ^SKDLLVMBCGen, format: SKDString, args: ^SKDAny, count: SKDLength) -> SKDString ---
    skd_llvmbc_node :: proc(gen: ^SKDLLVMBCGen, operands: ^SKDUint64, count: SKDLength) -> SKDUint64 ---
    skd_llvmbc_node_from :: proc(gen: ^SKDLLVMBCGen, mark: SKDLength) -> SKDUint64 ---
    skd_llvmbc_named_list :: proc(gen: ^SKDLLVMBCGen, name: SKDString, mark: SKDLength) ---
    skd_llvmbc_named_from :: proc(gen: ^SKDLLVMBCGen, name: SKDString, mark: SKDLength) ---
    skd_llvmbc_entry_node :: proc(gen: ^SKDLLVMBCGen) -> SKDUint64 ---
    skd_llvmbc_write_module :: proc(gen: ^SKDLLVMBCGen, triple: SKDString, layout: SKDString) -> SKDUint64 ---
    skd_llvmbc_math :: proc(gen: ^SKDLLVMBCGen) -> SKDUint32 ---
    skd_llvmbc_int :: proc(gen: ^SKDLLVMBCGen, bits: SKDUint32) -> SKDUint32 ---
    skd_llvmbc_scalar :: proc(gen: ^SKDLLVMBCGen, scalar: SKDScalarType) -> SKDUint32 ---
    skd_llvmbc_overload :: proc(text: ^SKDUint8, scalar: SKDScalarType, lanes: SKDUint32) -> SKDString ---
    skd_llvmbc_vector :: proc(gen: ^SKDLLVMBCGen, count: SKDUint32, elem: SKDUint32) -> SKDUint32 ---
    skd_llvmbc_array :: proc(gen: ^SKDLLVMBCGen, count: SKDUint64, elem: SKDUint32) -> SKDUint32 ---
    skd_llvmbc_pointer :: proc(gen: ^SKDLLVMBCGen, target: SKDUint32, space: SKDUint32) -> SKDUint32 ---
    skd_llvmbc_named_struct :: proc(gen: ^SKDLLVMBCGen, name: SKDString, fields: ^SKDUint32, count: SKDLength) -> SKDUint32 ---
    skd_llvmbc_opaque :: proc(gen: ^SKDLLVMBCGen, name: SKDString) -> SKDUint32 ---
    skd_llvmbc_struct :: proc(gen: ^SKDLLVMBCGen, fields: ^SKDUint32, count: SKDLength, packed: SKDBool) -> SKDUint32 ---
    skd_llvmbc_intrinsic :: proc(gen: ^SKDLLVMBCGen, name: SKDString, result: SKDUint32, args: SKDLLVMBCValues, attributes: SKDUint32) -> SKDUint64 ---
    skd_llvmbc_constant_int :: proc(gen: ^SKDLLVMBCGen, bits: SKDUint32, value: SKDUint64) -> SKDUint64 ---
    skd_llvmbc_constant_undef :: proc(gen: ^SKDLLVMBCGen, type: SKDUint32) -> SKDUint64 ---
    skd_llvmbc_constant_null :: proc(gen: ^SKDLLVMBCGen, type: SKDUint32) -> SKDUint64 ---
    skd_llvmbc_constant_number :: proc(gen: ^SKDLLVMBCGen, scalar: SKDScalarType, imm: SKDUint64) -> SKDUint64 ---
    skd_llvmbc_constant_aggregate :: proc(gen: ^SKDLLVMBCGen, type: SKDUint32, values: SKDLLVMBCValues) -> SKDUint64 ---
    skd_llvmbc_value_node :: proc(gen: ^SKDLLVMBCGen, type: SKDUint32, value: SKDUint64) -> SKDUint64 ---
    skd_llvmbc_int_node :: proc(gen: ^SKDLLVMBCGen, bits: SKDUint32, value: SKDUint64) -> SKDUint64 ---
    skd_llvmbc_extract_element :: proc(gen: ^SKDLLVMBCGen, type: SKDUint32, vector: SKDUint64, lane: SKDUint64) -> SKDUint64 ---
    skd_llvmbc_extract_element_at :: proc(gen: ^SKDLLVMBCGen, type: SKDUint32, vector: SKDUint64, index: SKDUint64) -> SKDUint64 ---
    skd_llvmbc_build_vector :: proc(gen: ^SKDLLVMBCGen, type: SKDUint32, parts: SKDLLVMBCValues) -> SKDUint64 ---
    skd_llvmbc_op :: proc(gen: ^SKDLLVMBCGen, opcode: SKDIROpcode, a: SKDUint64, b: SKDUint64) -> SKDUint64 ---
    skd_llvmbc_cast :: proc(gen: ^SKDLLVMBCGen, value: SKDUint64, type: SKDUint32, code: SKDUint32) -> SKDUint64 ---
    skd_llvmbc_compare_null :: proc(gen: ^SKDLLVMBCGen, value: SKDUint64, opcode: SKDIROpcode) -> SKDUint64 ---
    skd_llvmbc_atomic :: proc(gen: ^SKDLLVMBCGen, operation: SKDLLVMBCAtomic, pointer: SKDUint64, value: SKDUint64) -> SKDUint64 ---
    skd_llvmbc_compare_exchange :: proc(gen: ^SKDLLVMBCGen, pointer: SKDUint64, compare: SKDUint64, value: SKDUint64) -> SKDUint64 ---
    skd_llvmbc_alloca :: proc(gen: ^SKDLLVMBCGen, allocated: SKDUint32, align: SKDUint32) -> SKDUint64 ---
    skd_llvmbc_local :: proc(gen: ^SKDLLVMBCGen, target: ^SKDType) -> SKDUint64 ---
    skd_llvmbc_load :: proc(gen: ^SKDLLVMBCGen, pointer: SKDUint64, type: SKDUint32, align: SKDUint32) -> SKDUint64 ---
    skd_llvmbc_store :: proc(gen: ^SKDLLVMBCGen, pointer: SKDUint64, value: SKDUint64, align: SKDUint32) -> SKDUint64 ---
    skd_llvmbc_map_value :: proc(gen: ^SKDLLVMBCGen, value: SKDIRValue, ref: SKDUint64) ---
    skd_llvmbc_index_value :: proc(gen: ^SKDLLVMBCGen, inst: ^SKDIRInst, index: SKDLength, bits: SKDUint32) -> SKDUint64 ---
    skd_llvmbc_scope :: proc(gen: ^SKDLLVMBCGen, inst: ^SKDIRInst, at: SKDLength) -> SKDUint32 ---
    skd_llvmbc_uses_int :: proc(gen: ^SKDLLVMBCGen, bits: SKDUint32) -> SKDBool ---
    skd_llvmbc_uses_float :: proc(gen: ^SKDLLVMBCGen, bits: SKDUint32) -> SKDBool ---
    skd_llvmbc_uses_type :: proc(gen: ^SKDLLVMBCGen, type: SKDUint32) -> SKDBool ---
}
