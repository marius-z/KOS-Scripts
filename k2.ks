run once "system.ks".
run once "wait.ks".
run once "engines.ks".
run once "staging.ks".

// DECLARE PARAMETER orbitalt.
DECLARE parameter headingStart is 180. //TODO: read from ship
DECLARE parameter headingFlight is 90.

//ORBIT
DECLARE parameter minPitch to -0.5.
DECLARE parameter apTarget is 150 *1000.
DECLARE parameter peTarget is 100 *1000.
DECLARE parameter altTarget is 60 *1000.
declare parameter altTarget2 is 30 *1000.
DECLARE parameter velTarget is 1500.

DECLARE parameter altStart is .2 * 1000.
// DECLARE parameter velStart is 0.

DECLARE parameter preStagingStabilization to 4.

global xDbg to 36.

//init
SET headingFlightX to cos(headingFlight).
SET headingFlightY to sin(headingFlight).

global lock tarPitch to -VECTORANGLE(UP:VECTOR, STEERINGMANAGER:TARGET:FOREVECTOR).
global lock proPitch to -VECTORANGLE(UP:VECTOR, SHIP:SRFPROGRADE:FOREVECTOR).
global lock facePitch to -VECTORANGLE(UP:VECTOR, SHIP:FACING:FOREVECTOR).
global lock proDiff to vectorAngle(SHIP:FACING:FOREVECTOR, SHIP:SRFPROGRADE:FOREVECTOR).
global lock tarDiff to vectorAngle(SHIP:FACING:FOREVECTOR, STEERINGMANAGER:TARGET:FOREVECTOR).
global lock fullDiff to vectorAngle(SHIP:SRFPROGRADE:FOREVECTOR, STEERINGMANAGER:TARGET:FOREVECTOR).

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

function CalcSteering {
	declare parameter _pitch.
	return UP
		+ R(0, 0, headingStart) 
		+ R(headingFlightX * _pitch, headingFlightY * _pitch, 0).
}

FUNCTION LockPitch {
	DECLARE PARAMETER _pitch.
	LockSteering(CalcSteering(_pitch)).
}

FUNCTION LockSteering {
	DECLARE PARAMETER _vector.
	lock steering to _vector.
}

function UnlockSteering {
	unlock steering.
}

function LockThrottle {
	DECLARE PARAMETER _throttle to 0.
	lock throttle to _throttle.
}

function UnlockThrottle {
	LockThrottle().
	unlock throttle.
}

function UnlockBoth {
	declare parameter _keepThrottle to false.
	if not _keepThrottle {
		LockThrottle().
	}
	UnlockThrottle().
	UnlockSteering().
}


lock density_1 to ship:altitude / ((-1)*5000).
lock density to 1.221 * (2.7183^density_1).
function CalculateDrag {
    local surfSpeed to ((velocity:surface:x^2)+(velocity:surface:y^2)+(velocity:surface:z^2))^.5.
    local dynamicPressure to .5*density*(surfSpeed^2).
    local surfaceArea to ship:mass*.008.

    local drag to surfaceArea * dynamicPressure.
    print "Drag: " + round(drag) + "=" + round(surfaceArea, 2) + "*" + round(dynamicPressure) + "  @" + round(surfSpeed) + "=" + round(ship:groundspeed) + "    " at (0, 33).
    return drag.
}

LOCK apoapsisLinear to (ship:orbit:apoapsis - altStart) / (apTarget*0.9 - altStart).
LOCK altitudeLinear to (ship:altitude - altStart) / (altTarget - altStart).
lock alt2Linear to (ship:altitude - altStart) / (altTarget2 - altStart).
LOCK velocityLinear to velocity:surface:mag / velTarget.
LOCK densityLinear to 1 - (density / 1.222).

lock stagingFactor to choose 1 - (stage:deltav:duration / preStagingStabilization) if stage:deltav:duration < preStagingStabilization else 0.

// lock proDiffLinear to proDiff / 8.
// lock tarDiffLinear to tarDiff / 8.
// lock fullDiffLinear to fullDiff / 8.
// local tarDiffPitch to lerpPitch(min(tarDiffLinear, 1)).
// local proDiffPitch to lerpPitch(min(proDiffLinear, 1)).
// local fullDiffPitch to lerpPitch(min(fullDiffLinear, 1)).

FUNCTION HandlePitch {
	function lerpPitch {
		declare parameter _pitch.
		return minPitch + (-90-minPitch) *_pitch.
	} 
	
	local apoapsisPitch to lerpPitch(apoapsisLinear).
	set apoapsisPitch to choose apoapsisPitch if apoapsisPitch < minPitch else minPitch.
	local altitudePitch to lerpPitch(altitudeLinear).
	local alt2Pitch to lerpPitch(min(sqrt(alt2Linear), 1)).

	
	local densPitch to lerpPitch(densityLinear).

	local velocityPitch to lerpPitch(velocityLinear^2).
	
	local retPitch to (apoapsisPitch*3 + altitudePitch*5 + alt2Pitch*2 + densPitch*3 + velocityPitch*2) / 15.
	set retPitch to choose -90 if retPitch < -90 or altitude > 60000 else retPitch.
	set retPitch to tarPitch * stagingFactor + retPitch * (1 - stagingFactor).
	
	PRINT ": " + round(eta:apoapsis, 1) + "  " at(xDbg, 2).
	PRINT "" + round(fullDiff) + "|" + round(proDiff) + "|" + round(tarDiff) + "  " at(xDbg, 3).
	PRINT "Pitch    " at (xDbg, 4).
	PRINT "apo: " + round(apoapsisPitch, 1) + "  " at(xDbg, 5).
	PRINT "alt: " + round(altitudePitch, 1) + "  " at(xDbg, 6).
	PRINT "alt2:" + round(alt2Pitch, 1) + "  " at(xDbg, 7).
	PRINT "dens:" + round(densPitch, 1) + "  " at(xDbg, 8).
	PRINT "vel: " + round(velocityPitch, 1) + "  " at(xDbg, 9).
	PRINT "ret: " + round(retPitch, 1) + "  " at(xDbg, 10).
	PRINT "cur: " + round(facePitch, 1) + "  " at(xDbg, 11).
	PRINT "pro: " + round(proPitch, 1) + "  " at(xDbg, 12).
	PRINT "sta: " + round(stagingFactor, 1) + "  " at(xDbg, 13).
	LockPitch(retPitch).
}

FUNCTION HandleThrottle {
	LOCAL solid to 0.
	LOCAL liquid to 0.
	// local curPressure to ship:orbit:body:atm:altitudepressure(ship:altitude).
	FOR eng IN ship:engines {
		if eng:maxThrust > 0 {
			if eng:allowshutdown {
				SET liquid to liquid + eng:maxThrust.
			} else {
				SET solid to solid + eng:thrust.
			}
		}
	}

	if liquid = 0 {
		UnlockThrottle().
		DebugLive("Throttle: " + round(100*throttle) + " solid burn." + "     ").
	} else if solid = 0 {
		LockThrottle(1).
		DebugLive("Throttle: " + round(100*throttle) + " liquid burn." + "     ").
	} else {
		LOCAL massNeeded to (2.5 * 9.796 * ship:mass).
		LOCAL liquidNeeded to massNeeded - solid.
		// LOCAL liquidThrottle to (1 - altitudeLinear) * (liquidNeeded / liquidMax).
		LOCAL liquidThrottle to (liquidNeeded / liquid).
		Local altFactor to (choose 1 if ship:altitude < 20000 else (ship:altitude / 20000)^2).
		set retThrottle to liquidThrottle * altFactor.

		LockThrottle(retThrottle). 
		DebugLive("Throttle: " + round(100*retThrottle) + " mass:" + round(massNeeded) + "|" + round(solid) + "/" + round(liquid) + "     ").
	}.
}

/////////////////////////////////////////////////////////////
/////////////////////////////////////////////////////////////
/////////////////////////////////////////////////////////////
clearscreen.
stage.
SET altStart to altitude - 1. //save real value for calcs
Success("Curving. Target Apoapsis " + round(apTarget) + "m.").
until ship:orbit:apoapsis >= apTarget {
	HandlePitch().
	HandleStage().
	HandleThrottle().
	wait 0.
}.

LockPitch(-90).
if HasSolid() {
	Success("Apoapsis set. Wait for Flameout.").
	WaitFlameout().
} 
else {
	Success("Apoapsis set.").
}

Success("Waiting for Apoapsis.").
WaitApoapsis().

LockPitch(-90).
Wait 1.
Stabilize().

Success("Boosting for orbit.").
until ship:periapsis >= peTarget*0.995 {
	HandlePitch().
	HandleStage().
	LOCK throttle to 1.
	wait 0.
}.
Success("Periapsis set.").
UnlockBoth().

Success("Orbit achieved.").
Alert("Shuting down KOS module.").
wait 3.
shutdown.



// SCREEN_RESOLUTION_WIDTH = 2558
// SCREEN_RESOLUTION_HEIGHT = 1378