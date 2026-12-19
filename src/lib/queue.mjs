/**
 * @param {number} currentPosition 1-based queue position
 * @param {number} commissionPercent selected commission between 15 and 50
 * @returns {number} predicted position using the agreed inverse multiplier formula
 */
export function calculateBoostPosition(currentPosition, commissionPercent) {
  if (!Number.isFinite(currentPosition) || currentPosition < 1) throw new RangeError("currentPosition must be at least 1");
  if (!Number.isFinite(commissionPercent) || commissionPercent < 15 || commissionPercent > 50) throw new RangeError("commissionPercent must be between 15 and 50");
  return Math.max(1, Math.round(currentPosition / (commissionPercent / 15)));
}

/**
 * No-agreement keeps the freelancer at their pre-negotiation queue position.
 * @param {number} previousPosition
 */
export function returnAfterNoAgreement(previousPosition) {
  if (!Number.isInteger(previousPosition) || previousPosition < 1) throw new RangeError("previousPosition must be a positive integer");
  return previousPosition;
}

/** @param {number} successfulOrders @param {number} averageRating */
export function qualifiesForSeasonedTier(successfulOrders, averageRating) {
  return successfulOrders >= 3 && averageRating >= 4.5;
}

/** @param {number} queueSize */
export function positionAfterCompletion(queueSize) {
  if (!Number.isInteger(queueSize) || queueSize < 0) throw new RangeError("queueSize must be a non-negative integer");
  return queueSize + 1;
}
