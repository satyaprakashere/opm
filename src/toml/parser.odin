package toml

import "core:fmt"
import "core:mem"
import "core:strconv"
import "core:strings"

Parse_Error :: struct {
	line:    int,
	column:  int,
	message: string,
}

Parser :: struct {
	src:       string,
	pos:       int,
	line:      int,
	col:       int,
	allocator: mem.Allocator,
}

parse :: proc(src: string, allocator := context.allocator) -> (^Table, Parse_Error, bool) {
	p := Parser{
		src = src,
		pos = 0,
		line = 1,
		col = 1,
		allocator = allocator,
	}

	root := make_table(allocator)

	current_table_path := make([dynamic]string, context.temp_allocator)

	for !is_eof(&p) {
		skip_whitespace_and_comments(&p)
		if is_eof(&p) do break

		c := peek_char(&p)
		if c == '\n' || c == '\r' {
			advance_char(&p)
			continue
		}

		if c == '[' {
			advance_char(&p)
			is_array_of_tables := false
			if peek_char(&p) == '[' {
				advance_char(&p)
				is_array_of_tables = true
			}

			path, ok := parse_key_path(&p)
			if !ok {
				return root, Parse_Error{line = p.line, column = p.col, message = "Invalid table header path"}, false
			}

			skip_horizontal_ws(&p)
			if is_array_of_tables {
				if match_char(&p, ']') && match_char(&p, ']') {
					// ok
				} else {
					return root, Parse_Error{line = p.line, column = p.col, message = "Expected ']]' at end of table header"}, false
				}
			} else {
				if !match_char(&p, ']') {
					return root, Parse_Error{line = p.line, column = p.col, message = "Expected ']' at end of table header"}, false
				}
			}

			clear(&current_table_path)
			for part in path {
				append(&current_table_path, strings.clone(part, context.temp_allocator))
			}

			if is_array_of_tables {
				err := append_array_of_tables(root, current_table_path[:], allocator)
				if err != "" {
					return root, Parse_Error{line = p.line, column = p.col, message = err}, false
				}
			} else {
				err := ensure_table_path(root, current_table_path[:], allocator)
				if err != "" {
					return root, Parse_Error{line = p.line, column = p.col, message = err}, false
				}
			}

			skip_line_end(&p)
			continue
		}

		key, key_ok := parse_bare_or_quoted_key(&p)
		if !key_ok {
			return root, Parse_Error{line = p.line, column = p.col, message = "Expected key"}, false
		}

		skip_horizontal_ws(&p)
		if !match_char(&p, '=') {
			return root, Parse_Error{line = p.line, column = p.col, message = "Expected '=' after key"}, false
		}
		skip_horizontal_ws(&p)

		val, val_err := parse_value(&p)
		if val_err != "" {
			return root, Parse_Error{line = p.line, column = p.col, message = val_err}, false
		}

		target_tbl := get_target_table(root, current_table_path[:])
		if target_tbl == nil {
			return root, Parse_Error{line = p.line, column = p.col, message = "Could not locate active table"}, false
		}

		k_clone := strings.clone(key, allocator)
		target_tbl.entries[k_clone] = val

		skip_horizontal_ws(&p)
		skip_line_end(&p)
	}

	return root, Parse_Error{}, true
}

@(private="file")
ensure_table_path :: proc(root: ^Table, path: []string, allocator: mem.Allocator) -> string {
	curr := root
	for part in path {
		val, exists := curr.entries[part]
		if !exists {
			new_tbl := make_table(allocator)
			p_clone := strings.clone(part, allocator)
			curr.entries[p_clone] = new_tbl
			val = new_tbl
		}

		if t_ptr, is_tbl := val.(^Table); is_tbl {
			curr = t_ptr
		} else if arr_ptr, is_arr := val.(^Array); is_arr {
			if len(arr_ptr.elements) == 0 {
				return "Array of tables is empty"
			}
			last_idx := len(arr_ptr.elements) - 1
			if last_t, last_is_t := arr_ptr.elements[last_idx].(^Table); last_is_t {
				curr = last_t
			} else {
				return "Target in path is not a table"
			}
		} else {
			return "Conflicting non-table path component"
		}
	}
	return ""
}

@(private="file")
append_array_of_tables :: proc(root: ^Table, path: []string, allocator: mem.Allocator) -> string {
	if len(path) == 0 do return "Empty path"
	curr := root
	for i := 0; i < len(path) - 1; i += 1 {
		part := path[i]
		val, exists := curr.entries[part]
		if !exists {
			new_tbl := make_table(allocator)
			p_clone := strings.clone(part, allocator)
			curr.entries[p_clone] = new_tbl
			val = new_tbl
		}
		if t_ptr, is_tbl := val.(^Table); is_tbl {
			curr = t_ptr
		} else if arr_ptr, is_arr := val.(^Array); is_arr {
			if len(arr_ptr.elements) == 0 do return "Empty array of tables"
			last_idx := len(arr_ptr.elements) - 1
			if last_t, last_is_t := arr_ptr.elements[last_idx].(^Table); last_is_t {
				curr = last_t
			} else {
				return "Not a table in array"
			}
		} else {
			return "Key is not a table"
		}
	}

	last_key := path[len(path) - 1]
	val, exists := curr.entries[last_key]
	if !exists {
		arr := make_array(allocator)
		p_clone := strings.clone(last_key, allocator)
		curr.entries[p_clone] = arr
		val = arr
	}

	if arr_ptr, is_arr := val.(^Array); is_arr {
		new_tbl := make_table(allocator)
		append(&arr_ptr.elements, new_tbl)
		return ""
	}

	return "Expected array of tables"
}

@(private="file")
get_target_table :: proc(root: ^Table, path: []string) -> ^Table {
	curr := root
	for part in path {
		val, exists := curr.entries[part]
		if !exists do return nil
		if t_ptr, is_tbl := val.(^Table); is_tbl {
			curr = t_ptr
		} else if arr_ptr, is_arr := val.(^Array); is_arr {
			if len(arr_ptr.elements) == 0 do return nil
			last_idx := len(arr_ptr.elements) - 1
			if last_t, last_is_t := arr_ptr.elements[last_idx].(^Table); last_is_t {
				curr = last_t
			} else {
				return nil
			}
		} else {
			return nil
		}
	}
	return curr
}

@(private="file")
parse_key_path :: proc(p: ^Parser) -> ([]string, bool) {
	parts := make([dynamic]string, context.temp_allocator)
	for {
		skip_horizontal_ws(p)
		k, ok := parse_bare_or_quoted_key(p)
		if !ok do return nil, false
		append(&parts, k)
		skip_horizontal_ws(p)
		if peek_char(p) == '.' {
			advance_char(p)
			continue
		}
		break
	}
	return parts[:], true
}

@(private="file")
parse_bare_or_quoted_key :: proc(p: ^Parser) -> (string, bool) {
	skip_horizontal_ws(p)
	if is_eof(p) do return "", false
	c := peek_char(p)
	if c == '"' {
		return parse_basic_string(p)
	}

	start := p.pos
	for !is_eof(p) {
		ch := peek_char(p)
		if (ch >= 'a' && ch <= 'z') || (ch >= 'A' && ch <= 'Z') || (ch >= '0' && ch <= '9') || ch == '_' || ch == '-' {
			advance_char(p)
		} else {
			break
		}
	}
	if p.pos == start do return "", false
	return p.src[start:p.pos], true
}

@(private="file")
parse_value :: proc(p: ^Parser) -> (Value, string) {
	skip_whitespace_and_comments(p)
	if is_eof(p) do return nil, "Unexpected end of input"

	c := peek_char(p)
	if c == '"' {
		s, ok := parse_basic_string(p)
		if !ok do return nil, "Invalid string"
		return strings.clone(s, p.allocator), ""
	}

	if c == '[' {
		return parse_array(p)
	}

	if c == '{' {
		return parse_inline_table(p)
	}

	if strings.has_prefix(p.src[p.pos:], "true") {
		advance_n(p, 4)
		return true, ""
	}
	if strings.has_prefix(p.src[p.pos:], "false") {
		advance_n(p, 5)
		return false, ""
	}

	start := p.pos
	is_float := false
	if peek_char(p) == '+' || peek_char(p) == '-' {
		advance_char(p)
	}
	for !is_eof(p) {
		ch := peek_char(p)
		if ch >= '0' && ch <= '9' {
			advance_char(p)
		} else if ch == '.' {
			is_float = true
			advance_char(p)
		} else if ch == '_' {
			advance_char(p)
		} else {
			break
		}
	}
	if p.pos == start do return nil, "Invalid value"

	num_str := p.src[start:p.pos]
	clean_str, _ := strings.remove_all(num_str, "_", context.temp_allocator)

	if is_float {
		f_val, ok := strconv.parse_f64(clean_str)
		if !ok do return nil, "Failed to parse float"
		return f_val, ""
	} else {
		i_val, ok := strconv.parse_i64(clean_str)
		if !ok do return nil, "Failed to parse integer"
		return i_val, ""
	}
}

@(private="file")
parse_array :: proc(p: ^Parser) -> (Value, string) {
	advance_char(p) // '['
	arr := make_array(p.allocator)

	for !is_eof(p) {
		skip_whitespace_and_comments(p)
		if peek_char(p) == ']' {
			advance_char(p)
			return arr, ""
		}

		val, err := parse_value(p)
		if err != "" {
			destroy_array(arr, p.allocator)
			return nil, err
		}
		append(&arr.elements, val)

		skip_whitespace_and_comments(p)
		if peek_char(p) == ',' {
			advance_char(p)
			continue
		} else if peek_char(p) == ']' {
			advance_char(p)
			return arr, ""
		} else {
			destroy_array(arr, p.allocator)
			return nil, "Expected ',' or ']' in array"
		}
	}
	destroy_array(arr, p.allocator)
	return nil, "Unterminated array"
}

@(private="file")
parse_inline_table :: proc(p: ^Parser) -> (Value, string) {
	advance_char(p) // '{'
	tbl := make_table(p.allocator)

	for !is_eof(p) {
		skip_horizontal_ws(p)
		if peek_char(p) == '}' {
			advance_char(p)
			return tbl, ""
		}

		k, k_ok := parse_bare_or_quoted_key(p)
		if !k_ok {
			destroy_table(tbl, p.allocator)
			return nil, "Expected key in inline table"
		}

		skip_horizontal_ws(p)
		if !match_char(p, '=') {
			destroy_table(tbl, p.allocator)
			return nil, "Expected '=' in inline table"
		}
		skip_horizontal_ws(p)

		val, v_err := parse_value(p)
		if v_err != "" {
			destroy_table(tbl, p.allocator)
			return nil, v_err
		}

		tbl.entries[strings.clone(k, p.allocator)] = val

		skip_horizontal_ws(p)
		if peek_char(p) == ',' {
			advance_char(p)
			continue
		} else if peek_char(p) == '}' {
			advance_char(p)
			return tbl, ""
		} else {
			destroy_table(tbl, p.allocator)
			return nil, "Expected ',' or '}' in inline table"
		}
	}
	destroy_table(tbl, p.allocator)
	return nil, "Unterminated inline table"
}

@(private="file")
parse_basic_string :: proc(p: ^Parser) -> (string, bool) {
	advance_char(p) // skip starting '"'
	b := strings.builder_make(context.temp_allocator)

	for !is_eof(p) {
		c := advance_char(p)
		if c == '"' {
			return strings.to_string(b), true
		}
		if c == '\\' {
			if is_eof(p) do return "", false
			esc := advance_char(p)
			switch esc {
			case '"':  strings.write_rune(&b, '"')
			case '\\': strings.write_rune(&b, '\\')
			case 'n':  strings.write_rune(&b, '\n')
			case 't':  strings.write_rune(&b, '\t')
			case 'r':  strings.write_rune(&b, '\r')
			case:      strings.write_rune(&b, esc)
			}
		} else {
			strings.write_rune(&b, c)
		}
	}
	return "", false
}

@(private="file")
is_eof :: proc(p: ^Parser) -> bool {
	return p.pos >= len(p.src)
}

@(private="file")
peek_char :: proc(p: ^Parser) -> rune {
	if is_eof(p) do return 0
	return rune(p.src[p.pos])
}

@(private="file")
advance_char :: proc(p: ^Parser) -> rune {
	if is_eof(p) do return 0
	ch := rune(p.src[p.pos])
	p.pos += 1
	if ch == '\n' {
		p.line += 1
		p.col = 1
	} else {
		p.col += 1
	}
	return ch
}

@(private="file")
advance_n :: proc(p: ^Parser, n: int) {
	for i := 0; i < n; i += 1 {
		advance_char(p)
	}
}

@(private="file")
match_char :: proc(p: ^Parser, expected: rune) -> bool {
	if peek_char(p) == expected {
		advance_char(p)
		return true
	}
	return false
}

@(private="file")
skip_horizontal_ws :: proc(p: ^Parser) {
	for !is_eof(p) {
		c := peek_char(p)
		if c == ' ' || c == '\t' {
			advance_char(p)
		} else {
			break
		}
	}
}

@(private="file")
skip_whitespace_and_comments :: proc(p: ^Parser) {
	for !is_eof(p) {
		c := peek_char(p)
		if c == ' ' || c == '\t' || c == '\r' || c == '\n' {
			advance_char(p)
		} else if c == '#' {
			for !is_eof(p) && peek_char(p) != '\n' {
				advance_char(p)
			}
		} else {
			break
		}
	}
}

@(private="file")
skip_line_end :: proc(p: ^Parser) {
	for !is_eof(p) {
		c := peek_char(p)
		if c == ' ' || c == '\t' {
			advance_char(p)
		} else if c == '#' {
			for !is_eof(p) && peek_char(p) != '\n' {
				advance_char(p)
			}
		} else if c == '\r' || c == '\n' {
			advance_char(p)
			break
		} else {
			break
		}
	}
}
