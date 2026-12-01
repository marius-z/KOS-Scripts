run once "system.ks".
run once "wait.ks".
run once "engines.ks".
run once "staging.ks".

parameter headingStart is 180. //TODO: read from ship
parameter headingFlight is 90.
LOCAL headingFlightX to cos(headingFlight).
LOCAL headingFlightY to sin(headingFlight).

//ORBIT
LOCAL minPitch to -0.5.
LOCAL apTarget is 150 *1000.
LOCAL altTarget is 70 *1000.
LOCAL altTarget2 is 40 *1000.
LOCAL velTarget is 1500.

LOCAL twrDesired to 2.5.
LOCAL preStagingStabilization to 4.

local xDbg to 36.

//init
global lock tarPitch to -VECTORANGLE(UP:VECTOR, STEERINGMANAGER:TARGET:FOREVECTOR).
global lock proPitch to -VECTORANGLE(UP:VECTOR, SHIP:SRFPROGRADE:FOREVECTOR).
global lock facePitch to -VECTORANGLE(UP:VECTOR, SHIP:FACING:FOREVECTOR).
global lock proDiff to VECTORANGLE(SHIP:FACING:FOREVECTOR, SHIP:SRFPROGRADE:FOREVECTOR).
global lock tarDiff to VECTORANGLE(SHIP:FACING:FOREVECTOR, STEERINGMANAGER:TARGET:FOREVECTOR).
global lock fullDiff to VECTORANGLE(SHIP:SRFPROGRADE:FOREVECTOR, STEERINGMANAGER:TARGET:FOREVECTOR).

function CalcSteering {
	parameter _pitch.
	return UP
		+ R(0, 0, headingStart) 
		+ R(headingFlightX * _pitch, headingFlightY * _pitch, 0).
}

FUNCTION LockPitch {
	parameter _pitch.
	lock steering to CalcSteering(_pitch).
}

LOCK apoapsisLinear to (ship:orbit:apoapsis - altStart) / (apTarget*0.9 - altStart).
LOCK altitudeLinear to (ship:altitude - altStart) / (altTarget - altStart).
LOCK alt2Linear to (ship:altitude - altStart) / (altTarget2 - altStart).
LOCK velocityLinear to (velocity:surface:mag - velStart) / (velTarget - velStart).
LOCK densityLinear to 1 - (density / 1.222).
LOCK prsLinear to (prsStart - ship:body:atm:altitudepressure(ship:altitude)) / prsStart.
LOCK stagingFactor to choose 1 - (stage:deltav:duration / preStagingStabilization) if stage:deltav:duration < preStagingStabilization else 0.

FUNCTION HandlePitch {
	function lerpPitch {
		parameter _pitch.
		return minPitch + (-90-minPitch) *_pitch.
	} 
	
	local apoapsisPitch to choose lerpPitch(apoapsisLinear) if lerpPitch(apoapsisLinear) < minPitch else minPitch.
	local altitudePitch to lerpPitch(altitudeLinear).
	local alt2Pitch to lerpPitch(min(sqrt(alt2Linear), 1)).
	local densPitch to lerpPitch(densityLinear).
	local velocityPitch to lerpPitch(velocityLinear^2).
	local prsPitch to lerpPitch(prsLinear).
	
	local retPitch to (apoapsisPitch*2 + altitudePitch*3 + alt2Pitch*1 + prsPitch*1 + velocityPitch*10) / 17.
	set retPitch to choose -90 if retPitch < -90 or SHIP:ALTITUDE > 60000 else retPitch.
	set retPitch to tarPitch * stagingFactor + retPitch * (1 - stagingFactor).
	
	PRINT "apo: " + round(apoapsisPitch, 1) + "  " at(xDbg, 5).
	PRINT "alt: " + round(altitudePitch, 1) + "  " at(xDbg, 6).
	PRINT "alt2:" + round(alt2Pitch, 1) + "  " at(xDbg, 7).
	PRINT "dens:" + round(densPitch, 1) + "  " at(xDbg, 8).
	PRINT "vel: " + round(velocityPitch, 1) + "  " at(xDbg, 9).
	PRINT "prs: " + round(prsPitch, 1) + "  " at(xDbg, 10).
	PRINT "cur: " + round(facePitch, 1) + "  " at(xDbg, 11).
	PRINT "pro: " + round(proPitch, 1) + "  " at(xDbg, 12).
	PRINT "staF:" + round(stagingFactor, 1) + "  " at(xDbg, 13).
	PRINT "return: " + round(retPitch, 1) + " d:" + round(fullDiff) + "|" + round(proDiff) + "|" + round(tarDiff) + "  " at(xDbg, 14).
	PRINT "ETA Apoapsis: " + round(eta:apoapsis, 1) + "  " at(xDbg, 15).
	LockPitch(retPitch).
}

function calculateRemainingDeltaV {
	local currentStage to ship:sta.
	local remainingDeltaV to 0.

	from { local nStage is currentStage. }
	until nStage < 0
	step { set nStage to nStage - 1.}
	do {
		local delta to ship:STAGEDELTAV(nStage).
		set remainingDeltaV to remainingDeltaV + delta:current.
	}

	return remainingDeltaV.
}

function HandleThrottle {
	throttle_lock_twr(twrDesired).
}

/////////////////////////////////////////////////////////////
/////////////////////////////////////////////////////////////
/////////////////////////////////////////////////////////////
clearscreen.
stage.

local altStart is 500.
local velStart is velocity:surface:mag.
local prsStart is ship:body:atm:altitudepressure(altStart).

until ship:altitude > altStart {
	LockPitch(-1).
	stage_if_needed().
	HandleThrottle().
	wait 0.
}.

hud_success("Curving. Target Apoapsis " + round(apTarget) + "m.").
until ship:orbit:apoapsis > apTarget {
	HandlePitch().
	stage_if_needed().
	HandleThrottle().
	wait 0.
}.

LockPitch(-90).
hud_success("Apoapsis set. Waiting for flameout if needed.").
until not thrust_has_solid() {
	stage_if_needed().
	HandleThrottle().
	wait 0.
}.

lock throttle to 0.
lock steering to "kill".
hud_success("Waiting for Apoapsis.").
KillRotation().
wait_apoapsis().

// LockPitch(-90).
// Wait 1.
// Stabilize().

// hud_success("Boosting for orbit.").
// until ship:periapsis >= peTarget*0.995 {
// 	HandlePitch().
// 	stage_if_needed().
// 	LOCK throttle to 1.
// 	wait 0.
// }.
// hud_success("Periapsis set.").

// hud_success("Orbit achieved.").
// Alert("Shuting down KOS module.").
// wait 3.
// shutdown.

run "circularize-at-current.ks".

print "End of script.".