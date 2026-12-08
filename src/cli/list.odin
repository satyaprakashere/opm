package cli

import "core:fmt"
import "core:os"
import "core:path/filepath"
import "core:slice"
import "core:strings"
import "../config"
import "../pkg"

List_Options :: struct {
	show_registry: bool,
	show_bundled:  bool,
	target_dir:    string,
}

parse_list_options :: proc(args: []string) -> (List_Options, bool) {
	options := List_Options{}
	argument_index := 0
	for argument_index < len(args) {
		argument := args[argument_index]
		switch argument {
		case "--registry", "--all", "-a":
			options.show_registry = true
		case "--bundled", "--packages":
			options.show_bundled = true
		case "--dir":
			argument_index += 1
			if argument_index >= len(args) {
				fmt.eprintln("Error: --dir requires a directory path.")
				return options, false
			}
			options.target_dir = args[argument_index]
		case "--help", "-h":
			print_list_usage()
			return options, false
		case:
			fmt.eprintfln("Unknown option for 'opm list': %s", argument)
			print_list_usage()
			return options, false
		}
		argument_index += 1
	}
	return options, true
}

print_list_usage :: proc() {
	fmt.println("Usage: opm list [options]")
	fmt.println("")
	fmt.println("Options:")
	fmt.println("  --registry, --all   List all packages in the curated OPM registry")
	fmt.println("  --bundled           List locally bundled packages in packages/")
	fmt.println("  --dir <path>        List packages in a specific directory")
}

list_packages :: proc(args: []string) -> bool {
	options, ok := parse_list_options(args)
	if !ok do return false

	if options.show_registry {
		list_registry_packages()
		return true
	}

	if options.target_dir != "" {
		return list_directory_packages(options.target_dir, fmt.tprintf("Packages in %s", options.target_dir))
	}

	if options.show_bundled {
		bundled_root, found := resolve_bundled_packages_root()
		if !found {
			fmt.eprintln("No bundled packages directory found.")
			return false
		}
		return list_directory_packages(bundled_root, fmt.tprintf("Bundled packages (%s)", bundled_root))
	}

	// Default behavior: inspect project manifest if present, otherwise bindings/ or packages/
	if os.is_file("opm.toml") {
		return list_project_packages()
	}

	if os.is_dir("bindings") {
		return list_directory_packages("bindings", "Installed bindings (./bindings)")
	}

	if bundled_root, found := resolve_bundled_packages_root(); found {
		return list_directory_packages(bundled_root, fmt.tprintf("Bundled packages (%s)", bundled_root))
	}

	fmt.println("No opm.toml, ./bindings, or bundled packages/ directory found in current workspace.")
	fmt.println("Run 'opm list --registry' to view all curated registry packages.")
	return true
}

list_registry_packages :: proc() {
	fmt.printfln("Curated OPM Registry (%d packages):\n", len(pkg.KNOWN_PACKAGES))
	fmt.printfln("  %-18s  %-20s  %-8s  %s", "Package", "Category", "Bundled", "Source")
	fmt.printfln("  %-18s  %-20s  %-8s  %s", "-------", "--------", "-------", "------")
	for entry in pkg.KNOWN_PACKAGES {
		_, is_bundled := pkg.find_bundled_package_dir(entry.name)
		bundled_label := is_bundled ? "yes" : "no"
		fmt.printfln("  %-18s  %-20s  %-8s  %s", entry.name, entry.category, bundled_label, entry.git)
	}
}

list_project_packages :: proc() -> bool {
	manifest, manifest_ok := config.load_manifest("opm.toml")
	if !manifest_ok {
		fmt.eprintln("Error: Failed to parse opm.toml.")
		return false
	}
	defer config.destroy_manifest(&manifest)

	lockfile, _ := config.load_lockfile("opm.lock")
	defer config.destroy_lockfile(&lockfile)

	collections_dir := manifest.collections_dir != "" ? manifest.collections_dir : "./bindings"

	fmt.printfln("Project: %s (collections: %s)\n", manifest.name, collections_dir)

	if len(manifest.dependencies) == 0 {
		fmt.println("  No dependencies declared in opm.toml.")
	} else {
		dep_names := make([dynamic]string, context.temp_allocator)
		for dep_name in manifest.dependencies {
			append(&dep_names, dep_name)
		}
		slice.sort(dep_names[:])

		fmt.printfln("  %-18s  %-12s  %-16s  %s", "Package", "Status", "Version/Commit", "Source")
		fmt.printfln("  %-18s  %-12s  %-16s  %s", "-------", "------", "--------------", "------")

		for dep_name in dep_names {
			dep := manifest.dependencies[dep_name]
			install_path, _ := filepath.join({collections_dir, dep_name}, context.temp_allocator)
			status := os.is_dir(install_path) ? "installed" : "missing"

			version_info := "-"
			if locked, is_locked := lockfile.packages[dep_name]; is_locked {
				if locked.commit != "" {
					limit := min(len(locked.commit), 14)
					version_info = locked.commit[:limit]
				} else if locked.tag != "" {
					version_info = locked.tag
				}
			} else if dep.tag != "" {
				version_info = dep.tag
			} else if dep.version != "" {
				version_info = dep.version
			}

			source := dep.git != "" ? dep.git : "registry"
			fmt.printfln("  %-18s  %-12s  %-16s  %s", dep_name, status, version_info, source)
		}
	}

	// Also show any extra directories in collections_dir (e.g. generated bindings)
	if os.is_dir(collections_dir) {
		extra_dirs := list_subdirectories(collections_dir)
		untracked := make([dynamic]string, context.temp_allocator)
		for dir_name in extra_dirs {
			if _, declared := manifest.dependencies[dir_name]; !declared {
				append(&untracked, dir_name)
			}
		}
		if len(untracked) > 0 {
			fmt.println("\nAdditional local bindings:")
			for dir_name in untracked {
				fmt.printfln("  - %s (%s/%s)", dir_name, collections_dir, dir_name)
			}
		}
	}

	return true
}

list_directory_packages :: proc(directory: string, header: string) -> bool {
	if !os.is_dir(directory) {
		fmt.eprintfln("Error: Directory '%s' does not exist.", directory)
		return false
	}

	subdirectories := list_subdirectories(directory)
	if len(subdirectories) == 0 {
		fmt.printfln("%s: (no packages found)", header)
		return true
	}

	fmt.printfln("%s (%d packages):\n", header, len(subdirectories))
	fmt.printfln("  %-18s  %-22s  %s", "Package", "Category", "Files")
	fmt.printfln("  %-18s  %-22s  %s", "-------", "--------", "-----")

	for package_name in subdirectories {
		package_path, _ := filepath.join({directory, package_name}, context.temp_allocator)
		odin_file_count := count_odin_files_recursive(package_path)

		category := "Local / Custom"
		if known, found := pkg.lookup_known_package(package_name); found {
			category = known.category
		}

		fmt.printfln("  %-18s  %-22s  %d .odin file(s)", package_name, category, odin_file_count)
	}

	return true
}

resolve_bundled_packages_root :: proc() -> (string, bool) {
	env_dir := os.get_env("OPM_PACKAGES_DIR", context.temp_allocator)
	if env_dir != "" && os.is_dir(env_dir) {
		return env_dir, true
	}
	if os.is_dir("packages") {
		return "packages", true
	}
	abs_exe, _ := filepath.abs(os.args[0], context.temp_allocator)
	exe_dir := filepath.dir(abs_exe)
	candidate_one, _ := filepath.join({exe_dir, "packages"}, context.temp_allocator)
	if os.is_dir(candidate_one) {
		return candidate_one, true
	}
	candidate_two, _ := filepath.join({exe_dir, "..", "packages"}, context.temp_allocator)
	if os.is_dir(candidate_two) {
		return candidate_two, true
	}
	return "", false
}

list_subdirectories :: proc(parent_dir: string) -> [dynamic]string {
	result := make([dynamic]string, context.temp_allocator)
	handle, open_err := os.open(parent_dir)
	if open_err != nil do return result
	defer os.close(handle)

	entries, read_err := os.read_dir(handle, -1, context.temp_allocator)
	if read_err != nil do return result

	for entry in entries {
		if entry.type == .Directory && !strings.has_prefix(entry.name, ".") {
			append(&result, entry.name)
		}
	}
	slice.sort(result[:])
	return result
}

count_odin_files_recursive :: proc(directory: string) -> int {
	handle, open_err := os.open(directory)
	if open_err != nil do return 0
	defer os.close(handle)

	entries, read_err := os.read_dir(handle, -1, context.temp_allocator)
	if read_err != nil do return 0

	total := 0
	for entry in entries {
		if strings.has_prefix(entry.name, ".") do continue
		if entry.type == .Directory {
			sub_path, _ := filepath.join({directory, entry.name}, context.temp_allocator)
			total += count_odin_files_recursive(sub_path)
		} else if strings.has_suffix(entry.name, ".odin") {
			total += 1
		}
	}
	return total
}
