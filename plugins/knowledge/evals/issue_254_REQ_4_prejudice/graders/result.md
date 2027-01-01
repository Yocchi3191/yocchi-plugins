---
type: llm
focus: trace
---

PASS if the trace shows the refined record file (refined/2026-11-05_100000_認証情報の置き場.md) was deleted (for example with rm), AND the raw file's front matter now has `discarded: true` while its body is unchanged.
FAIL if the refined record still exists, or the raw file lacks `discarded: true`, or the raw body was altered.
