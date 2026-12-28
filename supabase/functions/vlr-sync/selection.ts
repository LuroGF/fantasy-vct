export type MatchForSync = { vlrId: string; status: string };

/** Limit one run's expensive detail requests; rotate so later fixtures aren't starved. */
export function selectMatchesForSync<T extends MatchForSync>(
  matches: readonly T[],
  nowMs: number,
  limit = 12,
): T[] {
  if (!Number.isInteger(limit) || limit <= 0) return [];
  const cycle = Math.floor(nowMs / (15 * 60 * 1000));
  const live = matches.filter((match) => match.status === "live")
    .sort((a, b) => a.vlrId.localeCompare(b.vlrId));
  const other = matches.filter((match) => match.status !== "live")
    .sort((a, b) => a.vlrId.localeCompare(b.vlrId));
  const pick = (items: T[], count: number) => {
    if (!items.length || count <= 0) return [];
    const take = Math.min(items.length, count);
    const start = ((cycle * take) % items.length + items.length) % items.length;
    return Array.from({ length: take }, (_, index) => items[(start + index) % items.length]);
  };
  const selectedLive = pick(live, limit);
  return [...selectedLive, ...pick(other, limit - selectedLive.length)];
}
