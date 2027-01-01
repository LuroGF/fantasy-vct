import assert from "node:assert/strict";
import test from "node:test";
import { activeNotificationFilter } from "../lib/notifications/expiration.ts";

test("only daily reward reminders are filtered after 24 hours", () => {
  const now = Date.parse("2027-01-03T12:34:56.000Z");
  assert.equal(
    activeNotificationFilter(now),
    "type.is.null,type.neq.daily_reward_reminder,created_at.gt.2027-01-02T12:34:56.000Z",
  );
});
