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

SKDLinkSource :: struct {
    module: ^SKDIRModule,
    prefix: SKDString,
    ids: [4]^SKDUint32,
    file_ids: ^SKDUint32,
    n_aliases: SKDLength,
}

SKDLinker :: struct {
    ctx: ^SKDContext,
    status: SKDStatus,
    builder: ^SKDIRBuilder,
    output: ^SKDIRModule,
    allocator: ^SKDAllocator,
    types: SKDTypeCloner,
    different: ^SKDType,
    sources: ^SKDLinkSource,
    sources_by_module: SKDTable,
    globals: SKDTable,
    given: SKDSet(SKDString),
    undefined: SKDTable,
    imports: SKDSet(SKDString),
    files: SKDSet(SKDIRFile),
    storage: ^SKDIRFile,
    instancer: SKDIRInstancer,
}

SKDLinkOptions :: struct {
    modules: SKDIRModules,
    eval: SKDEvalOptions,
}

@(default_calling_convention = "c")
foreign lib {
    skd_link_default_options :: proc() -> SKDLinkOptions ---
    skd_linker_init :: proc(linker: ^SKDLinker, builder: ^SKDIRBuilder, allocator: ^SKDAllocator, evaluator: ^SKDEval) ---
    skd_linker_fini :: proc(linker: ^SKDLinker) ---
    skd_linker_add :: proc(linker: ^SKDLinker, module: ^SKDIRModule) -> SKDStatus ---
    skd_linker_instantiate :: proc(linker: ^SKDLinker) -> SKDStatus ---
    skd_linker_instance :: proc(linker: ^SKDLinker, module: ^SKDIRModule, generic: SKDUint32, type: ^SKDType, at: SKDLocation, id: ^SKDUint32) -> SKDStatus ---
    skd_linker_function :: proc(linker: ^SKDLinker, module: ^SKDIRModule, function: SKDUint32, id: ^SKDUint32) -> SKDBool ---
    skd_link :: proc(options: ^SKDLinkOptions, output: ^SKDIRModule, ctx: ^SKDContext) -> SKDStatus ---
}
