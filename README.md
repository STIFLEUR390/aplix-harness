# Aplix Harness

Open-source agent harness (inspired by [DeepSeek Harness](https://github.com/deepseek-ai/deepseek-harness)),
rebuilt with a **Blood** core and a **Rust** backend for the heavy lifting.

- **Core / orchestration**: [Blood](https://github.com/anomalyco/blood) (pre-alpha `0.0.23`).
- **Heavy modules** (parsing, crypto, UI, …): Rust exposed through the C ABI and called from Blood via FFI.

> Status: developer preview. Blood is pre-alpha and there is no backward compatibility before 1.0.

## Layout

```
aplix-harness/
├── src/
│   ├── main.blood      # Blood entry point
│   └── rust_bridge.blood  # extern service declarations (FFI)
├── package.blood       # Blood manifest (FFI link to Rust)
├── rustcore/           # Rust crate (staticlib, C ABI exports)
│   ├── Cargo.toml
│   └── src/lib.rs
└── README.md
```

## Prerequisites

- Blood `0.0.23` (`~/.blood/bin/blood`).
- Rust toolchain via `mise` (shim not on `PATH` by default):
  ```sh
  export PATH="/opt/mise/shims:$HOME/.blood/bin:$PATH"
  ```
- Clang 16+ (`$BLOOD_CC`), as required by Blood.

## Install

### Linux / macOS

```sh
curl -fsSL https://raw.githubusercontent.com/STIFLEUR390/aplix-harness/main/install/install.sh | bash
```

### Windows (PowerShell)

```powershell
irm https://raw.githubusercontent.com/STIFLEUR390/aplix-harness/main/install/install.ps1 | iex
```

### Manual

```sh
git clone https://github.com/STIFLEUR390/aplix-harness.git
cd aplix-harness
export PATH="/opt/mise/shims:$HOME/.blood/bin:$PATH"
cd rustcore && cargo build --release && cd ..
rm -f rustcore/target/release/librustcore.so
blood check && blood test && blood run
```

## Build

```sh
# 1. Build the Rust static library
cd rustcore && cargo build --release && cd ..

# 2. (optional) remove a stale shared object left by a previous cdylib build
rm -f rustcore/target/release/librustcore.so

# 3. Check / test / run the Blood side
blood check
blood test
blood run
```

Expected output:

```
rust_add(40, 2) = 42
hello from aplix_harness
```

## Architecture

Blood owns the harness loop and calls Rust through an `extern service`:

```blood
pub extern service RustCore {
    fn rust_add(a: i32, b: i32) -> i32 = "rust_add";
}
```

```rust
#[no_mangle]
pub extern "C" fn rust_add(a: i32, b: i32) -> i32 { a + b }
```

The manifest links the static library:

```blood
ffi: Ffi {
    symbols: ["rust_add", "rust_greet"]
    linux: Link {
        libs: ["rustcore"]
        lib_dirs: ["rustcore/target/release"]
    }
}
```

## Limits and solutions

| Limit | Solution |
|---|---|
| Blood is pre-alpha (`0.0.23`), no back-compat before 1.0. | Pin the toolchain version; re-run `blood check`/`blood test` after any Blood update. |
| Rust shim not on `PATH` by default (installed via `mise`). | `export PATH="/opt/mise/shims:$HOME/.blood/bin:$PATH"`. |
| Switching the Rust crate-type from `cdylib` to `staticlib` leaves a stale `librustcore.so` that Blood may still pick up. | `rm -f rustcore/target/release/librustcore.so` after rebuilding. |
| No automatic binding generator: every FFI symbol must be declared by hand in `extern service` and listed in `ffi.symbols`. | Keep the FFI surface small; one `extern service` per Rust module; list exact symbol names (or a trailing `*`). |
| Ownership mismatch: Blood does not free Rust-allocated memory. | Export Rust functions that do not allocate, or manage allocation entirely on the Rust side (return indices/handles, not owned buffers). |
| Rust staticlib may pull in system libs (`libc`, `libm`, …) for heavier modules. | Add them under `linux: Link { libs: [...] }` in `package.blood`. |
| Go is a possible alternative backend, but its GC/runtime must stay on the Go side; not recommended for wasm. | Prefer Rust for portable/heavy modules. |

## Roadmap

- [x] PoC: Blood core calling Rust via FFI (`rust_add`).
- [ ] Port harness core (agent loop, file/shell tools) in Blood.
- [ ] Move heavy modules (HTTP, parsing, crypto) to Rust crates.

## License

MIT.
