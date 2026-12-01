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
clearScreen.

parameter geoTarget.
TR_SetTarget(geoTarget).

LOCAL suicideThrottle to 0.95.
LOCAL vNorthMax TO 1000.
LOCAL vEastMax TO 1000.
LOCAL dNorthMax TO 500.
LOCAL dEastMax TO 500.
LOCAL shipHeight TO 2 * ABS(ship_bounds:relmax:Z - ship_bounds:relmin:Z).
LOCAL targetAlt to TargetAltitude(geoTarget:terrainheight + shipHeight).

local ship_bounds to ship:bounds.
LOCK eastVector to VCRS(ship:up:vector, ship:north:vector).
LOCK eastOffset to VDOT(geoTarget:altitudeposition(ship:altitude) - SHIP:POSITION, eastVector).
LOCK steeringDifference to vectorAngle(SHIP:FACING:FOREVECTOR, STEERINGMANAGER:TARGET:FOREVECTOR).

global v_abs to vecDrawArgs({return ship_bounds:abscenter.}, {return 10*ship:facing:topvector.}, yellow, "center", 1, true).
global v_com to vecDrawArgs(v(0,0,0), {return 10*ship:facing:topvector.}, yellow, "mass", 1, true).
global v_Aero to vecDraw(v(0, 0, 0), {return 10*(ship:sensors:acc-(SHIP:FACING:VECTOR * SHIP:thrust / ship:mass)).}, yellow, "aero", 1, true).

SET STEERINGMANAGER:torqueepsilonmax TO 0.01. // D: 0.001
SET STEERINGMANAGER:torqueepsilonmin TO 0.002. // D: 0.0002
SET STEERINGMANAGER:showfacingvectors TO TRUE.
// SET STEERINGMANAGER:showangularvectors TO TRUE.
// SET STEERINGMANAGER:showsteeringstats TO TRUE.

local juggler to FuelJuggler(list("topTank", "centerTank", "botTank"), ship_bounds).
local jugglerTarget to 0.
when terminal:input:haschar then {
	local character to terminal:input:getchar().
    if character = "w" {
			set jugglerTarget to jugglerTarget + 0.1.
    }
		else if character = "s" {
			set jugglerTarget to jugglerTarget - 0.1.
		}
    preserve.
}


////////////////////////////////////////////////////////////////////////////
// Main program
////////////////////////////////////////////////////////////////////////////
hud_success("Gliding. suicideTwr=" + round(twr_from_thrust(suicideThrottle * thrust_all_engines()), 2)).
LOCK STEERING TO "kill".
LOCK THROTTLE TO 0.
juggler:Update(jugglerTarget).
airbrakes_enable().
engines_set_mode(false).

// local impactLast to TR_ImpactPos().
// local tLast to time:seconds.
wait until true.

local vecTarget to geoTarget:altitudeposition(targetAlt:getTarget()).// + (100 * eastVector).
local endGliding to false.
UNTIL endGliding {
	juggler:Update(jugglerTarget).
	TR_Debug().

	// LOCAL tNow to time:seconds.
	// LOCAL tDelta to tNow - tLast.
	// DebugList:debugKeyValue("tDelta", round(tDelta, 3)).
	// SET tLast to tNow.
	// LOCAL impactDelta to impactNow:altitudeposition(targetAlt:getTarget()) - impactLast:altitudeposition(targetAlt:getTarget()).
	// LOCAL vecVelocity to impactDelta / tDelta.

	LOCAL suicideTwr TO twr_from_thrust(suicideThrottle * thrust_all_engines()).
	LOCAL suicideAltitude TO 0.95 * (SHIP:VERTICALSPEED^2) / (2 * (suicideTwr * ship:sensors:grav:mag - ship:sensors:grav:mag)).

	LOCAL impactNow to TR_ImpactPos().
	LOCAL vecFromImpact to vecTarget - impactNow:altitudeposition(targetAlt:getTarget()).
	LOCAL dEast to VDOT(vecFromImpact, eastVector).
	LOCAL dNorth to VDOT(vecFromImpact, ship:north:vector).
	
	LOCAL vecVelocity to ship:velocity:surface.
	LOCAL vNorth to VDOT(vecVelocity, SHIP:north:vector).
	LOCAL vEast to -VDOT(vecVelocity, eastVector).

	LOCAL vNorthRelative to choose vNorth if northLinear > 0 else -vNorth.
	LOCAL vEastRelative to choose vEast if northLinear > 0 else -vEast.

	LOCAL dNorthFactor TO Clamp1Minus1(dNorth / dNorthMax).
	LOCAL vNorthFactor TO Clamp1Minus1(vNorthRelative / vNorthMax).

	LOCAL dEastFactor TO Clamp1Minus1(dEast / dEastMax).
	LOCAL vEastFactor TO Clamp1Minus1(vEastRelative / vEastMax).
	
	LOCAL eastLinear to Clamp1Minus1(dEast / 1000).
	LOCAL northLinear to Clamp1Minus1(dNorth / 1000).

	// IF abs(vEastRelative / vEastMax) > 3 {
	// 	SET vEastFactor TO vEastFactor * -2.
	// }
	// ELSE 
	// IF abs(vEastRelative / vEastMax) > 0.5 {
	// 	IF vEastFactor > 0 {
	// 		SET vEastFactor TO 1 - vEastFactor.
	// 	} ELSE {
	// 		SET vEastFactor TO -1 - vEastFactor.
	// 	}
	// }
	LOCAL eastFactor to Clamp1Minus1(0.1 + (dEastFactor + vEastFactor) / 2).

	// if abs(vNorthRelative / vNorthMax) > 3 {
	// 	SET vNorthFactor TO vNorthFactor * -2.
	// }
	// ELSE
	IF abs(vNorthRelative / vNorthMax) > 0.5 {
		IF vNorthFactor > 0 {
			SET vNorthFactor TO 1 - vNorthFactor.
		} ELSE {
			SET vNorthFactor TO -1 - vNorthFactor.
		}
	}
	LOCAL northFactor to Clamp1Minus1((dNorthFactor + vNorthFactor) / 2).

	LOCAL progradeAngle IS VANG(ship:velocity:surface, ship:sensors:grav).
	// set progradeAngle to choose progradeAngle if progradeAngle < 10 else 10 + 0.5*(progradeAngle - 10).
	LOCAL lngAngle to -progradeAngle - (45 * eastFactor).
	LOCAL latAngle to -15 * northFactor.

	DebugList:debugKeyValue("progradeAngle", round(progradeAngle)).
	DebugList:debugKeyValue("lngAngle", round(lngAngle)).
	DebugList:debugKeyValue("eastLinear", round(eastLinear, 2)).
	DebugList:debugKeyValue("dEast", round(dEast, 2)).
	DebugList:debugKeyValue("vEast", round(vEast, 2)).
	DebugList:debugKeyValue("northLinear", round(northLinear, 2)).
	DebugList:debugKeyValue("dNorth", round(dNorth, 2)).
	DebugList:debugKeyValue("vNorth", round(vNorth, 2)).
	DebugList:debugKeyValue("suicideTwr", round(suicideTwr, 2)).
	DebugList:debugKeyValue("suicideAlt", round(suicideAltitude)).
	// DebugList:debugKeyValue("suicideAlt2", round(suicideAltitude2)).
	// DebugList:debugKeyValue("TWR", round(thrust_all_engines()/ship:mass, 1)).
	
	if ship:altitude < suicideAltitude and ship:altitude < 10000 {
		set endGliding to true.
	}
	else {		
		lock steering to heading(90 + latAngle, 180 + lngAngle, 0).
		WAIT 0.
	}
}
DebugList:clearCategories().
hud_success("Gliding finished at " + round(ship:altitude) + "m").

getVoice(0):PLAY(LIST(SLIDENOTE("C5", "F5", 0.45, 0.5), NOTE("R", 0.2, 0.25))).


hud_success("Do a flip!").
local tFlip to TIME:SECONDS.
lock steering to heading(90, 90, 0).
wait until steeringDifference < 45.
lock throttle to 0.1.
wait until steeringDifference < 10.
hud_success("Flip performed in " + round(TIME:SECONDS - tFlip) + "s").
steeringManager:resetpids().
