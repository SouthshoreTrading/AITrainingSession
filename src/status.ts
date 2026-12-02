import type { AttendanceRecord } from "./records.ts";

/** Returns the status label for one record, or "" for no status. */
export function statusFor(record: AttendanceRecord): string {
  // No status rules yet.
  return "";
}

/** Returns a copy of the records with each status filled in. */
export function applyStatuses(records: AttendanceRecord[]): AttendanceRecord[] {
  return records.map((record) => ({ ...record, status: statusFor(record) }));
}
