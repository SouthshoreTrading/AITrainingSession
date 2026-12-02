// check: runs the tests, prints the attendance table, and ends with one PASS or FAIL line.
import { spawnSync } from "node:child_process";
import { readdirSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath, pathToFileURL } from "node:url";
import { t } from "./i18n.ts";
import { formatTable } from "./print-table.ts";

const root = join(dirname(fileURLToPath(import.meta.url)), "..");

const testFiles = readdirSync(join(root, "test"))
  .filter((name) => name.endsWith(".test.ts"))
  .map((name) => join("test", name));

const run = spawnSync(
  process.execPath,
  ["--disable-warning=ExperimentalWarning", "--test", "--test-reporter=spec", ...testFiles],
  { cwd: root, encoding: "utf8" },
);
process.stdout.write(run.stdout ?? "");
process.stderr.write(run.stderr ?? "");

const count = (label: string) => Number(new RegExp(`${label} (\\d+)`).exec(run.stdout ?? "")?.[1] ?? 0);
const tests = count("tests");
const failed = count("fail");

console.log(`\n${t("TABLE_TITLE")}`);
try {
  const { records } = await import(pathToFileURL(join(root, "src", "records.ts")).href);
  const { applyStatuses } = await import(pathToFileURL(join(root, "src", "status.ts")).href);
  console.log(formatTable(applyStatuses(records)));
} catch (error) {
  console.log(t("CANT_PRINT", { error: (error as Error).message }));
}

if (run.status === 0 && tests > 0 && failed === 0) {
  console.log(`\n${t("PASS_LINE", { tests })}`);
} else {
  console.log(`\n${t("FAIL_LINE", { failed, tests })}`);
  process.exit(1);
}
