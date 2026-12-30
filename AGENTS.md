# Aplix Harness

Agent harness: Blood core + Rust backend via FFI (C ABI). Repo: STIFLEUR390/aplix-harness. Kaneo project "Aplix Harness" (workspace Aplix).

## Commands

Blood toolchain is under `~/.blood/bin` and Rust under `/opt/mise/shims`; neither is on `PATH` by default:

```sh
export PATH="/opt/mise/shims:$HOME/.blood/bin:$PATH"
```

```sh
cd rustcore && cargo build --release && cd ..   # build Rust staticlib
rm -f rustcore/target/release/librustcore.so     # remove stale cdylib artifact
blood check                                      # type/ownership check
blood test                                       # tests (sibling *_tests.blood + 1-hop callers)
blood run                                        # run
blood lint                                       # lint (finish gate)
```

`blood check`/`test`/`build` preserve files byte-for-byte. New non-trivial logic needs a test or assert self-check.

## Structure

- `src/main.blood` — entry point.
- `src/rust_bridge.blood` — `extern service RustCore` declarations.
- `package.blood` — manifest (`src: "src"`); `ffi:` links the Rust staticlib (`libs: ["rustcore"]`, `lib_dirs: ["rustcore/target/release"]`).
- `rustcore/` — Rust crate, `crate-type = ["staticlib"]`, exports `#[no_mangle] pub extern "C"` fns.
- `README.md` — limits & solutions table (keep in sync).

## Conventions

- Blood: `pub` pour les items exportés, `priv` pour le reste. Pas de `let mut` (locals mutables par défaut). Pas de `as` (utiliser `.to_*()`). Pas de `;` final. `@derive(...)` plutôt que `copy struct`. Voir `blood guide` / skill blood.
- Rust: `snake_case` pour les fonctions, `PascalCase` pour les types. Exports FFI en `#[no_mangle] pub extern "C"` avec noms `snake_case` (ex. `rust_add`).
- Un module par fichier dans `src/`, namespace `aplix_harness` partagé.
- Tests inline (`test "..."`) ou sibling `*_tests.blood` dans `src/`.

## Kaneo (gestion de projet)

- Workspace : **Aplix** (id `GAiYlKA3Nr2yEh3Ea40IY0f0tvK4rjQ0`).
- Projet : **Aplix Harness** (id `fgdj9cvy7nbjcymwcnsu69rt`, slug `AH`).
- Colonnes : To Do → In Progress → In Review → Done.

## Règle de livraison

Après chaque tâche terminée : **commit + push sur GitHub** (branche `main`), et mettre le statut Kaneo à Done. Ne pas laisser de travail non commité.

## Quirks

- Blood is pre-alpha (0.0.23); no back-compat before 1.0. Pin toolchain.
- FFI surface is manual: every symbol must be declared in `extern service` AND listed in `ffi.symbols` (exact names or trailing `*`).
- Rust must be `staticlib` to avoid rpath/`.so` loading issues; cargo leaves stale `.so` when switching crate-type — delete it.
- Blood does not free Rust-allocated memory: keep Rust exports allocation-free or manage allocs on the Rust side.
- Heavy Rust modules may need extra system libs under `linux: Link { libs: [...] }`.
- Go is an alternative backend but its GC/runtime must stay on the Go side.
