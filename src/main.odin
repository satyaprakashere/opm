package main

import "core:fmt"
import "core:os"
import "core:strings"

import cli   "./cli"
import cfg   "./config"
import gen   "./gen"
import pkg   "./pkg"

USAGE :: `opm — Odin Package Manager for Bindings

Usage:
  opm <command> [options]

Commands:
  init [name]             Create a new opm.toml in the current directory
  add <pkg|git-url>       Add and install an Odin binding package
  install                 Install all packages listed in opm.toml
  update                  Update packages to their latest versions
  remove <name>           Remove a binding package
  list [options]          List installed, bundled, or registry packages
  check [opts] [pkg...]   Check packages/bindings for Odin compiler warnings or errors
  gen <header.h> [opts]   Generate Odin bindings from a C/C++ header
    --pkg <name>          Package name (default: derived from header filename)
    --lib <name>          Library link name (default: same as pkg)
    --prefix <str>        Strip prefix from all symbols
    --out <dir>           Output directory (default: ./bindings/<pkg>)
    -I<dir>               Additional include directory
  gen --rust <crate_dir>  Generate Odin bindings from a Rust crate (C ABI)
  search <query>          Search the OPM binding registry
  doctor                  Check environment for required tools

Examples:
  opm init my_game
  opm add raylib
  opm add https://github.com/user/odin-mylib.git
  opm gen include/mylib.h --lib mylib --prefix ml_
  opm gen --rust crates/core_ffi
  opm doctor
`

main :: proc() {
	args := os.args[1:]

	if len(args) == 0 {
		fmt.print(USAGE)
		os.exit(0)
	}

	cmd := args[0]
	rest := args[1:]

	switch cmd {
	case "init":
		name := "odin_project"
		if len(rest) > 0 do name = rest[0]
		cmd_init(name)

	case "add":
		if len(rest) == 0 {
			fmt.eprintln("Usage: opm add <package-or-git-url>")
			os.exit(1)
		}
		if !pkg.add_package(rest[0]) do os.exit(1)

	case "install":
		if !pkg.install_all() do os.exit(1)

	case "update":
		if !pkg.update_packages(rest) do os.exit(1)

	case "remove":
		if len(rest) == 0 {
			fmt.eprintln("Usage: opm remove <name>")
			os.exit(1)
		}
		if !pkg.remove_package(rest[0]) do os.exit(1)

	case "gen":
		if !cmd_gen(rest) do os.exit(1)

	case "search":
		query := ""
		if len(rest) > 0 do query = rest[0]
		cmd_search(query)

	case "list", "ls":
		if !cli.list_packages(rest) do os.exit(1)

	case "check":
		if !cli.check_packages(rest) do os.exit(1)

	case "doctor":
		cli.doctor()

	case "help", "--help", "-h":
		fmt.print(USAGE)

	case:
		fmt.eprintfln("Unknown command: %s\nRun 'opm help' for usage.", cmd)
		os.exit(1)
	}
}

cmd_init :: proc(name: string) {
	manifest_path := "opm.toml"
	if _, err := os.stat(manifest_path, context.temp_allocator); err == nil {
		fmt.eprintfln("'%s' already exists.", manifest_path)
		os.exit(1)
	}

	m := cfg.make_default_manifest(name)
	defer cfg.destroy_manifest(&m)

	if !cfg.save_manifest(manifest_path, &m) {
		fmt.eprintfln("Failed to write %s", manifest_path)
		os.exit(1)
	}

	fmt.printfln("Initialized opm project '%s' → %s", name, manifest_path)
	fmt.println("Next steps:")
	fmt.println("  opm add clay             # install a community binding")
	fmt.println("  opm gen include/lib.h    # generate bindings from a C header")
}

cmd_gen :: proc(args: []string) -> bool {
	if len(args) == 0 {
		fmt.eprintln("Usage: opm gen <header.h> [--pkg <name>] [--lib <name>] [--prefix <str>] [--out <dir>] [-I<dir>]")
		fmt.eprintln("       opm gen --rust <crate_dir> [--pkg <name>] [--lib <name>] [--out <dir>]")
		return false
	}

	// Parse arguments
	is_rust := false
	crate_or_header := ""
	opts := gen.Generator_Options{
		headers = make([dynamic]string, context.temp_allocator),
		include_dirs = make([dynamic]string, context.temp_allocator),
		extra_clang_args = make([dynamic]string, context.temp_allocator),
	}

	i := 0
	for i < len(args) {
		arg := args[i]
		switch {
		case arg == "--rust":
			is_rust = true
			i += 1
			if i < len(args) {
				crate_or_header = args[i]
			}
		case arg == "--pkg":
			i += 1
			if i < len(args) do opts.package_name = args[i]
		case arg == "--lib":
			i += 1
			if i < len(args) do opts.lib_name = args[i]
		case arg == "--prefix":
			i += 1
			if i < len(args) do opts.prefix_strip = args[i]
		case arg == "--out":
			i += 1
			if i < len(args) do opts.output_dir = args[i]
		case strings.has_prefix(arg, "-I"):
			append(&opts.include_dirs, arg[2:])
		case !strings.has_prefix(arg, "-"):
			if crate_or_header == "" {
				crate_or_header = arg
			}
		}
		i += 1
	}

	if crate_or_header == "" {
		fmt.eprintln("Error: No header or crate directory specified.")
		return false
	}

	// Derive defaults
	base := crate_or_header
	if !is_rust {
		// Strip directory and extension from header path
		last_slash := strings.last_index_byte(base, '/')
		if last_slash >= 0 do base = base[last_slash+1:]
		dot := strings.last_index_byte(base, '.')
		if dot >= 0 do base = base[:dot]
	} else {
		last_slash := strings.last_index_byte(base, '/')
		if last_slash >= 0 do base = base[last_slash+1:]
	}

	if opts.package_name == "" do opts.package_name = base
	if opts.lib_name == "" do opts.lib_name = opts.package_name
	if opts.output_dir == "" {
		opts.output_dir = strings.concatenate({"./bindings/", opts.package_name})
	}

	if is_rust {
		return gen.generate_rust_bindings(crate_or_header, opts)
	}

	// C/C++ header generation
	append(&opts.headers, crate_or_header)
	parsed, ok := gen.parse_clang_ast_for_header(crate_or_header, opts.include_dirs[:])
	if !ok do return false
	defer gen.destroy_parsed_header(&parsed)

	_, emit_ok := gen.emit_odin_bindings(&parsed, opts)
	return emit_ok
}

cmd_search :: proc(query: string) {
	if query == "" {
		fmt.println("Curated Odin binding packages in OPM registry:\n")
		fmt.printfln("  %-18s  %-18s  %s", "Package", "Category", "Description")
		fmt.printfln("  %-18s  %-18s  %s", "-------", "--------", "-----------")
		for p in pkg.KNOWN_PACKAGES {
			fmt.printfln("  %-18s  %-18s  %s", p.name, fmt.tprintf("[%s]", p.category), p.description)
		}
	} else {
		results := pkg.search_known_packages(query)
		if len(results) == 0 {
			fmt.printfln("No packages found matching '%s'.", query)
		} else {
			fmt.printfln("Packages matching '%s':\n", query)
			fmt.printfln("  %-18s  %-18s  %s", "Package", "Category", "Description")
			fmt.printfln("  %-18s  %-18s  %s", "-------", "--------", "-----------")
			for p in results {
				fmt.printfln("  %-18s  %-18s  %s", p.name, fmt.tprintf("[%s]", p.category), p.description)
			}
		}
	}
}
