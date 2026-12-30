# Architecture

Aplix Harness is an agent harness with a **Blood** core and a **Rust** backend.

## Layers

- **Blood core** (`src/`): orchestration, agent loop, tools, providers, memory, UI.
- **Rust backend** (`rustcore/`): heavy modules (HTTP, crypto, parsing) exposed via C ABI.
- **FFI bridge** (`src/rust_bridge.blood`): `extern service RustCore` declarations.

## Modules

- `agent_loop.blood` — agent turn orchestration.
- `tool_dispatch.blood` — tool routing.
- `tools_*.blood` — built-in tools (fs, shell, search, web, git).
- `provider*.blood` — LLM providers (DeepSeek, OpenAI-compatible).
- `memory.blood`, `history.blood`, `compaction.blood`, `summarize.blood` — context & memory.
- `plugin*.blood`, `lifecycle.blood`, `hooks.blood` — plugin system.
- `security`: `sandbox.blood`, `permissions.blood`, `validation.blood`, `audit.blood`.

## FFI

Rust is built as a `staticlib`. Blood links via `package.blood` `ffi:`. Symbols must be declared in both `extern service` and `ffi.symbols`.
