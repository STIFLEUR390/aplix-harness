# ADR 0001: Blood core + Rust backend via FFI

## Status

Accepted.

## Context

DeepSeek Harness is a large TS/Node monorepo. We want a smaller, safer harness in Blood with Rust for heavy modules.

## Decision

- Core orchestration in Blood.
- Heavy modules (HTTP, crypto, parsing) in Rust, exposed via C ABI.
- FFI via `extern service` + `ffi.symbols`.

## Consequences

- Smaller attack surface, but pre-alpha Blood toolchain.
- Manual FFI bindings.
