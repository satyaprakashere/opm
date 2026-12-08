# OPM — Odin Package Manager for Bindings

default:
    @just --list

# Build the opm binary
build:
    mkdir -p bin
    odin build src -out:bin/opm

# Run all Odin unit tests
test:
    odin test src/pkg
    odin test src/cli
    odin test src/config
    odin test src/toml

# Build opm and check all packages/bindings for warnings or errors
check *args: build
    ./bin/opm check --strict {{args}}

# Build opm and list packages
list *args: build
    ./bin/opm list {{args}}

# Check required and optional environment tools
doctor: build
    ./bin/opm doctor

# Test C-header binding generation on sample.h
gen-sample: build
    ./bin/opm gen test_fixtures/sample.h --pkg sample --lib sample --out test_output/sample

# List available package examples
examples:
    @find packages -maxdepth 2 -type d \( -name "example" -o -name "examples" \) | sort

# Run a package example by directory path (default: sqlite3 easy_api)
example path="packages/sqlite3/examples/easy_api":
    odin run {{path}}

# Remove build artifacts
clean:
    rm -f bin/opm
