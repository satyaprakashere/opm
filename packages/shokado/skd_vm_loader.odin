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

SKDVMOptions :: struct {
    memory: SKDLength,
    checked: SKDBool,
    locate: SKDIRLocate,
}

SKDVMLoader :: struct {
    ctx: ^SKDContext,
    arena: SKDArena,
    vm: SKDVM,
    locate: SKDIRLocate,
    memory: SKDLength,
    checked: SKDBool,
    image_end: SKDUint64,
    line_starts: ^SKDUint32,
    line_locations: ^SKDLocation,
}

@(default_calling_convention = "c")
foreign lib {
    skd_vm_default_options :: proc() -> SKDVMOptions ---
    skd_vm_loader_init :: proc(options: ^SKDVMOptions, loader: ^SKDVMLoader, ctx: ^SKDContext) ---
    skd_vm_loader_fini :: proc(loader: ^SKDVMLoader) ---
    skd_vm_loader_compile :: proc(loader: ^SKDVMLoader, module: ^SKDIRModule, externs: SKDWords, entries: ^SKDWords, from: SKDLocation) -> SKDStatus ---
    skd_vm_loader_call :: proc(loader: ^SKDVMLoader, entry: SKDUint32, type: ^SKDType, args: ^SKDConst, result: ^SKDConst, steps: SKDUint64, from: SKDLocation) -> SKDStatus ---
}
