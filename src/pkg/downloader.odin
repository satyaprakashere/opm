package pkg

import "core:fmt"
import "core:os"
import "core:path/filepath"
import "core:strings"
import "../config"

Exec_Result :: struct {
	stdout:    string,
	exit_code: int,
	success:   bool,
}

exec_cmd :: proc(args: []string, working_dir := "", allocator := context.allocator) -> Exec_Result {
	desc := os.Process_Desc{
		command = args,
		working_dir = working_dir,
	}
	state, stdout, stderr, err := os.process_exec(desc, allocator)
	defer delete(stderr, allocator)
	if err != nil {
		delete(stdout, allocator)
		return Exec_Result{stdout = "", exit_code = -1, success = false}
	}
	return Exec_Result{
		stdout = string(stdout),
		exit_code = state.exit_code,
		success = state.success,
	}
}

find_bundled_package_dir :: proc(name: string) -> (string, bool) {
	// 1. Environment variable override
	env_dir := os.get_env("OPM_PACKAGES_DIR", context.temp_allocator)
	if env_dir != "" {
		p, _ := filepath.join({env_dir, name}, context.temp_allocator)
		if os.is_dir(p) do return p, true
	}

	// 2. Local workspace packages/<name>
	local_p, _ := filepath.join({"packages", name}, context.temp_allocator)
	if os.is_dir(local_p) do return local_p, true

	// 3. Beside opm executable (<exe_dir>/packages/<name> or <exe_dir>/../packages/<name>)
	abs_exe, _ := filepath.abs(os.args[0], context.temp_allocator)
	exe_dir := filepath.dir(abs_exe)
	cand1, _ := filepath.join({exe_dir, "packages", name}, context.temp_allocator)
	if os.is_dir(cand1) do return cand1, true
	cand2, _ := filepath.join({exe_dir, "..", "packages", name}, context.temp_allocator)
	if os.is_dir(cand2) do return cand2, true

	return "", false
}

// Download or vendor a package into target_dir
fetch_binding :: proc(
	name: string,
	dep: config.Dependency,
	target_dir: string,
) -> (commit_sha: string, success: bool) {
	// 0. Local workspace path override (e.g. path = "../odin-wasix" with no git URL)
	if dep.git == "" && dep.path != "" && os.is_dir(dep.path) {
		fmt.printfln("Installing %s from local workspace path (%s)...", name, dep.path)
		os.make_directory_all(target_dir)
		if !copy_dir_contents(dep.path, target_dir) {
			fmt.eprintfln("Failed to copy local package files for %s from %s", name, dep.path)
			return "", false
		}
		return strings.clone("local-path"), true
	}

	// Check for bundled bindings for packages without official Odin repos
	if known, found := lookup_known_package(name); found {
		if !known.is_official && (dep.git == "" || dep.git == known.git) {
			if bundled_dir, has_bundled := find_bundled_package_dir(name); has_bundled {
				fmt.printfln("Installing %s from bundled packages (%s)...", name, bundled_dir)
				os.make_directory_all(target_dir)
				if !copy_dir_contents(bundled_dir, target_dir) {
					fmt.eprintfln("Failed to copy bundled files for %s to %s", name, target_dir)
					return "", false
				}
				return strings.clone("bundled-v1.0.0"), true
			}
		}
	}

	// 1. Determine git repository URL and branch/tag
	git_url := dep.git
	tag_or_branch := dep.tag != "" ? dep.tag : dep.branch
	subpath := dep.path
	is_official := false

	if git_url == "" {
		// Check known packages registry
		if known, found := lookup_known_package(name); found {
			git_url = known.git
			is_official = known.is_official
			if tag_or_branch == "" do tag_or_branch = known.default_tag
			if subpath == "" do subpath = known.subpath
		} else {
			fmt.eprintfln("Error: No git repository specified for '%s' and not in known registry.", name)
			return "", false
		}
	}

	// 2. Clone to a temporary directory in ~/.opm/cache
	home := os.get_env("HOME", context.temp_allocator)
	cache_root, _ := filepath.join({home, ".opm", "cache", name}, context.temp_allocator)
	os.make_directory_all(cache_root)
	defer os.remove_all(cache_root)

	clone_cmd := make([dynamic]string, context.temp_allocator)
	append(&clone_cmd, "git", "clone", "--depth", "1")
	if tag_or_branch != "" {
		append(&clone_cmd, "--branch", tag_or_branch)
	}
	append(&clone_cmd, git_url, cache_root)

	if is_official {
		fmt.printfln("Fetching %s from official upstream (%s)...", name, git_url)
	} else {
		fmt.printfln("Fetching %s from %s...", name, git_url)
	}
	res := exec_cmd(clone_cmd[:])
	delete(res.stdout)
	if !res.success {
		fmt.eprintfln("Failed to clone %s (%s)", name, git_url)
		return "", false
	}

	// 3. Obtain the exact commit hash
	rev_cmd := []string{"git", "rev-parse", "HEAD"}
	rev_res := exec_cmd(rev_cmd, working_dir = cache_root)
	defer delete(rev_res.stdout)
	sha := strings.trim_space(rev_res.stdout)

	// 4. Source directory to copy from
	src_dir := cache_root
	if subpath != "" {
		src_dir, _ = filepath.join({cache_root, subpath}, context.temp_allocator)
	}

	// 5. Ensure target destination exists and copy binding files
	os.make_directory_all(target_dir)
	copy_ok := copy_dir_contents(src_dir, target_dir)
	if !copy_ok {
		fmt.eprintfln("Failed to copy binding files for %s to %s", name, target_dir)
		return "", false
	}

	return strings.clone(sha), true
}

copy_dir_contents :: proc(src: string, dst: string) -> bool {
	f, err := os.open(src)
	if err != nil do return false
	defer os.close(f)

	entries, r_err := os.read_dir(f, -1, context.temp_allocator)
	if r_err != nil do return false

	for entry in entries {
		if entry.name == ".git" do continue

		src_item, _ := filepath.join({src, entry.name}, context.temp_allocator)
		dst_item, _ := filepath.join({dst, entry.name}, context.temp_allocator)

		if entry.type == .Directory {
			os.make_directory_all(dst_item)
			if !copy_dir_contents(src_item, dst_item) {
				return false
			}
		} else {
			data, read_err := os.read_entire_file(src_item, context.temp_allocator)
			if read_err != nil do return false
			write_err := os.write_entire_file(dst_item, data)
			if write_err != nil do return false
		}
	}
	return true
}
