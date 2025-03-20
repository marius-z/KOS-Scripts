run once "engines.ks".
run once "AltitudeCalculator.ks".
run once "PIDController.ks".
run once "trajectories.ks".
run once "geo.ks".
run once "gear.ks".
run once "csv.ks".
run once "staging.ks".
run once "system.ks".
run once "wait.ks".
run once "file.ks".
run once "steering.ks".
clearScreen.

LOCAL facingStart to ship:facing.
// LOCAL vfacingStart TO VECDRAWARGS(v(0, 0, 0),{ return facingStart:forevector * 20. },{ return RGBA(1, 1, RANDOM(), 1). },"facingStart",1,true).
parameter headingStart is 180. //TODO: read from ship
parameter headingFlight is 90.

SET STEERINGMANAGER:showfacingvectors TO TRUE.
// SET STEERINGMANAGER:showangularvectors TO TRUE.
// SET STEERINGMANAGER:showsteeringstats TO TRUE.
LOCAL apTarget is 150 *1000.
LOCAL altTarget is 60 *1000.
LOCAL altAtmosphere is 20 * 1000.
LOCAL velTarget is 1500.
LOCAL altStart is 9000.
LOCAL velStart is 1.
LOCAL twrDesired to 1.5.

LOCAL geoStart to SHIP:geoposition.
TR_SetTarget(geoStart).
LOCAL v_geoStart to vecDrawArgs({ return geoStart:position. }, { return geoStart:altitudeposition(1000) - geoStart:position. }, magenta, "geoStart", 1, true).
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
	
	LOCAL xDbg2 to 36.
	PRINT "tApo:" + round(eta:apoapsis, 1) + "  " at(xDbg2, 6).
	PRINT "apo: " + round(apoapsisPitch, 1) + "  " at(xDbg2, 7).
	PRINT "alt: " + round(altitudePitch, 1) + "  " at(xDbg2, 8).
	PRINT "vel: " + round(velocityPitch, 1) + "  " at(xDbg2, 9).
	PRINT "dens:" + round(densPitch, 1) + "  " at(xDbg2, 10).
	PRINT "atmo:" + round(atmospherePitch, 1) + "  " at(xDbg2, 11).
	PRINT "ret: " + round(retPitch, 1) + "  " at(xDbg2, 12).
	
	SteerAnglePitch(headingFlight, retPitch).
}
////////////////////////////////////////////////////////////////////////////
// Main program
////////////////////////////////////////////////////////////////////////////
// EnableCamera().
// PrintActions("BFRenginesB").
SetEngineMode(true).
EnableDebugVectors().
SteerAnglePitch(headingFlight, -0.33).
STAGE.
LOCK THROTTLE TO 1.
WAIT UNTIL SHIP:ALTITUDE > 150.
SET altStart to SHIP:ALTITUDE.
SET velStart to SHIP:VELOCITY:SURFACE:MAG.

Success("Curving east. Target Apoapsis " + round(apTarget) + "m.").
// UNTIL altitude > 30000 {
UNTIL ship:body:atm:altitudepressure(ship:altitude) < 0.005 {
	DebugGeo(geoStart).
	HandlePitch2().
	LockThrottleTwr(twrDesired).
	wait 0.
}

Success("Separating Booster Stage.").
getVoice(0):PLAY(LIST(SLIDENOTE("C5", "F5", 0.45, 0.5), NOTE("R", 0.2, 0.25))).
lock throttle to 0.
lock steering to "kill".
wait 3.
IF PROCESSOR("upper_stage"):CONNECTION:SENDMESSAGE("separate") {
  PRINT "upper_stage separate sent!".
}
WAIT 2.

Success("Return Boost: Turning west.").
RCS ON.
SteerAnglePitch(headingFlight, 0).
WAIT UNTIL steeringDifference < 10.
SteerAnglePitch(headingFlight, 60).
WAIT UNTIL steeringDifference < 10.
SteerAnglePitch(headingFlight, 95).
WAIT UNTIL steeringDifference < 5.
LOCK STEERING TO "kill".
wait 0.5.
RCS OFF.
steeringManager:resetpids().

LOCAL offsetEast to VDOT(geoStart:altitudeposition(ship:altitude) - SHIP:POSITION, VCRS(ship:up:vector, ship:north:vector)).
Success("Boostback: started. v=" + round(GetLngSpeed()) + " east=" + round(offsetEast)).
LockThrottleTwr(0.25).
LOCAL dBoostBack to abs(offsetEast) / 2.5.
LOCAL endBoostback to false.
UNTIL endBoostback {
	DebugGeo(geoStart).
	TR_Debug().
	
	LOCK STEERING TO (2 * heading(headingFlight, 90 + 95, -90):forevector) + (1 * TR_GetCorrectedVector()).

	LOCAL vecFromShip to geoStart:altitudeposition(ship:altitude) - SHIP:POSITION.
	// LOCAL northFromShip to VDOT(vecFromShip, SHIP:north:vector).
	LOCAL eastfromShip to VDOT(vecFromShip, VCRS(ship:up:vector, ship:north:vector)).
	LOCAL vecFromImpact to geoStart:altitudeposition(ship:altitude) - TR_ImpactPos():altitudeposition(ship:altitude).
	// LOCAL northFromImpact to VDOT(vecFromImpact, SHIP:north:vector).
	LOCAL eastFromImpact to VDOT(vecFromImpact, VCRS(ship:up:vector, ship:north:vector)).

	LOCAL throttleFactor to Clamp(0.1, 1, abs(eastFromImpact) / dBoostBack).
	LockThrottleTwr(throttleFactor).

	SET endBoostback to false.
	if eastfromShip < 0 {
		SET endBoostback to eastFromImpact > -dBoostBack.
	}
	else {
		SET endBoostback to eastFromImpact < dBoostBack.
	}
	WAIT 0.
}
Success("Boostback: done. v=" + round(GetLngSpeed()) + " east=" + round(offsetEast)).
EnableAirbrakes().
TransferFuel().
LOCK STEERING TO "kill".
LOCK THROTTLE TO 0.

WAIT UNTIL SHIP:VERTICALSPEED < 0.

Success("Descent: correcting angle").
RCS ON.
// UNTIL ship:body:atm:altitudepressure(ship:altitude) > 0.2 {
// 	LOCAL vLat to GetLatSpeed().
// 	LOCAL vLng to GetLngSpeed().
// 	// LOCAL latD to ship:geoposition:position - LATLNG(geoStart:lat, geoStart:lng):position.
// 	LOCAL latDur to 100 * latDiff / vLat.
// 	LOCAL lngDur to 100 * lngDiff / vLng.
// 	LOCAL latLinear to Clamp1Minus1((vLat * latDur) / 20).
// 	LOCAL lngLinear to Clamp1Minus1((vLng * lngDur) / 20).
// 	LOCAL deg to LinearToHeading(latLinear, lngLinear).
// 	LOCAL angle to -90 * (lngLinear + latLinear) / 2.
	
// 	// SteerAnglePitch(deg, angle).
// 	SteerAnglePitch(90, -90 * lngLinear).
// 	DebugLive("lng:Lin=" + round(lngLinear, 3) + " dur=" + round(lngDur, 1) + " v=" + round(GetLngSpeed()) + " dif=" + round(lngDiff, 3), 0).
// 	DebugLive("lat:Lin=" + round(latLinear, 3) + " dur=" + round(latDur, 1) + " v=" + round(GetLatSpeed()) + " dif=" + round(latDiff, 3), 1).
// 	DebugLive("deg:" + round(deg) + " angle:" + round(angle), 2).
// 	DebugDescent(geoStart).
// 	wait 0.
// }
// DebugClean().

Success("Descent: gliding").
UNTIL ship:altitude < 5000 or abs(lngDiff) < 0.2 {
	LOCAL vLat to GetLatSpeed().
	LOCAL vLng to GetLngSpeed().
	LOCAL latDur to 100 * latDiff / vLat.
	LOCAL lngDur to 100 * lngDiff / vLng.
	LOCAL latLinear to Clamp1Minus1((vLat * latDur) / 20).
	LOCAL lngLinear to Clamp1Minus1((vLng * lngDur) / 20).
	LOCAL deg to LinearToHeading(latLinear, lngLinear).
	LOCAL angle to -90 * (lngLinear + latLinear) / 2.
	
	SteerAnglePitch(90, -90 * lngLinear).
	DebugLive("lng:Lin=" + round(lngLinear, 3) + " dur=" + round(lngDur, 1) + " v=" + round(GetLngSpeed()) + " dif=" + round(lngDiff, 3), 0).
	DebugLive("lat:Lin=" + round(latLinear, 3) + " dur=" + round(latDur, 1) + " v=" + round(GetLatSpeed()) + " dif=" + round(latDiff, 3), 1).
	DebugLive("deg=" + round(deg) + " angle=" + round(angle), 2).
	DebugLive("pressure=" + round(ship:body:atm:altitudepressure(ship:altitude), 2), 3).
	DebugDescent(geoStart).
	TR_Debug().
	CalcImpactGeo().
	WAIT 0.
}

getVoice(0):PLAY(LIST(SLIDENOTE("C5", "F5", 0.45, 0.5), NOTE("R", 0.2, 0.25))).
LOCK throttle to 0.
SetEngineMode(false).

Success("Suicide Burn: Waiting.").
LOCAL shipHeight TO 2 * ABS(ship:bounds:relmax:Z - ship:bounds:relmin:Z).
LOCAL targetAlt to TargetAltitude(shipHeight).
LOCAL suicideThrottle to 0.66.
LOCAL engageBurn to false.
UNTIL engageBurn {
	LOCAL grav TO GetGravity().
	LOCAL twr TO GetTwrForThrust(suicideThrottle * ThrustForAllEngines()).
	LOCAL h TO ALTITUDE - SHIP:geoposition:terrainheight - shipHeight.
	LOCAL h_stop TO (SHIP:VERTICALSPEED^2) / (2 * (twr * grav - grav)).

	LOCAL vLat to GetLatSpeed().
	LOCAL vLng to GetLngSpeed().
	DebugLive("h: " + round(h) + ", h_stop: " + round(h_stop) + " twr:" + twr, 0).
	DebugLive("vLng:" + round(vLng, 3) + " vLat:" + round(vLat, 2), 2).
	TR_Debug().
	CalcImpactGeo().
	WAIT 0.
	SET engageBurn to h > h_stop.
}

Success("Suicide Burn: Executing at alt=" + round(ALTITUDE) + "m").
LOCAL PidAlt TO PIDLoop(0.01, 0.01, 0.001, 0.1, 1).
SET PidAlt:SETPOINT TO 0.

LOCAL localThrottle TO suicideThrottle.
LOCAL hAboveTarget TO targetAlt:above().
UNTIL hAboveTarget < 5 {
	SET hAboveTarget TO targetAlt:above().
	TR_Debug().
	CalcImpactGeo().

	// North/East Factor calc
	LOCAL vNorthMax TO 100.
	LOCAL vEastMax TO 100.
	LOCAL dNorthMax TO 1000.
	LOCAL dEastMax TO 1000.

	LOCAL geoImpact to TR_ImpactPos().
	LOCAL vecImpact to geoImpact:altitudeposition(max(0, geoImpact:terrainheight)).
	LOCAL vecDiff to vecImpact - geoStart:position.
	LOCAL dNorth to VDOT(vecDiff, SHIP:north:vector).
	LOCAL vecVelocity to ship:velocity:surface.

	LOCAL dEast to -VDOT(vecDiff, VCRS(ship:up:vector, ship:north:vector)).
	LOCAL vNorth to VDOT(vecVelocity, SHIP:north:vector).
	LOCAL vEast to -VDOT(vecVelocity, VCRS(ship:up:vector, ship:north:vector)).
	LOCAL vEastRel to vEast.
	IF dEast < 0 {
			SET vEastRel TO -vEast.
	}
	LOCAL dNorthFactor TO Clamp1Minus1(dNorth / dNorthMax).
	LOCAL vNorthFactor TO Clamp1Minus1(vNorth / vNorthMax).

	LOCAL dEastFactor TO Clamp1Minus1(dEast / dEastMax).
	LOCAL vEastFactor TO Clamp1Minus1(vEastRel / vEastMax).

	IF abs(vEastRel / vEastMax) > 3 {
		SET vEastFactor TO vEastFactor * -2.
	}
	ELSE IF abs(vEastRel / vEastMax) > 0.5 {
		IF vEastFactor > 0 {
			SET vEastFactor TO 1 - vEastFactor.
		} ELSE {
			SET vEastFactor TO -1 - vEastFactor.
		}
	}
	LOCAL eastFactor to Clamp1Minus1((dEastFactor + vEastFactor) / 2).

	LOCAL grav TO GetGravity().
	LOCAL twr TO GetTwrForThrust(localThrottle * ThrustForAllEngines()).
	LOCAL twrSuicide TO GetTwrForThrust(suicideThrottle * ThrustForAllEngines()).
	LOCAL twrFactor TO 1 / (1 + abs(eastFactor)).
	LOCAL hSuicideBurn TO abs((SHIP:VERTICALSPEED^2) / (2 * (twrFactor * twrSuicide * grav - grav))).
	LOCAL hAboveSuicide to hAboveTarget - hSuicideBurn.
	LOCAL hCurrentBurn TO abs((SHIP:VERTICALSPEED^2) / (2 * (twrFactor * twr * grav - grav))).
	LOCAL hAboveCurrent to hAboveTarget - hCurrentBurn.

	// set localThrottle to PidNeu:update(hAboveSuicide).
  SET localThrottle to PidAlt:UPDATE(TIME:second, hAboveSuicide).
  LOCK throttle to localThrottle.
	DebugLive("h: " + round(hAboveTarget), 0).
	DebugLive("hSuicide: " + round(hSuicideBurn) + " hAboveSuicide:" + round(hAboveSuicide), 1).
	DebugLive("hCurrent: " + round(hCurrentBurn) + " hAboveCurrent:" + round(hAboveCurrent), 2).
	DebugLive("twr:" + round(twr, 1) + " twrF:" + round(twrFactor, 1) + " terrain:" + round(SHIP:geoposition:terrainheight), 3).
	DebugLive("dEastFactor:" + round(dEastFactor, 1) + " vEastFactor:" + round(vEastFactor, 1) + " eastFactor:" + round(eastFactor, 1), 4).
	DebugLive("dEast:" + round(dEast, 1) + " vEast:" + round(vEast, 1) + " vEastRel:" + round(vEastRel, 1), 5).
	DebugGeo(geoStart).

	LOCAL maxAngle to 45.
	LOCAL angle to maxAngle * - eastFactor.
	LOCAL lonHeading to 90 - angle.
	LOCAL latHeading to 90.
	SteerLatLon(latHeading, lonHeading, angle).
	WAIT 0.
}.

runpath("0:/hover.ks", geoStart, shipHeight).