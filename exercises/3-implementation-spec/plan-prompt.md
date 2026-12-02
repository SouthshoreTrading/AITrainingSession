# Stage 3: Ask for an implementation plan (part of 30 minutes)

Paste this into Claude Code, adjusting the file list if you need to.

```
Read the approved feature specification in
exercises/2-feature-spec/feature-spec-v1.1.md.

Then read these files before you plan anything:
src/records.ts, src/status.ts, src/time.ts, src/labels.ts,
src/render.ts and test/status.test.ts.

Produce an implementation plan using the template in
exercises/3-implementation-spec/implementation-spec-template.md.
Label every statement as Observed (with the file and line you saw it in)
or Assumed. List the files to change, the changes, and the tests to add,
including one test for every acceptance criterion.
Do not change any files.
```

If your assistant cannot read the repository, paste instead: the approved specification, `src/records.ts`, `src/status.ts`, `src/time.ts`, `src/labels.ts`, one test file, the test command and its output, and the folder tree.

**Check question:** pick one statement in the plan. Did the assistant observe it in the repository or assume it, and how can you tell?
