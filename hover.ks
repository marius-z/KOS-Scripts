run once "system.ks".
run once "geo.ks".
run once "engines.ks".
run once "steering.ks".
run once "trajectories.ks".

parameter geoStart.
parameter hoverHeight is 100.
local bounds_box to ship:bounds.
local bottomAlt to bounds_box:BOTTOMALTRADAR.

hud_success("Hover: Executing at alt=" + round(ship:altitude) + "m").
LOCAL PipThrottle TO PIDLoop(0.06, 0.00001, 0.2, 0.1, 1).
SET PipThrottle:SETPOINT TO 0.
LOCAL localThrottle TO 0.1.
UNTIL not TR_HasImpact() {
	LOCAL twr TO twr_from_thrust(localThrottle * thrust_all_engines()).
	LOCAL hAboveTarget TO ship:altitude - geoStart:terrainheight - hoverHeight.

	// North/East Factor calc
	LOCAL vNorthMax TO 100.
	LOCAL vEastMax TO 100.
	LOCAL dNorthMax TO 1000.
	LOCAL dEastMax TO 1000.

	LOCAL geoImpact to TR_ImpactPos().
	LOCAL vecImpact to geoImpact:altitudeposition(max(0, geoImpact:terrainheight)).
	LOCAL vecDiff to vecImpact - geoStart:position.

	LOCAL vecVelocity to ship:velocity:surface.

	LOCAL dNorth to VDOT(vecDiff, SHIP:north:vector).
	LOCAL dEast to VDOT(vecDiff, VCRS(ship:up:vector, ship:north:vector)).

	LOCAL vNorth to VDOT(vecVelocity, SHIP:north:vector).
	LOCAL vEast to VDOT(vecVelocity, VCRS(ship:up:vector, ship:north:vector)).

	LOCAL vNorthRelative to choose vNorth if dNorth > 0 else -vNorth.
	LOCAL vEastRelative to choose vEast if dEast > 0 else -vEast.
	
	LOCAL dNorthFactor TO Clamp1Minus1(dNorth / dNorthMax).
	LOCAL vNorthFactor TO Clamp1Minus1(vNorthRelative / vNorthMax).
	
	LOCAL dEastFactor TO Clamp1Minus1(dEast / dEastMax).
	LOCAL vEastFactor TO Clamp1Minus1(vEastRelative / vEastMax).

	IF abs(vEastRelative / vEastMax) > 3 {
		SET vEastFactor TO vEastFactor * -2.
	}
	ELSE IF abs(vEastRelative / vEastMax) > 0.5 {
		IF vEastFactor > 0 {
			SET vEastFactor TO 1 - vEastFactor.
		} ELSE {
			SET vEastFactor TO -1 - vEastFactor.
		}
	}
	LOCAL eastFactor TO Clamp1Minus1((dEastFactor + vEastFactor) / 2).
	LOCAL lngFactor to -eastFactor.

	LOCAL twrFactor TO 1 / (1 + abs(lngFactor)).
  SET localThrottle to PipThrottle:UPDATE(TIME:second, hAboveTarget).
	SET localThrottle TO Clamp01(localThrottle/twrFactor).
  LOCK throttle to localThrottle.

	debug_live("h: " + round(hAboveTarget), 0).
	debug_live("twr:" + round(twr, 1) + " twrF:" + round(twrFactor, 1) + " terrain:" + round(SHIP:geoposition:terrainheight), 1).
	debug_live("dEastFactor:" + round(dEastFactor, 1) + " vEastFactor:" + round(vEastFactor, 1) + " eastFactor:" + round(eastFactor, 1), 2).
	debug_live("dEast:" + round(dEast, 1) + " vEast:" + round(vEast, 1) + " vEastRel:" + round(vEastRelative, 1), 3).
	geo_debug_print(geoStart).
	TR_Debug().

	LOCAL maxAngle to 45.
	LOCAL angle to maxAngle * -lngFactor.
	LOCAL lonHeading to 90 - angle.
	LOCAL latHeading to 90.
	
	set ship:control:starboard to dNorthFactor.
	set ship:control:top to -dEastFactor.
	// SteerLatLon(latHeading, lonHeading, angle).
	WAIT 0.
}.
Print "Hover: unable to get impact... have we 'landed'?".