# Stage 4: Generate the change (22 minutes)

First create a branch: `git switch -c my-change`

Then paste this into Claude Code:

```
Implement the approved plan in
exercises/3-implementation-spec/implementation-spec-approved.md.

You may change only these files:
- src/status.ts
- test/status.test.ts

Change no other files. Use the existing toMinutes helper and the
existing label constant. When you have finished, show the full diff and
the output of running the tests.
```

Then review your diff with `git diff` and fill in `diff-review-checklist.md`. Do the same for the prepared diff in `prepared.diff`.

**Check question:** the assistant says "all tests pass". What do you do next?
