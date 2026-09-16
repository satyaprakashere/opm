package toml

import "core:fmt"
import "core:strings"

write_table :: proc(b: ^strings.Builder, tbl: ^Table, prefix := "") {
	if tbl == nil do return

	// First pass: primitives, strings, basic arrays, inline tables
	for k, v in tbl.entries {
		#partial switch val in v {
		case ^Table:
			// Handled in sub-tables
		case ^Array:
			if len(val.elements) > 0 {
				if _, is_tbl := val.elements[0].(^Table); is_tbl {
					// Handled as array of tables later
					continue
				}
			}
			write_key_value(b, k, val)
		case:
			write_key_value(b, k, val)
		}
	}

	// Second pass: sub-tables
	for k, v in tbl.entries {
		if sub_tbl, is_tbl := v.(^Table); is_tbl {
			full_name := prefix == "" ? k : fmt.tprintf("%s.%s", prefix, k)
			fmt.sbprintf(b, "\n[%s]\n", full_name)
			write_table(b, sub_tbl, full_name)
		}
	}

	// Third pass: array of tables
	for k, v in tbl.entries {
		if arr, is_arr := v.(^Array); is_arr {
			if len(arr.elements) > 0 {
				if _, is_tbl := arr.elements[0].(^Table); is_tbl {
					full_name := prefix == "" ? k : fmt.tprintf("%s.%s", prefix, k)
					for item in arr.elements {
						if item_tbl, item_is_tbl := item.(^Table); item_is_tbl {
							fmt.sbprintf(b, "\n[[%s]]\n", full_name)
							write_table(b, item_tbl, full_name)
						}
					}
				}
			}
		}
	}
}

write_key_value :: proc(b: ^strings.Builder, key: string, val: Value) {
	fmt.sbprintf(b, "%s = ", key)
	write_value(b, val)
	strings.write_string(b, "\n")
}

write_value :: proc(b: ^strings.Builder, val: Value) {
	switch v in val {
	case string:
		fmt.sbprintf(b, "\"%s\"", escape_string(v))
	case i64:
		fmt.sbprintf(b, "%d", v)
	case f64:
		fmt.sbprintf(b, "%f", v)
	case bool:
		strings.write_string(b, v ? "true" : "false")
	case ^Array:
		strings.write_string(b, "[")
		for item, i in v.elements {
			if i > 0 do strings.write_string(b, ", ")
			write_value(b, item)
		}
		strings.write_string(b, "]")
	case ^Table:
		// Inline table
		strings.write_string(b, "{ ")
		first := true
		for k, item in v.entries {
			if !first do strings.write_string(b, ", ")
			first = false
			fmt.sbprintf(b, "%s = ", k)
			write_value(b, item)
		}
		strings.write_string(b, " }")
	}
}

@(private="file")
escape_string :: proc(s: string) -> string {
	b := strings.builder_make(context.temp_allocator)
	for r in s {
		switch r {
		case '"':  strings.write_string(&b, "\\\"")
		case '\\': strings.write_string(&b, "\\\\")
		case '\n': strings.write_string(&b, "\\n")
		case '\t': strings.write_string(&b, "\\t")
		case '\r': strings.write_string(&b, "\\r")
		case:      strings.write_rune(&b, r)
		}
	}
	return strings.to_string(b)
}
