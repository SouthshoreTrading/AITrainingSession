import type { AttendanceRecord } from "./records.ts";
import { STATUS_BADGES } from "./labels.ts";

function escapeHtml(value: string): string {
  return value
    .replaceAll("&", "&amp;")
    .replaceAll("<", "&lt;")
    .replaceAll(">", "&gt;")
    .replaceAll('"', "&quot;");
}

function statusCell(status: string): string {
  const badge = STATUS_BADGES[status];
  if (!badge) {
    return "<td class=\"status\"></td>";
  }
  return `<td class="status"><span class="badge" style="background:${badge.background};color:${badge.text}">${escapeHtml(status)}</span></td>`;
}

/** Returns the full attendance page as HTML. Pure: no I/O. */
export function renderPage(rows: AttendanceRecord[], date: string): string {
  const body = rows
    .map(
      (row) =>
        `<tr data-id="${escapeHtml(row.id)}"><td>${escapeHtml(row.employee)}</td>` +
        `<td>${escapeHtml(row.shiftStart)}–${escapeHtml(row.shiftEnd)}</td>` +
        `<td>${escapeHtml(row.clockOut)}</td>${statusCell(row.status)}</tr>`,
    )
    .join("\n");

  return `<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<title>Team attendance</title>
<style>
  body { font-family: system-ui, sans-serif; margin: 40px; color: #102840; }
  h1 { font-size: 28px; margin: 0 0 4px; }
  p.date { margin: 0 0 24px; color: #4F7185; }
  table { border-collapse: collapse; min-width: 560px; }
  th, td { text-align: left; padding: 10px 16px; border-bottom: 1px solid #D6E3EA; }
  th { font-size: 13px; text-transform: uppercase; letter-spacing: 0.04em; color: #4F7185; }
  .badge { padding: 3px 10px; border-radius: 12px; font-size: 13px; font-weight: 600; }
</style>
</head>
<body>
<h1>Team attendance, yesterday</h1>
<p class="date">${escapeHtml(date)}</p>
<table>
<thead><tr><th>Employee</th><th>Shift</th><th>Clock-out</th><th>Status</th></tr></thead>
<tbody>
${body}
</tbody>
</table>
</body>
</html>
`;
}
