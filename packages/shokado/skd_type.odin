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

SKDSpace :: enum c.int {
    SKD_SPACE_THREAD = 0,
    SKD_SPACE_WORKGROUP = 1,
    SKD_SPACE_STORAGE = 2,
    SKD_SPACE_CONSTANT = 3,
    SKD_SPACE_IMAGE = 4,
    SKD_SPACE_COUNT = 5,
}

SKDScalarKind :: enum c.int {
    SKD_SCALAR_KIND_BOOL = 0,
    SKD_SCALAR_KIND_SINT = 1,
    SKD_SCALAR_KIND_UINT = 2,
    SKD_SCALAR_KIND_FLOAT = 3,
}

SKDScalarKinds :: enum c.int {
    SKD_KINDS_BOOL = 0,
    SKD_KINDS_SINT = 1,
    SKD_KINDS_UINT = 2,
    SKD_KINDS_INT = 6,
    SKD_KINDS_FLOAT = 7,
    SKD_KINDS_NUMBER = 14,
    SKD_KINDS_BITWISE = 7,
    SKD_KINDS_ANY = 15,
}

SKDTypeKind :: enum c.int {
    SKD_TYPE_KIND_SCALAR = 0,
    SKD_TYPE_KIND_VECTOR = 1,
    SKD_TYPE_KIND_MATRIX = 2,
    SKD_TYPE_KIND_ARRAY = 3,
    SKD_TYPE_KIND_TABLE = 4,
    SKD_TYPE_KIND_ENUM = 5,
    SKD_TYPE_KIND_DOMAIN = 6,
    SKD_TYPE_KIND_STRUCT = 7,
    SKD_TYPE_KIND_SIG = 8,
    SKD_TYPE_KIND_FN = 9,
    SKD_TYPE_KIND_TUPLE = 10,
    SKD_TYPE_KIND_REF = 11,
    SKD_TYPE_KIND_IMAGE = 12,
    SKD_TYPE_KIND_SAMPLER = 13,
    SKD_TYPE_KIND_SPACE = 14,
    SKD_TYPE_KIND_PARAM = 15,
    SKD_TYPE_KIND_POISON = 16,
    SKD_TYPE_KIND_INFER = 17,
    SKD_TYPE_KIND_COUNT = 18,
}

SKDBound :: enum c.int {
    SKD_BOUND_ANY = 0,
    SKD_BOUND_NUMERIC = 1,
    SKD_BOUND_INTEGRAL = 2,
    SKD_BOUND_SIGNED = 3,
    SKD_BOUND_UNSIGNED = 4,
    SKD_BOUND_FLOATING = 5,
    SKD_BOUND_BOOLEAN = 6,
    SKD_BOUND_NUMERIC_VECTOR = 7,
    SKD_BOUND_INTEGRAL_VECTOR = 8,
    SKD_BOUND_SIGNED_VECTOR = 9,
    SKD_BOUND_UNSIGNED_VECTOR = 10,
    SKD_BOUND_FLOATING_VECTOR = 11,
    SKD_BOUND_BOOLEAN_VECTOR = 12,
    SKD_BOUND_NUMERIC_LIKE = 13,
    SKD_BOUND_INTEGRAL_LIKE = 14,
    SKD_BOUND_SIGNED_LIKE = 15,
    SKD_BOUND_UNSIGNED_LIKE = 16,
    SKD_BOUND_FLOATING_LIKE = 17,
    SKD_BOUND_BOOLEAN_LIKE = 18,
    SKD_BOUND_READABLE = 19,
    SKD_BOUND_WRITABLE = 20,
    SKD_BOUND_ATOMIC = 21,
    SKD_BOUND_COUNT = 22,
}

SKDStructFlag :: enum c.int {
    SKD_STRUCT_BOUND = 1,
    SKD_STRUCT_DATA = 2,
    SKD_STRUCT_FEATURE = 4,
}

SKDLayoutRule :: enum c.int {
    SKD_LAYOUT_NONE = 0,
    SKD_LAYOUT_STD140 = 1,
    SKD_LAYOUT_STD430 = 2,
    SKD_LAYOUT_SCALAR = 3,
    SKD_LAYOUT_COUNT = 4,
}

SKDImageKind :: enum c.int {
    SKD_IMAGE_STORAGE = 0,
    SKD_IMAGE_SAMPLED = 1,
    SKD_IMAGE_TEXTURE = 2,
    SKD_IMAGE_KIND_COUNT = 3,
}

SKDImageDimension :: enum c.int {
    SKD_IMAGE_NONE = 0,
    SKD_IMAGE_D1 = 1,
    SKD_IMAGE_D2 = 2,
    SKD_IMAGE_D3 = 3,
    SKD_IMAGE_CUBE = 4,
    SKD_IMAGE_DIMENSION_COUNT = 5,
}

SKDTypeFlag :: enum c.int {
    SKD_TYPE_GENERIC = 1,
    SKD_TYPE_HANDLES = 2,
    SKD_TYPE_TEXELS = 4,
    SKD_TYPE_PADDED = 8,
    SKD_TYPE_SAMPLED = 16,
    SKD_TYPE_RUNTIME = 32,
    SKD_TYPE_IMAGE_MULTISAMPLED = 8,
    SKD_TYPE_IMAGE_LAYERED = 32768,
    SKD_TYPE_SIG_CONST = 32768,
}

SKDTypeKindRow :: struct {
    text: SKDString,
    ir: SKDBool,
    least: SKDUint32,
    most: SKDUint32,
    args: SKDUint32,
    low: SKDUint64,
    high: SKDUint64,
    first: SKDUint32,
    lanes: SKDUint32,
    nominal: SKDBool,
    aggregate: SKDBool,
}

SKDImageDimensionRow :: struct {
    dimensions: SKDUint32,
    coordinates: SKDUint32,
    sizes: SKDUint32,
    layer_lane: SKDBool,
    layered: SKDBool,
    multisampled: SKDBool,
    flat: SKDBool,
    sparse: SKDBool,
    fetch: SKDBool,
}

SKDScalarType :: struct {
    kind: SKDScalarKind,
    bits: SKDUint32,
}

SKDImageInfo :: struct {
    dimensions: SKDUint32,
    kind: SKDImageKind,
    layered: SKDBool,
    multisampled: SKDBool,
}

SKDEnumerator :: struct {
    name: SKDString,
    value: SKDSint64,
}

SKDRange :: struct {
    low: SKDUint64,
    high: SKDUint64,
}

SKDArg :: struct {
    type: ^SKDType,
    value: SKDValues,
}

SKDType :: struct {
    kind: SKDUint8,
    align: SKDUint8,
    flags: SKDUint16,
    size: SKDUint32,
}

SKDTypeScalar :: struct {
    base: SKDType,
    scalar: SKDScalarType,
}

SKDTypeSpace :: struct {
    base: SKDType,
    space: SKDSpace,
}

SKDTypeRef :: struct {
    base: SKDType,
    parts: [2]^SKDType,
}

SKDTypeCounted :: struct {
    base: SKDType,
    elem: ^SKDType,
    param: ^SKDType,
    count: SKDUint64,
}

SKDTypeKeyed :: struct {
    base: SKDType,
    parts: [2]^SKDType,
}

SKDTypeImage :: struct {
    base: SKDType,
    texel: ^SKDType,
    count_params: [2]^SKDType,
    counts: [2]SKDUint64,
    dimensions: SKDUint8,
    image_kind: SKDUint8,
}

SKDTypeTuple :: struct {
    base: SKDType,
    n_elems: SKDLength,
}

SKDTypeParam :: struct {
    base: SKDType,
    name: SKDString,
    type: ^SKDType,
    index: SKDUint32,
    bound: SKDUint8,
    n_values: SKDUint16,
}

SKDTypeFn :: struct {
    base: SKDType,
    name: SKDString,
    signature: ^SKDType,
    n_args: SKDLength,
}

SKDTypeField :: struct {
    type: ^SKDType,
    name: SKDString,
    offset: SKDUint32,
    input: SKDUint8,
}

SKDTypeSig :: struct {
    base: SKDType,
    result: ^SKDType,
    params: ^^SKDType,
    generics: ^SKDArg,
    consts: SKDUint64,
    n_params: SKDUint16,
    n_generics: SKDUint16,
    implicits: SKDUint8,
    contexts: SKDUint8,
}

SKDTypeStruct :: struct {
    base: SKDType,
    name: SKDString,
    args: ^SKDArg,
    contexts: SKDUint32,
    n_args: SKDUint32,
    operand: SKDUint16,
    struct_flags: SKDUint8,
    layout: SKDUint8,
    n_fields: SKDUint32,
}

SKDTypeEnum :: struct {
    base: SKDType,
    name: SKDString,
    underlying: ^SKDType,
    n_enums: SKDLength,
}

SKDTypeRange :: struct {
    low: SKDUint64,
    high: SKDUint64,
    position: SKDUint64,
}

SKDTypeDomain :: struct {
    base: SKDType,
    name: SKDString,
    underlying: ^SKDType,
    count: SKDUint64,
    n_ranges: SKDLength,
}

SKDStructSpec :: struct {
    name: SKDString,
    fields: SKDTypes,
    names: ^SKDString,
    inputs: ^SKDUint8,
    args: SKDArgs,
    operand: SKDUint16,
    flags: SKDUint8,
    layout: SKDLayoutRule,
}

SKDSigSpec :: struct {
    result: ^SKDType,
    params: SKDTypes,
    generics: SKDArgs,
    consts: SKDUint64,
    implicits: SKDUint8,
    contexts: SKDUint8,
    constant: SKDBool,
}

SKDTypeTable :: struct {
    allocator: ^SKDAllocator,
    types: SKDSet(^SKDType),
}

SKDTypeCloner :: struct {
    ctx: ^SKDContext,
    table: ^SKDTypeTable,
    different: ^SKDType,
    clones: SKDMap(rawptr, rawptr),
    nominals: SKDSet(rawptr),
}

@(default_calling_convention = "c")
foreign lib {
    skd_type_cast_ :: proc(type: ^SKDType, want: SKDTypeKind) -> ^SKDType ---
    skd_type_as_counted_ :: proc(type: ^SKDType) -> ^SKDTypeCounted ---
    skd_type_tuple_elems_ :: proc(t: ^SKDTypeTuple) -> ^^SKDType ---
    skd_type_tuple_types_ :: proc(t: ^SKDTypeTuple) -> SKDTypes ---
    skd_type_param_values_ :: proc(p: ^SKDTypeParam) -> SKDRanges ---
    skd_type_fn_args_ :: proc(f: ^SKDTypeFn) -> SKDArgs ---
    skd_type_struct_fields_ :: proc(s: ^SKDTypeStruct) -> ^SKDTypeField ---
    skd_type_fields_ :: proc(s: ^SKDTypeStruct) -> SKDTypeFields ---
    skd_type_enum_items_ :: proc(e: ^SKDTypeEnum) -> ^SKDEnumerator ---
    skd_type_enums_ :: proc(e: ^SKDTypeEnum) -> SKDEnums ---
    skd_type_domain_ranges_ :: proc(d: ^SKDTypeDomain) -> ^SKDTypeRange ---
    skd_type_kind_ :: proc(type: ^SKDType) -> SKDTypeKind ---
    skd_type_size_ :: proc(type: ^SKDType) -> SKDUint32 ---
    skd_type_align_ :: proc(type: ^SKDType) -> SKDUint32 ---
    skd_type_natural_ :: proc(type: ^SKDType) -> SKDUint32 ---
    skd_type_depth_ :: proc(type: ^SKDType) -> SKDUint32 ---
    skd_type_heap_ :: proc(type: ^SKDType) -> SKDUint8 ---
    skd_type_is_generic_ :: proc(type: ^SKDType) -> SKDBool ---
    skd_type_has_handles_ :: proc(type: ^SKDType) -> SKDBool ---
    skd_type_has_sampled_ :: proc(type: ^SKDType) -> SKDBool ---
    skd_type_texels_valid_ :: proc(type: ^SKDType) -> SKDBool ---
    skd_type_is_runtime_sized_ :: proc(type: ^SKDType) -> SKDBool ---
    skd_type_is_counted_ :: proc(type: ^SKDType) -> SKDBool ---
    skd_type_is_aggregate_ :: proc(type: ^SKDType) -> SKDBool ---
    skd_type_is_sequence_ :: proc(type: ^SKDType) -> SKDBool ---
    skd_type_is_key_ :: proc(type: ^SKDType) -> SKDBool ---
    skd_type_is_nominal_ :: proc(type: ^SKDType) -> SKDBool ---
    skd_type_is_lane_ :: proc(type: ^SKDType) -> SKDBool ---
    skd_type_is_vector_or_matrix_ :: proc(type: ^SKDType) -> SKDBool ---
    skd_type_is_void_ :: proc(type: ^SKDType) -> SKDBool ---
    skd_type_is_handle_ :: proc(type: ^SKDType) -> SKDBool ---
    skd_type_is_image_ :: proc(type: ^SKDType) -> SKDBool ---
    skd_type_is_texture_ :: proc(type: ^SKDType) -> SKDBool ---
    skd_type_is_sampled_ :: proc(type: ^SKDType) -> SKDBool ---
    skd_type_is_layered_ :: proc(img: ^SKDTypeImage) -> SKDBool ---
    skd_type_is_multisampled_ :: proc(img: ^SKDTypeImage) -> SKDBool ---
    skd_type_is_cube_ :: proc(img: ^SKDTypeImage) -> SKDBool ---
    skd_type_is_mipmapped_ :: proc(type: ^SKDType) -> SKDBool ---
    skd_type_is_unsized_ :: proc(type: ^SKDType) -> SKDBool ---
    skd_type_is_feature_ :: proc(type: ^SKDType) -> SKDBool ---
    skd_type_is_bound_ :: proc(type: ^SKDType) -> SKDBool ---
    skd_type_has_data_ :: proc(type: ^SKDType) -> SKDBool ---
    skd_type_nominal_name_ :: proc(type: ^SKDType) -> SKDString ---
    skd_type_param_type_ :: proc(param: ^SKDTypeParam) -> ^SKDType ---
    skd_type_is_fn_ :: proc(type: ^SKDType) -> SKDBool ---
    skd_type_is_const_param_ :: proc(type: ^SKDType) -> SKDBool ---
    skd_type_is_count_param_ :: proc(param: ^SKDType) -> SKDBool ---
    skd_arg_value :: proc(type: ^SKDType, value: ^SKDUint64, count: SKDLength) -> SKDArg ---
    skd_arg_of :: proc(type: ^SKDType) -> SKDArg ---
    skd_arg_has_value :: proc(arg: SKDArg) -> SKDBool ---
    skd_arg_count :: proc(arg: SKDArg) -> SKDUint64 ---
    skd_arg_is_constant :: proc(generic: SKDArg) -> SKDBool ---
    skd_type_nonref_ :: proc(type: ^SKDType) -> ^SKDType ---
    skd_type_space_of_ :: proc(ref: ^SKDTypeRef) -> ^SKDType ---
    skd_type_ref_space_ :: proc(ref: ^SKDTypeRef) -> SKDSpace ---
    skd_type_in_ :: proc(type: ^SKDType, space: SKDSpace) -> SKDBool ---
    skd_type_is_shared_ :: proc(type: ^SKDType) -> SKDBool ---
    skd_type_underlying_ :: proc(type: ^SKDType) -> ^SKDType ---
    skd_type_input_ :: proc(s: ^SKDTypeStruct, index: SKDLength, _context: ^SKDUint32) -> SKDBool ---
    skd_type_sig_ :: proc(callee: ^SKDType) -> ^SKDType ---
    skd_type_result_ :: proc(sig: ^SKDTypeSig) -> ^SKDType ---
    skd_type_is_const_fn_ :: proc(sig: ^SKDTypeSig) -> SKDBool ---
    skd_type_params_ :: proc(sig: ^SKDTypeSig) -> SKDTypes ---
    skd_type_results_ :: proc(sig: ^SKDTypeSig) -> SKDTypes ---
    skd_type_has_consts_ :: proc(type: ^SKDType) -> SKDBool ---
    skd_type_is_const_param_at_ :: proc(sig: ^SKDTypeSig, index: SKDLength) -> SKDBool ---
    skd_type_is_static_ :: proc(sig: ^SKDTypeSig, index: SKDLength) -> SKDBool ---
    skd_type_contexts_first_ :: proc(sig: ^SKDTypeSig) -> SKDLength ---
    skd_type_arguments_ :: proc(sig: ^SKDTypeSig) -> SKDLength ---
    skd_type_takes_fns_ :: proc(type: ^SKDType) -> SKDBool ---
    skd_type_fn_first_ :: proc(sig: ^SKDTypeSig) -> SKDLength ---
    skd_type_static_first_ :: proc(sig: ^SKDTypeSig) -> SKDLength ---
    skd_type_sig_constants_ :: proc(sig: ^SKDTypeSig, limit: SKDLength) -> SKDLength ---
    skd_type_count_arg_ :: proc(c: ^SKDTypeCounted) -> SKDArg ---
    skd_type_has_count_ :: proc(c: ^SKDTypeCounted) -> SKDBool ---
    skd_type_image_arg_ :: proc(img: ^SKDTypeImage, index: SKDLength) -> SKDArg ---
    skd_type_lanes_ :: proc(type: ^SKDType) -> SKDUint32 ---
    skd_type_cols_ :: proc(m: ^SKDTypeCounted) -> SKDUint32 ---
    skd_type_rows_ :: proc(m: ^SKDTypeCounted) -> SKDUint32 ---
    skd_type_key_ :: proc(k: ^SKDTypeKeyed) -> ^SKDType ---
    skd_type_texel_type_ :: proc(img: ^SKDTypeImage) -> ^SKDType ---
    skd_type_texel_ :: proc(img: ^SKDTypeImage) -> SKDScalarType ---
    skd_type_layers_ :: proc(img: ^SKDTypeImage) -> SKDUint32 ---
    skd_type_samples_ :: proc(img: ^SKDTypeImage) -> SKDUint32 ---
    skd_type_scalar_make :: proc(kind: SKDScalarKind, bits: SKDUint32) -> SKDScalarType ---
    skd_type_scalar_equal :: proc(lhs: SKDScalarType, rhs: SKDScalarType) -> SKDBool ---
    skd_type_part_count_ :: proc(type: ^SKDType) -> SKDLength ---
    skd_type_part_ :: proc(type: ^SKDType, index: SKDLength) -> ^SKDType ---
    skd_type_arg_count_ :: proc(type: ^SKDType) -> SKDLength ---
    skd_type_arg_ :: proc(type: ^SKDType, index: SKDLength) -> SKDArg ---
    skd_type_generics_ :: proc(type: ^SKDType) -> SKDArgs ---
    skd_type_contents_ :: proc(type: ^SKDType) -> SKDUint32 ---
    skd_type_leaves_ :: proc(type: ^SKDType) -> SKDUint32 ---
    skd_type_nodes_ :: proc(type: ^SKDType) -> SKDUint32 ---
    skd_type_widths_ :: proc(type: ^SKDType) -> SKDUint32 ---
    skd_type_scalars_ :: proc(type: ^SKDType) -> SKDUint32 ---
    skd_type_kind_mask_ :: proc(type: ^SKDType) -> SKDUint32 ---
    skd_type_component :: proc(type: ^SKDType, scalar: ^SKDScalarType) -> SKDBool ---
    skd_type_scalar_of :: proc(type: ^SKDType) -> SKDScalarType ---
    skd_type_lane :: proc(type: ^SKDType, scalar: ^SKDScalarType) -> SKDBool ---
    skd_type_is_scalar_kind_ :: proc(type: ^SKDType, kind: SKDScalarKind) -> SKDBool ---
    skd_type_is_bool_ :: proc(type: ^SKDType) -> SKDBool ---
    skd_type_is_signed_ :: proc(type: ^SKDType) -> SKDBool ---
    skd_type_is_unsigned_ :: proc(type: ^SKDType) -> SKDBool ---
    skd_type_is_int_ :: proc(type: ^SKDType) -> SKDBool ---
    skd_type_is_float_ :: proc(type: ^SKDType) -> SKDBool ---
    skd_type_length :: proc(type: ^SKDType) -> SKDLength ---
    skd_type_fits_kind :: proc(type: ^SKDType) -> SKDBool ---
    skd_type_elem :: proc(type: ^SKDType) -> ^SKDType ---
    skd_type_member :: proc(type: ^SKDType, index: SKDLength) -> ^SKDType ---
    skd_type_unarray_ :: proc(type: ^SKDType) -> ^SKDType ---
    skd_type_name_count :: proc(nominal: ^SKDType) -> SKDLength ---
    skd_type_name :: proc(nominal: ^SKDType, index: SKDLength) -> SKDString ---
    skd_type_place :: proc(type: ^SKDType, at: ^SKDUint64) -> SKDUint32 ---
    skd_type_dimension_row :: proc(dimensions: SKDUint32) -> SKDImageDimension ---
    skd_type_dimension_ :: proc(img: ^SKDTypeImage) -> ^SKDImageDimensionRow ---
    skd_type_coordinates_ :: proc(img: ^SKDTypeImage) -> SKDUint32 ---
    skd_type_fits_handle :: proc(handle: ^SKDType, bits: ^SKDType) -> SKDBool ---
    skd_type_scalar :: proc(kind: SKDScalarKind, bits: SKDUint32) -> ^SKDType ---
    skd_type_scalar_builtin :: proc(scalar: SKDScalarType) -> ^SKDType ---
    skd_type_scalar_row :: proc(scalar: SKDScalarType) -> SKDLength ---
    skd_type_scalar_name :: proc(scalar: SKDScalarType) -> SKDString ---
    skd_type_space :: proc(space: SKDSpace) -> ^SKDType ---
    skd_type_space_name :: proc(space: SKDSpace) -> SKDString ---
    skd_type_space_find :: proc(name: SKDString, space: ^SKDSpace) -> SKDBool ---
    skd_type_void :: proc() -> ^SKDType ---
    skd_type_sampler :: proc() -> ^SKDType ---
    skd_type_bound_name :: proc(bound: SKDBound) -> SKDString ---
    skd_type_bound_kinds :: proc(bound: SKDBound) -> SKDUint32 ---
    skd_type_bound_restrict :: proc(bound: SKDBound, kinds: SKDUint32, found: ^SKDBound) -> SKDBool ---
    skd_type_bound_find :: proc(name: SKDString, bound: ^SKDBound) -> SKDBool ---
    skd_type_bound_allows :: proc(bound: SKDBound, type: ^SKDType) -> SKDBool ---
    skd_type_is_space :: proc(type: ^SKDType) -> SKDBool ---
    skd_type_readable :: proc(space: ^SKDType) -> SKDBool ---
    skd_type_writable :: proc(space: ^SKDType) -> SKDBool ---
    skd_type_builtin_at :: proc(index: SKDLength, scalar: ^SKDScalarType, cols: ^SKDUint32, rows: ^SKDUint32) -> SKDBool ---
    skd_type_product :: proc(lhs: ^SKDType, rhs: ^SKDType, cols: ^SKDArg, rows: ^SKDArg) -> SKDBool ---
    skd_type_scalar_part :: proc(type: ^SKDType) -> ^SKDType ---
    skd_type_kinds :: proc(type: ^SKDType) -> SKDUint32 ---
    skd_type_domain_compare :: proc(scalar: SKDScalarType, a: SKDUint64, b: SKDUint64) -> SKDSint32 ---
    skd_type_domain_advance :: proc(position: SKDUint64, span: SKDUint64) -> SKDUint64 ---
    skd_type_domain_count :: proc(domain: ^SKDType) -> SKDUint64 ---
    skd_type_domain_at :: proc(domain: ^SKDType, position: SKDUint64) -> SKDUint64 ---
    skd_type_domain_find :: proc(domain: ^SKDType, value: SKDUint64, position: ^SKDUint64) -> SKDBool ---
    skd_type_domain_find_range :: proc(domain: ^SKDType, low: SKDUint64, high: SKDUint64, first: ^SKDUint64, last: ^SKDUint64) -> SKDBool ---
    skd_type_key_find :: proc(keys: ^SKDType, value: SKDUint64, position: ^SKDUint64) -> SKDBool ---
    skd_type_key_count :: proc(keys: ^SKDType) -> SKDUint64 ---
    skd_type_enum_find :: proc(enumeration: ^SKDType, value: SKDSint64, position: ^SKDUint64) -> SKDBool ---
    skd_type_next_run :: proc(keys: ^SKDType, cursor: ^SKDLength, position: ^SKDUint64, run: ^SKDRange) -> SKDBool ---
    skd_type_table_init :: proc(table: ^SKDTypeTable, allocator: ^SKDAllocator, seed: SKDHashSeed) ---
    skd_type_adopt :: proc(table: ^SKDTypeTable, ctx: ^SKDContext, type: ^^SKDType) -> SKDBool ---
    skd_type_intern_counted :: proc(table: ^SKDTypeTable, ctx: ^SKDContext, kind: SKDTypeKind, elem: ^SKDType, count: SKDArg, type: ^^SKDType) -> SKDBool ---
    skd_type_intern_vector :: proc(table: ^SKDTypeTable, ctx: ^SKDContext, scalar: SKDScalarType, lanes: SKDUint32, type: ^^SKDType) -> SKDBool ---
    skd_type_intern_matrix :: proc(table: ^SKDTypeTable, ctx: ^SKDContext, scalar: SKDScalarType, cols: SKDUint32, rows: SKDUint32, type: ^^SKDType) -> SKDBool ---
    skd_type_intern_array :: proc(table: ^SKDTypeTable, ctx: ^SKDContext, elem: ^SKDType, count: SKDUint64, type: ^^SKDType) -> SKDBool ---
    skd_type_intern_table :: proc(table: ^SKDTypeTable, ctx: ^SKDContext, key: ^SKDType, elem: ^SKDType, type: ^^SKDType) -> SKDBool ---
    skd_type_intern_ref :: proc(table: ^SKDTypeTable, ctx: ^SKDContext, target: ^SKDType, space: SKDSpace, type: ^^SKDType) -> SKDBool ---
    skd_type_intern_ref_in :: proc(table: ^SKDTypeTable, ctx: ^SKDContext, target: ^SKDType, space: ^SKDType, type: ^^SKDType) -> SKDBool ---
    skd_type_intern_image :: proc(table: ^SKDTypeTable, ctx: ^SKDContext, texel: ^SKDType, info: SKDImageInfo, layers: SKDArg, samples: SKDArg, type: ^^SKDType) -> SKDBool ---
    skd_type_intern_tuple :: proc(table: ^SKDTypeTable, ctx: ^SKDContext, elems: ^^SKDType, count: SKDLength, type: ^^SKDType) -> SKDBool ---
    skd_type_intern_param :: proc(table: ^SKDTypeTable, ctx: ^SKDContext, name: SKDString, index: SKDUint32, bound: SKDBound, held: ^SKDType, values: SKDRanges, type: ^^SKDType) -> SKDBool ---
    skd_type_intern_fn :: proc(table: ^SKDTypeTable, ctx: ^SKDContext, signature: ^SKDType, name: SKDString, args: SKDArgs, type: ^^SKDType) -> SKDBool ---
    skd_type_intern_sig :: proc(table: ^SKDTypeTable, ctx: ^SKDContext, signature: ^SKDType, type: ^^SKDType) -> SKDBool ---
    skd_type_make_sig :: proc(table: ^SKDTypeTable, ctx: ^SKDContext, spec: ^SKDSigSpec, type: ^^SKDType) -> SKDBool ---
    skd_type_make_struct :: proc(table: ^SKDTypeTable, ctx: ^SKDContext, allocator: ^SKDAllocator, spec: ^SKDStructSpec, type: ^^SKDType) -> SKDBool ---
    skd_type_make_enum :: proc(table: ^SKDTypeTable, ctx: ^SKDContext, allocator: ^SKDAllocator, name: SKDString, underlying: ^SKDType, enums: SKDEnums, type: ^^SKDType) -> SKDBool ---
    skd_type_make_domain :: proc(table: ^SKDTypeTable, ctx: ^SKDContext, allocator: ^SKDAllocator, name: SKDString, underlying: ^SKDType, ranges: SKDRanges, type: ^^SKDType) -> SKDBool ---
    skd_type_header_size :: proc(kind: SKDTypeKind) -> SKDLength ---
    skd_type_byte_size :: proc(type: ^SKDType) -> SKDLength ---
    skd_type_checked_size :: proc(type: ^SKDType, limit: SKDLength, size: ^SKDLength) -> SKDBool ---
    skd_type_finish :: proc(type: ^SKDType) ---
    skd_type_cloner_init :: proc(cloner: ^SKDTypeCloner, ctx: ^SKDContext, table: ^SKDTypeTable) ---
    skd_type_cloner_fini :: proc(cloner: ^SKDTypeCloner) ---
    skd_type_clone :: proc(cloner: ^SKDTypeCloner, prefix: SKDString, source: ^SKDType, type: ^^SKDType) ---
    skd_type_deduce :: proc(ctx: ^SKDContext, pattern: ^SKDType, type: ^SKDType, bindings: ^SKDArg) -> SKDBool ---
    skd_arg_equal :: proc(a: SKDArg, b: SKDArg) -> SKDBool ---
    skd_arg_allows :: proc(param: ^SKDType, arg: SKDArg) -> SKDBool ---
    skd_type_substitute :: proc(table: ^SKDTypeTable, ctx: ^SKDContext, type: ^SKDType, bindings: ^SKDArg, result: ^^SKDType) ---
    skd_type_hash :: proc(hash: SKDUint64, type: ^SKDType) -> SKDUint64 ---
    skd_type_print :: proc(stream: ^SKDStream, type: ^SKDType) ---
    skd_type_print_open :: proc(stream: ^SKDStream, type: ^SKDType, open: ^SKDTypes) ---
    skd_type_print_generics :: proc(stream: ^SKDStream, generics: SKDArgs) ---
    skd_type_print_arg :: proc(stream: ^SKDStream, arg: SKDArg) ---
    skd_type_is_padded_ :: proc(type: ^SKDType) -> SKDBool ---
    skd_layout_fits_ :: proc(type: ^SKDType, rule: SKDLayoutRule) -> SKDBool ---
    skd_type_layout_ :: proc(type: ^SKDType) -> SKDLayoutRule ---
    skd_layout_stride :: proc(type: ^SKDType) -> SKDUint64 ---
    skd_layout_offset :: proc(type: ^SKDType, index: SKDLength) -> SKDUint64 ---
}
