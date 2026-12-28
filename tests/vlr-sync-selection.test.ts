import assert from "node:assert/strict";
import { describe, it } from "node:test";
import { selectMatchesForSync } from "../supabase/functions/vlr-sync/selection.ts";

describe("VLR match request budget", () => {
  it("limits details requests and rotates through all fixtures", () => {
    const matches = Array.from({ length: 25 }, (_, i) => ({ vlrId: String(i).padStart(2, "0"), status: "upcoming" }));
    const batches = [0, 1, 2].map((cycle) => selectMatchesForSync(matches, cycle * 900_000));
    assert.ok(batches.every((batch) => batch.length === 12));
    assert.equal(new Set(batches.flat().map((match) => match.vlrId)).size, 25);
  });
  it("prioritizes live matches while preserving room for other fixtures", () => {
    const matches = [
      { vlrId: "01", status: "upcoming" },
      { vlrId: "02", status: "live" },
      { vlrId: "03", status: "upcoming" },
    ];
    assert.deepEqual(selectMatchesForSync(matches, 0, 2).map((match) => match.vlrId), ["02", "01"]);
  });
  it("does not process a fixture twice within a run", () => {
    const matches = [{ vlrId: "01", status: "live" }, { vlrId: "02", status: "upcoming" }];
    assert.equal(selectMatchesForSync(matches, 0, 12).length, 2);
  });
  it("rotates all other fixtures when live matches consume part of the budget", () => {
    const matches = [
      ...Array.from({ length: 6 }, (_, i) => ({ vlrId: `live-${i}`, status: "live" })),
      ...Array.from({ length: 24 }, (_, i) => ({ vlrId: `other-${i}`, status: "upcoming" })),
    ];
    const selected = [0, 1, 2, 3].flatMap((cycle) => selectMatchesForSync(matches, cycle * 900_000));
    assert.equal(new Set(selected.filter((match) => match.status === "upcoming").map((match) => match.vlrId)).size, 24);
  });
});
