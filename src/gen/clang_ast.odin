package gen

import "core:encoding/json"
import "core:fmt"
import "core:mem"
import "core:os"
import "core:path/filepath"
import "core:strconv"
import "core:strings"

Enum_Constant :: struct {
	name:  string,
	value: i64,
}

Enum_Decl :: struct {
	name:      string,
	constants: [dynamic]Enum_Constant,
}

Field_Decl :: struct {
	name: string,
	type: string,
}

Struct_Decl :: struct {
	name:     string,
	is_union: bool,
	fields:   [dynamic]Field_Decl,
}

Param_Decl :: struct {
	name: string,
	type: string,
}

Function_Decl :: struct {
	name:        string,
	return_type: string,
	params:      [dynamic]Param_Decl,
	is_variadic: bool,
}

Typedef_Decl :: struct {
	name:        string,
	target_type: string,
}

Parsed_Header :: struct {
	enums:     [dynamic]Enum_Decl,
	structs:   [dynamic]Struct_Decl,
	functions: [dynamic]Function_Decl,
	typedefs:  [dynamic]Typedef_Decl,
}

destroy_parsed_header :: proc(p: ^Parsed_Header) {
	for e in p.enums {
		delete(e.name)
		for c in e.constants do delete(c.name)
		delete(e.constants)
	}
	delete(p.enums)

	for s in p.structs {
		delete(s.name)
		for f in s.fields {
			delete(f.name)
			delete(f.type)
		}
		delete(s.fields)
	}
	delete(p.structs)

	for fn in p.functions {
		delete(fn.name)
		delete(fn.return_type)
		for param in fn.params {
			delete(param.name)
			delete(param.type)
		}
		delete(fn.params)
	}
	delete(p.functions)

	for td in p.typedefs {
		delete(td.name)
		delete(td.target_type)
	}
	delete(p.typedefs)
}

parse_clang_ast_for_header :: proc(header_path: string, include_dirs: []string, allocator := context.allocator) -> (Parsed_Header, bool) {
	// Build clang invocation
	cmd := make([dynamic]string, context.temp_allocator)
	append(&cmd, "clang", "-Xclang", "-ast-dump=json", "-fsyntax-only", header_path)
	for inc in include_dirs {
		append(&cmd, fmt.tprintf("-I%s", inc))
	}

	desc := os.Process_Desc{
		command = cmd[:],
	}
	state, stdout, stderr, err := os.process_exec(desc, allocator)
	defer delete(stderr, allocator)
	if err != nil || !state.success {
		delete(stdout, allocator)
		fmt.eprintfln("Clang execution failed for %s", header_path)
		return Parsed_Header{}, false
	}
	defer delete(stdout, allocator)

	json_val, j_err := json.parse(stdout, allocator = allocator)
	if j_err != .None {
		fmt.eprintfln("Failed to parse clang AST JSON: %v", j_err)
		return Parsed_Header{}, false
	}
	defer json.destroy_value(json_val, allocator)

	root_obj, is_obj := json_val.(json.Object)
	if !is_obj do return Parsed_Header{}, false

	inner_val, has_inner := root_obj["inner"]
	if !has_inner do return Parsed_Header{}, false
	inner_arr, is_arr := inner_val.(json.Array)
	if !is_arr do return Parsed_Header{}, false

	parsed := Parsed_Header{
		enums = make([dynamic]Enum_Decl, allocator),
		structs = make([dynamic]Struct_Decl, allocator),
		functions = make([dynamic]Function_Decl, allocator),
		typedefs = make([dynamic]Typedef_Decl, allocator),
	}

	target_base := filepath.base(header_path)
	current_file := ""

	for item in inner_arr {
		node, n_ok := item.(json.Object)
		if !n_ok do continue

		// Track current source file from "loc"
		if loc_val, has_loc := node["loc"]; has_loc {
			if loc_obj, l_ok := loc_val.(json.Object); l_ok {
				if f_val, has_f := loc_obj["file"]; has_f {
					if f_str, s_ok := f_val.(string); s_ok {
						current_file = f_str
					}
				}
			}
		}

		// Only include declarations originating from the target header
		if current_file != "" && !strings.contains(current_file, target_base) {
			continue
		}

		kind, _ := node["kind"].(string)
		name, _ := node["name"].(string)
		if name == "" do continue

		switch kind {
		case "EnumDecl":
			e_decl := parse_enum_node(node, name, allocator)
			if len(e_decl.constants) > 0 {
				append(&parsed.enums, e_decl)
			}

		case "RecordDecl":
			tag, _ := node["tagUsed"].(string)
			is_def, _ := node["completeDefinition"].(bool)
			if is_def && (tag == "struct" || tag == "union") {
				s_decl := parse_record_node(node, name, tag == "union", allocator)
				append(&parsed.structs, s_decl)
			}

		case "FunctionDecl":
			f_decl := parse_function_node(node, name, allocator)
			append(&parsed.functions, f_decl)

		case "TypedefDecl":
			td_decl, ok := parse_typedef_node(node, name, allocator)
			if ok {
				append(&parsed.typedefs, td_decl)
			}
		}
	}

	return parsed, true
}

@(private="file")
parse_enum_node :: proc(node: json.Object, name: string, allocator: mem.Allocator) -> Enum_Decl {
	e_decl := Enum_Decl{
		name = strings.clone(name, allocator),
		constants = make([dynamic]Enum_Constant, allocator),
	}

	inner_val, has_inner := node["inner"]
	if !has_inner do return e_decl
	inner_arr, is_arr := inner_val.(json.Array)
	if !is_arr do return e_decl

	next_val: i64 = 0
	for child in inner_arr {
		c_node, ok := child.(json.Object)
		if !ok do continue
		c_kind, _ := c_node["kind"].(string)
		if c_kind != "EnumConstantDecl" do continue

		c_name, _ := c_node["name"].(string)
		if c_name == "" do continue

		assigned_val := next_val
		// Check for explicit value in inner ConstantExpr
		if c_inner, has_c_inner := c_node["inner"]; has_c_inner {
			if c_arr, c_arr_ok := c_inner.(json.Array); c_arr_ok && len(c_arr) > 0 {
				if const_expr, ce_ok := c_arr[0].(json.Object); ce_ok {
					if val_str, has_val := const_expr["value"].(string); has_val {
						if parsed_int, p_ok := strconv.parse_i64(val_str); p_ok {
							assigned_val = parsed_int
						}
					}
				}
			}
		}

		append(&e_decl.constants, Enum_Constant{
			name = strings.clone(c_name, allocator),
			value = assigned_val,
		})
		next_val = assigned_val + 1
	}

	return e_decl
}

@(private="file")
parse_record_node :: proc(node: json.Object, name: string, is_union: bool, allocator: mem.Allocator) -> Struct_Decl {
	s_decl := Struct_Decl{
		name = strings.clone(name, allocator),
		is_union = is_union,
		fields = make([dynamic]Field_Decl, allocator),
	}

	inner_val, has_inner := node["inner"]
	if !has_inner do return s_decl
	inner_arr, is_arr := inner_val.(json.Array)
	if !is_arr do return s_decl

	for child in inner_arr {
		c_node, ok := child.(json.Object)
		if !ok do continue
		c_kind, _ := c_node["kind"].(string)
		if c_kind != "FieldDecl" do continue

		f_name, _ := c_node["name"].(string)
		type_obj, t_ok := c_node["type"].(json.Object)
		if !t_ok do continue
		qual_type, _ := type_obj["qualType"].(string)

		append(&s_decl.fields, Field_Decl{
			name = strings.clone(f_name, allocator),
			type = strings.clone(qual_type, allocator),
		})
	}

	return s_decl
}

@(private="file")
parse_function_node :: proc(node: json.Object, name: string, allocator: mem.Allocator) -> Function_Decl {
	type_obj, _ := node["type"].(json.Object)
	qual_type, _ := type_obj["qualType"].(string)

	// Extract return type: e.g. "int (int, int)" -> "int"
	ret_type := "void"
	paren_idx := strings.index_byte(qual_type, '(')
	if paren_idx > 0 {
		ret_type = strings.trim_space(qual_type[:paren_idx])
	}

	f_decl := Function_Decl{
		name = strings.clone(name, allocator),
		return_type = strings.clone(ret_type, allocator),
		params = make([dynamic]Param_Decl, allocator),
		is_variadic = strings.contains(qual_type, "..."),
	}

	inner_val, has_inner := node["inner"]
	if !has_inner do return f_decl
	inner_arr, is_arr := inner_val.(json.Array)
	if !is_arr do return f_decl

	param_idx := 0
	for child in inner_arr {
		c_node, ok := child.(json.Object)
		if !ok do continue
		c_kind, _ := c_node["kind"].(string)
		if c_kind != "ParmVarDecl" do continue

		p_name, _ := c_node["name"].(string)
		if p_name == "" {
			p_name = fmt.tprintf("arg%d", param_idx)
		}
		param_idx += 1

		p_type_obj, pt_ok := c_node["type"].(json.Object)
		p_qual_type := ""
		if pt_ok {
			p_qual_type, _ = p_type_obj["qualType"].(string)
		}

		append(&f_decl.params, Param_Decl{
			name = strings.clone(p_name, allocator),
			type = strings.clone(p_qual_type, allocator),
		})
	}

	return f_decl
}

@(private="file")
parse_typedef_node :: proc(node: json.Object, name: string, allocator: mem.Allocator) -> (Typedef_Decl, bool) {
	type_obj, _ := node["type"].(json.Object)
	qual_type, _ := type_obj["qualType"].(string)

	// If it's a simple "typedef struct Foo Foo;", skip as Odin structs don't need aliases
	trimmed_qual := strings.trim_space(qual_type)
	if trimmed_qual == fmt.tprintf("struct %s", name) || trimmed_qual == fmt.tprintf("enum %s", name) {
		return Typedef_Decl{}, false
	}

	return Typedef_Decl{
		name = strings.clone(name, allocator),
		target_type = strings.clone(qual_type, allocator),
	}, true
}
