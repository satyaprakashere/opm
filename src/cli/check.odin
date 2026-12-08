package cli

import "core:fmt"
import "core:os"
import "core:path/filepath"
import "core:slice"
import "core:strings"
import "../config"

Check_Status :: enum {
	OK,
	Warning,
	Error,
}

Check_Options :: struct {
	target_dir:         string,
	use_bundled:        bool,
	use_bindings:       bool,
	compiler_target:    string,
	warnings_as_errors: bool,
	verbose:            bool,
	package_filters:    [dynamic]string,
}

Subpackage_Check_Result :: struct {
	subpath:         string,
	status:          Check_Status,
	compiler_output: string,
}

Package_Check_Result :: struct {
	package_name: string,
	status:       Check_Status,
	subresults:   [dynamic]Subpackage_Check_Result,
}

parse_check_options :: proc(args: []string) -> (Check_Options, bool) {
	options := Check_Options{
		package_filters = make([dynamic]string, context.temp_allocator),
	}

	argument_index := 0
	for argument_index < len(args) {
		argument := args[argument_index]
		switch argument {
		case "--dir":
			argument_index += 1
			if argument_index >= len(args) {
				fmt.eprintln("Error: --dir requires a directory path.")
				return options, false
			}
			options.target_dir = args[argument_index]
		case "--bundled", "--packages":
			options.use_bundled = true
		case "--bindings":
			options.use_bindings = true
		case "--target":
			argument_index += 1
			if argument_index >= len(args) {
				fmt.eprintln("Error: --target requires a target name (e.g. wasi_wasm32).")
				return options, false
			}
			options.compiler_target = args[argument_index]
		case "--strict", "--warnings-as-errors":
			options.warnings_as_errors = true
		case "--verbose", "-v":
			options.verbose = true
		case "--help", "-h":
			print_check_usage()
			return options, false
		case:
			if strings.has_prefix(argument, "-") {
				fmt.eprintfln("Unknown option for 'opm check': %s", argument)
				print_check_usage()
				return options, false
			}
			append(&options.package_filters, argument)
		}
		argument_index += 1
	}

	return options, true
}

print_check_usage :: proc() {
	fmt.println("Usage: opm check [options] [package...]")
	fmt.println("")
	fmt.println("Check Odin binding packages for compiler warnings or errors using 'odin check'.")
	fmt.println("")
	fmt.println("Options:")
	fmt.println("  --dir <path>                 Check packages in a specific directory")
	fmt.println("  --bundled, --packages        Check locally bundled packages in packages/")
	fmt.println("  --bindings                   Check installed project bindings (./bindings)")
	fmt.println("  --target <target>            Pass -target:<target> to 'odin check'")
	fmt.println("  --strict, --warnings-as-errors  Exit non-zero if any warnings are found")
	fmt.println("  --verbose, -v                Show full compiler diagnostics for all findings")
}

check_packages :: proc(args: []string) -> bool {
	options, parse_ok := parse_check_options(args)
	if !parse_ok do return false

	root_dir, root_ok := resolve_check_root_dir(options)
	if !root_ok {
		return false
	}

	package_names: [dynamic]string
	if len(options.package_filters) > 0 {
		package_names = options.package_filters
	} else {
		package_names = list_subdirectories(root_dir)
	}

	if len(package_names) == 0 {
		fmt.printfln("No packages found to check in '%s'.", root_dir)
		return true
	}

	// Print Odin compiler version for context (especially useful after compiler updates)
	odin_version := get_odin_version_line()
	if odin_version != "" {
		fmt.printfln("Checking %d package(s) in '%s' with %s...\n", len(package_names), root_dir, odin_version)
	} else {
		fmt.printfln("Checking %d package(s) in '%s'...\n", len(package_names), root_dir)
	}

	ok_count := 0
	warning_count := 0
	error_count := 0

	results := make([dynamic]Package_Check_Result, context.temp_allocator)
	for package_name in package_names {
		package_path, _ := filepath.join({root_dir, package_name}, context.temp_allocator)
		if !os.is_dir(package_path) {
			fmt.printfln("  [ERR ] %-18s  Directory not found: %s", package_name, package_path)
			error_count += 1
			continue
		}

		result := check_single_package(package_name, package_path, options)
		append(&results, result)

		switch result.status {
		case .OK:
			ok_count += 1
			fmt.printfln("  [ OK ] %-18s  (%d target(s))", package_name, len(result.subresults))
		case .Warning:
			warning_count += 1
			fmt.printfln("  [WARN] %-18s  (%d target(s))", package_name, len(result.subresults))
		case .Error:
			error_count += 1
			fmt.printfln("  [ERR ] %-18s  (%d target(s))", package_name, len(result.subresults))
		}

		// Print diagnostics for warnings and errors
		for subresult in result.subresults {
			if subresult.status == .OK do continue
			if subresult.compiler_output == "" do continue

			if subresult.subpath != "" {
				fmt.printfln("         -> subpackage '%s':", subresult.subpath)
			}
			print_indented_diagnostics(subresult.compiler_output, options.verbose)
		}
	}

	fmt.println("")
	fmt.printfln("Summary: %d ok, %d with warnings, %d with errors (total %d).",
		ok_count, warning_count, error_count, ok_count + warning_count + error_count)

	if error_count > 0 {
		return false
	}
	if options.warnings_as_errors && warning_count > 0 {
		return false
	}
	return true
}

resolve_check_root_dir :: proc(options: Check_Options) -> (string, bool) {
	if options.target_dir != "" {
		if !os.is_dir(options.target_dir) {
			fmt.eprintfln("Error: Directory '%s' does not exist.", options.target_dir)
			return "", false
		}
		return options.target_dir, true
	}

	if options.use_bundled {
		bundled_root, found := resolve_bundled_packages_root()
		if !found {
			fmt.eprintln("Error: Could not find bundled packages/ directory.")
			return "", false
		}
		return bundled_root, true
	}

	if options.use_bindings {
		collections_dir := resolve_project_collections_dir()
		if !os.is_dir(collections_dir) {
			fmt.eprintfln("Error: Bindings directory '%s' does not exist.", collections_dir)
			return "", false
		}
		return collections_dir, true
	}

	// Auto-detect: opm.toml -> ./bindings -> packages/
	if os.is_file("opm.toml") {
		collections_dir := resolve_project_collections_dir()
		if os.is_dir(collections_dir) {
			return collections_dir, true
		}
	}

	if os.is_dir("bindings") {
		return "bindings", true
	}

	if bundled_root, found := resolve_bundled_packages_root(); found {
		return bundled_root, true
	}

	fmt.eprintln("Error: No ./bindings or packages/ directory found. Specify --dir <path>.")
	return "", false
}

resolve_project_collections_dir :: proc() -> string {
	if os.is_file("opm.toml") {
		manifest, ok := config.load_manifest("opm.toml")
		if ok {
			defer config.destroy_manifest(&manifest)
			if manifest.collections_dir != "" {
				return strings.clone(manifest.collections_dir, context.temp_allocator)
			}
		}
	}
	return "./bindings"
}

check_single_package :: proc(package_name: string, package_path: string, options: Check_Options) -> Package_Check_Result {
	result := Package_Check_Result{
		package_name = package_name,
		status = .OK,
		subresults = make([dynamic]Subpackage_Check_Result, context.temp_allocator),
	}

	targets := collect_check_targets(package_path)
	if len(targets) == 0 {
		append(&result.subresults, Subpackage_Check_Result{
			subpath = "",
			status = .Error,
			compiler_output = "No .odin files found in package directory or immediate subpackages.",
		})
		result.status = .Error
		return result
	}

	for target_rel in targets {
		check_dir := package_path
		if target_rel != "" {
			check_dir, _ = filepath.join({package_path, target_rel}, context.temp_allocator)
		}

		subresult := run_odin_check_on_dir(check_dir, target_rel, options.compiler_target)
		append(&result.subresults, subresult)

		if subresult.status == .Error {
			result.status = .Error
		} else if subresult.status == .Warning && result.status == .OK {
			result.status = .Warning
		}
	}

	return result
}

collect_check_targets :: proc(package_path: string) -> [dynamic]string {
	targets := make([dynamic]string, context.temp_allocator)

	// If the root directory itself has .odin files, check the root package directly.
	if directory_has_direct_odin_files(package_path) {
		append(&targets, "")
		return targets
	}

	// Otherwise inspect immediate subdirectories (for multi-subpackage layouts like wasix, fmod, mimalloc).
	subdirs := list_subdirectories(package_path)
	for subdir in subdirs {
		if is_non_library_subdir(subdir) do continue
		sub_path, _ := filepath.join({package_path, subdir}, context.temp_allocator)
		if directory_has_direct_odin_files(sub_path) {
			append(&targets, subdir)
		}
	}

	return targets
}

is_non_library_subdir :: proc(name: string) -> bool {
	lower := strings.to_lower(name, context.temp_allocator)
	switch lower {
	case "example", "examples", "test", "tests", "addons", "docs", "doc":
		return true
	}
	return false
}

directory_has_direct_odin_files :: proc(directory: string) -> bool {
	handle, open_err := os.open(directory)
	if open_err != nil do return false
	defer os.close(handle)

	entries, read_err := os.read_dir(handle, -1, context.temp_allocator)
	if read_err != nil do return false

	for entry in entries {
		if entry.type != .Directory && strings.has_suffix(entry.name, ".odin") {
			return true
		}
	}
	return false
}

detect_wasm32_build_tag :: proc(directory: string) -> bool {
	handle, open_err := os.open(directory)
	if open_err != nil do return false
	defer os.close(handle)

	entries, read_err := os.read_dir(handle, -1, context.temp_allocator)
	if read_err != nil do return false

	for entry in entries {
		if entry.type == .Directory || !strings.has_suffix(entry.name, ".odin") do continue
		file_path, _ := filepath.join({directory, entry.name}, context.temp_allocator)
		data, read_file_err := os.read_entire_file(file_path, context.temp_allocator)
		if read_file_err != nil do continue

		content := string(data)
		// Inspect the header lines for #+build wasm32
		line_count := 0
		for line in strings.split_lines_iterator(&content) {
			trimmed := strings.trim_space(line)
			if strings.has_prefix(trimmed, "#+build") && strings.contains(trimmed, "wasm32") {
				return true
			}
			line_count += 1
			if line_count >= 10 do break
		}
	}
	return false
}

run_odin_check_on_dir :: proc(check_dir: string, subpath: string, explicit_target: string) -> Subpackage_Check_Result {
	cmd := make([dynamic]string, context.temp_allocator)
	append(&cmd, "odin", "check", check_dir, "-no-entry-point")

	effective_target := explicit_target
	if effective_target == "" && detect_wasm32_build_tag(check_dir) {
		effective_target = "wasi_wasm32"
	}
	if effective_target != "" {
		append(&cmd, fmt.tprintf("-target:%s", effective_target))
	}

	desc := os.Process_Desc{command = cmd[:]}
	state, stdout, stderr, exec_err := os.process_exec(desc, context.temp_allocator)

	combined_parts := make([dynamic]string, context.temp_allocator)
	out_trimmed := strings.trim_space(string(stdout))
	err_trimmed := strings.trim_space(string(stderr))
	if out_trimmed != "" do append(&combined_parts, out_trimmed)
	if err_trimmed != "" do append(&combined_parts, err_trimmed)
	combined := strings.join(combined_parts[:], "\n", context.temp_allocator)

	if exec_err != nil || !state.success {
		if combined == "" {
			combined = "odin check exited with non-zero status."
		}
		return Subpackage_Check_Result{
			subpath = subpath,
			status = .Error,
			compiler_output = combined,
		}
	}

	if combined != "" {
		return Subpackage_Check_Result{
			subpath = subpath,
			status = .Warning,
			compiler_output = combined,
		}
	}

	return Subpackage_Check_Result{
		subpath = subpath,
		status = .OK,
		compiler_output = "",
	}
}

print_indented_diagnostics :: proc(output: string, verbose: bool) {
	lines := strings.split_lines(output, context.temp_allocator)
	max_lines := verbose ? len(lines) : min(len(lines), 8)
	for index := 0; index < max_lines; index += 1 {
		fmt.printfln("         %s", lines[index])
	}
	if !verbose && len(lines) > max_lines {
		fmt.printfln("         ... (%d more lines; pass --verbose to view all)", len(lines) - max_lines)
	}
}

get_odin_version_line :: proc() -> string {
	desc := os.Process_Desc{command = {"odin", "version"}}
	state, stdout, _, err := os.process_exec(desc, context.temp_allocator)
	if err != nil || !state.success do return ""
	trimmed := strings.trim_space(string(stdout))
	if newline := strings.index_byte(trimmed, '\n'); newline > 0 {
		trimmed = strings.trim_space(trimmed[:newline])
	}
	return trimmed
}
