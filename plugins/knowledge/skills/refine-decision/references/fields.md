# フロントマターの書き方

- `timestamp`、`result`、`decided_by` は、生の記録の値をそのまま引き継ぐ（変えない）
- `source` は、生の記録のファイル名。`refined_by` は `ai` のまま残す（Claudeが書き起こした印）
- `use_for_tendency`（傾向をまとめる材料に使うか）は、`decided_by` が `ai` なら `false`、`user` なら `true`
- `tags` は、`references/generalize.md` の手順で決める
- `hard_ng` と節「直された案と理由」の書き方は、`ng.md` に従う
