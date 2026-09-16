package config

import "core:fmt"
import "core:os"
import "core:strings"
import "../toml"

Dependency :: struct {
	version: string,
	git:     string,
	tag:     string,
	branch:  string,
	commit:  string,
	path:    string,
}

Generator_Config :: struct {
	type:         string, // "c", "cpp", "rust"
	headers:      [dynamic]string,
	include_dirs: [dynamic]string,
	lib_name:     string,
	prefix_strip: string,
	output_dir:   string,
	crate_dir:    string, // for rust
}

Manifest :: struct {
	name:            string,
	version:         string,
	description:     string,
	collections_dir: string,
	dependencies:    map[string]Dependency,
	generators:      map[string]Generator_Config,
}

Locked_Package :: struct {
	name:   string,
	source: string,
	commit: string,
	tag:    string,
	branch: string,
}

Lockfile :: struct {
	version:  int,
	packages: map[string]Locked_Package,
}

make_default_manifest :: proc(name := "my_project", allocator := context.allocator) -> Manifest {
	return Manifest{
		name = strings.clone(name, allocator),
		version = strings.clone("0.1.0", allocator),
		description = strings.clone("Odin project with OPM bindings", allocator),
		collections_dir = strings.clone("./bindings", allocator),
		dependencies = make(map[string]Dependency, allocator),
		generators = make(map[string]Generator_Config, allocator),
	}
}

destroy_manifest :: proc(m: ^Manifest, allocator := context.allocator) {
	delete(m.name, allocator)
	delete(m.version, allocator)
	delete(m.description, allocator)
	delete(m.collections_dir, allocator)

	for k, dep in m.dependencies {
		delete(k, allocator)
		delete(dep.version, allocator)
		delete(dep.git, allocator)
		delete(dep.tag, allocator)
		delete(dep.branch, allocator)
		delete(dep.commit, allocator)
		delete(dep.path, allocator)
	}
	delete(m.dependencies)

	for k, gen in m.generators {
		delete(k, allocator)
		delete(gen.type, allocator)
		delete(gen.lib_name, allocator)
		delete(gen.prefix_strip, allocator)
		delete(gen.output_dir, allocator)
		delete(gen.crate_dir, allocator)
		for h in gen.headers do delete(h, allocator)
		delete(gen.headers)
		for inc in gen.include_dirs do delete(inc, allocator)
		delete(gen.include_dirs)
	}
	delete(m.generators)
}

destroy_lockfile :: proc(l: ^Lockfile, allocator := context.allocator) {
	for k, pkg in l.packages {
		delete(k, allocator)
		delete(pkg.name, allocator)
		delete(pkg.source, allocator)
		delete(pkg.commit, allocator)
		delete(pkg.tag, allocator)
		delete(pkg.branch, allocator)
	}
	delete(l.packages)
}

load_manifest :: proc(path: string) -> (Manifest, bool) {
	data, err := os.read_entire_file(path, context.allocator)
	if err != nil do return Manifest{}, false
	defer delete(data)

	tbl, _, parse_ok := toml.parse(string(data))
	if !parse_ok do return Manifest{}, false
	defer toml.destroy_table(tbl)

	m := make_default_manifest()

	if name, has_name := toml.get_string(tbl, "name"); has_name {
		delete(m.name)
		m.name = strings.clone(name)
	}
	if ver, has_ver := toml.get_string(tbl, "version"); has_ver {
		delete(m.version)
		m.version = strings.clone(ver)
	}
	if desc, has_desc := toml.get_string(tbl, "description"); has_desc {
		delete(m.description)
		m.description = strings.clone(desc)
	}
	if cdir, has_cdir := toml.get_string(tbl, "collections_dir"); has_cdir {
		delete(m.collections_dir)
		m.collections_dir = strings.clone(cdir)
	}

	// Dependencies
	if deps_tbl, has_deps := toml.get_table(tbl, "dependencies"); has_deps {
		for dep_name, dep_val in deps_tbl.entries {
			dep := Dependency{}
			#partial switch v in dep_val {
			case string:
				dep.version = strings.clone(v)
			case ^toml.Table:
				if ver, ok := toml.get_string(v, "version"); ok do dep.version = strings.clone(ver)
				if git, ok := toml.get_string(v, "git"); ok do dep.git = strings.clone(git)
				if tag, ok := toml.get_string(v, "tag"); ok do dep.tag = strings.clone(tag)
				if branch, ok := toml.get_string(v, "branch"); ok do dep.branch = strings.clone(branch)
				if commit, ok := toml.get_string(v, "commit"); ok do dep.commit = strings.clone(commit)
				if subpath, ok := toml.get_string(v, "path"); ok do dep.path = strings.clone(subpath)
			}
			m.dependencies[strings.clone(dep_name)] = dep
		}
	}

	// Generators
	if gens_tbl, has_gens := toml.get_table(tbl, "generators"); has_gens {
		for gen_name, gen_val in gens_tbl.entries {
			if g_tbl, is_tbl := gen_val.(^toml.Table); is_tbl {
				cfg := Generator_Config{
					type = "c",
					headers = make([dynamic]string),
					include_dirs = make([dynamic]string),
				}
				if t, ok := toml.get_string(g_tbl, "type"); ok do cfg.type = strings.clone(t)
				if lib, ok := toml.get_string(g_tbl, "lib_name"); ok do cfg.lib_name = strings.clone(lib)
				if pfix, ok := toml.get_string(g_tbl, "prefix_strip"); ok do cfg.prefix_strip = strings.clone(pfix)
				if out, ok := toml.get_string(g_tbl, "output_dir"); ok do cfg.output_dir = strings.clone(out)
				if crate, ok := toml.get_string(g_tbl, "crate_dir"); ok do cfg.crate_dir = strings.clone(crate)

				if hdrs, ok := toml.get_array(g_tbl, "headers"); ok {
					for h in hdrs.elements {
						if s, is_str := h.(string); is_str {
							append(&cfg.headers, strings.clone(s))
						}
					}
				}

				if incs, ok := toml.get_array(g_tbl, "include_dirs"); ok {
					for inc in incs.elements {
						if s, is_str := inc.(string); is_str {
							append(&cfg.include_dirs, strings.clone(s))
						}
					}
				}

				m.generators[strings.clone(gen_name)] = cfg
			}
		}
	}

	return m, true
}

save_manifest :: proc(path: string, m: ^Manifest) -> bool {
	b := strings.builder_make(context.temp_allocator)

	strings.write_string(&b, "# OPM Manifest File\n")
	fmt.sbprintf(&b, "name = \"%s\"\n", m.name)
	fmt.sbprintf(&b, "version = \"%s\"\n", m.version)
	if m.description != "" {
		fmt.sbprintf(&b, "description = \"%s\"\n", m.description)
	}
	fmt.sbprintf(&b, "collections_dir = \"%s\"\n", m.collections_dir)

	// Dependencies
	strings.write_string(&b, "\n[dependencies]\n")
	for name, dep in m.dependencies {
		if dep.git != "" {
			fmt.sbprintf(&b, "%s = {{ git = \"%s\"", name, dep.git)
			if dep.tag != "" do fmt.sbprintf(&b, ", tag = \"%s\"", dep.tag)
			if dep.branch != "" do fmt.sbprintf(&b, ", branch = \"%s\"", dep.branch)
			if dep.commit != "" do fmt.sbprintf(&b, ", commit = \"%s\"", dep.commit)
			if dep.path != "" do fmt.sbprintf(&b, ", path = \"%s\"", dep.path)
			strings.write_string(&b, " }\n")
		} else if dep.version != "" {
			fmt.sbprintf(&b, "%s = \"%s\"\n", name, dep.version)
		}
	}

	// Generators
	if len(m.generators) > 0 {
		for name, gen in m.generators {
			fmt.sbprintf(&b, "\n[generators.%s]\n", name)
			fmt.sbprintf(&b, "type = \"%s\"\n", gen.type)
			if gen.lib_name != "" do fmt.sbprintf(&b, "lib_name = \"%s\"\n", gen.lib_name)
			if gen.prefix_strip != "" do fmt.sbprintf(&b, "prefix_strip = \"%s\"\n", gen.prefix_strip)
			if gen.output_dir != "" do fmt.sbprintf(&b, "output_dir = \"%s\"\n", gen.output_dir)
			if gen.crate_dir != "" do fmt.sbprintf(&b, "crate_dir = \"%s\"\n", gen.crate_dir)

			if len(gen.headers) > 0 {
				strings.write_string(&b, "headers = [")
				for h, i in gen.headers {
					if i > 0 do strings.write_string(&b, ", ")
					fmt.sbprintf(&b, "\"%s\"", h)
				}
				strings.write_string(&b, "]\n")
			}

			if len(gen.include_dirs) > 0 {
				strings.write_string(&b, "include_dirs = [")
				for inc, i in gen.include_dirs {
					if i > 0 do strings.write_string(&b, ", ")
					fmt.sbprintf(&b, "\"%s\"", inc)
				}
				strings.write_string(&b, "]\n")
			}
		}
	}

	out_str := strings.to_string(b)
	err := os.write_entire_file(path, transmute([]byte)out_str)
	return err == nil
}

load_lockfile :: proc(path: string) -> (Lockfile, bool) {
	data, err := os.read_entire_file(path, context.allocator)
	if err != nil do return Lockfile{version = 1, packages = make(map[string]Locked_Package)}, false
	defer delete(data)

	tbl, _, parse_ok := toml.parse(string(data))
	if !parse_ok do return Lockfile{version = 1, packages = make(map[string]Locked_Package)}, false
	defer toml.destroy_table(tbl)

	lf := Lockfile{
		version = 1,
		packages = make(map[string]Locked_Package),
	}

	if ver, ok := toml.get_int(tbl, "version"); ok {
		lf.version = int(ver)
	}

	if pkgs, ok := toml.get_array(tbl, "package"); ok {
		for item in pkgs.elements {
			if p_tbl, is_tbl := item.(^toml.Table); is_tbl {
				pkg := Locked_Package{}
				if n, ok := toml.get_string(p_tbl, "name"); ok do pkg.name = strings.clone(n)
				if s, ok := toml.get_string(p_tbl, "source"); ok do pkg.source = strings.clone(s)
				if c, ok := toml.get_string(p_tbl, "commit"); ok do pkg.commit = strings.clone(c)
				if t, ok := toml.get_string(p_tbl, "tag"); ok do pkg.tag = strings.clone(t)
				if b, ok := toml.get_string(p_tbl, "branch"); ok do pkg.branch = strings.clone(b)

				if pkg.name != "" {
					lf.packages[strings.clone(pkg.name)] = pkg
				}
			}
		}
	}

	return lf, true
}

save_lockfile :: proc(path: string, lf: ^Lockfile) -> bool {
	b := strings.builder_make(context.temp_allocator)

	strings.write_string(&b, "# This file is automatically generated by opm. Do not edit manually.\n")
	fmt.sbprintf(&b, "version = %d\n", lf.version)

	for name, pkg in lf.packages {
		strings.write_string(&b, "\n[[package]]\n")
		fmt.sbprintf(&b, "name = \"%s\"\n", pkg.name)
		if pkg.source != "" do fmt.sbprintf(&b, "source = \"%s\"\n", pkg.source)
		if pkg.commit != "" do fmt.sbprintf(&b, "commit = \"%s\"\n", pkg.commit)
		if pkg.tag != "" do fmt.sbprintf(&b, "tag = \"%s\"\n", pkg.tag)
		if pkg.branch != "" do fmt.sbprintf(&b, "branch = \"%s\"\n", pkg.branch)
	}

	out_str := strings.to_string(b)
	err := os.write_entire_file(path, transmute([]byte)out_str)
	return err == nil
}
