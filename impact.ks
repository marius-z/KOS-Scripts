run once "engines.ks".
run once "system.ks".
run once "DebugList.ks".

GLOBAL impact_duration IS false.
GLOBAL impact_geo IS false.
GLOBAL impact_vec IS false.

LOCAL _tStep to 3.

/// similar to positionat but allows individually setting position, velocity and acceleration
FUNCTION POSITIONAT1 {
	PARAMETER shipPosition, shipVelocity, shipAcceleration, deltaT.
	
	// Basic physics equation: position = initial_position + velocity*time + 0.5*acceleration*time^2
	return shipPosition + (shipVelocity * deltaT) + (0.5 * shipAcceleration * deltaT^2).
}

/// similar to velocityat but allows individually setting velocity and acceleration
FUNCTION VELOCITYAT1 {
	PARAMETER shipVelocity, shipAcceleration, deltaT.

	// Basic physics equation: velocity = initial_velocity + acceleration*time
	return shipVelocity + (shipAcceleration * deltaT).
}

/// Tries to calculate the impact of the ship.
/// Assumes the current acceleration will be held for the passed duration and using gravity afterwards.
function ImpactCalculateGeo {
	parameter accelDuration is 5.
	parameter hImpactAboveTerrain is 0. // todo: handle this as absolute altitude
	local debugDraw to true.
	local iMax to 40.
	LOCAL iGoal to 10.

	LOCAL tEstimate to ImpactEstimateTime(hImpactAboveTerrain, ship:sensors:acc, accelDuration).
	if tEstimate <= 0 {
		SET impact_duration TO -1.
		SET impact_geo TO 0.
		SET impact_vec TO 0.
		return.
	}
	
	LOCAL accelerationIterations is iGoal * (accelDuration / tEstimate).
	SET _tStep to max(0.1, tEstimate / iGoal). 

	if debugDraw {
		clearVecDraws().
	}

	LOCAL pos to ship:position.
	LOCAL vel to ship:velocity:surface.
	LOCAL geo to BODY:GEOPOSITIONOF(pos).
	LOCAL alti to BODY:altitudeof(pos).
	LOCAL srfPos to geo:altitudeposition(alti).

	///
	set posNext to POSITIONAT1(pos, vel, ship:sensors:acc, _tStep).
	set velNext to VELOCITYAT1(vel, ship:sensors:acc, _tStep).
	set geoNext to BODY:GEOPOSITIONOF(posNext).
	set altiNext to BODY:altitudeof(posNext).
	set srfPosNext to geo:altitudeposition(altiNext).
	
	if debugDraw {
		vecDrawArgs(srfPos, srfPosNext - srfPos, red, "0", 1, true).	
	}	

	LOCAL error to alti - max(0, geo:TerrainHeight) - hImpactAboveTerrain.
	local i to 0.
	Until error < 5 or i > iMax {
		if i < accelerationIterations {
			set posNext to POSITIONAT1(pos, vel, ship:sensors:acc, _tStep).
			set velNext to VELOCITYAT1(vel, ship:sensors:acc, _tStep).
			set geoNext to BODY:GEOPOSITIONOF(posNext).
			set altiNext to BODY:altitudeof(posNext).
			set srfPosNext to geo:altitudeposition(altiNext).
			if debugDraw {
				vecDrawArgs(srfPos, srfPosNext - srfPos, red, i, 1, true).
			}
		}
		else {
			set posNext to POSITIONAT1(pos, vel, ship:sensors:grav, _tStep).
			set velNext to VELOCITYAT1(vel, ship:sensors:grav, _tStep).
			set geoNext to BODY:GEOPOSITIONOF(posNext).
			set altiNext to BODY:altitudeof(posNext).
			set srfPosNext to geoNext:altitudeposition(altiNext).
			if debugDraw {
				vecDrawArgs(srfPos, srfPosNext - srfPos, green, i, 1, true).
			}
		}

		SET pos to posNext.
		SET vel to velNext.
		SET geo to geoNext.
		SET alti to altiNext.
		SET srfPos to srfPosNext.
		Set error to alti - max(0, geoNext:TerrainHeight) - hImpactAboveTerrain.
		Set i to i + 1.
	}

	if i > iMax {
		SET impact_duration TO -1.
		SET impact_geo TO 0.
		SET impact_vec TO 0.
		return.
	}
	else {
		SET impact_duration TO (i) * _tStep. //(t + _tStep) - time:Seconds.
		LOCAL vecImpact TO (SHIP:VELOCITY:surface * impact_duration).
		SET impact_geo TO BODY:GEOPOSITIONOF(vecImpact).
		SET impact_vec TO impact_geo:altitudeposition(max(0, impact_geo:terrainheight)).
		if debugDraw {
			vecDrawArgs(srfPos, ship:up:vector * 100, blue, "impact", 2, true).
		}
	}

	debug_live("impact=" + round(impact_duration, 1) +  "s i=" + round(i) + " ia" + round(accelerationIterations) + " step=" + round(_tStep,1) + "   ", 6).
}

/// Estimates the time to impact based on the current altitude and vertical speed.
function ImpactEstimateTime {
	parameter hImpactAboveTerrain is 0.
	parameter accelerationVector is v(0,0,0).
	parameter accelerationDuration is 0.
	local grav to GetGravity().
	
	local currentAltitude to SHIP:ALTITUDE - hImpactAboveTerrain.
	local currentSpeedVertical to SHIP:VERTICALSPEED.
	
	local estimatedTimeToImpact to 0.
	if accelerationDuration > 0 {
		LOCAL accelVertical to vdot(accelerationVector, ship:up:vector).
		local adjustedVSpeed to currentSpeedVertical + accelVertical * accelerationDuration.
		local adjustedAltitude to currentAltitude + currentSpeedVertical * accelerationDuration + 0.5 * accelVertical * accelerationDuration^2.
		if adjustedAltitude < 0 {
			local discriminant to currentSpeedVertical^2 - 2*accelVertical*-currentAltitude.
			if discriminant >= 0 {
				set estimatedTimeToImpact to (-currentSpeedVertical + sqrt(discriminant)) / (accelVertical).
				PRINT "ImpactEstimateTime: " + round(estimatedTimeToImpact, 1) + "s" at (0, 0).
				return estimatedTimeToImpact.
			}
		}
		set currentAltitude to adjustedAltitude.
		set currentSpeedVertical to adjustedVSpeed.
	}
	
	if currentSpeedVertical < 0 {
		local gHalf to 0.5 * grav.
		local vel to currentSpeedVertical.    
		local discriminant to vel^2 - 4*gHalf*-currentAltitude.
		if discriminant >= 0 {
			set estimatedTimeToImpact to (-vel + sqrt(discriminant)) / (2*gHalf).
		}
	}
	else {
		local timeToApex to currentSpeedVertical / grav.
		local heightGained to currentSpeedVertical * timeToApex - 0.5 * grav * timeToApex^2.
		local apexHeight to currentAltitude + heightGained.
		local timeToFall to sqrt(2 * apexHeight / grav).
		set estimatedTimeToImpact to timeToApex + timeToFall.
	}
		
	return estimatedTimeToImpact.
}

function ImpactEstimateTime2 {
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
