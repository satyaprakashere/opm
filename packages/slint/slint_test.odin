package slint

import "core:testing"

@(test)
test_compiler_build_and_properties :: proc(t: ^testing.T) {
	compiler := compiler_create()
	testing.expect(t, compiler != nil, "compiler_create should return non-nil handle")
	defer compiler_destroy(compiler)

	ui_source := `
		export component TestWindow inherits Window {
			in-out property <int> counter: 42;
			in-out property <string> label_text: "नमस्ते";
			in-out property <bool> is_active: true;
			callback increment(int) -> int;
		}
	`

	definition, ok := compiler_build_from_source(compiler, ui_source, "test.slint")
	testing.expect(t, ok, "compiler_build_from_source should succeed")
	if !ok do return
	defer definition_destroy(definition)

	name := definition_name(definition)
	defer delete(name)
	testing.expect_value(t, name, "TestWindow")
}

@(test)
test_value_ffi_roundtrip :: proc(t: ^testing.T) {
	text := string("नमस्ते")
	c_str := slint_value_new_string(raw_data(text), len(text))
	defer slint_value_free(c_str)
	odin_str := value_from_c(c_str)
	if s, ok := odin_str.(string); ok {
		testing.expect_value(t, s, "नमस्ते")
		delete(s)
	} else {
		testing.fail_now(t, "expected string Value")
	}

	c_num := slint_value_new_number(108.5)
	defer slint_value_free(c_num)
	if n, ok := value_from_c(c_num).(f64); ok {
		testing.expect_value(t, n, 108.5)
	} else {
		testing.fail_now(t, "expected f64 Value")
	}

	c_bool := slint_value_new_bool(true)
	defer slint_value_free(c_bool)
	if b, ok := value_from_c(c_bool).(bool); ok {
		testing.expect_value(t, b, true)
	} else {
		testing.fail_now(t, "expected bool Value")
	}
}

@(test)
test_compiler_diagnostics_on_error :: proc(t: ^testing.T) {
	compiler := compiler_create()
	defer compiler_destroy(compiler)

	bad_source := `export component Broken inherits Window { unknown_prop: 123; }`
	_, ok := compiler_build_from_source(compiler, bad_source, "broken.slint")
	testing.expect(t, !ok, "invalid .slint should fail compilation")

	diags := compiler_diagnostics(compiler)
	defer {
		for d in diags {
			delete(d.message)
			delete(d.source_file)
		}
		delete(diags)
	}
	testing.expect(t, len(diags) > 0, "compiler_diagnostics should report at least one diagnostic")
}

@(test)
test_vec_model_operations :: proc(t: ^testing.T) {
	model := vec_model_create()
	defer vec_model_destroy(model)

	testing.expect(t, vec_model_push(model, "एकम्"), "push first item")
	testing.expect(t, vec_model_push(model, "द्वे"), "push second item")
	testing.expect_value(t, vec_model_count(model), 2)

	row0, ok0 := vec_model_get(model, 0)
	testing.expect(t, ok0, "get row 0")
	if s, is_str := row0.(string); is_str {
		testing.expect_value(t, s, "एकम्")
		delete(s)
	}

	testing.expect(t, vec_model_remove(model, 0), "remove row 0")
	testing.expect_value(t, vec_model_count(model), 1)
}
