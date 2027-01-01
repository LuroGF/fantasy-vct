export const DAILY_REWARD_REMINDER_TYPE = "daily_reward_reminder";
export const DAILY_REWARD_REMINDER_TTL_MS = 24 * 60 * 60 * 1000;

/** PostgREST filter shared by notification lists, counts and push delivery. */
export function activeNotificationFilter(now = Date.now()): string {
  const cutoff = new Date(now - DAILY_REWARD_REMINDER_TTL_MS).toISOString();
  return `type.is.null,type.neq.${DAILY_REWARD_REMINDER_TYPE},created_at.gt.${cutoff}`;
}
