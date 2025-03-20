run once "engines.ks".
run once "geo.ks".
run once "staging.ks".
run once "system.ks".
run once "wait.ks".
run once "steering.ks".
clearScreen.

LOCAL facingStart to ship:facing.
parameter headingStart is 180. //TODO: read from ship
parameter headingFlight is 90.

SET STEERINGMANAGER:showfacingvectors TO TRUE.
// SET STEERINGMANAGER:showangularvectors TO TRUE.
// SET STEERINGMANAGER:showsteeringstats TO TRUE.
LOCAL v0 TO VECDRAWARGS(v(0, 0, 0),{ return facingStart:forevector * 20. },{ return RGBA(1, 1, RANDOM(), 1). },"facingStart",1,true).
LOCAL apTarget is 150 *1000.
LOCAL altTarget is 50 *1000.
LOCAL altAtmosphere is 20 * 1000.
LOCAL velTarget is 1500.
LOCAL altStart is 9000.
LOCAL velStart is 1.
LOCAL twrDesired to 1.5.

LOCAL geoStart to SHIP:geoposition.
LOCK lngDiff TO SHIP:longitude - geoStart:LNG.
LOCK latDiff TO SHIP:latitude - geoStart:LAT.
LOCK steeringDifference to vectorAngle(SHIP:FACING:FOREVECTOR, STEERINGMANAGER:TARGET:FOREVECTOR).

FUNCTION TransferFuel {
	parameter _sourceTag IS "botTank".
	parameter _destinationTag IS "topTank".

	SET sourceParts to SHIP:partsdubbed(_sourceTag).
	SET destinationParts to SHIP:PARTSDUBBED(_destinationTag).
	GLOBAL foo TO TRANSFERALL("liquidfuel", sourceParts, destinationParts).
	SET foo:ACTIVE to TRUE.
	GLOBAL foo2 TO TRANSFERALL("oxidizer", sourceParts, destinationParts).
	SET foo2:ACTIVE to TRUE.
}

FUNCTION HandlePitch2 {
	function lerpPitch {
		parameter _pitch.
		return -90 *_pitch.
	} 
	LOCAL apoapsisLinear to (ship:orbit:apoapsis - altStart) / (apTarget * 0.9 - altStart).
	LOCAL altitudeLinear to (ship:altitude - altStart) / (altTarget - altStart).
	LOCAL atmoshpereLinear to (ship:altitude - altStart) / (altAtmosphere - altStart).
	LOCAL velocityLinear to (velocity:surface:mag - velStart) / (velTarget - velStart).
	LOCAL densityLinear to 1 - (1.221 * (2.7183^(ship:altitude / ((-1)*5000))) / 1.222).
	
	LOCAL apoapsisPitch to choose lerpPitch(apoapsisLinear) if lerpPitch(apoapsisLinear) < 0 else 0.
	LOCAL altitudePitch to lerpPitch(altitudeLinear).
	LOCAL atmospherePitch to lerpPitch(atmoshpereLinear).
	LOCAL velocityPitch to lerpPitch(velocityLinear^2).
	LOCAL densPitch to lerpPitch(densityLinear).
	
	LOCAL retPitch to (apoapsisPitch*1 + altitudePitch*6 + atmospherePitch*2 + densPitch*1) / 10.
	SET retPitch to choose -90 if retPitch < -90 or altitude > 60000 else retPitch.
	
	LOCAL xDbg to 36.
	PRINT "tApo:" + round(eta:apoapsis, 1) + "  " at(xDbg, 4).
	PRINT "apo: " + round(apoapsisPitch, 1) + "  " at(xDbg, 5).
	PRINT "alt: " + round(altitudePitch, 1) + "  " at(xDbg, 6).
	PRINT "vel: " + round(velocityPitch, 1) + "  " at(xDbg, 7).
	PRINT "dens:" + round(densPitch, 1) + "  " at(xDbg, 8).
	PRINT "atmo:" + round(atmospherePitch, 1) + "  " at(xDbg, 9).
	PRINT "ret: " + round(retPitch, 1) + "  " at(xDbg, 10).
	
	SteerAnglePitch(headingFlight, retPitch).
}
////////////////////////////////////////////////////////////////////////////
// Main program
////////////////////////////////////////////////////////////////////////////
// PrintActions("Grid Fin S Titanium").
// EnableCamera().
EnableDebugVectors().
SteerAnglePitch(headingFlight, -0.33).
STAGE.
LOCK THROTTLE TO 1.
WAIT UNTIL SHIP:ALTITUDE > 150.
SET altStart to SHIP:ALTITUDE.
SET velStart to SHIP:VELOCITY:SURFACE:MAG.

Success("Curving east. Target Apoapsis " + round(apTarget) + "m.").
UNTIL altitude > 700 {
	DebugGeo(geoStart).
	HandlePitch2().
	LockThrottleTwr(twrDesired).
	// wait 0.001.
}.

Success("Separating Booster Stage.").
getVoice(0):PLAY(LIST(SLIDENOTE("C5", "F5", 0.45, 0.5), NOTE("R", 0.2, 0.25))).
lock throttle to 0.
lock steering to "kill".
EnableAirbrakes().
wait 1.
IF PROCESSOR("upper_stage"):CONNECTION:SENDMESSAGE("separate") {
  PRINT "upper_stage separate sent!".
}
WAIT 3.
DisableAirbrakes().

// Success("Turning west.").
// RCS ON.
// SteerAnglePitch(headingFlight, 0).
// WAIT UNTIL steeringDifference < 3.
// SteerAnglePitch(headingFlight, 90).
// WAIT UNTIL steeringDifference < 3.
// RCS OFF.

// Success("Boosting west.").
// PRINT "vLng=" + round(GetLngSpeed(), 1).
// LOCAL altVel to ship:geoPosition:altitudevelocity(ship:altitude).
// LOCAL returnVector to geoStart:altitudeposition(ship:altitude).
// LOCAL returnSpeed to returnVector:mag / 90.
// PRINT "returnSpeed=" + round(returnSpeed).
// PRINT "altVel=" + altVel:orbit:mag.
// SteerAnglePitch(headingFlight, 105).
// LockThrottleTwr(1).
// UNTIL GetLngSpeed() < -returnSpeed {
// 	DebugLive("vLng=" + round(GetLngSpeed(), 1), 1).
// 	WAIT 0.01.
// }
PRINT "Boosting ended. vLng=" + round(GetLngSpeed(), 1).
TransferFuel().
LOCK STEERING TO "kill".
LOCK THROTTLE TO 0.

EnableAirbrakes().
RCS ON.
Success("Descent: reentering").
UNTIL ship:altitude < 5000 {
	LOCAL vLat to GetLatSpeed().
	LOCAL vLng to GetLngSpeed().
	LOCAL latDur to 100 * latDiff / vLat.
	LOCAL lngDur to 100 * lngDiff / vLng.
	LOCAL latLinear to Clamp1Minus1((vLat * latDur) / 20).
	LOCAL lngLinear to Clamp1Minus1((vLng * lngDur) / 20).
	LOCAL deg to LinearToHeading(latLinear, lngLinear).
	LOCAL angle to -90 * (lngLinear + latLinear) / 2.
	
	SteerAnglePitch(90, -90 * lngLinear).
	DebugDescent(geoStart).
	DebugGeo(geoStart).
	DebugLive("lng:Lin=" + round(lngLinear, 3) + " dur=" + round(lngDur, 1), 0).
	DebugLive("lat:Lin=" + round(latLinear, 3) + " dur=" + round(latDur, 1), 1).
	DebugLive("deg:" + round(deg) + " angle:" + round(angle), 2).
	WAIT 0.001.
}

getVoice(0):PLAY(LIST(SLIDENOTE("C5", "F5", 0.45, 0.5),NOTE("R", 0.2, 0.25))).
LOCK throttle to 0.

Success("Landing").

LOCAL shipHeight TO ABS(ship:bounds:relmax:Z - ship:bounds:relmin:Z).
LOCAL suicideThrottle to 0.9.
LOCAL engageBurn to false.
UNTIL engageBurn {
	LOCAL grav TO GetGravity().
	LOCAL twr TO GetTwrForThrust(suicideThrottle * ThrustForAllEngines()).
	LOCAL h TO ALTITUDE - geoStart:terrainheight - shipHeight.
	LOCAL h_stop TO abs((SHIP:VERTICALSPEED^2) / (2 * (twr * grav - grav))).

	DebugLive("h: " + round(h) + ", h_stop: " + round(h_stop) + " twr:" + twr, 0).
	DebugDescent(geoStart).
	DebugGeo(geoStart).
	WAIT 0.001.
	SET engageBurn to h < h_stop.
}.

Success("Initiating burn. alt=" + round(ALTITUDE) + "m").

LOCAL PidAlt TO PIDLoop(0.01, 0.01, 0.001, 0.1, 1).
SET PidAlt:SETPOINT TO 0.

LOCAL localThrottle TO suicideThrottle.
LOCAL hAboveTarget TO ALTITUDE - geoStart:terrainheight - shipHeight.
// UNTIL SHIP:verticalspeed >= 0 {
UNTIL hAboveTarget < 0.1{
	LOCAL grav TO GetGravity().
	LOCAL twr TO GetTwrForThrust(localThrottle * ThrustForAllEngines()).
	LOCAL suicideTwr TO GetTwrForThrust(suicideThrottle * ThrustForAllEngines()).
	SET hAboveTarget TO ALTITUDE - geoStart:terrainheight - shipHeight.
	LOCAL hSuicideBurn TO abs((SHIP:VERTICALSPEED^2) / (2 * (suicideTwr * grav - grav))).
	LOCAL hAboveSuicide to hAboveTarget - hSuicideBurn.
	LOCAL hCurrentBurn TO abs((SHIP:VERTICALSPEED^2) / (2 * (twr * grav - grav))).
	LOCAL hAboveCurrent to hAboveTarget - hCurrentBurn.

  SET localThrottle to PidAlt:UPDATE(TIME:second, hAboveSuicide).
  LOCK throttle to localThrottle.
	DebugLive("h: " + round(hAboveTarget), 0).
	DebugLive("hSuicide: " + round(hSuicideBurn) + " hAboveSuicide:" + round(hAboveSuicide), 1).
	DebugLive("hCurrent: " + round(hCurrentBurn) + " hAboveCurrent:" + round(hAboveCurrent), 2).
	DebugLive("twr:" + round(twr, 1) + " thr:" + round(localThrottle * 100) + " terrain:" + round(SHIP:geoposition:terrainheight), 3).
	DebugGeo(geoStart).
	
	LOCAL maxAngle to 45.
	LOCAL latDiffMax to 0.15.
	LOCAL lngDiffMax to 0.15.
	LOCAL vLat to GetLatSpeed().
	LOCAL vLng to GetLngSpeed().
	LOCAL lat to ship:latitude.
	LOCAL dLat to geoStart:lat - lat.
	LOCAL lon to ship:longitude.
	LOCAL dLon to geoStart:lng - lon.
	LOCAL fLon to max(-1, min(1, dLon / lngDiffMax)) * (1 - abs(vLng/100)).
	if localThrottle < 0.01 and PidAlt:output < 0.01 {
		SET fLon to -fLon.
	}
	LOCAL lonHeading to 90 - (maxAngle * fLon).
	LOCAL latHeading to 90.
	SteerLatLon(latHeading, lonHeading, 0).
	SET SHIP:control:starboard to fLon.
	WAIT 0.001.
}.

SET PidAlt TO PIDLoop(0.06, 0.00001, 0.2, 0.1, 1).
SET PidAlt:SETPOINT TO 0.
// UNTIL SHIP:verticalspeed >= 0 {
UNTIL false {
	SET hAboveTarget TO ALTITUDE - geoStart:terrainheight - shipHeight.
  SET localThrottle to PidAlt:UPDATE(TIME:second, hAboveTarget).
  LOCK THROTTLE TO localThrottle.
	DebugLive("h: " + round(hAboveTarget), 0).
	
	LOCAL maxAngle to 45.
	LOCAL latDiffMax to 0.15.
	LOCAL lngDiffMax to 0.15.
	LOCAL vLat to GetLatSpeed().
	LOCAL vLng to GetLngSpeed().
	LOCAL lat to ship:latitude.
	LOCAL dLat to geoStart:lat - lat.
	LOCAL lon to ship:longitude.
	LOCAL dLon to geoStart:lng - lon.
	LOCAL fLon to max(-1, min(1, dLon / lngDiffMax)) * (1 - abs(vLng/100)).
	LOCAL lonHeading to 90 - (maxAngle * fLon).
	LOCAL latHeading to 90.
	SteerLatLon(latHeading, lonHeading, 0).
	SET SHIP:control:starboard to fLon.
	WAIT 0.
}.

LOCK THROTTLE TO 0.  // Stop the engine
