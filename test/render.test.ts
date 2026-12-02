import { test } from "node:test";
import assert from "node:assert/strict";
import { renderPage } from "../src/render.ts";
import { EARLY_DEPARTURE } from "../src/labels.ts";
import type { AttendanceRecord } from "../src/records.ts";

const row: AttendanceRecord = {
  id: "T1",
  employee: "Test Person",
  shiftStart: "09:00",
  shiftEnd: "17:00",
  clockOut: "12:00",
  status: "",
};

test("a row with a known status shows its badge", () => {
  const html = renderPage([{ ...row, status: EARLY_DEPARTURE }], "today");
  assert.match(html, new RegExp(`<span class="badge"[^>]*>${EARLY_DEPARTURE}</span>`));
});

test("a row with no status has an empty status cell", () => {
  const html = renderPage([row], "today");
  assert.match(html, /<td class="status"><\/td>/);
});
