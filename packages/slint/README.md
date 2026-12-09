# `slint` — Slint GUI Library Bindings for Odin

Declarative, GPU-accelerated native GUI bindings for the [Odin programming language](https://odin-lang.org/), powered by [Slint](https://slint.dev/) (`slint-interpreter` + `i-slint-compiler`) over a zero-C++-mangling C-ABI bridge.

## Architecture

1. **Rust C-ABI Bridge (`bridge/`)**: Exposes `slint-interpreter` (`ComponentCompiler`, `ComponentDefinition`, `ComponentInstance`, `Value`, `VecModel`, callbacks, globals, and event-loop dispatch) as flat `extern "C"` functions with `catch_unwind` panic safety.
2. **Raw FFI Layer (`ffi.odin`)**: Auto-generated C-ABI bindings from `cbindgen` + `opm`.
3. **Idiomatic Odin Wrapper (`slint.odin`, `compiler.odin`, `instance.odin`, `value.odin`, `model.odin`)**: Allocator-aware Odin procedures, tagged `Value` unions, `defer`-safe handles, and typed property/callback helpers.
4. **AOT Code Generator (`codegen/`)**: Compiles `.slint` files into strongly-typed Odin wrapper structs (`slint-odin-codegen`).

## Quick Start

### 1. Install via OPM
```sh
opm add slint
```

### 2. Build the Native Bridge Library
```sh
just -f bindings/slint/justfile build-bridge
```
This compiles `libslint_odin_bridge.a` into `bindings/slint/lib/` and regenerates `include/slint_odin_bridge.h`.

### 3. Dynamic Interpreter Example
```odin
package main

import "core:fmt"
import slint "bindings:slint"

main :: proc() {
    compiler := slint.compiler_create()
    defer slint.compiler_destroy(compiler)

    ui_source := `
        import { Button, VerticalBox } from "std-widgets.slint";
        export component MainWindow inherits Window {
            in-out property <int> counter: 0;
            callback increment();
            VerticalBox {
                Text { text: "Count: " + root.counter; }
                Button { text: "Increment"; clicked => { root.increment(); } }
            }
        }
    `

    definition, ok := slint.compiler_build_from_source(compiler, ui_source, "main.slint")
    if !ok {
        fmt.eprintln("Compile failed:", slint.last_error())
        return
    }
    defer slint.definition_destroy(definition)

    instance, inst_ok := slint.definition_create_instance(definition)
    if !inst_ok do return
    defer slint.instance_destroy(instance)

    slint.instance_set_callback(instance, "increment", proc(args: []slint.Value, user_data: rawptr) -> slint.Value {
        win := cast(slint.Instance)user_data
        current, _ := slint.instance_get_f64(win, "counter")
        slint.instance_set_f64(win, "counter", current + 1)
        return slint.value_void()
    }, instance)

    slint.instance_run(instance)
}
```

### 4. Ahead-of-Time (AOT) Typed Codegen
```sh
cargo run --manifest-path codegen/Cargo.toml -- --input ui/app.slint --output src/ui_generated.odin
```

## Platform Linking Notes

- **macOS**: Links `lib/libslint_odin_bridge.a` along with `-framework Cocoa -framework Metal -framework QuartzCore -framework CoreFoundation -framework CoreGraphics -framework CoreText -framework AppKit -framework CoreVideo -lc++`.
- **Linux**: Links `lib/libslint_odin_bridge.a` along with `-lm -ldl -lpthread -lX11 -lGL` (or Wayland libraries depending on enabled Slint features).
- **Windows**: Links `lib/slint_odin_bridge.lib` along with system Win32/Direct3D libraries.
