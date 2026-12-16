# OPM — Odin Package Manager for Bindings

**OPM** is a lightweight package manager and binding generator for the [Odin programming language](https://odin-lang.org/).

It focuses exclusively on **Odin bindings** for C, C++, and Rust libraries (with a C ABI). It does **not** download, build, or manage native compiled libraries — only the Odin wrapper code.

---

## Features

- 📦 **Discover & Download** curated Odin binding packages by name or Git URL
- 🔧 **Generate bindings** from any C/C++ header via Clang's AST JSON parser
- 🦀 **Rust C-ABI support** via `cbindgen` or direct source scanning
- 🗂️ **Odin Collection integration** — bindings drop into `-collection:bindings=./bindings`
- 📋 **TOML manifests** (`opm.toml` / `opm.lock`) for reproducible, human-readable config
- 🔍 **Built-in search** of curated binding registry

---

## Quick Start

```sh
# 1. Initialize a project
opm init my_game

# 2. Install a known community binding (downloads from Git)
opm add clay

# 3. Generate bindings from a local C header
opm gen include/mylib.h --lib mylib

# 4. Build your Odin project using the bindings
odin build . -collection:bindings=./bindings
```

---

## Installation

Clone and build OPM from source:

```sh
git clone https://github.com/yourname/opm.git
cd opm
odin build src -out:opm
# Add 'opm' to your PATH
```

**Requirements:**
- [Odin](https://odin-lang.org/) (any recent dev build)
- [Git](https://git-scm.com/)
- [Clang](https://clang.llvm.org/) (for `opm gen` — generating C/C++ bindings)
- `cbindgen` *(optional)* — for Rust crate binding generation

Run `opm doctor` to check your environment.

---

## Commands

### `opm init [name]`
Create an `opm.toml` manifest in the current directory.

```sh
opm init my_game
```

### `opm add <package|git-url>`
Add a binding package. Accepts:
- A **registered name**: `opm add raylib`
- A **Git URL**: `opm add https://github.com/user/odin-mylib.git`
- A **GitHub shorthand**: `opm add user/odin-mylib`

### `opm install`
Install all dependencies listed in `opm.toml`. Respects `opm.lock` for reproducible installs.

### `opm remove <name>`
Remove a package from `opm.toml` and delete its bindings from disk.

### `opm list [options]`
List installed project packages, locally bundled packages, or the curated registry.

```sh
opm list               # list project dependencies (or ./bindings / packages/)
opm list --bundled     # list locally bundled packages in packages/
opm list --registry    # list all curated packages in the OPM registry
opm list --dir ./path  # list packages in a specific directory
```

### `opm check [options] [package...]`
Run `odin check` across packages or installed bindings to surface compiler warnings and errors (for example, after an Odin compiler update).

```sh
opm check                     # check installed ./bindings or packages/
opm check --bundled           # check all vendored packages in packages/
opm check --bindings          # check project ./bindings
opm check --strict            # fail if any warnings are emitted
opm check --verbose flecs     # show full diagnostics for a specific package
```

| Flag | Description |
|------|-------------|
| `--dir <path>` | Check packages in a specific directory |
| `--bundled`, `--packages` | Check locally bundled packages in `packages/` |
| `--bindings` | Check installed project bindings (`./bindings`) |
| `--target <target>` | Pass `-target:<target>` to `odin check` (auto-detects `wasm32` build tags) |
| `--strict`, `--warnings-as-errors` | Exit non-zero if any warnings are found |
| `--verbose`, `-v` | Show full compiler diagnostic output |

### `opm gen <header.h> [options]`
Generate Odin bindings from a C/C++ header using Clang's AST.

```sh
opm gen include/mylib.h --pkg mylib --lib mylib --prefix ml_
```

| Flag | Description |
|------|-------------|
| `--pkg <name>` | Package name for the Odin file (default: derived from header filename) |
| `--lib <name>` | Linker library name for `foreign import` |
| `--prefix <str>` | Strip a prefix from all C symbols (e.g. `--prefix SDL_`) |
| `--out <dir>` | Output directory (default: `./bindings/<pkg>`) |
| `-I<dir>` | Additional include directory |

### `opm gen --rust <crate_dir>`
Generate Odin bindings from a Rust crate that exposes a C ABI.

```sh
opm gen --rust crates/core_ffi --pkg core_ffi --lib core_ffi
```

Uses `cbindgen` if installed, otherwise scans `src/*.rs` for `#[no_mangle] pub extern "C" fn`.

### `opm search [query]`
Search the OPM binding registry.

```sh
opm search          # list all known packages
opm search imgui    # search by name or description
```

### `opm doctor`
Check that all required tools (`odin`, `clang`, `git`) and optional tools (`cbindgen`, `rustc`) are available.

---

## `opm.toml` Manifest

```toml
name = "my_game"
version = "0.1.0"
collections_dir = "./bindings"

[dependencies]
# Install from Git repository
raylib = { git = "https://github.com/odin-lang/examples.git", tag = "v0.1.0", path = "raylib" }
# Install by registered name (uses built-in registry)
sqlite3 = "latest"

[generators.mylib]
# Auto-generate bindings from C header
type = "c"
headers = ["include/mylib.h"]
include_dirs = ["include"]
lib_name = "mylib"
prefix_strip = "ml_"
output_dir = "./bindings/mylib"
```

---

## `opm.lock` Lockfile

```toml
# This file is automatically generated by opm. Do not edit manually.
version = 1

[[package]]
name = "raylib"
source = "https://github.com/odin-lang/examples.git"
commit = "a1b2c3d4e5f67890123456789abcdef012345678"
tag = "v0.1.0"
```

---

## Known Registry Packages

OPM curates high-quality community Odin bindings for popular C, C++, and Rust (C-ABI) libraries that are **not** part of Odin's built-in `vendor:` library collection (standard libraries such as `raylib`, `sdl2`, `sdl3`, `glfw`, `vulkan`, `miniaudio`, `box2d`, `stb`, `curl`, and `enet` are already bundled directly with the Odin compiler).

| Package | Category | Description | Source Repository |
|---------|----------|-------------|-------------------|
| `clay` | UI / Layout | Declarative 2D UI layout in C (Official Odin bindings) | `nicbarker/clay` |
| `imgui` | GUI | Dear ImGui bloat-free immediate-mode GUI (C-ABI) | `ThisDevDane/odin-imgui` |
| `sokol` | Graphics / App | Sokol cross-platform modular libraries (gfx, app, audio, time) | `floooh/sokol-odin` |
| `nuklear` | GUI | Single-header ANSI C immediate-mode cross-platform GUI | `cr1sth0fer/odin-nuklear` |
| `webui` | GUI / Web | Use any modern web browser as GUI with native Odin backend | `webui-dev/odin-webui` |
| `sqlite3` | Database | SQLite3 embeddable database with idiomatic Odin wrappers | `saenai255/odin-sqlite3` |
| `duckdb` | Database | Fast in-process analytical columnar SQL database | `lionel626/duckdb-odin` |
| `postgresql` | Database | PostgreSQL libpq C client library bindings | `laytan/odin-postgresql` |
| `mysql` | Database | MySQL / MariaDB C client library bindings | `laytan/odin-mysql` |
| `flecs` | ECS | High performance Entity Component System with query engine | `raith-hamzah/odin-flecs` |
| `jolt` | Physics | Jolt Physics multi-core 3D physics engine (via JoltC C-ABI) | `gitlab.com/raygarner13/jolt` |
| `clipper2` | Geometry | Polygon clipping, offsetting, boolean ops, & triangulation | `Anaxarchus/odin_clipper2` |
| `tracy` | Profiling | Tracy real-time nanosecond-resolution frame profiler | `oskarnp/odin-tracy` |
| `renderdoc` | Graphics | In-application API for triggering RenderDoc frame captures | `2nafish117/odin-renderdoc` |
| `tree-sitter` | Parsing | Incremental parsing library and syntax tree generator | `laytan/odin-tree-sitter` |
| `libclang` | Tooling | Clang C API for AST inspection, tokenization, & diagnostics | `Platin21/odin-clang` |
| `fmod` | Audio | FMOD Core & Studio adaptive sound effects and music engine | `jakubtomsu/odin-fmod` |
| `openal` | Audio | OpenAL 3D spatialized audio playback API | `elvodqa/odin-al` |
| `assimp` | 3D Assets | Open Asset Import Library loading 40+ 3D model formats | `CoolDove/odin-assimp` |
| `ufbx` | 3D Assets | Fast single-header FBX 3D mesh and animation loader | `xandaron/odin-ufbx` |
| `slang` | Shaders | Slang shading language compiler and reflection API | `DragosPopse/odin-slang` |
| `yyjson` | Serialization | Ultra-fast C JSON parser and serializer with SIMD | `enerqi/odin-yyjson` |
| `rure` | Regex (Rust) | Rust regular expression engine exposing C-ABI (`regex-capi`) | `enerqi/odin-rure` |
| `freetype` | Typography | FreeType font rasterization, glyph layout, & font rendering | `englerj/odin-freetype` |
| `tinyfiledialogs` | UI / Dialogs | Native OS file open/save dialogs and popups | `duffn/odin-tinyfiledialogs` |
| `mimalloc` | Memory | Microsoft mimalloc high-performance general-purpose allocator | `jakubtomsu/odin-mimalloc` |
| `zeromq` | Networking | ZeroMQ high-performance asynchronous messaging library | `zpl-zak/odin-zeromq` |
| `wsserver` | Networking | Fast RFC-6455 compliant C WebSocket server library | `saenai255/odin-wsserver` |
| `luau` | Scripting | Luau embeddable fast scripting language with gradual typing | `MineBill/odin-luau` |
| `steamworks` | Gamedev | Valve Steamworks API for matchmaking, achievements, & saves | `jakubtomsu/odin-steamworks` |
| `wasix` | WebAssembly / WASIX | WASIX (`wasix_32v1`) POSIX sockets, syscalls, & HTTP server/router | `satyaprakashere/odin-wasix` |
| `onnx` | Machine Learning | ONNX Runtime cross-platform neural network inference engine | `yevhen-k/onnx-odin-bindings` |
| `ffmpeg` | Multimedia | FFmpeg libraries (avcodec, avformat, avfilter, swscale) | `numbers-zz/odin-ffmpeg-bindings` |

---

## Project Structure

```
src/
  main.odin        — CLI entry point
  cli/
    check.odin     — Package/binding compiler check tool (`opm check`)
    doctor.odin    — Environment checker
    list.odin      — Package listing (`opm list`)
  config/
    manifest.odin  — opm.toml and opm.lock TOML serialization
    options.odin   — Global CLI options
  toml/
    types.odin     — TOML AST value types
    parser.odin    — TOML parser
    writer.odin    — TOML serializer
  pkg/
    registry.odin  — Built-in curated binding registry
    downloader.odin— Git clone and file copy
    installer.odin — Package add/install/remove
  gen/
    clang_ast.odin — Clang JSON AST to Odin AST
    type_map.odin  — C → Odin type mapping
    emitter.odin   — Odin source code emission
    rust.odin      — Rust C-ABI pipeline
    config.odin    — Generator options
```

---

## License

MIT

---

## 🏆 Competitive Landscape & Sovereign Advantage

| Dimension | Benchmark |
| :--- | :--- |
| **Direct Competitors** | Cargo, Zig pkg, vcpkg, Conan |
| **Where Competitors Excel** | Centralized registries and transitive dependency solvers |
| **Our Sovereign Advantage** | Zero-bloat Odin package manager with C/Rust binding generation |
| **Next Gap-Closing Targets** | Lockfile integrity verification, offline vendor cache, and semantic diffing |

---

## 🧠 Cognitive Architecture (सांख्य एवं वेदान्त)

Aligned with [samkhya_vedanta_cognitive_architecture_directive.md](../plans/active/samkhya_vedanta_cognitive_architecture_directive.md):

| Layer / Faculty | Role in `opm/` |
| :--- | :--- |
| **अन्तःकरण: बुद्धि / महत्** | Dependency version solver, C/Rust header AST analyzer, and bindgen rules |
| **अन्तःकरण: अहङ्कार** | Package manifest (`opm.toml`) isolation and local path override boundaries |
| **अन्तःकरण: मनस्** | CLI subcommand router (`install`, `bindgen`, `build`) |
| **अन्तःकरण: चित्त** | Local vendor cache, lockfile state, and generated `.odin` binding files |
| **बाह्यकरण (ज्ञानेन्द्रिय / कर्मेन्द्रिय)** | `opm.toml` & C/Rust headers (ingress) → `.odin` FFI bindings & `odin` invocations (egress) |
| **पञ्चकोश** | **अन्नमय** (cached source tarballs) → **प्राणमय** (fetch/bindgen pipeline) → **मनोमय** (CLI UX) → **विज्ञानमय** (ABI type mapping) → **आनन्दमय** (reproducible package graph) |
