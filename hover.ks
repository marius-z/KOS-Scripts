run once "system.ks".
run once "geo.ks".
run once "engines.ks".
run once "steering.ks".
run once "trajectories.ks".

parameter geoStart.
parameter hoverHeight is 100.

Success("Hover: Executing at alt=" + round(ALTITUDE) + "m").
LOCAL PipThrottle TO PIDLoop(0.06, 0.00001, 0.2, 0.1, 1).
SET PipThrottle:SETPOINT TO 0.
LOCAL localThrottle TO 0.1.
UNTIL false {
	LOCAL twr TO GetTwrForThrust(localThrottle * ThrustForAllEngines()).
	LOCAL hAboveTarget TO ALTITUDE - geoStart:terrainheight - hoverHeight.

	// North/East Factor calc
	LOCAL vNorthMax TO 100.
	LOCAL vEastMax TO 100.
	LOCAL dNorthMax TO 1000.
	LOCAL dEastMax TO 1000.

	LOCAL geoImpact to TR_ImpactPos().
	LOCAL vecImpact to geoImpact:altitudeposition(max(0, geoImpact:terrainheight)).
	LOCAL vecDiff to vecImpact - geoStart:position.
	LOCAL dNorth to VDOT(vecDiff, SHIP:north:vector).
	LOCAL dEast to VDOT(vecDiff, VCRS(ship:up:vector, ship:north:vector)).

	LOCAL vecVelocity to ship:velocity:surface.
	LOCAL vNorth to VDOT(vecVelocity, SHIP:north:vector).
	LOCAL vEast to VDOT(vecVelocity, VCRS(ship:up:vector, ship:north:vector)).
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
	LOCAL eastFactor TO Clamp1Minus1((dEastFactor + vEastFactor) / 2).
	LOCAL lngFactor to -eastFactor.

	LOCAL twrFactor TO 1 / (1 + abs(lngFactor)).
  SET localThrottle to PipThrottle:UPDATE(TIME:second, hAboveTarget).
	SET localThrottle TO Clamp01(localThrottle/twrFactor).
  LOCK throttle to localThrottle.

	DebugLive("h: " + round(hAboveTarget), 0).
	DebugLive("twr:" + round(twr, 1) + " twrF:" + round(twrFactor, 1) + " terrain:" + round(SHIP:geoposition:terrainheight), 1).
	DebugLive("dEastFactor:" + round(dEastFactor, 1) + " vEastFactor:" + round(vEastFactor, 1) + " eastFactor:" + round(eastFactor, 1), 2).
	DebugLive("dEast:" + round(dEast, 1) + " vEast:" + round(vEast, 1) + " vEastRel:" + round(vEastRel, 1), 3).
	DebugGeo(geoStart).
	TR_Debug().

	LOCAL maxAngle to 45.
	LOCAL angle to maxAngle * -lngFactor.
	LOCAL lonHeading to 90 - angle.
	LOCAL latHeading to 90.
	SteerLatLon(latHeading, lonHeading, angle).
	WAIT 0.
}.