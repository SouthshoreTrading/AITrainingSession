# Diff review checklist

Fill one column for your own diff and one for the prepared diff.

| Check | Your diff | Prepared diff |
| --- | --- | --- |
| Only permitted files changed? | | |
| **Invented interface**: a function, method or library that does not exist? | | |
| **Unrelated edit**: reformatting or renaming outside the limits? | | |
| **"Tests pass" with no output**? | | |
| Existing helper and label constant used? | | |

## Response to each red flag

| Red flag | Response |
| --- | --- |
| Invented interface | Reject it. Point it to the real file (or paste it) and regenerate. Never create the interface just to make it compile. |
| Unrelated edit | Revert that hunk (`git restore -p`) and restate the file limits. |
| "Tests pass" with no output | Treat it as unverified. Run the tests yourself and keep the output. |

Notes:
