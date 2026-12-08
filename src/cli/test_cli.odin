package cli

import "core:testing"

@(test)
test_parse_list_options :: proc(t: ^testing.T) {
	opts_reg, ok_reg := parse_list_options({"--registry"})
	testing.expect(t, ok_reg, "Expected --registry to parse")
	testing.expect(t, opts_reg.show_registry, "Expected show_registry to be true")

	opts_dir, ok_dir := parse_list_options({"--dir", "packages"})
	testing.expect(t, ok_dir, "Expected --dir packages to parse")
	testing.expect_value(t, opts_dir.target_dir, "packages")

	_, ok_missing := parse_list_options({"--dir"})
	testing.expect(t, !ok_missing, "Expected missing --dir value to fail")
}

@(test)
test_parse_check_options :: proc(t: ^testing.T) {
	opts, ok := parse_check_options({"--bundled", "--strict", "--target", "wasi_wasm32", "wasix", "ufbx"})
	testing.expect(t, ok, "Expected valid check options to parse")
	testing.expect(t, opts.use_bundled, "Expected use_bundled to be true")
	testing.expect(t, opts.warnings_as_errors, "Expected warnings_as_errors to be true")
	testing.expect_value(t, opts.compiler_target, "wasi_wasm32")
	testing.expect_value(t, len(opts.package_filters), 2)
	testing.expect_value(t, opts.package_filters[0], "wasix")
	testing.expect_value(t, opts.package_filters[1], "ufbx")
}

@(test)
test_is_non_library_subdir :: proc(t: ^testing.T) {
	testing.expect(t, is_non_library_subdir("examples"), "Expected examples to be skipped")
	testing.expect(t, is_non_library_subdir("test"), "Expected test to be skipped")
	testing.expect(t, !is_non_library_subdir("http"), "Expected http to be checked")
	testing.expect(t, !is_non_library_subdir("sys"), "Expected sys to be checked")
}
