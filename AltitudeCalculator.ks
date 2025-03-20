// AltitudeCalculator Calculator for kOS
// This function calculates a ship's altitude above a specific geographical coordinate
// Parameters:
//   geoCoord - The geographical coordinate (must be a GeoCoordinates object)
//   additionalHeight - Optional additional height value to add (default: 0)

function AltitudeCalculator {
	parameter _geoCoord.
	parameter _additionalHeight is 0.
	parameter _minIsSealevel is True. // Minimum altitude above sea level

	print "AltitudeCalculator initialized for " + _geoCoord:toString().
	print "with additional height " + _additionalHeight + " meters".
	
	return lexicon(
		"calculate", {
			if _minIsSealevel {
				return ship:altitude - max(0, _geoCoord:terrainheight) + _additionalHeight.
			} else {
				return ship:altitude - _geoCoord:terrainheight + _additionalHeight.
			}
		}
	).
}

function TargetAltitude {
	parameter _targetAbsoluteAltitude is 0.
	
	return lexicon(
		"above", {
			return ship:altitude - _targetAbsoluteAltitude.
		},
		"estimateImpact", {
			parameter curPos, curVel, curAcc.

			local velVertical to vdot(curVel, ship:up:vector).
			local accVertical to vdot(curAcc, ship:up:vector).
			local aboveTarget to (curPos - BODY:POSITION):MAG - BODY:RADIUS - _targetAbsoluteAltitude.

			local estimatedTimeToImpact to 0.

			// Case 1: Moving downward (negative velocity)
			if velVertical < 0 {
					
					// Case 1A: No vertical acceleration
					if accVertical = 0 {
							set estimatedTimeToImpact to -aboveTarget / velVertical.
					}
					// Case 1B: Downward acceleration (speeding up descent)
					else if accVertical < 0 {
							// Using quadratic formula: t = (-v - sqrt(v² - 2ad))/a where a is negative
							local discriminant to velVertical^2 - 2 * accVertical * aboveTarget.
							if discriminant >= 0 {
									set estimatedTimeToImpact to (-velVertical - sqrt(discriminant)) / accVertical.
									// For negative acceleration, we want the smaller positive root
									if estimatedTimeToImpact <= 0 {
											set estimatedTimeToImpact to (-velVertical + sqrt(discriminant)) / accVertical.
									}
							}
							else {
									// This should not happen with real physics
									set estimatedTimeToImpact to -aboveTarget / velVertical. // Fallback to constant velocity
							}
					}
					// Case 1C: Upward acceleration (slowing descent)
					else {
							// Using quadratic formula: t = (-v + sqrt(v² - 2ad))/a where a is positive
							local discriminant to velVertical^2 + 2 * accVertical * aboveTarget.
							if discriminant >= 0 {
									set estimatedTimeToImpact to (-velVertical + sqrt(discriminant)) / accVertical.
									if estimatedTimeToImpact < 0 {
											// If we get a negative time, it means acceleration is enough to prevent impact
											set estimatedTimeToImpact to 0.
									}
							}
							else {
									set estimatedTimeToImpact to 0.
							}
					}
			}
			// Case 2: Moving upward (positive velocity)
			else {
					// Case 2A: Upward or no acceleration (will never come down or continues to gain altitude)
					if accVertical >= 0 {
							set estimatedTimeToImpact to 0.
					}
					// Case 2B: Downward acceleration (will eventually come down)
					else {
							
							// Time to reach apex (v=0)
							local timeToApex to -velVertical / accVertical.
							
							// Height gained until apex (h = vt + 0.5at²)
							local heightGained to velVertical * timeToApex + 0.5 * accVertical * timeToApex^2.
							
							// Total height at apex
							local heightApex to aboveTarget + heightGained.
							
							// Time to fall from apex (t = sqrt(2h/|a|))
							if heightApex > 0 {
									local timeToFall to sqrt(2 * heightApex / abs(accVertical)).
									set estimatedTimeToImpact to timeToApex + timeToFall.
							}
							else {
									// Already below apex, shouldn't happen with positive velocity
									set estimatedTimeToImpact to 0.
							}
					}
			}
			if estimatedTimeToImpact < 0 {
					return 0.
			}
			return estimatedTimeToImpact.
		}
	).
}

function EstimateImpactDuration {
	parameter curPos.
	parameter curVel.
	parameter curAcc.
	parameter targetAbsoluteAltitude is -1.

	local velVertical to vdot(curVel, ship:up:vector).
	local accVertical to vdot(curAcc, ship:up:vector).
	local aboveTarget to 0.
	if targetAbsoluteAltitude = -1 {
		set aboveTarget to (curPos - BODY:POSITION):MAG - BODY:RADIUS.
	}
	else {
		set aboveTarget to (curPos - BODY:POSITION):MAG - BODY:RADIUS - targetAbsoluteAltitude.
	}

	local estimatedTimeToImpact to 0.

	// Case 1: Moving downward (negative velocity)
	if velVertical < 0 {
		// Case 1A: No vertical acceleration
		if accVertical = 0 {
			set estimatedTimeToImpact to -aboveTarget / velVertical.
		}
		// Case 1B: Downward acceleration (speeding up descent)
		else if accVertical < 0 {
			// Using quadratic formula: t = (-v - sqrt(v² - 2ad))/a where a is negative
			local discriminant to velVertical^2 - 2 * accVertical * aboveTarget.
			if discriminant >= 0 {
				set estimatedTimeToImpact to (-velVertical - sqrt(discriminant)) / accVertical.
				// For negative acceleration, we want the smaller positive root
				if estimatedTimeToImpact <= 0 {
					set estimatedTimeToImpact to (-velVertical + sqrt(discriminant)) / accVertical.
				}
			}
			else {
				// This should not happen with real physics
				set estimatedTimeToImpact to -aboveTarget / velVertical. // Fallback to constant velocity
			}
		}
		// Case 1C: Upward acceleration (slowing descent)
		else {
			// Using quadratic formula: t = (-v + sqrt(v² - 2ad))/a where a is positive
			local discriminant to velVertical^2 + 2 * accVertical * aboveTarget.
			if discriminant >= 0 {
				set estimatedTimeToImpact to (-velVertical + sqrt(discriminant)) / accVertical.
				if estimatedTimeToImpact < 0 {
					// If we get a negative time, it means acceleration is enough to prevent impact
					set estimatedTimeToImpact to 0.
				}
			}
			else {
				set estimatedTimeToImpact to 0.
			}
		}
	}
	// Case 2: Moving upward (positive velocity)
	else {
		// Case 2A: Upward or no acceleration (will never come down or continues to gain altitude)
		if accVertical >= 0 {
			set estimatedTimeToImpact to 0.
		}
		// Case 2B: Downward acceleration (will eventually come down)
		else {
			local timeToApex to -velVertical / accVertical.
			local heightGained to velVertical * timeToApex + 0.5 * accVertical * timeToApex^2.
			local heightApex to aboveTarget + heightGained.
			
			// Time to fall from apex (t = sqrt(2h/|a|))
			if heightApex > 0 {
					local timeToFall to sqrt(2 * heightApex / abs(accVertical)).
					set estimatedTimeToImpact to timeToApex + timeToFall.
			}
			else {
				// Already below apex, shouldn't happen with positive velocity
				set estimatedTimeToImpact to 0.
			}
		}
	}
	if estimatedTimeToImpact < 0 {
		return 0.
	}
	return estimatedTimeToImpact.
}

// Example usage:
// LOCAL vecThrust TO (SHIP:FACING:VECTOR * SHIP:thrust) / ship:mass.
// print "above=" + round(ta:above(), 1).
// print "acc       =" + round(ta:estimateImpact(ship:position, ship:velocity:surface, ship:sensors:acc), 1).
// print "acc-thrust=" + round(ta:estimateImpact(ship:position, ship:velocity:surface, ship:sensors:acc-vecThrust), 1).
// print "grav      =" + round(ta:estimateImpact(ship:position, ship:velocity:surface, ship:sensors:grav), 1).