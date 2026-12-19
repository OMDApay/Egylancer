import test from "node:test";
import assert from "node:assert/strict";
import { calculateBoostPosition, qualifiesForSeasonedTier, returnAfterNoAgreement, positionAfterCompletion } from "../src/lib/queue.mjs";

test("commission boost uses the agreed inverse multiplier and rounds to nearest integer", () => {
  assert.equal(calculateBoostPosition(12, 15), 12);
  assert.equal(calculateBoostPosition(12, 30), 6);
  assert.equal(calculateBoostPosition(5, 30), 3);
  assert.equal(calculateBoostPosition(20, 50), 6);
  assert.equal(calculateBoostPosition(1, 50), 1);
});

test("no agreement preserves the exact prior queue position", () => {
  assert.equal(returnAfterNoAgreement(4), 4);
  assert.equal(returnAfterNoAgreement(1), 1);
  assert.throws(() => returnAfterNoAgreement(0), RangeError);
});

test("rising tier promotion requires both three completed orders and a 4.5 rating", () => {
  assert.equal(qualifiesForSeasonedTier(3, 4.5), true);
  assert.equal(qualifiesForSeasonedTier(5, 4.9), true);
  assert.equal(qualifiesForSeasonedTier(2, 5), false);
  assert.equal(qualifiesForSeasonedTier(3, 4.49), false);
});

test("completed orders append the freelancer to the queue tail", () => {
  assert.equal(positionAfterCompletion(5), 6);
  assert.equal(positionAfterCompletion(0), 1);
});
