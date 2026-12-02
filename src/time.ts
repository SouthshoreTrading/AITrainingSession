// Time helper. Use this for every time calculation in the application.

/** Converts "HH:MM" to minutes after midnight. Throws on an invalid value. */
export function toMinutes(time: string): number {
  const match = /^([01]\d|2[0-3]):([0-5]\d)$/.exec(time);
  if (!match) {
    throw new Error(`Invalid time "${time}". Expected HH:MM.`);
  }
  return Number(match[1]) * 60 + Number(match[2]);
}
