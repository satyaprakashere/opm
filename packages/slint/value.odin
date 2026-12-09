package slint

import "core:c"
import "core:strings"

// Idiomatic Odin representation of a Slint runtime value.
Value :: union {
	bool,
	f64,
	string,
	Color,
	StructValue,
	[]Value,
	VecModel,
}

Color :: SlintColor

StructField :: struct {
	name:  string,
	value: Value,
}

StructValue :: struct {
	fields: []StructField,
}

value_void :: proc() -> Value {
	return nil
}

// Clones a `SlintStringSlice` into an Odin-allocated `string` and frees the Rust buffer.
@(private)
consume_rust_string :: proc(rust_slice: SlintStringSlice, allocator := context.allocator) -> string {
	defer slint_string_free(rust_slice)
	if rust_slice.data_pointer == nil || rust_slice.byte_length == 0 {
		return ""
	}
	raw_bytes := ([^]u8)(rust_slice.data_pointer)[:rust_slice.byte_length]
	return strings.clone(string(raw_bytes), allocator)
}

// Borrows an Odin `string` as a `SlintStringSlice` without allocating.
@(private)
borrow_odin_string :: proc(text: string) -> SlintStringSlice {
	return SlintStringSlice{
		data_pointer = raw_data(text),
		byte_length  = c.size_t(len(text)),
		capacity     = 0,
	}
}

// Converts an FFI `SlintValue` (owned by Rust) into an Odin `Value`, cloning nested strings/arrays.
value_from_c :: proc(c_val: SlintValue, allocator := context.allocator) -> Value {
	switch c_val.kind {
	case .Void:
		return nil
	case .Bool:
		return c_val.bool_value
	case .Number:
		return c_val.number_value
	case .String:
		if c_val.string_value.data_pointer == nil || c_val.string_value.byte_length == 0 {
			return ""
		}
		raw_bytes := ([^]u8)(c_val.string_value.data_pointer)[:c_val.string_value.byte_length]
		return strings.clone(string(raw_bytes), allocator)
	case .Color:
		return c_val.color_value
	case .Struct:
		count := int(c_val.struct_field_count)
		fields := make([]StructField, count, allocator)
		if c_val.struct_fields != nil && count > 0 {
			raw_fields := ([^]SlintStructField)(c_val.struct_fields)[:count]
			for index in 0 ..< count {
				raw_name := raw_fields[index].field_name
				name_str := ""
				if raw_name.data_pointer != nil && raw_name.byte_length > 0 {
					name_str = strings.clone(string(([^]u8)(raw_name.data_pointer)[:raw_name.byte_length]), allocator)
				}
				fields[index] = StructField{
					name  = name_str,
					value = value_from_c(raw_fields[index].field_value, allocator),
				}
			}
		}
		return StructValue{fields = fields}
	case .Array:
		count := int(c_val.array_item_count)
		items := make([]Value, count, allocator)
		if c_val.array_items != nil && count > 0 {
			raw_items := ([^]SlintValue)(c_val.array_items)[:count]
			for index in 0 ..< count {
				items[index] = value_from_c(raw_items[index], allocator)
			}
		}
		return items
	case .Model:
		return VecModel{handle = c_val.model_handle}
	}
	return nil
}

// Converts an Odin `Value` into a borrowed `SlintValue` (temporary allocations use `temp_allocator`).
value_to_c :: proc(val: Value, allocator := context.temp_allocator) -> SlintValue {
	result := SlintValue{kind = .Void}
	switch v in val {
	case bool:
		result.kind = .Bool
		result.bool_value = v
	case f64:
		result.kind = .Number
		result.number_value = v
	case string:
		result.kind = .String
		result.string_value = borrow_odin_string(v)
	case Color:
		result.kind = .Color
		result.color_value = v
	case StructValue:
		result.kind = .Struct
		if len(v.fields) > 0 {
			c_fields := make([]SlintStructField, len(v.fields), allocator)
			for field, index in v.fields {
				c_fields[index] = SlintStructField{
					field_name  = borrow_odin_string(field.name),
					field_value = value_to_c(field.value, allocator),
				}
			}
			result.struct_fields = raw_data(c_fields)
			result.struct_field_count = c.size_t(len(c_fields))
		}
	case []Value:
		result.kind = .Array
		if len(v) > 0 {
			c_items := make([]SlintValue, len(v), allocator)
			for item, index in v {
				c_items[index] = value_to_c(item, allocator)
			}
			result.array_items = raw_data(c_items)
			result.array_item_count = c.size_t(len(c_items))
		}
	case VecModel:
		result.kind = .Model
		result.model_handle = v.handle
	}
	return result
}

// Returns the last error message recorded on the current thread.
last_error :: proc(allocator := context.allocator) -> string {
	return consume_rust_string(slint_last_error_message(), allocator)
}
