// Prints the attendance rows as a text table for the terminal, with the page's column names.
import { t } from "./i18n.ts";

type Row = { employee: string; shiftStart: string; shiftEnd: string; clockOut: string; status: string };

export function formatTable(rows: Row[]): string {
  const header = [t("COL_EMPLOYEE"), t("COL_SHIFT"), t("COL_CLOCKOUT"), t("COL_STATUS")];
  const lines = rows.map((r) => [r.employee, `${r.shiftStart}-${r.shiftEnd}`, r.clockOut, r.status || "-"]);
  const widths = header.map((h, i) => Math.max(h.length, ...lines.map((l) => l[i].length)));
  const format = (cells: string[]) => cells.map((c, i) => c.padEnd(widths[i])).join("  ");
  return [format(header), widths.map((w) => "-".repeat(w)).join("  "), ...lines.map(format)].join("\n");
}
