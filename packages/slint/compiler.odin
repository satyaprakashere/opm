package slint

import "core:c"
import "core:strings"

Compiler   :: distinct ^SlintCompilerHandle
Definition :: distinct ^SlintDefinitionHandle

DiagnosticLevel :: SlintDiagnosticLevel

Diagnostic :: struct {
	level:         DiagnosticLevel,
	message:       string,
	source_file:   string,
	line_number:   u32,
	column_number: u32,
}

compiler_create :: proc() -> Compiler {
	return Compiler(slint_compiler_new())
}

compiler_destroy :: proc(compiler: Compiler) {
	slint_compiler_free((^SlintCompilerHandle)(compiler))
}

compiler_add_include_path :: proc(compiler: Compiler, include_path: string) -> bool {
	return slint_compiler_add_include_path(
		(^SlintCompilerHandle)(compiler),
		raw_data(include_path),
		c.size_t(len(include_path)),
	)
}

compiler_set_style :: proc(compiler: Compiler, style_name: string) -> bool {
	return slint_compiler_set_style(
		(^SlintCompilerHandle)(compiler),
		raw_data(style_name),
		c.size_t(len(style_name)),
	)
}

compiler_build_from_path :: proc(compiler: Compiler, file_path: string) -> (Definition, bool) {
	handle := slint_compiler_build_from_path(
		(^SlintCompilerHandle)(compiler),
		raw_data(file_path),
		c.size_t(len(file_path)),
	)
	return Definition(handle), handle != nil
}

compiler_build_from_source :: proc(compiler: Compiler, source_code: string, virtual_path := "main.slint") -> (Definition, bool) {
	handle := slint_compiler_build_from_source(
		(^SlintCompilerHandle)(compiler),
		raw_data(source_code),
		c.size_t(len(source_code)),
		raw_data(virtual_path),
		c.size_t(len(virtual_path)),
	)
	return Definition(handle), handle != nil
}

compiler_diagnostics :: proc(compiler: Compiler, allocator := context.allocator) -> []Diagnostic {
	raw_list := slint_compiler_diagnostics((^SlintCompilerHandle)(compiler))
	defer slint_diagnostics_free(raw_list)

	count := int(raw_list.count)
	if raw_list.items == nil || count == 0 {
		return nil
	}

	raw_items := ([^]SlintDiagnostic)(raw_list.items)[:count]
	results := make([]Diagnostic, count, allocator)
	for index in 0 ..< count {
		entry := raw_items[index]
		msg := ""
		if entry.message.data_pointer != nil && entry.message.byte_length > 0 {
			msg = strings.clone(string(([^]u8)(entry.message.data_pointer)[:entry.message.byte_length]), allocator)
		}
		src := ""
		if entry.source_file.data_pointer != nil && entry.source_file.byte_length > 0 {
			src = strings.clone(string(([^]u8)(entry.source_file.data_pointer)[:entry.source_file.byte_length]), allocator)
		}
		results[index] = Diagnostic{
			level         = entry.level,
			message       = msg,
			source_file   = src,
			line_number   = entry.line_number,
			column_number = entry.column_number,
		}
	}
	return results
}

definition_destroy :: proc(definition: Definition) {
	slint_definition_free((^SlintDefinitionHandle)(definition))
}

definition_name :: proc(definition: Definition, allocator := context.allocator) -> string {
	return consume_rust_string(slint_definition_name((^SlintDefinitionHandle)(definition)), allocator)
}

definition_create_instance :: proc(definition: Definition) -> (Instance, bool) {
	handle := slint_definition_create((^SlintDefinitionHandle)(definition))
	return Instance(handle), handle != nil
}
