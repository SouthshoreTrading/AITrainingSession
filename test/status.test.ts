import { test } from "node:test";
import assert from "node:assert/strict";
import { statusFor } from "../src/status.ts";
import { records } from "../src/records.ts";

test("an on-time departure has no status", () => {
  const onTime = records.find((r) => r.clockOut === r.shiftEnd);
  assert.ok(onTime);
  assert.equal(statusFor(onTime), "");
});
