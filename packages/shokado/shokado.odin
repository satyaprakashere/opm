// Odin bindings for Shokado GPU Compiler Infrastructure (v0.1.1-alpha)
// https://github.com/shokado/shokado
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

SKDSlice :: struct($T: typeid) {
	buffer: ^T,
	length: SKDLength,
}

SKDArray :: struct($T: typeid, $N: int) {
	buffer: [N]T,
	length: SKDLength,
}

SKDMap :: struct($K, $V: typeid) {
	table:  SKDTable,
	keys:   ^K,
	values: ^V,
}

SKDSet :: struct($K: typeid) {
	table: SKDTable,
	keys:  ^K,
}

SKDString    :: SKDSlice(SKDUint8)
SKDBytes     :: SKDSlice(SKDUint8)
SKDWords     :: SKDSlice(SKDUint32)
SKDElements  :: struct { buffer: rawptr, length: SKDLength }
SKDLanes     :: SKDSlice(SKDUint64)
SKDLocations :: SKDSlice(SKDLocation)

SKD_BIGINT_BITS  :: 1536
SKD_BIGINT_LIMBS :: SKD_BIGINT_BITS / 64 when size_of(uintptr) == 8 else SKD_BIGINT_BITS / 32
SKDBigintWord    :: SKDUint64 when size_of(uintptr) == 8 else SKDUint32
SKDBigint        :: SKDArray(SKDBigintWord, SKD_BIGINT_LIMBS)

// Helper to convert an Odin string to SKDString without allocation.
to_skd_string :: #force_inline proc "contextless" (s: string) -> SKDString {
	return SKDString{buffer = (^SKDUint8)(raw_data(s)), length = SKDLength(len(s))}
}

// Helper to convert an SKDString back to an Odin string (aliasing the underlying buffer).
from_skd_string :: #force_inline proc "contextless" (s: SKDString) -> string {
	if s.buffer == nil || s.length == 0 {
		return ""
	}
	return string(([^]u8)(s.buffer)[:s.length])
}

// Opaque C structs
SKDArenaChunk :: struct {}
SKDFile       :: struct {}
SKDLLVMBCGen  :: struct {}

// Closure & slice typedefs from macros
SKDConstClosure :: struct($Fn: typeid) {
	fn:    Fn,
	udata: rawptr,
}

SKDIRLocate   :: SKDConstClosure(SKDIRLocateFn)
SKDIRModules  :: SKDSlice(^SKDIRModule)
SKDIRFeatures :: SKDSlice(SKDIRFeature)
SKDIRValues   :: SKDSlice(SKDIRValue)
SKDTypes      :: SKDSlice(^SKDType)
SKDArgs       :: SKDSlice(SKDArg)

SKDLLVMBCValues :: SKDSlice(SKDUint64)
SKDIRInsts      :: SKDSlice(SKDIRSlot)
SKDIRBlocks     :: SKDSlice(^SKDIRBlock)
SKDIRValueInfos :: SKDSlice(SKDIRValueInfo)
SKDIRBindings   :: SKDSlice(SKDIRBinding)
SKDIRFunctions  :: SKDSlice(^SKDIRFunction)
SKDIRNames      :: SKDSlice(SKDString)
SKDIRFiles      :: SKDSlice(SKDIRFile)
SKDIRAliases    :: SKDSlice(SKDIRAlias)
SKDIRCallees    :: SKDSlice(SKDIRCallee)
SKDIRGlobals    :: SKDSlice(^SKDIRGlobal)
SKDIRCloneKey   :: SKDSlice(SKDUint64)
SKDTypeFields   :: SKDSlice(SKDTypeField)
SKDEnums        :: SKDSlice(SKDEnumerator)
SKDRanges       :: SKDSlice(SKDRange)
SKDValues       :: SKDSlice(SKDUint64)

SKDIREdit      :: struct {}
SKDIRFrame     :: struct {}
SKDClosure :: struct($Fn: typeid) {
	fn:    Fn,
	udata: rawptr,
}
SKDIRRemap     :: SKDClosure(SKDIRRemapFn)
SKDIRSummaries :: SKDMap(^SKDIRFunction, SKDIRSummary)
