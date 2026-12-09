package pkg

import "core:strings"

Known_Package :: struct {
	name:        string,
	category:    string,
	description: string,
	git:         string,
	subpath:     string,
	default_tag: string,
	is_official: bool,
}

// Curated list of popular community Odin bindings (excluding libraries present in Odin vendor:)
KNOWN_PACKAGES := []Known_Package{
	// UI, Immediate-Mode & Layout
	{
		name = "clay",
		category = "UI / Layout",
		description = "High-performance flexbox-like declarative 2D UI layout in C (Official Odin bindings)",
		git = "https://github.com/nicbarker/clay.git",
		subpath = "bindings/odin/clay-odin",
		default_tag = "main",
		is_official = true,
	},
	{
		name = "imgui",
		category = "GUI",
		description = "Dear ImGui bloat-free immediate-mode GUI for tools and games (C-ABI)",
		git = "https://github.com/ThisDevDane/odin-imgui.git",
		subpath = "",
		default_tag = "master",
	},
	{
		name = "sokol",
		category = "Graphics / App",
		description = "Sokol cross-platform single-header C libraries (gfx, app, audio, time, fetch)",
		git = "https://github.com/floooh/sokol-odin.git",
		subpath = "sokol",
		default_tag = "main",
		is_official = true,
	},
	{
		name = "nuklear",
		category = "GUI",
		description = "Single-header ANSI C immediate-mode cross-platform GUI library",
		git = "https://github.com/cr1sth0fer/odin-nuklear.git",
		subpath = "",
		default_tag = "main",
	},
	{
		name = "webui",
		category = "GUI / Web",
		description = "WebUI library to use any web browser as GUI with native Odin backend",
		git = "https://github.com/webui-dev/odin-webui.git",
		subpath = "",
		default_tag = "main",
		is_official = true,
	},
	{
		name = "slint",
		category = "GUI",
		description = "Slint declarative GPU-accelerated GUI toolkit bindings (C-ABI bridge + AOT codegen)",
		git = "https://github.com/satyaprakashere/slint-odin.git",
		subpath = "",
		default_tag = "main",
		is_official = true,
	},

	// Databases & Storage
	{
		name = "sqlite3",
		category = "Database",
		description = "SQLite3 embeddable relational database engine with idiomatic Odin wrappers",
		git = "https://github.com/saenai255/odin-sqlite3.git",
		subpath = "",
		default_tag = "master",
	},
	{
		name = "duckdb",
		category = "Database",
		description = "DuckDB fast in-process analytical columnar SQL database",
		git = "https://github.com/lionel626/duckdb-odin.git",
		subpath = "",
		default_tag = "dev",
	},
	{
		name = "postgresql",
		category = "Database",
		description = "PostgreSQL libpq C client library bindings for Odin",
		git = "https://github.com/laytan/odin-postgresql.git",
		subpath = "",
		default_tag = "main",
	},
	{
		name = "mysql",
		category = "Database",
		description = "MySQL and MariaDB C client library bindings for Odin",
		git = "https://github.com/laytan/odin-mysql.git",
		subpath = "",
		default_tag = "main",
	},

	// Entity Component Systems & Physics
	{
		name = "flecs",
		category = "ECS",
		description = "Fast, lightweight Entity Component System with query engine & reflection in C",
		git = "https://github.com/nowhereware/flecs_odin.git",
		subpath = "",
		default_tag = "master",
	},
	{
		name = "jolt",
		category = "Physics",
		description = "Jolt Physics multi-core 3D physics engine for games and VR (via JoltC C-ABI)",
		git = "https://gitlab.com/raygarner13/jolt.git",
		subpath = "",
		default_tag = "main",
	},
	{
		name = "clipper2",
		category = "Geometry",
		description = "Clipper2 polygon clipping, offsetting, boolean operations, and triangulation",
		git = "https://github.com/Anaxarchus/odin_clipper2.git",
		subpath = "",
		default_tag = "main",
	},

	// Profiling, Parsing & Tooling
	{
		name = "tracy",
		category = "Profiling",
		description = "Tracy real-time, nanosecond-resolution frame and memory profiler client",
		git = "https://github.com/oskarnp/odin-tracy.git",
		subpath = "",
		default_tag = "master",
	},
	{
		name = "renderdoc",
		category = "Graphics",
		description = "RenderDoc in-application graphics frame capture API",
		git = "https://github.com/2nafish117/odin-renderdoc.git",
		subpath = "",
		default_tag = "main",
	},
	{
		name = "shokado",
		category = "Graphics / Compiler",
		description = "Shokado zero-dependency C GPU compiler infrastructure (IR, optimizer, SPIR-V/AIR/DXIL/GLSL codegen, VM)",
		git = "https://github.com/shokado/shokado.git",
		subpath = "",
		default_tag = "main",
	},
	{
		name = "tree-sitter",
		category = "Parsing",
		description = "Tree-sitter incremental parsing library and AST analysis engine",
		git = "https://github.com/laytan/odin-tree-sitter.git",
		subpath = "",
		default_tag = "main",
	},
	{
		name = "libclang",
		category = "Tooling",
		description = "Clang C API (libclang) for C/C++ AST inspection, tokenization, and diagnostics",
		git = "https://github.com/Platin21/odin-clang.git",
		subpath = "",
		default_tag = "main",
	},

	// Audio & 3D Formats
	{
		name = "fmod",
		category = "Audio",
		description = "FMOD Core and Studio adaptive sound effects and music engine",
		git = "https://github.com/jakubtomsu/odin-fmod.git",
		subpath = "fmod",
		default_tag = "main",
	},
	{
		name = "openal",
		category = "Audio",
		description = "OpenAL 3D spatialized audio playback and environmental effects",
		git = "https://github.com/elvodqa/odin-al.git",
		subpath = "",
		default_tag = "master",
	},
	{
		name = "assimp",
		category = "3D Assets",
		description = "Open Asset Import Library (Assimp) loading 40+ 3D file formats",
		git = "https://github.com/CoolDove/odin-assimp.git",
		subpath = "",
		default_tag = "master",
	},
	{
		name = "ufbx",
		category = "3D Assets",
		description = "ufbx fast single-header FBX file loader for 3D meshes and animations",
		git = "https://github.com/xandaron/odin-ufbx.git",
		subpath = "ufbx",
		default_tag = "xandaron",
	},
	{
		name = "slang",
		category = "Shaders",
		description = "Slang next-generation shading language compiler and reflection API",
		git = "https://github.com/DragosPopse/odin-slang.git",
		subpath = "slang",
		default_tag = "master",
	},

	// Serialization, Text & System Utilities
	{
		name = "yyjson",
		category = "Serialization",
		description = "Ultra-fast JSON parser and serializer in C utilizing SIMD instructions",
		git = "https://github.com/enerqi/odin-yyjson.git",
		subpath = "",
		default_tag = "master",
	},
	{
		name = "rure",
		category = "Regex (Rust)",
		description = "Rust regular expression engine exposing official C-ABI (regex-capi)",
		git = "https://github.com/enerqi/odin-rure.git",
		subpath = "",
		default_tag = "master",
	},
	{
		name = "freetype",
		category = "Typography",
		description = "FreeType font rasterization, glyph layout, and TrueType/OpenType rendering",
		git = "https://github.com/englerj/odin-freetype.git",
		subpath = "",
		default_tag = "main",
	},
	{
		name = "tinyfiledialogs",
		category = "UI / Dialogs",
		description = "Native OS file open/save dialogs, notification popups, and color pickers",
		git = "https://github.com/duffn/odin-tinyfiledialogs.git",
		subpath = "tinyfiledialogs",
		default_tag = "main",
	},
	{
		name = "mimalloc",
		category = "Memory",
		description = "Microsoft mimalloc compact high-performance general-purpose allocator",
		git = "https://github.com/jakubtomsu/odin-mimalloc.git",
		subpath = "",
		default_tag = "main",
	},

	// Networking, Web & Scripting
	{
		name = "zeromq",
		category = "Networking",
		description = "ZeroMQ high-performance asynchronous messaging and socket library",
		git = "https://github.com/zpl-zak/odin-zeromq.git",
		subpath = "",
		default_tag = "master",
	},
	{
		name = "wsserver",
		category = "Networking",
		description = "wsServer tiny, fast RFC-6455 compliant C WebSocket server library",
		git = "https://github.com/saenai255/odin-wsserver.git",
		subpath = "",
		default_tag = "main",
	},
	{
		name = "luau",
		category = "Scripting",
		description = "Luau embeddable, fast scripting language with gradual typing (derived from Lua)",
		git = "https://github.com/MineBill/odin-luau.git",
		subpath = "",
		default_tag = "master",
	},
	{
		name = "steamworks",
		category = "Gamedev",
		description = "Valve Steamworks API for matchmaking, achievements, stats, and cloud saves",
		git = "https://github.com/jakubtomsu/odin-steamworks.git",
		subpath = "steamworks",
		default_tag = "main",
	},
	{
		name = "wasix",
		category = "WebAssembly / WASIX",
		description = "WASIX (wasix_32v1) POSIX sockets, system calls, and HTTP server/router bindings for Odin (odin-wasix)",
		git = "https://github.com/satyaprakashere/odin-wasix.git",
		subpath = "pkg/wasix",
		default_tag = "master",
	},

	// Machine Learning & Multimedia
	{
		name = "onnx",
		category = "Machine Learning",
		description = "ONNX Runtime cross-platform machine learning and neural network inference engine",
		git = "https://github.com/yevhen-k/onnx-odin-bindings.git",
		subpath = "",
		default_tag = "master",
	},
	{
		name = "ffmpeg",
		category = "Multimedia",
		description = "FFmpeg multimedia libraries (avcodec, avformat, avfilter, swscale, swresample)",
		git = "https://github.com/numbers-zz/odin-ffmpeg-bindings.git",
		subpath = "new-odin-bindings",
		default_tag = "main",
	},
}

lookup_known_package :: proc(name: string) -> (Known_Package, bool) {
	for pkg in KNOWN_PACKAGES {
		if pkg.name == name {
			return pkg, true
		}
	}
	if strings.has_prefix(name, "odin-") {
		trimmed := strings.trim_prefix(name, "odin-")
		for pkg in KNOWN_PACKAGES {
			if pkg.name == trimmed {
				return pkg, true
			}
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
		cat_lower := strings.to_lower(pkg.category, context.temp_allocator)
		if strings.contains(name_lower, q_lower) || strings.contains(desc_lower, q_lower) || strings.contains(cat_lower, q_lower) {
			append(&results, pkg)
		}
	}
	return results
}
