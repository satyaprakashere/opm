package slint

import "core:c"

when ODIN_OS == .Windows {
	when #exists("lib/slint_odin_bridge.lib") {
		foreign import slint_bridge {
			"lib/slint_odin_bridge.lib",
			"system:kernel32.lib",
			"system:user32.lib",
			"system:gdi32.lib",
			"system:shell32.lib",
			"system:ole32.lib",
			"system:advapi32.lib",
			"system:ws2_32.lib",
			"system:userenv.lib",
			"system:ntdll.lib",
			"system:bcrypt.lib",
		}
	} else {
		foreign import slint_bridge "system:slint_odin_bridge"
	}
} else when ODIN_OS == .Darwin {
	when #exists("lib/libslint_odin_bridge.a") {
		foreign import slint_bridge {
			"lib/libslint_odin_bridge.a",
			"system:Cocoa.framework",
			"system:OpenGL.framework",
			"system:Carbon.framework",
			"system:Metal.framework",
			"system:QuartzCore.framework",
			"system:CoreFoundation.framework",
			"system:CoreGraphics.framework",
			"system:CoreText.framework",
			"system:CoreVideo.framework",
			"system:IOKit.framework",
			"system:Security.framework",
			"system:c++",
			"system:System",
		}
	} else {
		foreign import slint_bridge "system:slint_odin_bridge"
	}
} else {
	when #exists("lib/libslint_odin_bridge.a") {
		foreign import slint_bridge {
			"lib/libslint_odin_bridge.a",
			"system:pthread",
			"system:dl",
			"system:m",
			"system:stdc++",
		}
	} else {
		foreign import slint_bridge "system:slint_odin_bridge"
	}
}

SlintCompilerHandle     :: struct {}
SlintDefinitionHandle   :: struct {}
SlintInstanceHandle     :: struct {}
SlintWeakInstanceHandle :: struct {}
SlintVecModelHandle     :: struct {}

SlintStringSlice :: struct {
	data_pointer: [^]u8,
	byte_length:  c.size_t,
	capacity:     c.size_t,
}

SlintDiagnosticLevel :: enum c.int32_t {
	Error   = 0,
	Warning = 1,
	Note    = 2,
}

SlintDiagnostic :: struct {
	level:         SlintDiagnosticLevel,
	message:       SlintStringSlice,
	source_file:   SlintStringSlice,
	line_number:   u32,
	column_number: u32,
}

SlintDiagnosticList :: struct {
	items:    [^]SlintDiagnostic,
	count:    c.size_t,
	capacity: c.size_t,
}

SlintColor :: struct {
	red:   u8,
	green: u8,
	blue:  u8,
	alpha: u8,
}

SlintValueKind :: enum c.int32_t {
	Void   = 0,
	Bool   = 1,
	Number = 2,
	String = 3,
	Color  = 4,
	Struct = 5,
	Array  = 6,
	Model  = 7,
}

SlintStructField :: struct {
	field_name:  SlintStringSlice,
	field_value: SlintValue,
}

SlintValue :: struct {
	kind:                  SlintValueKind,
	bool_value:            bool,
	number_value:          f64,
	string_value:          SlintStringSlice,
	color_value:           SlintColor,
	struct_fields:         [^]SlintStructField,
	struct_field_count:    c.size_t,
	struct_field_capacity: c.size_t,
	array_items:           [^]SlintValue,
	array_item_count:      c.size_t,
	array_item_capacity:   c.size_t,
	model_handle:          ^SlintVecModelHandle,
}

SlintCallbackProc       :: #type proc "c" (arguments: [^]SlintValue, argument_count: c.size_t, user_data: rawptr, out_return_value: ^SlintValue)
SlintUserDataDestructor :: #type proc "c" (user_data: rawptr)
SlintEventLoopCallback  :: #type proc "c" (user_data: rawptr)

@(default_calling_convention = "c")
foreign slint_bridge {
	// Error handling
	slint_last_error_message :: proc() -> SlintStringSlice ---
	slint_clear_last_error   :: proc() ---

	// String & diagnostic memory management
	slint_string_free      :: proc(slice_to_free: SlintStringSlice) ---
	slint_diagnostics_free :: proc(diagnostic_list: SlintDiagnosticList) ---

	// Value construction & destruction
	slint_value_free       :: proc(value_to_free: SlintValue) ---
	slint_value_new_bool   :: proc(value: bool) -> SlintValue ---
	slint_value_new_number :: proc(value: f64) -> SlintValue ---
	slint_value_new_string :: proc(data_pointer: [^]u8, byte_length: c.size_t) -> SlintValue ---
	slint_value_new_color  :: proc(red: u8, green: u8, blue: u8, alpha: u8) -> SlintValue ---

	// Compiler & Definition
	slint_compiler_new               :: proc() -> ^SlintCompilerHandle ---
	slint_compiler_free              :: proc(compiler_handle: ^SlintCompilerHandle) ---
	slint_compiler_add_include_path  :: proc(compiler_handle: ^SlintCompilerHandle, path_pointer: [^]u8, path_length: c.size_t) -> bool ---
	slint_compiler_set_style         :: proc(compiler_handle: ^SlintCompilerHandle, style_pointer: [^]u8, style_length: c.size_t) -> bool ---
	slint_compiler_build_from_path   :: proc(compiler_handle: ^SlintCompilerHandle, path_pointer: [^]u8, path_length: c.size_t) -> ^SlintDefinitionHandle ---
	slint_compiler_build_from_source :: proc(compiler_handle: ^SlintCompilerHandle, source_pointer: [^]u8, source_length: c.size_t, path_pointer: [^]u8, path_length: c.size_t) -> ^SlintDefinitionHandle ---
	slint_compiler_diagnostics       :: proc(compiler_handle: ^SlintCompilerHandle) -> SlintDiagnosticList ---
	slint_definition_free            :: proc(definition_handle: ^SlintDefinitionHandle) ---
	slint_definition_name            :: proc(definition_handle: ^SlintDefinitionHandle) -> SlintStringSlice ---

	// ComponentInstance & Weak handle
	slint_definition_create            :: proc(definition_handle: ^SlintDefinitionHandle) -> ^SlintInstanceHandle ---
	slint_instance_free                :: proc(instance_handle: ^SlintInstanceHandle) ---
	slint_instance_show                :: proc(instance_handle: ^SlintInstanceHandle) -> bool ---
	slint_instance_hide                :: proc(instance_handle: ^SlintInstanceHandle) -> bool ---
	slint_instance_run                 :: proc(instance_handle: ^SlintInstanceHandle) -> bool ---
	slint_instance_weak                :: proc(instance_handle: ^SlintInstanceHandle) -> ^SlintWeakInstanceHandle ---
	slint_weak_free                    :: proc(weak_handle: ^SlintWeakInstanceHandle) ---
	slint_weak_upgrade                 :: proc(weak_handle: ^SlintWeakInstanceHandle) -> ^SlintInstanceHandle ---
	slint_instance_get_property        :: proc(instance_handle: ^SlintInstanceHandle, name_pointer: [^]u8, name_length: c.size_t, out_value: ^SlintValue) -> bool ---
	slint_instance_set_property        :: proc(instance_handle: ^SlintInstanceHandle, name_pointer: [^]u8, name_length: c.size_t, value_pointer: ^SlintValue) -> bool ---
	slint_instance_get_global_property :: proc(instance_handle: ^SlintInstanceHandle, global_pointer: [^]u8, global_length: c.size_t, name_pointer: [^]u8, name_length: c.size_t, out_value: ^SlintValue) -> bool ---
	slint_instance_set_global_property :: proc(instance_handle: ^SlintInstanceHandle, global_pointer: [^]u8, global_length: c.size_t, name_pointer: [^]u8, name_length: c.size_t, value_pointer: ^SlintValue) -> bool ---
	slint_instance_invoke_callback     :: proc(instance_handle: ^SlintInstanceHandle, name_pointer: [^]u8, name_length: c.size_t, arguments: [^]SlintValue, argument_count: c.size_t, out_return_value: ^SlintValue) -> bool ---
	slint_instance_set_callback        :: proc(instance_handle: ^SlintInstanceHandle, name_pointer: [^]u8, name_length: c.size_t, callback_proc: SlintCallbackProc, user_data: rawptr, user_data_destructor: SlintUserDataDestructor) -> bool ---
	slint_instance_set_global_callback :: proc(instance_handle: ^SlintInstanceHandle, global_pointer: [^]u8, global_length: c.size_t, name_pointer: [^]u8, name_length: c.size_t, callback_proc: SlintCallbackProc, user_data: rawptr, user_data_destructor: SlintUserDataDestructor) -> bool ---

	// VecModel
	slint_vec_model_new          :: proc() -> ^SlintVecModelHandle ---
	slint_vec_model_free         :: proc(model_handle: ^SlintVecModelHandle) ---
	slint_vec_model_push         :: proc(model_handle: ^SlintVecModelHandle, value_pointer: ^SlintValue) -> bool ---
	slint_vec_model_set_row_data :: proc(model_handle: ^SlintVecModelHandle, row_index: c.size_t, value_pointer: ^SlintValue) -> bool ---
	slint_vec_model_remove       :: proc(model_handle: ^SlintVecModelHandle, row_index: c.size_t) -> bool ---
	slint_vec_model_row_count    :: proc(model_handle: ^SlintVecModelHandle) -> c.size_t ---
	slint_vec_model_row_data     :: proc(model_handle: ^SlintVecModelHandle, row_index: c.size_t, out_value: ^SlintValue) -> bool ---
	slint_vec_model_as_value     :: proc(model_handle: ^SlintVecModelHandle) -> SlintValue ---

	// Event loop
	slint_run_event_loop         :: proc() -> bool ---
	slint_quit_event_loop        :: proc() -> bool ---
	slint_invoke_from_event_loop :: proc(callback_proc: SlintEventLoopCallback, user_data: rawptr) -> bool ---
}
