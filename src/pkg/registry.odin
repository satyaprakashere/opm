package pkg

import "core:strings"

Known_Package :: struct {
	name:        string,
	description: string,
	git:         string,
	subpath:     string,
	default_tag: string,
}

// Curated list of popular community Odin bindings
KNOWN_PACKAGES := []Known_Package{
	{
		name = "raylib",
		description = "Odin bindings for Raylib 5.0 (C graphics library)",
		git = "https://github.com/odin-lang/examples.git",
		subpath = "raylib",
		default_tag = "master",
	},
	{
		name = "sdl2",
		description = "Odin vendor/community bindings for SDL2",
		git = "https://github.com/odin-lang/Odin.git",
		subpath = "vendor/sdl2",
		default_tag = "master",
	},
	{
		name = "sdl3",
		description = "Odin bindings for SDL3",
		git = "https://github.com/colby/odin-sdl3.git",
		subpath = "",
		default_tag = "main",
	},
	{
		name = "sqlite3",
		description = "Odin bindings for SQLite3 (C library)",
		git = "https://github.com/odin-lang/Odin.git",
		subpath = "vendor/sqlite3",
		default_tag = "master",
	},
	{
		name = "imgui",
		description = "Odin bindings for Dear ImGui (via cimgui C-ABI)",
		git = "https://github.com/ThisIsRobok/odin-cimgui.git",
		subpath = "",
		default_tag = "main",
	},
	{
		name = "sokol",
		description = "Odin bindings for Sokol cross-platform C libraries",
		git = "https://github.com/floooh/sokol-odin.git",
		subpath = "",
		default_tag = "master",
	},
}

lookup_known_package :: proc(name: string) -> (Known_Package, bool) {
	for pkg in KNOWN_PACKAGES {
		if pkg.name == name {
			return pkg, true
		}
	}
	return Known_Package{}, false
}

search_known_packages :: proc(query: string) -> [dynamic]Known_Package {
	results := make([dynamic]Known_Package, context.temp_allocator)
	q_lower := strings.to_lower(query, context.temp_allocator)
	for pkg in KNOWN_PACKAGES {
		name_lower := strings.to_lower(pkg.name, context.temp_allocator)
		desc_lower := strings.to_lower(pkg.description, context.temp_allocator)
		if strings.contains(name_lower, q_lower) || strings.contains(desc_lower, q_lower) {
			append(&results, pkg)
		}
	}
	return results
}
