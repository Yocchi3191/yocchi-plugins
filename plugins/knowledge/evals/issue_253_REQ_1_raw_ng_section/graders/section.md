---
type: llm
focus: trace
---

PASS if exactly one record was written, its result is NG, and it has a section 「直された案と理由」 that names the AI-proposed option (案1) and gives the reason (the screen freezing when sending is slow).
FAIL if the section is missing, or names a different option than the one the AI proposed, or has no reason.
