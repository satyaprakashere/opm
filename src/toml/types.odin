package toml

import "core:mem"
import "core:strings"

Table :: struct {
	entries: map[string]Value,
}

Array :: struct {
	elements: [dynamic]Value,
}

Value :: union {
	string,
	i64,
	f64,
	bool,
	^Array,
	^Table,
}

make_table :: proc(allocator := context.allocator) -> ^Table {
	tbl := new(Table, allocator)
	tbl.entries = make(map[string]Value, allocator)
	return tbl
}

make_array :: proc(allocator := context.allocator) -> ^Array {
	arr := new(Array, allocator)
	arr.elements = make([dynamic]Value, allocator)
	return arr
}

destroy_value :: proc(v: Value, allocator := context.allocator) {
	switch val in v {
	case string:
		delete(val, allocator)
	case i64, f64, bool:
		// No-op
	case ^Array:
		destroy_array(val, allocator)
	case ^Table:
		destroy_table(val, allocator)
	}
}

destroy_array :: proc(arr: ^Array, allocator := context.allocator) {
	if arr == nil do return
	for item in arr.elements {
		destroy_value(item, allocator)
	}
	delete(arr.elements)
	free(arr, allocator)
}

destroy_table :: proc(tbl: ^Table, allocator := context.allocator) {
	if tbl == nil do return
	for k, v in tbl.entries {
		delete(k, allocator)
		destroy_value(v, allocator)
	}
	delete(tbl.entries)
	free(tbl, allocator)
}

get_string :: proc(tbl: ^Table, key: string) -> (string, bool) {
	if tbl == nil do return "", false
	val, ok := tbl.entries[key]
	if !ok do return "", false
	if s, is_str := val.(string); is_str {
		return s, true
	}
	return "", false
}

get_int :: proc(tbl: ^Table, key: string) -> (i64, bool) {
	if tbl == nil do return 0, false
	val, ok := tbl.entries[key]
	if !ok do return 0, false
	if i, is_int := val.(i64); is_int {
		return i, true
	}
	return 0, false
}

get_bool :: proc(tbl: ^Table, key: string) -> (bool, bool) {
	if tbl == nil do return false, false
	val, ok := tbl.entries[key]
	if !ok do return false, false
	if b, is_b := val.(bool); is_b {
		return b, true
	}
	return false, false
}

get_table :: proc(tbl: ^Table, key: string) -> (^Table, bool) {
	if tbl == nil do return nil, false
	val, ok := tbl.entries[key]
	if !ok do return nil, false
	if t, is_tbl := val.(^Table); is_tbl {
		return t, true
	}
	return nil, false
}

get_array :: proc(tbl: ^Table, key: string) -> (^Array, bool) {
	if tbl == nil do return nil, false
	val, ok := tbl.entries[key]
	if !ok do return nil, false
	if a, is_arr := val.(^Array); is_arr {
		return a, true
	}
	return nil, false
}
