package pkg

import "core:os"
import "core:strings"
import "core:testing"
import "../config"

@(test)
test_registry_lookup :: proc(t: ^testing.T) {
	// Look up valid package
	pkg_clay, found_clay := lookup_known_package("clay")
	testing.expect(t, found_clay, "Failed to find clay package")
	testing.expect_value(t, pkg_clay.name, "clay")
	testing.expect_value(t, pkg_clay.category, "UI / Layout")
	testing.expect(t, strings.contains(pkg_clay.git, "nicbarker/clay"), "Invalid clay git url")

	// Look up wasix package directly and via odin-wasix alias
	pkg_wasix, found_wasix := lookup_known_package("wasix")
	testing.expect(t, found_wasix, "Failed to find wasix package")
	testing.expect_value(t, pkg_wasix.name, "wasix")
	testing.expect_value(t, pkg_wasix.subpath, "pkg/wasix")

	pkg_odin_wasix, found_odin_wasix := lookup_known_package("odin-wasix")
	testing.expect(t, found_odin_wasix, "Failed to find odin-wasix alias")
	testing.expect_value(t, pkg_odin_wasix.name, "wasix")

	// Look up non-existent package
	_, found_fake := lookup_known_package("nonexistent_package_xyz")
	testing.expect(t, !found_fake, "Expected nonexistent_package_xyz to not be found")
}

@(test)
test_registry_search :: proc(t: ^testing.T) {
	// Search by category
	db_results := search_known_packages("database")
	testing.expect(t, len(db_results) >= 4, "Expected at least 4 database packages")

	// Search by name
	flecs_results := search_known_packages("flecs")
	testing.expect(t, len(flecs_results) == 1, "Expected 1 flecs match")
	testing.expect_value(t, flecs_results[0].name, "flecs")

	// Search by Rust keyword
	rust_results := search_known_packages("rust")
	testing.expect(t, len(rust_results) >= 1, "Expected at least 1 Rust match (rure)")
}

@(test)
test_registry_no_vendor_collisions :: proc(t: ^testing.T) {
	// Ensure common standard vendor packages are not duplicated in community registry
	vendor_pkgs := []string{"raylib", "sdl2", "sdl3", "glfw", "vulkan", "miniaudio", "box2d", "stb", "curl", "enet"}
	for v in vendor_pkgs {
		_, found := lookup_known_package(v)
		testing.expectf(t, !found, "Package '%s' is an Odin vendor package and should not be in OPM registry", v)
	}
}

@(test)
test_local_path_override :: proc(t: ^testing.T) {
	source_dir := "/tmp/opm_test_local_src"
	target_dir := "/tmp/opm_test_local_dst"
	os.remove_all(source_dir)
	os.remove_all(target_dir)
	os.make_directory_all(source_dir)
	defer os.remove_all(source_dir)
	defer os.remove_all(target_dir)

	sample_file := "/tmp/opm_test_local_src/hello.odin"
	sample_data := "package hello\n"
	write_err := os.write_entire_file(sample_file, transmute([]u8)sample_data)
	testing.expect(t, write_err == nil, "Failed to write sample source file")

	dep := config.Dependency{path = source_dir}
	sha, ok := fetch_binding("hello", dep, target_dir)
	defer delete(sha)
	testing.expect(t, ok, "Expected fetch_binding to succeed for local path override")
	testing.expect_value(t, sha, "local-path")
	testing.expect(t, os.is_file("/tmp/opm_test_local_dst/hello.odin"), "Expected copied file in target_dir")
}

