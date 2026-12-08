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

SKDEvalOptions :: struct {
    steps: SKDUint64,
    vm: SKDVMOptions,
}

SKDEval :: struct {
    ctx: ^SKDContext,
    piece: SKDIRModule,
    loader: SKDVMLoader,
    addresses: ^SKDUint32,
    steps: SKDUint64,
    undefined_function: SKDUint32,
}

SKDIRInstantiateOptions :: struct {
    features: SKDIRFeatures,
    eval: SKDEvalOptions,
}

@(default_calling_convention = "c")
foreign lib {
    skd_eval_default_options :: proc() -> SKDEvalOptions ---
    skd_ir_instantiate_default_options :: proc() -> SKDIRInstantiateOptions ---
    skd_ir_instantiate :: proc(options: ^SKDIRInstantiateOptions, module: ^SKDIRModule, ctx: ^SKDContext) -> SKDStatus ---
    skd_eval_init :: proc(options: ^SKDEvalOptions, evaluator: ^SKDEval, ctx: ^SKDContext) ---
    skd_eval_fini :: proc(evaluator: ^SKDEval) ---
    skd_eval_acquire :: proc(evaluator: ^SKDEval) ---
    skd_eval_release :: proc(evaluator: ^SKDEval) ---
    skd_eval_call :: proc(evaluator: ^SKDEval, module: ^SKDIRModule, function: SKDUint32, args: ^SKDConst, result: ^SKDConst, from: SKDLocation) -> SKDStatus ---
}
