package pkg

import "core:fmt"
import "core:os"
import "core:path/filepath"
import "core:strings"
import "../config"

install_all :: proc(manifest_path := "opm.toml", lock_path := "opm.lock") -> bool {
	m, m_ok := config.load_manifest(manifest_path)
	if !m_ok {
		fmt.eprintfln("Error: Could not read '%s'. Run 'opm init' first.", manifest_path)
		return false
	}
	defer config.destroy_manifest(&m)

	lf, _ := config.load_lockfile(lock_path)
	defer config.destroy_lockfile(&lf)

	bindings_dir := m.collections_dir != "" ? m.collections_dir : "./bindings"
	os.make_directory_all(bindings_dir)

	fmt.printfln("Resolving dependencies for %s (into %s)...", m.name, bindings_dir)

	updated_any := false
	for name, dep in m.dependencies {
		target_dir, _ := filepath.join({bindings_dir, name}, context.temp_allocator)

		// Check if already installed
		if os.is_dir(target_dir) {
			if _, locked := lf.packages[name]; locked {
				fmt.printfln("  -> %s is up to date.", name)
				continue
			}
		}

		fmt.printfln("  -> Installing binding: %s", name)
		sha, ok := fetch_binding(name, dep, target_dir)
		if !ok {
			fmt.eprintfln("Failed to install binding: %s", name)
			return false
		}

		// Update lockfile
		source_str := dep.git != "" ? dep.git : (dep.path != "" ? dep.path : name)
		tag_str := dep.tag != "" ? dep.tag : dep.branch
		lf.packages[strings.clone(name)] = config.Locked_Package{
			name = strings.clone(name),
			source = strings.clone(source_str),
			commit = sha,
			tag = strings.clone(tag_str),
		}
		updated_any = true
	}

	if updated_any {
		config.save_lockfile(lock_path, &lf)
		fmt.printfln("Updated %s successfully.", lock_path)
	}

	fmt.println("All bindings installed successfully.")
	fmt.printfln("To use with Odin, pass: -collection:bindings=%s", bindings_dir)
	return true
}

add_package :: proc(pkg_arg: string, manifest_path := "opm.toml", lock_path := "opm.lock") -> bool {
	m, m_ok := config.load_manifest(manifest_path)
	if !m_ok {
		m = config.make_default_manifest("odin_project")
	}
	defer config.destroy_manifest(&m)

	lf, _ := config.load_lockfile(lock_path)
	defer config.destroy_lockfile(&lf)

	bindings_dir := m.collections_dir != "" ? m.collections_dir : "./bindings"
	os.make_directory_all(bindings_dir)

	pkg_name := pkg_arg
	dep := config.Dependency{}

	// Check if pkg_arg is a git URL
	if strings.has_prefix(pkg_arg, "https://") || strings.has_prefix(pkg_arg, "git@") || strings.has_suffix(pkg_arg, ".git") {
		dep.git = strings.clone(pkg_arg)
		base := filepath.base(pkg_arg)
		base = strings.trim_suffix(base, ".git")
		base = strings.trim_prefix(base, "odin-")
		pkg_name = base
	} else if known, found := lookup_known_package(pkg_arg); found {
		pkg_name = known.name
		dep.git = strings.clone(known.git)
		dep.tag = strings.clone(known.default_tag)
		dep.path = strings.clone(known.subpath)
	} else {
		// Assume GitHub shorthand: e.g. "github.com/user/odin-raylib" or "user/odin-raylib"
		if strings.contains(pkg_arg, "/") {
			if !strings.has_prefix(pkg_arg, "https://") {
				dep.git = fmt.tprintf("https://%s", pkg_arg)
			}
			base := filepath.base(pkg_arg)
			base = strings.trim_suffix(base, ".git")
			base = strings.trim_prefix(base, "odin-")
			pkg_name = base
		} else {
			fmt.eprintfln("Error: Unknown package '%s'. Specify a git URL or choose a registered package.", pkg_arg)
			return false
		}
	}

	target_dir, _ := filepath.join({bindings_dir, pkg_name}, context.temp_allocator)
	sha, ok := fetch_binding(pkg_name, dep, target_dir)
	if !ok {
		return false
	}

	// Record in manifest
	m.dependencies[strings.clone(pkg_name)] = dep
	config.save_manifest(manifest_path, &m)

	// Record in lockfile
	lf.packages[strings.clone(pkg_name)] = config.Locked_Package{
		name = strings.clone(pkg_name),
		source = strings.clone(dep.git),
		commit = sha,
		tag = strings.clone(dep.tag),
	}
	config.save_lockfile(lock_path, &lf)

	fmt.printfln("Added '%s' to %s and downloaded to %s.", pkg_name, manifest_path, target_dir)
	fmt.printfln("Use in your code: import \"bindings:%s\"", pkg_name)
	return true
}

remove_package :: proc(pkg_name: string, manifest_path := "opm.toml", lock_path := "opm.lock") -> bool {
	m, m_ok := config.load_manifest(manifest_path)
	if !m_ok {
		fmt.eprintfln("Error: Could not load '%s'", manifest_path)
		return false
	}
	defer config.destroy_manifest(&m)

	if _, exists := m.dependencies[pkg_name]; !exists {
		fmt.eprintfln("Package '%s' is not in %s", pkg_name, manifest_path)
		return false
	}

	delete_key(&m.dependencies, pkg_name)
	config.save_manifest(manifest_path, &m)

	lf, lf_ok := config.load_lockfile(lock_path)
	if lf_ok {
		delete_key(&lf.packages, pkg_name)
		config.save_lockfile(lock_path, &lf)
		config.destroy_lockfile(&lf)
	}

	bindings_dir := m.collections_dir != "" ? m.collections_dir : "./bindings"
	target_dir, _ := filepath.join({bindings_dir, pkg_name}, context.temp_allocator)
	if os.is_dir(target_dir) {
		os.remove_all(target_dir)
	}

	fmt.printfln("Removed '%s' from %s and %s.", pkg_name, manifest_path, target_dir)
	return true
}

update_packages :: proc(pkg_names: []string = {}, manifest_path := "opm.toml", lock_path := "opm.lock") -> bool {
	m, m_ok := config.load_manifest(manifest_path)
	if !m_ok {
		fmt.eprintfln("Error: Could not read '%s'. Run 'opm init' first.", manifest_path)
		return false
	}
	defer config.destroy_manifest(&m)

	lf, _ := config.load_lockfile(lock_path)
	defer config.destroy_lockfile(&lf)

	bindings_dir := m.collections_dir != "" ? m.collections_dir : "./bindings"
	os.make_directory_all(bindings_dir)

	fmt.printfln("Updating dependencies for %s (in %s)...", m.name, bindings_dir)

	updated_any := false
	for name, dep in m.dependencies {
		// If specific packages were requested, skip others
		if len(pkg_names) > 0 {
			found := false
			for req in pkg_names {
				if req == name {
					found = true
					break
				}
			}
			if !found do continue
		}

		target_dir, _ := filepath.join({bindings_dir, name}, context.temp_allocator)

		prev_commit := ""
		if locked, is_locked := lf.packages[name]; is_locked {
			prev_commit = locked.commit
		}

		fmt.printfln("  -> Updating binding: %s", name)
		if os.is_dir(target_dir) {
			os.remove_all(target_dir)
		}

		sha, ok := fetch_binding(name, dep, target_dir)
		if !ok {
			fmt.eprintfln("Failed to update binding: %s", name)
			return false
		}

		if prev_commit != "" && prev_commit == sha {
			fmt.printfln("     Already at latest commit (%s).", sha[:min(8, len(sha))])
		} else if prev_commit != "" {
			fmt.printfln("     Updated commit: %s -> %s", prev_commit[:min(8, len(prev_commit))], sha[:min(8, len(sha))])
		} else {
			fmt.printfln("     Installed at commit: %s", sha[:min(8, len(sha))])
		}

		source_str := dep.git != "" ? dep.git : name
		tag_str := dep.tag != "" ? dep.tag : dep.branch
		lf.packages[strings.clone(name)] = config.Locked_Package{
			name = strings.clone(name),
			source = strings.clone(source_str),
			commit = sha,
			tag = strings.clone(tag_str),
		}
		updated_any = true
	}

	if updated_any {
		config.save_lockfile(lock_path, &lf)
		fmt.printfln("Updated %s successfully.", lock_path)
	}

	fmt.println("All requested bindings updated successfully.")
	return true
}
