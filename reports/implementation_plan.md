# Implementation Plan: Odin Package Manager for Bindings (OPM)

Build **OPM (`opm`)**, an Odin package manager and toolchain designed specifically for **discovering, downloading, and generating Odin bindings** for C, C++, and Rust libraries (with C ABI).

OPM does **not** manage, build, or distribute compiled native binary libraries (`.so`, `.dylib`, `.dll`, `.a`); it focuses exclusively on the Odin binding layer:
- Odin wrapper source code
- `foreign import` and `foreign` blocks
- Structs, enums, unions, type aliases, and proc signatures
- Integration with Odin's native `-collection:` flag system
- Configured via **`opm.toml`** with full support for comments and tables

---

## User Review Required

> [!IMPORTANT]
> **Key Architectural Decisions:**
> 1. **Configuration Language (TOML)**: Using **`opm.toml`** for project manifests and **`opm.lock`** (in TOML, following Cargo conventions). A self-contained, lightweight TOML parser will be included in `src/toml/`.
> 2. **Implementation Language**: Written in **Odin** itself (utilizing `core:os`, `core:path/filepath`, `core:strings`, `core:flags`, etc.) for zero external runtime dependencies and native speed.
> 3. **Header Parsing Approach for Generator**: Using `clang -Xclang -ast-dump=json` as the parser backend. This avoids linking native C libraries to compile OPM itself and works out of the box with any installed Clang.
> 4. **Package Storage & Odin Collections**: Bindings are placed in a configurable directory (default: `./bindings/<name>`), allowing Odin projects to immediately use `-collection:bindings=./bindings`.

---

## Open Questions

> [!NOTE]
> 1. **Registry Format**: Should OPM support a central Git-backed index (like `Homebrew-core` or `crates.io-index`, a single lightweight repo containing metadata files for community bindings) or direct Git URL references (like `opm add github.com/user/odin-raylib`), or both? *(Recommended: Both, with direct Git URLs supported first and an index repo as default registry)*.
> 2. **Rust C-ABI Integration**: For Rust projects with `extern "C"`, should OPM invoke `cbindgen` directly if installed to produce a C header and then generate Odin bindings, or support reading Rust `.rs` files directly? *(Recommended: `cbindgen` invocation pipeline with fallback to direct header parsing)*.

---

## Proposed System Architecture

```
                                  +-----------------------+
                                  |    opm CLI Runner     |
                                  +-----------+-----------+
                                              |
                     +------------------------+-----------------------+
                     |                                                |
          [ Binding Downloader ]                             [ Binding Generator ]
                     |                                                |
     +---------------+---------------+                +---------------+---------------+
     |                               |                |                               |
Git Remote / Registry           Local Cache      C/C++ Headers                 Rust (C-ABI)
(e.g., github.com/...)       (~/.opm/cache/)     (Clang AST JSON)           (cbindgen -> Clang)
     |                               |                |                               |
     +---------------+---------------+                +---------------+---------------+
                     |                                                |
                     v                                                v
              Downloaded Bindings                              Generated Bindings
                     |                                                |
                     +------------------------+-----------------------+
                                              |
                                              v
                              Project Bindings (`./bindings/`)
                                 + `opm.lock` + `opm.toml`
                                              |
                                              v
                              Odin App (`odin build . -collection:bindings=./bindings`)
```

---

## Proposed Changes

We will build the project inside the `/Users/prakash/Documents/projects/opm` workspace.

### Core Components

#### 1. TOML Parser & Config Layer
- **[NEW] `src/toml/lexer.odin`**: Lexer for TOML tokens (keys, strings, multiline strings, integers, floats, booleans, dates, arrays, tables `[table]`, inline tables `{}`).
- **[NEW] `src/toml/parser.odin`**: AST / Value representation for TOML (`Value`, `Table`, `Array`).
- **[NEW] `src/config/manifest.odin`**: Definition and TOML serializer/deserializer for `opm.toml` and `opm.lock`.
- **[NEW] `src/config/options.odin`**: Global CLI options, verbosity, custom cache and binding paths.

#### 2. CLI Runner
- **[NEW] `src/main.odin`**: CLI entry point, argument dispatching (`init`, `add`, `install`, `update`, `remove`, `gen`, `search`, `doctor`).

#### 3. Dependency Management & Downloader (`opm install` / `opm add`)
- **[NEW] `src/pkg/downloader.odin`**: Git repository cloner / archive fetcher using system `git` with sparse-checkout and tag/branch resolution.
- **[NEW] `src/pkg/lockfile.odin`**: Deterministic lockfile generation (`opm.lock`) recording Git commit hashes, version tags, and source URLs.
- **[NEW] `src/pkg/registry.odin`**: Registry index search and resolution (supporting Git URL shorthand and community registry).
- **[NEW] `src/pkg/installer.odin`**: Unpacks and links bindings to `./bindings/<pkg_name>` and manages Odin collection layout.

#### 4. Binding Generator (`opm gen`)
- **[NEW] `src/gen/clang_ast.odin`**: Parses `clang -Xclang -ast-dump=json` AST nodes (`FunctionDecl`, `RecordDecl`, `EnumDecl`, `TypedefDecl`, `VarDecl`).
- **[NEW] `src/gen/type_map.odin`**: Accurate mapping from C/Rust ABI types to Odin types:
  - Primitive types (`int` -> `c.int`, `uint32_t` -> `u32`, `size_t` -> `uint`, `float` -> `f32`, `double` -> `f64`, etc.)
  - Pointers and strings (`char*` -> `cstring`, `void*` -> `rawptr`)
  - Function pointers -> `proc "c" (...) -> ...`
  - Fixed-size arrays and nested anonymous structs/unions
- **[NEW] `src/gen/emitter.odin`**: Emits clean, idiomatic Odin code:
  - Header doc comments
  - `foreign import` blocks with platform-specific link flags (`when ODIN_OS == .Darwin foreign import ...`)
  - `foreign` function blocks
  - Struct definitions with appropriate `#packed` and field alignment
  - Typed enums
- **[NEW] `src/gen/rust.odin`**: Pipeline for Rust crates: runs `cbindgen` or processes exported C-ABI functions.
- **[NEW] `src/gen/config.odin`**: Generator configuration (prefix trimming, casing transforms, symbol exclusions, library linking directives).

#### 5. Diagnostics & Documentation
- **[NEW] `src/cli/doctor.odin`**: Validates availability of `odin`, `clang`, `git`, and checks Odin collection settings.
- **[NEW] `README.md`**: Complete documentation on using `opm` for managing and generating Odin bindings.

---

## Detailed Specifications

### 1. Manifest Specification (`opm.toml`)
```toml
name = "my_odin_app"
version = "0.1.0"
collections_dir = "./bindings"

[dependencies]
# Curated or direct git repository bindings
raylib = { git = "https://github.com/odin-lang/examples.git", tag = "v0.1.0", path = "raylib" }
sqlite3 = "3.45.0"

# Auto-generate bindings from C/C++ or Rust headers
[generators.my_c_lib]
type = "c"
headers = ["./include/my_c_lib.h"]
include_dirs = ["./include"]
lib_name = "my_c_lib"
prefix_strip = "mcl_"
output_dir = "./bindings/my_c_lib"

[generators.my_rust_crate]
type = "rust"
crate_dir = "./crates/core_ffi"
lib_name = "core_ffi"
output_dir = "./bindings/core_ffi"
```

### 2. Lockfile Specification (`opm.lock`)
```toml
# This file is automatically generated by opm. Do not edit manually.
version = 1

[[package]]
name = "raylib"
source = "git+https://github.com/odin-lang/examples.git"
commit = "a1b2c3d4e5f67890123456789abcdef012345678"
tag = "v0.1.0"
```

### 3. CLI Command Suite
- `opm init`: Initialize a new `opm.toml` in the current folder.
- `opm add <pkg-or-git-url>`: Add and download an Odin binding.
- `opm install`: Fetch all dependencies listed in `opm.toml` according to `opm.lock`.
- `opm update`: Update dependencies to latest matching tags/commits and update `opm.lock`.
- `opm remove <name>`: Remove a binding from `opm.toml` and disk.
- `opm gen [options] <header.h>`: Generate an Odin binding package directly from a C/C++ header.
- `opm gen --rust <crate_dir>`: Generate an Odin binding for a Rust crate exposing a C ABI.
- `opm doctor`: Check environment for `odin`, `clang`, `git`, `cbindgen`.

---

## Verification Plan

### Automated & Integration Tests
1. **TOML Parser Unit Tests**:
   - Parse sample TOML files testing tables, inline tables, comments, multiline strings, arrays, booleans, and numbers.
2. **CLI Tests**:
   - `odin run src -init`: Verify `opm.toml` creation.
   - `odin run src -doctor`: Verify environment detection output (`odin`, `clang`, `git`).
3. **Binding Downloader Test**:
   - Run `opm add` with a real public Odin binding repository (e.g. `github.com/odin-lang/examples` or a public binding repo) and verify files are cloned/downloaded into `./bindings/<pkg>`.
   - Verify `opm.lock` contains reproducible commit SHA and tag.
4. **C Header Binding Generator Test**:
   - Create a sample C header (`test_fixtures/sample.h`) with:
     - Structs (nested, packed, typedef)
     - Enums (explicit values, standard C enum)
     - Function signatures with various primitive types and pointer types
     - Function pointers
   - Run `opm gen test_fixtures/sample.h -o test_output/sample -l sample`
   - Run `odin check test_output/sample` to ensure the generated Odin code compiles without syntax or type errors.
5. **Rust C-ABI Generator Test**:
   - Create a minimal Rust crate with `#[no_mangle] pub extern "C" fn add(a: i32, b: i32) -> i32`.
   - Run `opm gen --rust test_fixtures/rust_crate -o test_output/rust_crate`
   - Run `odin check test_output/rust_crate` to ensure the generated Odin binding compiles cleanly.
