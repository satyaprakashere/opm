package gen

import "core:fmt"
import "core:os"
import "core:path/filepath"
import "core:strings"

generate_rust_bindings :: proc(
	crate_dir: string,
	opts: Generator_Options,
	allocator := context.allocator,
) -> bool {
	// 1. Check if cbindgen is installed
	check_desc := os.Process_Desc{
		command = []string{"which", "cbindgen"},
	}
	state, out, _, _ := os.process_exec(check_desc, context.temp_allocator)
	has_cbindgen := state.success && len(out) > 0

	temp_header, _ := filepath.join({crate_dir, "target", "opm_cbindgen.h"}, context.temp_allocator)
	os.make_directory_all(filepath.dir(temp_header))
	defer os.remove(temp_header)

	if has_cbindgen {
		fmt.printfln("Using cbindgen to extract C-ABI from Rust crate: %s", crate_dir)
		cb_cmd := []string{"cbindgen", "--crate", crate_dir, "--output", temp_header, "--lang", "c"}
		cb_desc := os.Process_Desc{command = cb_cmd}
		cb_state, cb_out, cb_err, p_err := os.process_exec(cb_desc, context.temp_allocator)
		if p_err != nil || !cb_state.success {
			fmt.eprintfln("cbindgen failed: %s", string(cb_err))
			has_cbindgen = false
		}
	}

	if !has_cbindgen {
		fmt.printfln("Extracting C-ABI directly from Rust source files in %s/src...", crate_dir)
		ok := scan_rust_crate_c_abi(crate_dir, temp_header)
		if !ok {
			fmt.eprintfln("Failed to extract C ABI from Rust crate.")
			return false
		}
	}

	// Now run Clang AST generator on the generated C header
	parsed, parse_ok := parse_clang_ast_for_header(temp_header, opts.include_dirs[:], allocator)
	if !parse_ok {
		return false
	}
	defer destroy_parsed_header(&parsed)

	_, emit_ok := emit_odin_bindings(&parsed, opts, allocator)
	return emit_ok
}

// Fallback: Scan Rust source files for `#[no_mangle] pub extern "C" fn` and `#[repr(C)]`
@(private="file")
scan_rust_crate_c_abi :: proc(crate_dir: string, output_header_path: string) -> bool {
	src_dir, _ := filepath.join({crate_dir, "src"}, context.temp_allocator)
	f, err := os.open(src_dir)
	if err != nil {
		fmt.eprintfln("Could not open %s", src_dir)
		return false
	}
	defer os.close(f)

	entries, r_err := os.read_dir(f, -1, context.temp_allocator)
	if r_err != nil do return false

	b := strings.builder_make(context.temp_allocator)
	strings.write_string(&b, "#include <stdint.h>\n#include <stdbool.h>\n\n")

	found_any := false

	for entry in entries {
		if !strings.has_suffix(entry.name, ".rs") do continue
		full_rs, _ := filepath.join({src_dir, entry.name}, context.temp_allocator)
		data, read_err := os.read_entire_file(full_rs, context.temp_allocator)
		if read_err != nil do continue

		rs_code := string(data)
		lines := strings.split(rs_code, "\n", context.temp_allocator)

		has_no_mangle := false
		for line in lines {
			trimmed := strings.trim_space(line)
			if strings.contains(trimmed, "#[no_mangle]") {
				has_no_mangle = true
				continue
			}

			if has_no_mangle && strings.contains(trimmed, "pub extern \"C\" fn") {
				// e.g.: pub extern "C" fn add(a: i32, b: i32) -> i32 {
				fn_sig := parse_rust_fn_signature_to_c(trimmed)
				if fn_sig != "" {
					fmt.sbprintf(&b, "%s;\n", fn_sig)
					found_any = true
				}
				has_no_mangle = false
			}
		}
	}

	if !found_any {
		fmt.eprintfln("No `pub extern \"C\" fn` functions found with `#[no_mangle]` in %s", src_dir)
		return false
	}

	header_str := strings.to_string(b)
	w_err := os.write_entire_file(output_header_path, transmute([]byte)header_str)
	return w_err == nil
}

@(private="file")
parse_rust_fn_signature_to_c :: proc(fn_line: string) -> string {
	// e.g. pub extern "C" fn add(a: i32, b: i32) -> i32 {
	prefix := "pub extern \"C\" fn"
	idx := strings.index(fn_line, prefix)
	if idx < 0 do return ""

	rest := strings.trim_space(fn_line[idx + len(prefix):])
	// rest is: add(a: i32, b: i32) -> i32 {
	brace_idx := strings.index_byte(rest, '{')
	if brace_idx >= 0 {
		rest = strings.trim_space(rest[:brace_idx])
	}

	paren_idx := strings.index_byte(rest, '(')
	if paren_idx < 0 do return ""

	name := strings.trim_space(rest[:paren_idx])
	after_paren := rest[paren_idx+1:]
	close_paren := strings.index_byte(after_paren, ')')
	if close_paren < 0 do return ""

	params_str := strings.trim_space(after_paren[:close_paren])
	ret_str := "void"
	arrow_idx := strings.index(after_paren[close_paren:], "->")
	if arrow_idx >= 0 {
		ret_str = strings.trim_space(after_paren[close_paren + arrow_idx + 2:])
	}

	ret_c := rust_type_to_c(ret_str)

	b := strings.builder_make(context.temp_allocator)
	fmt.sbprintf(&b, "%s %s(", ret_c, name)

	if params_str != "" {
		param_pairs := strings.split(params_str, ",", context.temp_allocator)
		for pair, i in param_pairs {
			if i > 0 do strings.write_string(&b, ", ")
			colon_idx := strings.index_byte(pair, ':')
			if colon_idx > 0 {
				p_name := strings.trim_space(pair[:colon_idx])
				p_type := strings.trim_space(pair[colon_idx+1:])
				c_t := rust_type_to_c(p_type)
				fmt.sbprintf(&b, "%s %s", c_t, p_name)
			}
		}
	} else {
		strings.write_string(&b, "void")
	}
	strings.write_string(&b, ")")

	return strings.to_string(b)
}

@(private="file")
rust_type_to_c :: proc(rs_type: string) -> string {
	t := strings.trim_space(rs_type)
	switch t {
	case "i8":  return "int8_t"
	case "u8":  return "uint8_t"
	case "i16": return "int16_t"
	case "u16": return "uint16_t"
	case "i32": return "int32_t"
	case "u32": return "uint32_t"
	case "i64": return "int64_t"
	case "u64": return "uint64_t"
	case "f32": return "float"
	case "f64": return "double"
	case "bool": return "bool"
	case "usize": return "size_t"
	case "isize": return "ssize_t"
	case "*const c_char", "*const i8", "*const u8": return "const char *"
	case "*mut c_char", "*mut i8", "*mut u8": return "char *"
	case "*const c_void": return "const void *"
	case "*mut c_void": return "void *"
	case: return t
	}
}
