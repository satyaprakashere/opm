package toml

import "core:testing"

@(test)
test_toml_parsing_and_writing :: proc(t: ^testing.T) {
	toml_sample := `
# Project configuration
name = "my_game"
version = "0.1.0"
is_active = true
max_retry = 5

[dependencies]
raylib = { git = "https://github.com/odin-lang/examples.git", tag = "v0.1.0" }
sqlite3 = "3.45.0"

[generators.my_c_lib]
type = "c"
headers = ["include/lib.h", "include/util.h"]
lib_name = "my_c_lib"

[[package]]
name = "raylib"
commit = "abc1234"

[[package]]
name = "sqlite3"
commit = "def5678"
`
	tbl, err, ok := parse(toml_sample)
	testing.expect(t, ok, "Failed to parse TOML sample")

	name, has_name := get_string(tbl, "name")
	testing.expect(t, has_name && name == "my_game", "Expected name == my_game")

	retry, has_retry := get_int(tbl, "max_retry")
	testing.expect(t, has_retry && retry == 5, "Expected max_retry == 5")

	deps, has_deps := get_table(tbl, "dependencies")
	testing.expect(t, has_deps, "Expected dependencies table")
	if has_deps {
		sqlite, has_sqlite := get_string(deps, "sqlite3")
		testing.expect(t, has_sqlite && sqlite == "3.45.0", "Expected sqlite == 3.45.0")

		raylib_table, has_raylib := get_table(deps, "raylib")
		testing.expect(t, has_raylib, "Expected raylib inline table")
		if has_raylib {
			tag, has_tag := get_string(raylib_table, "tag")
			testing.expect(t, has_tag && tag == "v0.1.0", "Expected tag == v0.1.0")
		}
	}

	gens, has_gens := get_table(tbl, "generators")
	testing.expect(t, has_gens, "Expected generators table")
	if has_gens {
		c_gen, has_c_gen := get_table(gens, "my_c_lib")
		testing.expect(t, has_c_gen, "Expected my_c_lib table")
		if has_c_gen {
			headers, has_headers := get_array(c_gen, "headers")
			testing.expect(t, has_headers && len(headers.elements) == 2, "Expected 2 headers")
		}
	}

	packages, has_pkgs := get_array(tbl, "package")
	testing.expect(t, has_pkgs && len(packages.elements) == 2, "Expected 2 packages in array of tables")

	destroy_table(tbl)
}
