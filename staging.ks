
function KillRotation {
	parameter _duration is 5.
	parameter _sas is true.
	parameter _rcs is false.

	lock targetAngleDiff to VECTORANGLE(SHIP:FACING:FOREVECTOR, STEERINGMANAGER:TARGET:FOREVECTOR).
	// lock progradeAngleDiff to VECTORANGLE(SHIP:FACING:FOREVECTOR, STEERINGMANAGER:TARGET:FOREVECTOR).

	local t0 to time:seconds.
	until ship:angularvel:mag < 0.05 or time:seconds > t0 + _duration {
		DebugLive("KillRot1: " + round(targetAngleDiff, 1) + " | " + round(ship:angularvel:mag,2)).
		wait 0.
	}
	local t1 to time:seconds.
	local d1 to t1 - t0.
	
	lock steering to "kill".
	if _sas {sas on.}
	if _rcs {rcs on.}
	until ship:angularvel:mag < 0.001 {
		DebugLive("KillRot2: " + round(targetAngleDiff, 1) + " | " + round(ship:angularvel:mag)).
		wait 0.
	}
	local t2 to time:seconds.
	local d2 to t2 - t1.
	local dSum to t2 - t0.
	Success("Rotation stopped: " + round(d1, 1) + "s | " + round(d2, 1) + "s").
	
	if _sas {sas off.}
	if _rcs {rcs off.}
}

local _stagingReason to " ".

/// <summary> Checks if the stage needs to be activated. </summary>
/// <returns> True if the stage needs to be activated. </returns>
FUNCTION NeedStage {
	local string to " ".
	local flameout to HasFlameout().
	if flameout {
		set string to string + "Flameout.".
	}
	local zeroPossible to GetPossible() <= 0.
	if zeroPossible { 
		set string to string + "Possible 0.".
	}
	local zeroMax to GetMax() <= 0.
	if zeroMax { 
		set string to string + "Max 0.".
	}
	//info
	if not stage:ready {
		set string to string + "NotReady.".
	} 
	if stage:deltav:current = 0 {
		set string to string + "DeltaV 0.".
	}
	if stage:resourcesLex["SolidFuel"]:amount = 0 {
		set string to string + "Solid 0.".
	}
	if stage:resourcesLex["LiquidFuel"]:amount = 0 {
		set string to string + "Liquid 0.".
	}

	set _stagingReason to string.
	return flameout or zeroPossible or zeroMax.
}

FUNCTION DoStage {
	parameter waitAfterStage is .3.
	Success("Staging stage " + stage:number + ". DeltaV=" + round(stage:deltav:current) + " reason=" + _stagingReason).
	stage.
	wait waitAfterStage.
}

FUNCTION HandleStage {
	if NeedStage() {
		Stabilize().
		DoStage().
	}
}

// SCREEN_RESOLUTION_WIDTH = 2560
// SCREEN_RESOLUTION_HEIGHT = 1378

