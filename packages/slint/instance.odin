package slint

import "base:runtime"
import "core:c"

Instance     :: distinct ^SlintInstanceHandle
WeakInstance :: distinct ^SlintWeakInstanceHandle

CallbackProc :: #type proc(args: []Value, user_data: rawptr) -> Value

@(private)
CallbackClosure :: struct {
	procedure: CallbackProc,
	user_data: rawptr,
	odin_ctx:  runtime.Context,
}

@(private)
callback_trampoline :: proc "c" (
	arguments: [^]SlintValue,
	argument_count: c.size_t,
	raw_closure: rawptr,
	out_return_value: ^SlintValue,
) {
	if raw_closure == nil do return
	closure := cast(^CallbackClosure)raw_closure
	context = closure.odin_ctx

	count := int(argument_count)
	odin_args := make([]Value, count, context.temp_allocator)
	if arguments != nil && count > 0 {
		raw_args := arguments[:count]
		for index in 0 ..< count {
			odin_args[index] = value_from_c(raw_args[index], context.temp_allocator)
		}
	}

	ret_val := closure.procedure(odin_args, closure.user_data)
	if out_return_value != nil {
		// Note: If returning a string/struct/array from Odin callback, allocate via Rust helpers or copy.
		if s, is_str := ret_val.(string); is_str {
			out_return_value^ = slint_value_new_string(raw_data(s), c.size_t(len(s)))
		} else if b, is_bool := ret_val.(bool); is_bool {
			out_return_value^ = slint_value_new_bool(b)
		} else if n, is_num := ret_val.(f64); is_num {
			out_return_value^ = slint_value_new_number(n)
		} else if col, is_col := ret_val.(Color); is_col {
			out_return_value^ = slint_value_new_color(col.red, col.green, col.blue, col.alpha)
		} else {
			out_return_value^ = SlintValue{kind = .Void}
		}
	}
	free_all(context.temp_allocator)
}

@(private)
callback_closure_destructor :: proc "c" (raw_closure: rawptr) {
	if raw_closure == nil do return
	closure := cast(^CallbackClosure)raw_closure
	context = closure.odin_ctx
	free(closure)
}

instance_destroy :: proc(instance: Instance) {
	slint_instance_free((^SlintInstanceHandle)(instance))
}

instance_show :: proc(instance: Instance) -> bool {
	return slint_instance_show((^SlintInstanceHandle)(instance))
}

instance_hide :: proc(instance: Instance) -> bool {
	return slint_instance_hide((^SlintInstanceHandle)(instance))
}

instance_run :: proc(instance: Instance) -> bool {
	return slint_instance_run((^SlintInstanceHandle)(instance))
}

instance_as_weak :: proc(instance: Instance) -> WeakInstance {
	return WeakInstance(slint_instance_weak((^SlintInstanceHandle)(instance)))
}

weak_destroy :: proc(weak: WeakInstance) {
	slint_weak_free((^SlintWeakInstanceHandle)(weak))
}

weak_upgrade :: proc(weak: WeakInstance) -> (Instance, bool) {
	handle := slint_weak_upgrade((^SlintWeakInstanceHandle)(weak))
	return Instance(handle), handle != nil
}

instance_get_property :: proc(instance: Instance, property_name: string, allocator := context.allocator) -> (Value, bool) {
	c_val: SlintValue
	ok := slint_instance_get_property(
		(^SlintInstanceHandle)(instance),
		raw_data(property_name),
		c.size_t(len(property_name)),
		&c_val,
	)
	if !ok do return nil, false
	defer slint_value_free(c_val)
	return value_from_c(c_val, allocator), true
}

instance_set_property :: proc(instance: Instance, property_name: string, val: Value) -> bool {
	c_val := value_to_c(val, context.temp_allocator)
	return slint_instance_set_property(
		(^SlintInstanceHandle)(instance),
		raw_data(property_name),
		c.size_t(len(property_name)),
		&c_val,
	)
}

instance_get_global_property :: proc(instance: Instance, global_name: string, property_name: string, allocator := context.allocator) -> (Value, bool) {
	c_val: SlintValue
	ok := slint_instance_get_global_property(
		(^SlintInstanceHandle)(instance),
		raw_data(global_name),
		c.size_t(len(global_name)),
		raw_data(property_name),
		c.size_t(len(property_name)),
		&c_val,
	)
	if !ok do return nil, false
	defer slint_value_free(c_val)
	return value_from_c(c_val, allocator), true
}

instance_set_global_property :: proc(instance: Instance, global_name: string, property_name: string, val: Value) -> bool {
	c_val := value_to_c(val, context.temp_allocator)
	return slint_instance_set_global_property(
		(^SlintInstanceHandle)(instance),
		raw_data(global_name),
		c.size_t(len(global_name)),
		raw_data(property_name),
		c.size_t(len(property_name)),
		&c_val,
	)
}

instance_set_callback :: proc(instance: Instance, callback_name: string, procedure: CallbackProc, user_data: rawptr = nil) -> bool {
	closure := new(CallbackClosure)
	closure^ = CallbackClosure{
		procedure = procedure,
		user_data = user_data,
		odin_ctx  = context,
	}
	ok := slint_instance_set_callback(
		(^SlintInstanceHandle)(instance),
		raw_data(callback_name),
		c.size_t(len(callback_name)),
		callback_trampoline,
		closure,
		callback_closure_destructor,
	)
	if !ok {
		free(closure)
	}
	return ok
}

instance_set_global_callback :: proc(instance: Instance, global_name: string, callback_name: string, procedure: CallbackProc, user_data: rawptr = nil) -> bool {
	closure := new(CallbackClosure)
	closure^ = CallbackClosure{
		procedure = procedure,
		user_data = user_data,
		odin_ctx  = context,
	}
	ok := slint_instance_set_global_callback(
		(^SlintInstanceHandle)(instance),
		raw_data(global_name),
		c.size_t(len(global_name)),
		raw_data(callback_name),
		c.size_t(len(callback_name)),
		callback_trampoline,
		closure,
		callback_closure_destructor,
	)
	if !ok {
		free(closure)
	}
	return ok
}

instance_invoke_callback :: proc(instance: Instance, callback_name: string, args: []Value = nil, allocator := context.allocator) -> (Value, bool) {
	c_args: []SlintValue
	if len(args) > 0 {
		c_args = make([]SlintValue, len(args), context.temp_allocator)
		for arg, index in args {
			c_args[index] = value_to_c(arg, context.temp_allocator)
		}
	}
	c_ret: SlintValue
	ok := slint_instance_invoke_callback(
		(^SlintInstanceHandle)(instance),
		raw_data(callback_name),
		c.size_t(len(callback_name)),
		raw_data(c_args),
		c.size_t(len(c_args)),
		&c_ret,
	)
	if !ok do return nil, false
	defer slint_value_free(c_ret)
	return value_from_c(c_ret, allocator), true
}

// Typed convenience helpers
instance_set_f64 :: proc(instance: Instance, name: string, val: f64) -> bool {
	return instance_set_property(instance, name, val)
}

instance_get_f64 :: proc(instance: Instance, name: string) -> (f64, bool) {
	val, ok := instance_get_property(instance, name)
	if !ok do return 0, false
	num, is_num := val.(f64)
	return num, is_num
}

instance_set_bool :: proc(instance: Instance, name: string, val: bool) -> bool {
	return instance_set_property(instance, name, val)
}

instance_get_bool :: proc(instance: Instance, name: string) -> (bool, bool) {
	val, ok := instance_get_property(instance, name)
	if !ok do return false, false
	b, is_bool := val.(bool)
	return b, is_bool
}

instance_set_string :: proc(instance: Instance, name: string, val: string) -> bool {
	return instance_set_property(instance, name, val)
}

instance_get_string :: proc(instance: Instance, name: string, allocator := context.allocator) -> (string, bool) {
	val, ok := instance_get_property(instance, name, allocator)
	if !ok do return "", false
	s, is_str := val.(string)
	return s, is_str
}
