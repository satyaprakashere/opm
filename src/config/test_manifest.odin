package config

import "core:os"
import "core:strings"
import "core:testing"

@(test)
test_manifest_roundtrip :: proc(t: ^testing.T) {
	test_toml_path := "test_opm.toml"
	test_lock_path := "test_opm.lock"
	defer os.remove(test_toml_path)
	defer os.remove(test_lock_path)

	m := make_default_manifest("test_game")
	delete(m.version)
	delete(m.collections_dir)
	m.version = strings.clone("1.2.3")
	m.collections_dir = strings.clone("./custom_bindings")
	m.dependencies[strings.clone("raylib")] = Dependency{
		git = strings.clone("https://github.com/odin-lang/examples.git"),
		tag = strings.clone("v1.0.0"),
		path = strings.clone("raylib"),
	}
	m.dependencies[strings.clone("sqlite")] = Dependency{
		version = strings.clone("3.45.0"),
	}

	saved := save_manifest(test_toml_path, &m)
	testing.expect(t, saved, "Failed to save manifest")

	loaded, ok := load_manifest(test_toml_path)
	testing.expect(t, ok, "Failed to load manifest")
	testing.expect(t, loaded.name == "test_game", "Loaded name mismatch")
	testing.expect(t, loaded.version == "1.2.3", "Loaded version mismatch")
	testing.expect(t, loaded.collections_dir == "./custom_bindings", "Loaded collections_dir mismatch")
	testing.expect(t, len(loaded.dependencies) == 2, "Loaded dependencies count mismatch")

	lf := Lockfile{
		version = 1,
		packages = make(map[string]Locked_Package),
	}
	lf.packages[strings.clone("raylib")] = Locked_Package{
		name = strings.clone("raylib"),
		source = strings.clone("https://github.com/odin-lang/examples.git"),
		commit = strings.clone("1234567890abcdef"),
		tag = strings.clone("v1.0.0"),
	}

	saved_lf := save_lockfile(test_lock_path, &lf)
	testing.expect(t, saved_lf, "Failed to save lockfile")

	loaded_lf, lf_ok := load_lockfile(test_lock_path)
	testing.expect(t, lf_ok, "Failed to load lockfile")
	testing.expect(t, loaded_lf.version == 1, "Lockfile version mismatch")
	testing.expect(t, len(loaded_lf.packages) == 1, "Lockfile packages count mismatch")

	destroy_manifest(&m)
	destroy_manifest(&loaded)
	destroy_lockfile(&lf)
	destroy_lockfile(&loaded_lf)
}
