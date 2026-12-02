import { test } from "node:test";
import assert from "node:assert/strict";
import { toMinutes } from "../src/time.ts";

test("toMinutes converts 17:00 to 1020", () => {
  assert.equal(toMinutes("17:00"), 1020);
});

test("toMinutes converts 00:00 to 0", () => {
  assert.equal(toMinutes("00:00"), 0);
});

test("toMinutes rejects an invalid time", () => {
  assert.throws(() => toMinutes("25:61"));
});
