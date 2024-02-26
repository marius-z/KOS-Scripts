run once "system.ks".
run once "wait.ks".
run once "engines.ks".
run once "stage.ks".

// DECLARE PARAMETER orbitalt.
DECLARE parameter headingStart is 180. //TODO: read from ship
DECLARE parameter headingFlight is 90.

//ORBIT
DECLARE parameter minPitch to -6.
DECLARE parameter apTarget is 150 *1000.
DECLARE parameter peTarget is 80 *1000.
DECLARE parameter altTarget is 60 *1000.
declare parameter altTarget2 is 20 *1000.
DECLARE parameter velTarget is 1600.

DECLARE parameter altStart is .2 * 1000.
DECLARE parameter velStart is 0.

SET xDbg to 36.

//init

SET headingFlightX to cos(headingFlight).
SET headingFlightY to sin(headingFlight).

FUNCTION DoStage {
	DECLARE parameter waitAfterStage is .3.
	print "Staging...".
	stage.
	wait waitAfterStage.
}

lock tarPitch to -VECTORANGLE(UP:VECTOR, STEERINGMANAGER:TARGET:FOREVECTOR).
lock proPitch to -VECTORANGLE(UP:VECTOR, SHIP:SRFPROGRADE:FOREVECTOR).
lock facePitch to -VECTORANGLE(UP:VECTOR, SHIP:FACING:FOREVECTOR).
lock proDiff to vectorAngle(SHIP:FACING:FOREVECTOR, SHIP:SRFPROGRADE:FOREVECTOR).
lock tarDiff to vectorAngle(SHIP:FACING:FOREVECTOR, STEERINGMANAGER:TARGET:FOREVECTOR).
lock fullDiff to vectorAngle(SHIP:SRFPROGRADE:FOREVECTOR, STEERINGMANAGER:TARGET:FOREVECTOR).

function UnlockSteering {
	unlock steering.
}
function UnlockThrottle {
    UNLOCK throttle.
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
	// SetPitch(newPitch).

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

		local altFactor to choose 1 + (altitude/30000) if altitude < 30000 else 1. //multiplier for low alt
		local pitchLin to altFactor * (ABS(tarPitch - facePitch)).
		set pitchLin to choose pitchLin if pitchLin < 1 else 1.
		//local err to (pitchLin^2 + angularLin*2) / 3.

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
			SetPitch(facePitch).
		}
		wait .05.
		local yDbg to 18.
		PRINT "P:" + round(pitchLin, 2) + "|L:" + round(angularLin, 2) + " " at(xDbg, yDbg).
		PRINT "cur:" + round(facePitch, 2) + " " at(xDbg, yDbg + 1).
		PRINT "tar:" + round(tarPitch, 2) + " " at(xDbg, yDbg + 2).
		PRINT "pro:" + round(proPitch, 2) + " " at(xDbg, yDbg + 3).
		PRINT "fact:"+ round(altFactor, 2) + " " at(xDbg, yDbg + 4).
	}
	PRINT iIteration + " iterations needed. Errors:" + iErrors.
}

FUNCTION HandleStage {
	if NeedStage() {
		Stabilize().
		DoStage().
	}
}


FUNCTION SetPitch {
	DECLARE PARAMETER _pitch.
	lock steering to UP
		+ R(0, 0, headingStart) 
		+ R(headingFlightX * _pitch, headingFlightY * _pitch, 0).
}
function UnsetPitch {
	lock steering to V(0,0,0).
	unlock steering.
}


LOCK apoapsisLinear to (ship:orbit:apoapsis - altStart) / (apTarget*0.9 - altStart).
LOCK altitudeLinear to (ship:altitude - altStart) / (altTarget - altStart).
lock alt2Linear to (ship:altitude - altStart) / (altTarget2 - altStart).
LOCK velocityLinear to velocity:surface:mag / velTarget.
LOCK densityLinear to 1 - (density / 1.222).
lock eccentLinear to ship:orbit:eccentricity.

lock proDiffLinear to proDiff / 8.
lock tarDiffLinear to tarDiff / 8.
lock fullDiffLinear to fullDiff / 8.

FUNCTION HandlePitch {
	function lerpPitch {
		declare parameter _pitch.
		return minPitch + (-90-minPitch) *_pitch.
	} 
	
	local apoapsisPitch to lerpPitch(apoapsisLinear).
	set apoapsisPitch to choose apoapsisPitch if apoapsisPitch < minPitch else minPitch.
	local altitudePitch to lerpPitch(altitudeLinear).
	local alt2Pitch to lerpPitch(min(sqrt(alt2Linear), 1)).

	local tarDiffPitch to lerpPitch(min(tarDiffLinear, 1)).
	local proDiffPitch to lerpPitch(min(proDiffLinear, 1)).
	local fullDiffPitch to lerpPitch(min(fullDiffLinear, 1)).
	
	local densPitch to lerpPitch(densityLinear).

	local velocityPitch to lerpPitch(velocityLinear).
	
	local retPitch to (apoapsisPitch*4 + altitudePitch*4 + velocityPitch*1 + alt2Pitch*4 + densPitch*1) / 14.
	set retPitch to choose -90 if retPitch < -90 or altitude > 60000 else retPitch.
	
	PRINT "" + round(fullDiff, 1) + "|" + round(proDiff, 1) + "|" + round(tarDiff, 1) + "  " at(xDbg, 3).
	PRINT "Pitch    " at (xDbg, 4).
	PRINT "apo: " + round(apoapsisPitch, 1) + "  " at(xDbg, 5).
	PRINT "alt: " + round(altitudePitch, 1) + "  " at(xDbg, 6).
	PRINT "alt2:" + round(alt2Pitch, 1) + "  " at(xDbg, 7).
	PRINT "dens:" + round(densPitch, 1) + "  " at(xDbg, 8).
	PRINT "vel: " + round(velocityPitch, 1) + "  " at(xDbg, 9).
	PRINT "ret: " + round(retPitch, 1) + "  " at(xDbg, 10).
	PRINT "cur: " + round(facePitch, 1) + "  " at(xDbg, 11).
	PRINT "pro: " + round(proPitch, 1) + "  " at(xDbg, 12).
	SetPitch(retPitch).
}

FUNCTION HandleThrottle {
	LOCAL solid to 0.
	LOCAL liquid to 0.
	local curPressure to ship:orbit:body:atm:altitudepressure(ship:altitude).
	FOR eng IN ship:engines {
		local engMaxThrust to eng:maxThrustAt(curPressure).
		if engMaxThrust > 0 {
			if eng:allowshutdown {
				SET liquid to liquid + engMaxThrust.
			} else {
				SET solid to solid + engMaxThrust.
			}
		}
	}

	if liquid = 0 {
		LOCK throttle to 1.
		DebugLive("Throttle: " + round(100*throttle) + " no liquid." + "     ").
	} else if solid = 0 {
		LOCK throttle to 1.
		DebugLive("Throttle: " + round(100*throttle) + " solid burn." + "     ").
	} else {
		LOCAL liquidNeeded to (4 * 18 * ship:mass) - solid.
		// LOCAL liquidThrottle to (1 - altitudeLinear) * (liquidNeeded / liquidMax).
		LOCAL liquidThrottle to (liquidNeeded / liquid).
		Local altFactor to (choose 1 if ship:altitude < 20000 else (ship:altitude / 20000)^2).
		set retThrottle to liquidThrottle * altFactor.

		LOCK throttle to retThrottle. 
		DebugLive("Throttle: " + round(100*throttle) + " mixed:" + round(altFactor*100) + "|" + round(4 * 18 * ship:mass) + "|" + round(solid) + "|" + round(liquid) + "     ").
	}.
}

/////////////////////////////////////////////////////////////
/////////////////////////////////////////////////////////////
/////////////////////////////////////////////////////////////
clearscreen.
// LOCK throttle to 1.
stage.
SET altStart to altitude. //save real value for calcs
SET velStart to velocity:surface:mag. //save real value for calcs

Success("Curving... alt:" + round(altStart) + "m vel:" + round(velStart,1) + "m/s").
until ship:orbit:apoapsis >= apTarget {
	HandlePitch().
	HandleStage().
	HandleThrottle().
	wait .033.
}.

SetPitch(-90).
if HasSolidThrust() {
	Success("Apoapsis set. Wait for Flameout.").
	WaitFlameout().
} 
else {
	Success("Apoapsis set.").
}

// KillRotation().
lock throttle to 0.
unlock throttle.
unlock steering.

// WaitApoapsis(80). 
TimeWarpTo(eta:apoapsis).

SetPitch(-90).
wait .5.

until ship:periapsis >= peTarget*0.995 {
	HandlePitch().
	HandleStage().
	LOCK throttle to 1.
	wait .033.
}.
Success("Periapsis set. Orbit achieved!?").

LOCK throttle to 0.
UNLOCK throttle.
UNLOCK steering.

Success("Orbit achieved. Shuting down KOS module.").
wait 3.
shutdown.
