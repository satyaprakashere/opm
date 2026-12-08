# Shokado Odin Bindings (`shokado`)

Odin bindings for [**Shokado**](https://github.com/shokado/shokado) (`v0.1.1-alpha`) — a zero-dependency C GPU compiler infrastructure (IR, verifier, linker, optimizer, SPIR-V / DXIL / AIR / GLSL code generators, and VM).

## Structure

- `shokado.odin`: `foreign import lib`, generic container types (`SKDSlice`, `SKDArray`, `SKDMap`, `SKDSet`), and string helpers (`to_skd_string`, `from_skd_string`).
- `skd_*.odin`: Generated C-ABI bindings from `src/lib/shokado/skd_*.h` via `opm gen`.
- `lib/darwin/libshokado.a`: Prebuilt static library for macOS.
- `build.sh`: Rebuilds `libshokado.a` from `https://github.com/shokado/shokado`.
- `example/main.odin`: Minimal example verifying linking, arena allocation, and `SKDContext` lifecycle.

## Quickstart

```sh
# Run the example
odin run opm/packages/shokado/example

# Rebuild libshokado.a from upstream source
./opm/packages/shokado/build.sh
```

## License

MIT License (see [LICENSE](LICENSE)).
