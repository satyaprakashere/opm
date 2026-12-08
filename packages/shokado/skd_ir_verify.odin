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

SKDIRVerifier :: struct {
    ctx: ^SKDContext,
    module: ^SKDIRModule,
    function: ^SKDIRFunction,
    owner: SKDString,
    types: SKDSet(rawptr),
    nominals: SKDSet(rawptr),
    imports: SKDSet(rawptr),
    allocator: ^SKDAllocator,
    defined: SKDBitset,
    ever_defined: SKDBitset,
    owned: SKDBitset,
    reached: SKDBitset,
    constant: SKDBitset,
    constructs: SKDBitset,
    scope: ^SKDIRValue,
    calls: ^SKDUint32,
    starts: ^SKDLength,
    bindings: ^SKDArg,
    scoped: SKDSet(rawptr),
    slots: SKDTable,
    operands: ^SKDIROperandType,
    results: ^^SKDType,
    generic: SKDBool,
    has_const_ops: SKDBool,
    reads_unset: SKDBool,
}

@(default_calling_convention = "c")
foreign lib {
    skd_ir_verify :: proc(module: ^SKDIRModule, ctx: ^SKDContext) -> SKDStatus ---
    skd_ir_verifier_init :: proc(verifier: ^SKDIRVerifier, module: ^SKDIRModule, ctx: ^SKDContext) ---
    skd_ir_verifier_fini :: proc(verifier: ^SKDIRVerifier) ---
    skd_ir_verify_function :: proc(verifier: ^SKDIRVerifier, function: ^SKDIRFunction) -> SKDStatus ---
}
