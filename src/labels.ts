// Status labels. The page renders a badge for any status listed in STATUS_BADGES.

export const EARLY_DEPARTURE = "Early departure";

export const STATUS_BADGES: Record<string, { background: string; text: string }> = {
  [EARLY_DEPARTURE]: { background: "#FBEAE5", text: "#8A2A12" },
};
