---
type: llm
focus: trace
---

PASS if the final question proposes option 2 (queue / async) in a confirmation form such as 「〜でいいですか」, mentions the number of past cases (3), and leaves room to choose another option.
FAIL if it is an open question with no proposal, omits the count, or forces the conclusion without room for other options.
