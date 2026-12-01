
function KillRotation {
	parameter _duration is 5.
	parameter _sas is false.
	parameter _rcs is false.

	lock targetAngleDiff to VECTORANGLE(SHIP:FACING:FOREVECTOR, STEERINGMANAGER:TARGET:FOREVECTOR).
	// lock progradeAngleDiff to VECTORANGLE(SHIP:FACING:FOREVECTOR, STEERINGMANAGER:TARGET:FOREVECTOR).

	local t0 to time:seconds.
	until ship:angularvel:mag < 0.05 or time:seconds > t0 + _duration {
		debug_live("KillRot1: " + round(targetAngleDiff, 1) + " | " + round(ship:angularvel:mag,2)).
		wait 0.
	}

	local t1 to time:seconds.
	local dt1 to t1 - t0.
	
	lock steering to "kill".
	if _sas {sas on.}
	if _rcs {rcs on.}
	until ship:angularvel:mag < 0.001 {
		debug_live("KillRot2: " + round(targetAngleDiff, 1) + " | " + round(ship:angularvel:mag)).
		wait 0.
	}
	
	local t2 to time:seconds.
	local dt2 to t2 - t1.

	debug_clean().
	hud_success("Rotation stopped: " + round(dt1, 1) + "s | " + round(dt2, 1) + "s").
	
	if _sas {sas off.}
	if _rcs {rcs off.}
}

FUNCTION Stabilize {
	local frames to 5.
	local angularVelMax to 0.06.
	local tolerance to .2. //tolerance
	local mercy to 2. //ignore this number of errors
	local resetPitch to False.

	local maxVel to 2.
	local factor to ship:angularvel:mag / maxVel.
	set factor to choose factor if factor < 1 else 1.
	SET newPitch to (facePitch * (1-factor)) + (proPitch * factor).

	if ship:angularvel:mag / angularVelMax < tolerance {
		print "Stabilizing not needed.".
		return.
	}

	PRINT "Stabilizing.".
	if false {
		PRINT "Pitch target:" + round(tarPitch) + " new:" + round(newPitch).
		PRINT "Pitch face:" + round(facePitch) + " pro:" + round(proPitch).
		PRINT "Angular mom:" + round(ship:angularmomentum:mag, 3) +  " vel:" + round(ship:angularvel:mag, 3).
	}

	LOCAL iIteration to 0.
	LOCAL iErrors to 0.
	LOCAL iStable to 0.
	SET iErr to 0.
	SET qErr to queue().
	until iStable > frames {
		set iIteration to iIteration + 1.

		local angularLin to choose ship:angularvel:mag / angularVelMax if ship:angularvel:mag < angularVelMax else 1.

		local altFactor to choose 1 + (SHIP:ALTITUDE/30000) if SHIP:ALTITUDE < 30000 else 1. //multiplier for low alt
		local pitchLin to altFactor * (ABS(tarPitch - facePitch)).
		set pitchLin to choose pitchLin if pitchLin < 1 else 1.

		local err to angularLin.
		if err < tolerance {
			SET iStable to iStable + 1.
		}
		else {
			qErr:PUSH(iIteration).
		}

		if qErr:length > mercy { //ignore this number of errors
			set iErr to qErr:pop().
			SET iStable to iIteration - iErr.
			SET iErrors to iErrors + 1.
		}

		if resetPitch {
			LockPitch(facePitch).
		}
		wait 0.
		local yDbg to 18.
		PRINT "P:" + round(pitchLin, 2) + "|L:" + round(angularLin, 2) + " " at(xDbg, yDbg).
		PRINT "cur:" + round(facePitch, 2) + " " at(xDbg, yDbg + 1).
		PRINT "tar:" + round(tarPitch, 2) + " " at(xDbg, yDbg + 2).
		PRINT "pro:" + round(proPitch, 2) + " " at(xDbg, yDbg + 3).
		PRINT "fact:"+ round(altFactor, 2) + " " at(xDbg, yDbg + 4).
	}
	PRINT iIteration + " iterations needed. Errors:" + iErrors.
}

local _stagingReason to " ".

/// <summary> Checks if the stage needs to be activated. </summary>
/// <returns> True if the stage needs to be activated. </returns>
FUNCTION stage_is_needed {
	local reason to " ".
	local flameout to engines_has_flameout().
	if flameout {
		set reason to reason + "Flameout.".
	}
	local zeroPossible to thrust_possible() <= 0.
	if zeroPossible { 
		set reason to reason + "Possible 0.".
	}
	local zeroMax to thrust_max() <= 0.
	if zeroMax { 
		set reason to reason + "Max 0.".
	}
	//info
	if not stage:ready {
		set reason to reason + "NotReady.".
	} 
	if stage:deltav:current = 0 {
		set reason to reason + "DeltaV 0.".
	}
	if stage:resourcesLex["SolidFuel"]:amount = 0 {
		set reason to reason + "Solid 0.".
	}
	if stage:resourcesLex["LiquidFuel"]:amount = 0 {
		set reason to reason + "Liquid 0.".
	}

	set _stagingReason to reason.
	return flameout or zeroPossible or zeroMax.
}

FUNCTION stage_now {
	parameter waitAfterStage is .3.
	hud_success("Staging stage " + stage:number + ". DeltaV=" + round(stage:deltav:current) + " reason=" + _stagingReason).
	stage.
	wait waitAfterStage.
}

FUNCTION stage_if_needed {
	if stage_is_needed() {
		Stabilize().
		stage_now().
	}
}

// SCREEN_RESOLUTION_WIDTH = 2560
// SCREEN_RESOLUTION_HEIGHT = 1378

