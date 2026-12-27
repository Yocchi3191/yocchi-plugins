## テストフレームワーク

- Node/TS: `package.json`の`devDependencies`に`vitest`、`jest`、`mocha`、`node:test`の利用があるか。
- Python: `pyproject.toml`、`requirements*.txt`に`pytest`/`unittest`があるか、既存の`test_*.py`ファイルがあるか。
- Go: 標準の`testing`パッケージ — Goプロジェクトはほぼ常にこれを持っている。`*_test.go`ファイルが存在するか、作成可能かを確認すればよい。
- Rust: 標準の`cargo test` — `tests/`ディレクトリまたは`#[test]`の利用が可能であることを確認する。
- Java/Kotlin: `pom.xml`/`build.gradle`のJUnit。

## ミューテーションテストツール

- Node/TS: Stryker（`@stryker-mutator/core`）。
- Python: `mutmut`または`cosmic-ray`。
- Rust: `cargo-mutants`。
- Go: `go-mutesting`。
- Java: PIT（`pitest`）。
