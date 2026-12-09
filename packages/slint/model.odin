package slint

import "core:c"

VecModel :: struct {
	handle: ^SlintVecModelHandle,
}

vec_model_create :: proc() -> VecModel {
	return VecModel{handle = slint_vec_model_new()}
}

vec_model_destroy :: proc(model: VecModel) {
	slint_vec_model_free(model.handle)
}

vec_model_push :: proc(model: VecModel, val: Value) -> bool {
	c_val := value_to_c(val, context.temp_allocator)
	return slint_vec_model_push(model.handle, &c_val)
}

vec_model_set :: proc(model: VecModel, row_index: int, val: Value) -> bool {
	c_val := value_to_c(val, context.temp_allocator)
	return slint_vec_model_set_row_data(model.handle, c.size_t(row_index), &c_val)
}

vec_model_remove :: proc(model: VecModel, row_index: int) -> bool {
	return slint_vec_model_remove(model.handle, c.size_t(row_index))
}

vec_model_count :: proc(model: VecModel) -> int {
	return int(slint_vec_model_row_count(model.handle))
}

vec_model_get :: proc(model: VecModel, row_index: int, allocator := context.allocator) -> (Value, bool) {
	c_val: SlintValue
	if !slint_vec_model_row_data(model.handle, c.size_t(row_index), &c_val) {
		return nil, false
	}
	defer slint_value_free(c_val)
	return value_from_c(c_val, allocator), true
}
