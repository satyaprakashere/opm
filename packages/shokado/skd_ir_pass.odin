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

SKDIRPassWalk :: #type proc "c" (arg0: ^SKDIRPass)

SKDIRPassVisit :: #type proc "c" (arg0: ^SKDIRPass, arg1: ^SKDIRBlock)

SKDIRSite :: struct {
    block: ^SKDIRBlock,
    index: SKDLength,
    uses: SKDUint32,
}

SKDIRPass :: struct {
    module: ^SKDIRModule,
    ctx: ^SKDContext,
    function: ^SKDIRFunction,
    function_id: SKDLength,
    scratch: ^SKDArena,
    replace: ^SKDIROperand,
    values: SKDLength,
    changed: SKDLength,
    drop_undefs: SKDBool,
    concrete: SKDBool,
    editor: SKDIREditor,
    loop: ^SKDIRInst,
    exits: SKDIRInsts,
    stack: SKDStack,
    effects: ^SKDUint16,
    order: ^SKDUint32,
    wants: ^SKDUint64,
    sites: ^SKDIRSite,
}

@(default_calling_convention = "c")
foreign lib {
    skd_ir_pass_init :: proc(pass: ^SKDIRPass, module: ^SKDIRModule, ctx: ^SKDContext) ---
    skd_ir_pass_fini :: proc(pass: ^SKDIRPass) ---
    skd_ir_pass_run_function :: proc(pass: ^SKDIRPass, function: ^SKDIRFunction, walk: SKDIRPassWalk) ---
    skd_ir_pass_run :: proc(pass: ^SKDIRPass, walk: SKDIRPassWalk) ---
    skd_ir_pass_each_block :: proc(pass: ^SKDIRPass, block: ^SKDIRBlock, visit: SKDIRPassVisit) ---
    skd_ir_pass_each :: proc(pass: ^SKDIRPass, visit: proc "c" (pass: ^SKDIRPass, block: ^SKDIRBlock, index: SKDLength)) ---
    skd_ir_pass_new_inst :: proc(pass: ^SKDIRPass, opcode: SKDUint32, flags: SKDUint32, result: SKDIRValue, operands: ^SKDIROperand, count: SKDUint32, location: SKDLocation) -> SKDIRSlot ---
    skd_ir_pass_new_value :: proc(pass: ^SKDIRPass, opcode: SKDUint32, type: ^SKDType, operands: ^SKDIROperand, count: SKDUint32, location: SKDLocation) -> SKDIRSlot ---
    skd_ir_pass_new_arm :: proc(pass: ^SKDIRPass, fast: SKDUint8, slots: ^SKDIRSlot, count: SKDLength) -> SKDUint32 ---
    skd_ir_pass_replace :: proc(pass: ^SKDIRPass, value: SKDIRValue, with: SKDIROperand) ---
    skd_ir_pass_remove :: proc(pass: ^SKDIRPass, inst: ^SKDIRInst, with: SKDIROperand) ---
    skd_ir_pass_rewrite :: proc(pass: ^SKDIRPass, slot: ^SKDIRSlot) ---
    skd_ir_pass_detach :: proc(pass: ^SKDIRPass, block: ^SKDIRBlock) ---
    skd_ir_pass_cut :: proc(pass: ^SKDIRPass, block: ^SKDIRBlock, at: SKDLength) ---
    skd_ir_pass_store :: proc(pass: ^SKDIRPass, block: ^SKDIRBlock, out: ^SKDIRSlot, changed: SKDBool) ---
    skd_ir_pass_prune_incoming :: proc(pass: ^SKDIRPass, branch: ^SKDIRInst, phis: ^SKDIRSlot, count: SKDLength) ---
    skd_ir_pass_effects :: proc(pass: ^SKDIRPass) -> SKDUint16 ---
    skd_ir_pass_sites :: proc(pass: ^SKDIRPass) -> ^SKDIRSite ---
    skd_ir_pass_effect_of :: proc(effects: ^SKDUint16, inst: ^SKDIRInst) -> SKDUint16 ---
    skd_ir_pass_generic :: proc(pass: ^SKDIRPass, inst: ^SKDIRInst) -> SKDBool ---
    skd_ir_pass_add_params :: proc(pass: ^SKDIRPass, types: ^^SKDType, count: SKDLength) -> SKDIRValue ---
    skd_ir_pass_results :: proc(pass: ^SKDIRPass, inst: ^SKDIRInst) -> SKDUint32 ---
    skd_ir_pass_lone :: proc(block: ^SKDIRBlock, opcode: SKDIROpcode) -> SKDBool ---
    skd_ir_pass_apply :: proc(pass: ^SKDIRPass, module: ^SKDIRModule, ctx: ^SKDContext, walk: SKDIRPassWalk, wants: ^SKDUint64, concrete: SKDBool) -> SKDLength ---
}
