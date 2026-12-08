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

SKDIRResolved :: struct {
    template_id: SKDUint32,
    instance: ^SKDType,
}

SKDIRInstancer :: struct {
    ctx: ^SKDContext,
    module: ^SKDIRModule,
    builder: ^SKDIRBuilder,
    evaluator: ^SKDEval,
    locate: SKDIRLocate,
    allocator: ^SKDAllocator,
    clones: SKDMap(rawptr, rawptr),
    resolved_callees: SKDMap(rawptr, rawptr),
    n_functions: SKDLength,
    n_templates: SKDLength,
    n_values: SKDUint64,
    n_cloned_values: SKDUint64,
    max_cloned_values: SKDUint64,
    instantiation_depth: SKDLength,
    built_values: ^SKDIROperand,
    pending_phis: ^^SKDIRInst,
    substituted: SKDMap(rawptr, rawptr),
    runtime_steps: ^SKDIROperand,
    constants: ^SKDConst,
    phi_jumped_arms: ^SKDUint8,
    iv_values: ^SKDUint64,
    key: ^SKDUint64,
    pending_instantiations: ^SKDUint32,
    pending: SKDBitset,
    callers_to_clone_for: ^SKDUint32,
    dropped_args: ^SKDIRValue,
    value_uses: ^SKDUint32,
    scratch: ^SKDArena,
    stack: ^SKDStack,
    unknown: SKDBitset,
    eval: SKDIREval,
    verifier: SKDIRVerifier,
    bindings: ^SKDArg,
    latch_value: SKDUint64,
    loop_unrolls: SKDLength,
    jumped_arms: SKDUint8,
    unreachable: SKDBool,
    loop_breaks: SKDBool,
    latched: SKDBool,
}

@(default_calling_convention = "c")
foreign lib {
    skd_ir_instancer_init :: proc(instancer: ^SKDIRInstancer, builder: ^SKDIRBuilder, allocator: ^SKDAllocator, evaluator: ^SKDEval) ---
    skd_ir_instancer_fini :: proc(instancer: ^SKDIRInstancer) ---
    skd_ir_instancer_instantiate :: proc(instancer: ^SKDIRInstancer, stack: ^SKDStack) -> SKDBool ---
    skd_ir_instancer_request :: proc(instancer: ^SKDIRInstancer, stack: ^SKDStack, template_id: SKDUint32, type: ^SKDType, at: SKDLocation, id: ^SKDUint32) -> SKDBool ---
}
