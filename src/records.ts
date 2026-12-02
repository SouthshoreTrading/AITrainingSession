// Fictional attendance records for yesterday. Times are "HH:MM", recorded to the minute.

export type AttendanceRecord = {
  id: string;
  employee: string;
  shiftStart: string;
  shiftEnd: string;
  clockOut: string;
  status: string;
};

export const records: AttendanceRecord[] = [
  { id: "E101", employee: "Avery Shaw", shiftStart: "09:00", shiftEnd: "17:00", clockOut: "16:54", status: "" },
  { id: "E102", employee: "Blake Moreno", shiftStart: "09:00", shiftEnd: "17:00", clockOut: "16:55", status: "" },
  { id: "E103", employee: "Casey Lin", shiftStart: "09:00", shiftEnd: "17:00", clockOut: "16:56", status: "" },
  { id: "E104", employee: "Drew Okafor", shiftStart: "09:00", shiftEnd: "17:00", clockOut: "17:00", status: "" },
];
