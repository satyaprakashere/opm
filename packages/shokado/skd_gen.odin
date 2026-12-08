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

SKDGenExtension :: enum c.int {
    SKD_GEN_EXT_NONE = 0,
    SKD_GEN_EXT_EXPLICIT_TYPES = 1,
    SKD_GEN_EXT_INT64 = 2,
    SKD_GEN_EXT_NV_SHADER5 = 3,
    SKD_GEN_EXT_AMD_INT16 = 4,
    SKD_GEN_EXT_AMD_HALF_FLOAT = 5,
    SKD_GEN_EXT_SUBGROUP = 6,
    SKD_GEN_EXT_BINDLESS = 7,
    SKD_GEN_EXT_SPARSE = 8,
    SKD_GEN_EXT_CLAMP = 9,
    SKD_GEN_EXT_SHADOW_LOD = 10,
    SKD_GEN_EXT_FORMATTED = 11,
    SKD_GEN_EXT_NOPERSPECTIVE = 12,
    SKD_GEN_EXT_GPU_SHADER5 = 13,
    SKD_GEN_EXT_DUAL_SOURCE = 14,
    SKD_GEN_EXT_DEMOTE = 15,
    SKD_GEN_EXT_FUNCTIONS2 = 16,
    SKD_GEN_EXT_TRINARY = 17,
    SKD_GEN_EXT_IDOT = 18,
    SKD_GEN_EXT_MIXDOT = 19,
    SKD_GEN_EXT_PRESERVE = 20,
    SKD_GEN_EXT_DRAW = 21,
    SKD_GEN_EXT_CONTROLS2 = 22,
    SKD_GEN_EXT_STORAGE16 = 23,
    SKD_GEN_EXT_UNIFORM16 = 24,
    SKD_GEN_EXT_INPUT_OUTPUT16 = 25,
    SKD_GEN_EXT_STORAGE8 = 26,
    SKD_GEN_EXT_UNIFORM8 = 27,
    SKD_GEN_EXT_PUSH_CONSTANT16 = 28,
    SKD_GEN_EXT_PUSH_CONSTANT8 = 29,
    SKD_GEN_EXT_STORAGE_CLASS = 30,
    SKD_GEN_EXT_DESCRIPTOR_HEAP = 31,
    SKD_GEN_EXT_UNTYPED_POINTERS = 32,
    SKD_GEN_EXT_NON_UNIFORM = 33,
    SKD_GEN_EXT_DESCRIPTOR_ARRAY = 34,
    SKD_GEN_EXT_SAMPLED_INDEXING = 35,
    SKD_GEN_EXT_STORAGE_INDEXING = 36,
    SKD_GEN_EXT_BALLOT = 37,
    SKD_GEN_EXT_DERIVATIVE = 38,
    SKD_GEN_EXT_QUERY = 39,
    SKD_GEN_EXT_SUBGROUP_VOTE = 40,
    SKD_GEN_EXT_SUBGROUP_BALLOT = 41,
    SKD_GEN_EXT_SUBGROUP_SHUFFLE = 42,
    SKD_GEN_EXT_SUBGROUP_RELATIVE = 43,
    SKD_GEN_EXT_SUBGROUP_ARITHMETIC = 44,
    SKD_GEN_EXT_SUBGROUP_CLUSTERED = 45,
    SKD_GEN_EXT_SUBGROUP_QUAD = 46,
    SKD_GEN_EXT_SUBGROUP_ROTATE = 47,
    SKD_GEN_EXT_ATOMIC_INT64 = 48,
    SKD_GEN_EXT_ATOMIC_FLOAT_ADD = 49,
    SKD_GEN_EXT_ATOMIC_FLOAT_MINMAX = 50,
    SKD_GEN_EXT_IMAGE_ATOMIC = 51,
    SKD_GEN_EXT_SUBGROUP_INT8 = 52,
    SKD_GEN_EXT_SUBGROUP_INT16 = 53,
    SKD_GEN_EXT_SUBGROUP_INT64 = 54,
    SKD_GEN_EXT_SUBGROUP_FLOAT16 = 55,
    SKD_GEN_EXT_GEOMETRY = 56,
    SKD_GEN_EXT_VIEWPORTS = 57,
    SKD_GEN_EXT_VIEWPORT_LAYER = 58,
    SKD_GEN_EXT_CLIP_DISTANCE = 59,
    SKD_GEN_EXT_CULL_DISTANCE = 60,
    SKD_GEN_EXT_SAMPLE_RATE = 61,
    SKD_GEN_EXT_SAMPLE_MASK = 62,
    SKD_GEN_EXT_SAMPLE_INTERPOLATE = 63,
    SKD_GEN_EXT_CONSERVATIVE_DEPTH = 64,
    SKD_GEN_EXT_REPLICATED = 65,
    SKD_GEN_EXT_CONSTANT_DATA = 66,
    SKD_GEN_EXT_COUNT = 67,
}

SKDLowerBit :: enum c.int {
    SKD_LOWER_BIT_IDOT = 0,
    SKD_LOWER_BIT_POWI = 1,
    SKD_LOWER_BIT_CLASSIFY = 2,
    SKD_LOWER_BIT_REDUCE = 3,
    SKD_LOWER_BIT_CLAMP = 4,
    SKD_LOWER_BIT_SIGN = 5,
    SKD_LOWER_BIT_ISIGN = 6,
    SKD_LOWER_BIT_IABS = 7,
    SKD_LOWER_BIT_POW = 8,
    SKD_LOWER_BIT_EXP = 9,
    SKD_LOWER_BIT_LOG = 10,
    SKD_LOWER_BIT_ATAN2 = 11,
    SKD_LOWER_BIT_HYPERBOLIC = 12,
    SKD_LOWER_BIT_LDEXP = 13,
    SKD_LOWER_BIT_LENGTH = 14,
    SKD_LOWER_BIT_NORMALIZE = 15,
    SKD_LOWER_BIT_CROSS = 16,
    SKD_LOWER_BIT_SMOOTHSTEP = 17,
    SKD_LOWER_BIT_REFLECT = 18,
    SKD_LOWER_BIT_DISTANCE = 19,
    SKD_LOWER_BIT_FACEFORWARD = 20,
    SKD_LOWER_BIT_REFRACT = 21,
    SKD_LOWER_BIT_DETERMINANT = 22,
    SKD_LOWER_BIT_INVERSE = 23,
    SKD_LOWER_BIT_MIX = 24,
    SKD_LOWER_BIT_STEP = 25,
    SKD_LOWER_BIT_IREM = 26,
    SKD_LOWER_BIT_FREM = 27,
    SKD_LOWER_BIT_ANGLES = 28,
    SKD_LOWER_BIT_SATURATE = 29,
    SKD_LOWER_BIT_DECIMAL = 30,
    SKD_LOWER_BIT_PI = 31,
    SKD_LOWER_BIT_SINCOS = 32,
    SKD_LOWER_BIT_NEXTAFTER = 33,
    SKD_LOWER_BIT_ILOGB = 34,
    SKD_LOWER_BIT_MODF = 35,
    SKD_LOWER_BIT_FREXP = 36,
    SKD_LOWER_BIT_TRINARY = 37,
    SKD_LOWER_BIT_NANS = 38,
    SKD_LOWER_BIT_NARROW = 39,
    SKD_LOWER_BIT_WIDTHS = 40,
    SKD_LOWER_BIT_FINDWIDTHS = 41,
    SKD_LOWER_BIT_CARRIES = 42,
    SKD_LOWER_BIT_EXTENDED = 43,
    SKD_LOWER_BIT_ZEROS = 44,
    SKD_LOWER_BIT_LEADING = 45,
    SKD_LOWER_BIT_LEADING64 = 46,
    SKD_LOWER_BIT_TRAILING = 47,
    SKD_LOWER_BIT_TRAILING64 = 48,
    SKD_LOWER_BIT_UNSIGNED = 49,
    SKD_LOWER_BIT_FINDLSB = 50,
    SKD_LOWER_BIT_FINDMSB = 51,
    SKD_LOWER_BIT_ROTATE = 52,
    SKD_LOWER_BIT_SATURATING = 53,
    SKD_LOWER_BIT_MADSAT = 54,
    SKD_LOWER_BIT_ABSDIFF = 55,
    SKD_LOWER_BIT_HALVING = 56,
    SKD_LOWER_BIT_MULHI = 57,
    SKD_LOWER_BIT_MUL24 = 58,
    SKD_LOWER_BIT_MAD = 59,
    SKD_LOWER_BIT_FINENESS = 60,
    SKD_LOWER_BIT_FWIDTH = 61,
    SKD_LOWER_BIT_NORMS = 62,
    SKD_LOWER_BIT_PACKS = 63,
    SKD_LOWER_BIT_SNORMS = 64,
    SKD_LOWER_BIT_PACK8 = 65,
    SKD_LOWER_BIT_HALF = 66,
    SKD_LOWER_BIT_HALFBITS = 67,
    SKD_LOWER_BIT_HALVES = 68,
    SKD_LOWER_BIT_DOTS = 69,
    SKD_LOWER_BIT_HALFDOT = 70,
    SKD_LOWER_BIT_MSAD = 71,
    SKD_LOWER_BIT_NURI = 72,
    SKD_LOWER_BIT_ATOMICLOAD = 73,
    SKD_LOWER_BIT_ATOMICSTORE = 74,
    SKD_LOWER_BIT_ATOMICSUB = 75,
    SKD_LOWER_BIT_SIMDROTATE = 76,
    SKD_LOWER_BIT_SIMDSHUFFLES = 77,
    SKD_LOWER_BIT_SIMDBALLOTS = 78,
    SKD_LOWER_BIT_SIMDCOUNTS = 79,
    SKD_LOWER_BIT_SIMDPREFIX = 80,
    SKD_LOWER_BIT_SIMDLOGICAL = 81,
    SKD_LOWER_BIT_SIMDCLUSTERS = 82,
    SKD_LOWER_BIT_SIMDSCANS = 83,
    SKD_LOWER_BIT_SIMDWIDE = 84,
    SKD_LOWER_BIT_SIMDEQUAL = 85,
    SKD_LOWER_BIT_SIMDMASKS = 86,
    SKD_LOWER_BIT_SIMDGROUPS = 87,
    SKD_LOWER_BIT_SPILL = 88,
    SKD_LOWER_BIT_COLUMNS = 89,
    SKD_LOWER_BIT_PRODUCTS = 90,
    SKD_LOWER_BIT_HEAPS = 91,
    SKD_LOWER_BIT_LAYERS = 92,
    SKD_LOWER_BIT_CUBES = 93,
    SKD_LOWER_BIT_DEMOTE = 94,
    SKD_LOWER_BIT_KILL = 95,
    SKD_LOWER_BIT_RANGES = 96,
    SKD_LOWER_BIT_BASEVERTEX = 97,
    SKD_LOWER_BIT_BASEINSTANCE = 98,
    SKD_LOWER_BIT_POINTCOORD = 99,
    SKD_LOWER_BIT_ZEROSIZE = 100,
    SKD_LOWER_COUNT = 101,
}

SKDGenAPI :: enum c.int {
    SKD_GEN_API_NONE = 0,
    SKD_GEN_API_GL = 1,
    SKD_GEN_API_VK = 2,
}

SKDGenEnter :: #type proc "c" (arg0: rawptr, arg1: ^SKDIRFunction)

SKDGenVisit :: #type proc "c" (arg0: rawptr, arg1: ^SKDIRInst)

SKDLowerFlags :: struct {
    words: [2]SKDUint64,
}

SKDGenEnvironment :: struct {
    missing: SKDLowerFlags,
    native: SKDLowerFlags,
    api: SKDGenAPI,
}

SKDGenOptions :: struct {
    target: SKDString,
    entry: SKDString,
    environment: SKDString,
    version: SKDUint32,
    es: SKDBool,
    math_override: SKDBool,
    math_flags: SKDUint32,
    opt: SKDOptFlags,
    origin: SKDUint64,
    externs: SKDWords,
    vk_combined_image_samplers: SKDBool,
    vk_descriptor_heap: SKDBool,
    vk_maintenance8: SKDBool,
    vk_maintenance9: SKDBool,
    vk_shader_integer_dot_product: SKDBool,
    vk_shader_integer_functions2: SKDBool,
    vk_shader_trinary_minmax: SKDBool,
    vk_shader_mixed_float_dot_product: SKDBool,
    vk_shader_float_controls2: SKDBool,
    vk_signed_zero_inf_nan_preserve: SKDBool,
    vk_shader_atomic_float: SKDBool,
    vk_shader_atomic_float2: SKDBool,
    vk_shader_atomic_int64: SKDBool,
    vk_shader_subgroup_rotate: SKDBool,
    vk_scalar_block_layout: SKDBool,
    vk_uniform_buffer_standard_layout: SKDBool,
    vk_shader_replicated_composites: SKDBool,
    vk_shader_constant_data: SKDBool,
    gl_demote_to_helper_invocation: SKDBool,
    gl_integer_dot_product: SKDBool,
    gl_shader_integer_functions2: SKDBool,
    gl_shader_trinary_minmax: SKDBool,
    gl_shader_atomic_float: SKDBool,
    gl_shader_atomic_float2: SKDBool,
    gl_shader_atomic_int64: SKDBool,
    gl_shader_subgroup_rotate: SKDBool,
    gl_arb_gpu_shader_int64: SKDBool,
    gl_nv_gpu_shader5: SKDBool,
    gl_amd_gpu_shader_int16: SKDBool,
    gl_amd_gpu_shader_half_float: SKDBool,
    gl_quirk_unpack_unorm4x8: SKDBool,
}

SKDLowerPlace :: struct {
    block: ^SKDIRBlock,
    index: SKDLength,
}

SKDLower :: struct {
    pass: SKDIRPass,
    flags: SKDLowerFlags,
    at: SKDLowerPlace,
    slot: ^SKDIRSlot,
    type: ^SKDType,
}

SKDGenerator :: struct {
    module: ^SKDIRModule,
    options: ^SKDGenOptions,
    stream: ^SKDStream,
    ctx: ^SKDContext,
    entry: ^SKDIRFunction,
    function: ^SKDIRFunction,
}

@(default_calling_convention = "c")
foreign lib {
    skd_lower_has :: proc(flags: SKDLowerFlags, bit: SKDLowerBit) -> SKDBool ---
    skd_lower_join :: proc(a: SKDLowerFlags, b: SKDLowerFlags) -> SKDLowerFlags ---
    skd_lower_drop :: proc(a: SKDLowerFlags, b: SKDLowerFlags) -> SKDLowerFlags ---
    skd_lower_intern_vector :: proc(pass: ^SKDIRPass, scalar: SKDScalarType, lanes: SKDUint32) -> ^SKDType ---
    skd_lower_intern_reference :: proc(pass: ^SKDIRPass, target: ^SKDType, space: SKDSpace) -> ^SKDType ---
    skd_lower_site :: proc(sites: ^SKDIRSite, value: SKDIRValue) -> SKDLowerPlace ---
    skd_lower_value_at :: proc(inst: ^SKDIRInst, index: SKDLength) -> SKDIRValue ---
    skd_lower_insert :: proc(pass: ^SKDIRPass, at: SKDLowerPlace, opcode: SKDIROpcode, type: ^SKDType, operands: ^SKDIROperand, count: SKDUint32) -> SKDIROperand ---
    skd_lower_named :: proc(pass: ^SKDIRPass, type: ^SKDType) -> SKDIROperand ---
    skd_lower_alloca :: proc(pass: ^SKDIRPass, at: SKDLowerPlace, type: ^SKDType) -> SKDIRValue ---
    skd_lower_insert_cast :: proc(pass: ^SKDIRPass, at: SKDLowerPlace, opcode: SKDIROpcode, to: ^SKDType, value: SKDIROperand, from: ^SKDType) -> SKDIROperand ---
    skd_lower_emit :: proc(lower: ^SKDLower, opcode: SKDIROpcode, type: ^SKDType, operands: ^SKDIROperand, count: SKDUint32) -> SKDIROperand ---
    skd_lower_apply :: proc(lower: ^SKDLower, opcode: SKDIROpcode, type: ^SKDType, a: SKDIROperand, b: SKDIROperand) -> SKDIROperand ---
    skd_lower_compare :: proc(lower: ^SKDLower, opcode: SKDIROpcode, type: ^SKDType, operand: ^SKDType, a: SKDIROperand, b: SKDIROperand) -> SKDIROperand ---
    skd_lower_select :: proc(lower: ^SKDLower, type: ^SKDType, test: SKDIROperand, yes: SKDIROperand, no: SKDIROperand) -> SKDIROperand ---
    skd_lower_extract :: proc(lower: ^SKDLower, type: ^SKDType, composite: SKDIROperand, index: SKDUint32) -> SKDIROperand ---
    skd_lower_cast :: proc(lower: ^SKDLower, opcode: SKDIROpcode, to: ^SKDType, value: SKDIROperand, from: ^SKDType) -> SKDIROperand ---
    skd_lower_rebuild :: proc(pass: ^SKDIRPass, slot: ^SKDIRSlot, opcode: SKDIROpcode, operands: ^SKDIROperand, count: SKDUint32) ---
    skd_lower_add_args :: proc(pass: ^SKDIRPass, slot: ^SKDIRSlot, args: ^SKDIROperand, count: SKDUint32) ---
    skd_lower_finish :: proc(lower: ^SKDLower, opcode: SKDIROpcode, a: SKDIROperand, b: SKDIROperand) ---
    skd_lower_finish_compare :: proc(lower: ^SKDLower, opcode: SKDIROpcode, operand: ^SKDType, a: SKDIROperand, b: SKDIROperand) ---
    skd_gen_type_of :: proc(generator: ^SKDGenerator, value: SKDIRValue) -> ^SKDType ---
    skd_gen_is_word :: proc(type: ^SKDType) -> SKDBool ---
    skd_gen_operand_type :: proc(generator: ^SKDGenerator, inst: ^SKDIRInst, index: SKDLength) -> ^SKDType ---
    skd_generator_find_entry :: proc(generator: ^SKDGenerator, target: SKDString, status: SKDStatus) ---
    skd_gen_default_options :: proc() -> SKDGenOptions ---
    skd_gen_math :: proc(options: ^SKDGenOptions, fast: SKDUint32) -> SKDUint32 ---
    skd_gen_execute :: proc(generator: ^SKDGenerator, size: SKDLength, base: SKDGenerator, execute: SKDExecute) -> SKDStatus ---
    skd_gen_check :: proc(generator: ^SKDGenerator, fn: ^SKDIRFunction) ---
    skd_gen_check_scope :: proc(generator: ^SKDGenerator, scope: SKDUint32, status: SKDStatus) ---
    skd_gen_is_constant :: proc(inst: ^SKDIRInst, constants: ^SKDBool) -> SKDBool ---
    skd_gen_buffer_layout :: proc(contents: ^SKDType) -> SKDLayoutRule ---
    skd_gen_layout_name :: proc(rule: SKDLayoutRule) -> SKDString ---
    skd_gen_check_gl_buffer :: proc(generator: ^SKDGenerator, bind: SKDIRBind, type: ^SKDType) -> SKDLayoutRule ---
    skd_gen_check_gl_texels :: proc(generator: ^SKDGenerator, samples: ^SKDUint8, status: SKDStatus) ---
    skd_gen_check_format :: proc(generator: ^SKDGenerator, format: SKDIRFormat, api: SKDUint8, api_name: SKDString, atomic: SKDBool, status: SKDStatus) ---
    skd_gen_walk :: proc(generator: ^SKDGenerator, samples: ^SKDUint8, enter: SKDGenEnter, visit: SKDGenVisit, udata: rawptr) ---
    skd_gen :: proc(options: ^SKDGenOptions, module: ^SKDIRModule, stream: ^SKDStream, ctx: ^SKDContext) -> SKDStatus ---
    skd_gen_lower :: proc(options: ^SKDGenOptions, module: ^SKDIRModule, ctx: ^SKDContext) -> SKDStatus ---
    skd_gen_for_vm :: proc(options: ^SKDGenOptions, module: ^SKDIRModule, stream: ^SKDStream, ctx: ^SKDContext) -> SKDStatus ---
}
