run once "engines.ks".
run once "TargetAltitude.ks".
run once "trajectories.ks".
run once "geo.ks".
run once "gear.ks".
run once "csv.ks".
run once "staging.ks".
run once "system.ks".
run once "wait.ks".
run once "file.ks".
run once "steering.ks".
run once "DebugList.ks".
run once "FuelJuggler.ks".
run once "angle-of-attack.ks".
clearScreen.

parameter headingStart is 180. //TODO: read from ship
parameter headingFlight is 90.

local facingStart to ship:facing.
local ship_bounds to ship:bounds.

global v_aero to vecDraw(v(0, 0, 0), {return 10*(ship:sensors:acc-(SHIP:FACING:VECTOR * SHIP:thrust / ship:mass)).}, yellow, "aero", 1, true).

// SET STEERINGMANAGER:torqueepsilonmax TO 0.1. // D: 0.001
// SET STEERINGMANAGER:torqueepsilonmin TO 0.02. // D: 0.0002
// SET STEERINGMANAGER:showfacingvectors TO TRUE.
// SET STEERINGMANAGER:showangularvectors TO TRUE.
// SET STEERINGMANAGER:showsteeringstats TO TRUE.

LOCAL apTarget is 150 *1000.
LOCAL altTarget is 60 *1000.
LOCAL altAtmosphere is 20 * 1000.
LOCAL velTarget is 1500.
LOCAL altStart is 9000.
LOCAL velStart is 1.
LOCAL twrDesired to 1.5.
LOCAL suicideThrottle to 0.95.

LOCAL geoStart to SHIP:geoposition.
TR_SetTarget(geoStart).

LOCK steeringDifference to vectorAngle(SHIP:FACING:FOREVECTOR, STEERINGMANAGER:TARGET:FOREVECTOR).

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
	SET retPitch to choose -90 if retPitch < -90 or ship:altitude > 60000 else retPitch.
	
	// DebugList:debugKeyValue("apo", round(apoapsisPitch, 1)).
	// DebugList:debugKeyValue("alt", round(altitudePitch, 1)).
	// DebugList:debugKeyValue("vel", round(velocityPitch, 1)).
	// DebugList:debugKeyValue("dens", round(densityLinear, 1)).
	// DebugList:debugKeyValue("atmo", round(atmospherePitch, 1)).
	// DebugList:debugKeyValue("ret", round(retPitch, 1)).
	
	SteerAnglePitch(headingFlight, retPitch).
}

////////////////////////////////////////////////////////////////////////////
// Main program
////////////////////////////////////////////////////////////////////////////
// EnableCamera().
// PrintActions("BFRenginesB").
// geo_debug_vecdraw().
engines_set_mode(true).
SteerAnglePitch(headingFlight, -0.33).

local juggler to FuelJuggler(list("topTank", "centerTank", "botTank"), ship_bounds).
local jugglerTarget to 0.

hud_success("Liftoff.").
STAGE.
LOCK THROTTLE TO 1.
UNTIL SHIP:ALTITUDE > 1000 {
  throttle_lock_twr(twrDesired).
}
SET altStart to SHIP:ALTITUDE.
SET velStart to SHIP:VELOCITY:SURFACE:MAG.

hud_success("Curving east. Target Apoapsis " + round(apTarget) + "m.").
UNTIL ship:body:atm:altitudepressure(ship:altitude) < 0.002 {
  // Start timing
  LOCAL tStart TO TIME:SECONDS.

  HandlePitch2().
  throttle_lock_twr(twrDesired).
  juggler:BalanceStep(jugglerTarget).

  LOCAL tEnd TO TIME:SECONDS.

  print round((tEnd - tStart)*1000) + "ms        " at (0, 0).
	wait 0.
}

hud_success("Separating Booster Stage.").
TIMEWARP_STOP().
getVoice(0):PLAY(LIST(SLIDENOTE("C5", "F5", 0.45, 0.5), NOTE("R", 0.2, 0.25))).
lock throttle to 0.
lock steering to "kill".
wait 1.
IF PROCESSOR("upper_stage"):CONNECTION:SENDMESSAGE("separate") {
  PRINT "upper_stage:separate sent!".
}
wait 0.1.
set ship_bounds to ship:bounds.
juggler:SetBounds(ship_bounds).
juggler:Initialize().
juggler:BalanceStep(jugglerTarget).
wait 1.

hud_success("Turning west for boostback.").
RCS ON.
SteerAnglePitch(headingFlight, 0).
WAIT UNTIL steeringDifference < 40.
SteerAnglePitch(headingFlight, 45).
WAIT UNTIL steeringDifference < 40.
SteerAnglePitch(headingFlight, 90).
WAIT UNTIL steeringDifference < 30.
// LOCK STEERING TO "kill".
// wait 0.5.
RCS OFF.
steeringManager:resetpids().

hud_success("Boostback started. v=" + round(geo_lng_velocity())).
DebugList:clearCategories().

LOCK eastVector to VCRS(ship:up:vector, ship:north:vector).
LOCAL eastOffset to VDOT(geoStart:altitudeposition(ship:altitude) - SHIP:POSITION, eastVector).
LOCK throttle to 0.4.
LOCAL dBoostBack to abs(eastOffset) / 4.

LOCAL vecTarget to geoStart:altitudeposition(ship:altitude).
LOCAL vecShipToTarget to vecTarget - SHIP:POSITION.
LOCAL vecShipToTargetLast to vecShipToTarget.

LOCAL vecImpact to TR_ImpactPos():altitudeposition(ship:altitude).
LOCAL vecImpactLast to vecImpact.

LOCAL vecImpactToTarget to vecTarget - vecImpact.

LOCAL eastFromImpactInitial to VDOT(vecImpactToTarget, eastVector).
LOCAL endBoostback to false.
UNTIL endBoostback {
	// LOCAL upVelocity to VDOT(ship:velocity:surface, ship:up:vector).
	// LOCAL pitchDown to 6 * Clamp01(upVelocity/100).
	// LOCK STEERING TO heading(headingFlight, 180 + pitchDown, -90).
  
	LOCAL geoImpact to TR_ImpactPos().
	SET vecImpact to geoImpact:altitudeposition(max(0, geoImpact:terrainheight)).
  SET vecImpactBeacon to geoImpact:altitudeposition(ship:altitude).

  LOCAL localEast to -(vecImpactBeacon - SHIP:POSITION):normalized().
  // LOCAL localUp to (ship:up:vector + (vecImpactBeacon - vecImpact):normalized()):normalized().
  // LOCAL localNorth to VCRS(localEast, localUp).
  
  SET vecTarget to geoStart:altitudeposition(ship:altitude).
  SET vecShipToTarget to PROJECT_TO_HORIZONTAL(vecTarget - SHIP:POSITION).
  SET vecShipToTargetLast to vecShipToTarget.

  LOCAL vecImpactDelta to PROJECT_TO_HORIZONTAL(vecImpact - vecImpactLast).
  SET vecImpactLast to vecImpact.
  
  LOCAL vecPrograde to PROJECT_TO_HORIZONTAL(ship:srfprograde:forevector).
  LOCAL isProgradeTowardsTarget to VDOT(vecShipToTarget, vecPrograde) > 0.

  if not isProgradeTowardsTarget {
    LOCK STEERING TO vecShipToTarget.
  }
  else {
    LOCAL vecCorrected to ROTATE_IN_PLANE(vecPrograde, vecShipToTarget, 0.5).
    LOCK STEERING TO vecCorrected:normalized().
    GLOBAL v_Corrected to vecDrawArgs(v(0,0,0), vecCorrected:normalized() * 75, rgb(1.0, 0, 0.5), "vecCorrected", 1, true).
  }

  GLOBAL v_impactDelta to vecDrawArgs(v(0,0,0), vecImpactDelta:normalized() * 50, rgb(1.0, 0, 0), "vecImpactDelta", 1, true).
  GLOBAL v_shipToTarget to vecDrawArgs(v(0,0,0), vecShipToTarget:normalized() * 50, rgb(1.0, 0.5, 0), "vecShipToTarget", 1, true).
  
  SET vecImpactToTarget to vecTarget - vecImpact.
  LOCAL eastFromImpact to VDOT(vecImpactToTarget, localEast).
	SET endBoostback to
    choose eastFromImpact > -dBoostBack
    if eastFromImpactInitial < 0
    else eastFromImpact < dBoostBack.
	WAIT 0.
}
LOCK STEERING TO "kill".
LOCK THROTTLE TO 0.
juggler:BalanceStep(jugglerTarget).
hud_success("Boostback: done. v=" + round(geo_lng_velocity()) + " east=" + round(eastOffset)).

airbrakes_enable().
engines_set_mode(false).

WHEN ship:altitude < 20000 or steeringDifference > 15 THEN { RCS ON. hud_success("RCS ON"). }

LOCAL shipHeight TO 2 * ABS(ship_bounds:relmax:Z - ship_bounds:relmin:Z).
LOCAL targetAlt to TargetAltitude(geoStart:terrainheight + shipHeight).

hud_success("Gliding. suicideTwr=" + round(twr_from_thrust(suicideThrottle * thrust_all_engines()), 2)).
LOCAL vNorthMax TO 2000.
LOCAL vEastMax TO 2000.
LOCAL dNorthMax TO 1000.
LOCAL dEastMax TO 1000.
local vecTarget to geoStart:altitudeposition(targetAlt:getTarget()).
local vecImpactBeacon to geoStart:altitudeposition(ship:altitude).
local endGliding to false.
UNTIL endGliding {
	juggler:BalanceStep(jugglerTarget).
	TR_Debug().
  
  AOA_DEBUG_PRINT().

	LOCAL suicideTwr TO twr_from_thrust(suicideThrottle * thrust_all_engines()).
	LOCAL suicideAltitude TO (SHIP:VERTICALSPEED^2) / (2 * (suicideTwr * ship:sensors:grav:mag - ship:sensors:grav:mag)).
	LOCAL suicideAltitude2 to targetAlt:suicideAltitude(suicideThrottle * thrust_all_engines()).

	LOCAL geoImpact to TR_ImpactPos().
	SET vecImpact to geoImpact:altitudeposition(max(0, geoImpact:terrainheight)).
  SET vecImpactBeacon to geoImpact:altitudeposition(ship:altitude).

  LOCAL localEast to -(vecImpactBeacon - SHIP:POSITION):normalized().
  LOCAL localUp to (ship:up:vector + (vecImpactBeacon - vecImpact):normalized()):normalized().
  LOCAL localNorth to VCRS(localEast, localUp).

	LOCAL vecFromImpact to vecImpact - geoStart:position.
	LOCAL vecVelocity to ship:velocity:surface.

	LOCAL dImpactNorth to VDOT(vecFromImpact, localNorth).
	LOCAL dImpactEast to VDOT(vecFromImpact, localEast).


	LOCAL vNorth to VDOT(vecVelocity, localNorth).
	LOCAL vEast to VDOT(vecVelocity, eastVector).

	LOCAL vNorthRelative to choose vNorth if dImpactNorth > 0 else -vNorth.
	LOCAL vEastRelative to choose vEast if dImpactEast > 0 else -vEast.

	LOCAL dImpactNorthFactor TO Clamp1Minus1(dImpactNorth / dNorthMax).
	LOCAL dImpactEastFactor TO Clamp1Minus1(dImpactEast / dEastMax).

	LOCAL vNorthFactor TO Clamp1Minus1(vNorthRelative / vNorthMax).
	LOCAL vEastFactor TO Clamp1Minus1(vEastRelative / vEastMax).

	LOCAL northFactor to Clamp1Minus1((dImpactNorthFactor + vNorthFactor) / 2).
	LOCAL eastFactor to Clamp1Minus1((dImpactEastFactor + vEastFactor) / 2).

	LOCAL progradeAngle IS VANG(ship:velocity:surface, ship:sensors:grav).
	set progradeAngle to choose progradeAngle if progradeAngle < 10 else 10 + 0.25*(progradeAngle - 10).

	LOCAL eastAngle to -progradeAngle + (45 * eastFactor).
	LOCAL northAngle to -30 * northFactor.

  // add distance needed to flip
  LOCAL velocityDown TO -VDOT(ship:velocity:surface, ship:up:vector).
  LOCAL distanceToFlip to velocityDown * 4.5.
  SET suicideAltitude to suicideAltitude + distanceToFlip.
  SET suicideAltitude2 to suicideAltitude2 + distanceToFlip.

  DebugList:debugkeyValue("drag", round(DRAG_GET())).
	DebugList:debugKeyValue("progradeAngle", round(progradeAngle)).
	// DebugList:debugKeyValue("suicideTwr", round(suicideTwr, 2)).
	DebugList:debugKeyValue("suicideAlt", round(suicideAltitude)).
	DebugList:debugKeyValue("suicideAlt2", round(suicideAltitude2)).
	DebugList:debugKeyValue("EAST", round(eastFactor, 2):tostring():padleft(7)).
	DebugList:debugKeyValue("dImpactEast", round(dImpactEast):tostring():padleft(6) + " " + round(dImpactEastFactor, 1):tostring():padleft(4)).
	DebugList:debugKeyValue("vEast", round(vEast):tostring():padleft(6) + " " + round(vEastFactor, 1):tostring():padleft(4)).
	DebugList:debugKeyValue("eastAngle", round(eastAngle)).
	DebugList:debugKeyValue("NORTH", round(northFactor, 2):tostring():padleft(7)).
	DebugList:debugKeyValue("dImpactNorth", round(dImpactNorth):tostring():padleft(6) + " " + round(dImpactNorthFactor, 1):tostring():padleft(4)).
	DebugList:debugKeyValue("vNorth", round(vNorth):tostring():padleft(6) + " " + round(vNorthFactor, 1):tostring():padleft(4)).
	DebugList:debugKeyValue("northAngle", round(northAngle)).
	
	if ship:altitude < suicideAltitude and ship:altitude < 10000 {
		set endGliding to true.
	}
	else {		
		lock steering to heading(90 + northAngle, 180 + eastAngle, 0).
		WAIT 0.
	}
}
DebugList:clearCategories().
hud_success("Gliding finished at " + round(ship:altitude) + "m").

getVoice(0):PLAY(LIST(SLIDENOTE("C5", "F5", 0.45, 0.5), NOTE("R", 0.2, 0.25))).
STAGE.

hud_success("Flip initiated").
local tFlip to TIME:SECONDS.
lock steering to ship:up.
wait until steeringDifference < 45.
lock throttle to 0.15.
wait until steeringDifference < 15.
steeringManager:resetpids().
hud_success("Flip performed in " + round(TIME:SECONDS - tFlip) + "s").

hud_success("Suicide Burn initiated at alt=" + round(ship:altitude) + "m").
LOCAL PidAlt TO PIDLoop(0.01, 0.01, 0.001, 0.1, 1).
SET PidAlt:SETPOINT TO 0.

LOCAL localThrottle TO suicideThrottle.
LOCK throttle to localThrottle.
LOCAL hAboveTarget TO targetAlt:above().
UNTIL hAboveTarget < 5 {
	TR_Debug().
	SET hAboveTarget TO targetAlt:above().

	// North/East Factor calc
	LOCAL vNorthMax TO 150.
	LOCAL vEastMax TO 150.
	LOCAL dNorthMax TO 100.
	LOCAL dEastMax TO 100.

	LOCAL geoImpact to TR_ImpactPos().
	LOCAL vecImpact to geoImpact:altitudeposition(max(0, geoImpact:terrainheight)).
	LOCAL vecDiff to vecImpact - geoStart:position.
	LOCAL vecVelocity to ship:velocity:surface.

	LOCAL dNorth to VDOT(vecDiff, SHIP:north:vector).
	LOCAL dEast to -VDOT(vecDiff, VCRS(ship:up:vector, ship:north:vector)).

	LOCAL vNorth to VDOT(vecVelocity, SHIP:north:vector).
	LOCAL vEast to -VDOT(vecVelocity, VCRS(ship:up:vector, ship:north:vector)).

	LOCAL vNorthRel to choose vNorth if dNorth > 0 else -vNorth.
	LOCAL vEastRel to choose vEast if dEast > 0 else -vEast.

	LOCAL dNorthFactor TO Clamp1Minus1(dNorth / dNorthMax).
	LOCAL dEastFactor TO Clamp1Minus1(dEast / dEastMax).

	LOCAL vNorthFactor TO Clamp1Minus1(vNorthRel / vNorthMax).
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

	if abs(vNorthRel / vNorthMax) > 3 {
		SET vNorthFactor TO vNorthFactor * -2.
	}
	ELSE IF abs(vNorthRel / vNorthMax) > 0.5 {
		IF vNorthFactor > 0 {
			SET vNorthFactor TO 1 - vNorthFactor.
		} ELSE {
			SET vNorthFactor TO -1 - vNorthFactor.
		}
	}
	LOCAL northFactor to Clamp1Minus1((dNorthFactor + vNorthFactor) / 2).

	LOCAL grav TO GetGravity().
	LOCAL twr TO twr_from_thrust(suicideThrottle * thrust_all_engines()).

	LOCAL suicideAltitude TO abs((SHIP:VERTICALSPEED^2) / (2 * (twr * grav - grav))).
	LOCAL hAboveSuicide to hAboveTarget - suicideAltitude.

  SET localThrottle to PidAlt:UPDATE(TIME:second, hAboveSuicide).
	DebugList:debugKeyValue("hAboveSuicide", round(hAboveSuicide)).
	DebugList:debugKeyValue("suicideTwr", round(twr, 2)).
	DebugList:debugKeyValue("suicideAlt", round(suicideAltitude, 2)).

	DebugList:debugKeyValue("EAST", round(eastFactor, 2):tostring():padleft(7)).
	DebugList:debugKeyValue("dEast", round(dEast):tostring():padleft(6) + " " + round(dEastFactor, 1):tostring():padleft(4)).
	DebugList:debugKeyValue("vEast", round(vEast):tostring():padleft(6) + " " + round(vEastFactor, 1):tostring():padleft(4)).
	
  DebugList:debugKeyValue("NORTH", round(northFactor, 2):tostring():padleft(7)).
	DebugList:debugKeyValue("dNorth", round(dNorth):tostring():padleft(6) + " " + round(dNorthFactor, 1):tostring():padleft(4)).
	DebugList:debugKeyValue("vNorth", round(vNorth):tostring():padleft(6) + " " + round(vNorthFactor, 1):tostring():padleft(4)).

	set ship:control:starboard to Clamp01(-northFactor * 2).
	set ship:control:top to Clamp01(-eastFactor * 2).
	WAIT 0.
}.
DebugList:clearCategories().

runpath("0:/hover.ks", geoStart, shipHeight).
