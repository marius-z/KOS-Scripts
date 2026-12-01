run once "system.ks".

function descent_debug {
	parameter _target is SHIP:geoposition.
	parameter _twr is 0.
  
	LOCAL upVector to ship:geoposition:altitudeposition(ship:altitude+1000):normalized - ship:position.
	LOCAL vecGrav TO SHIP:SENSORS:GRAV.
	LOCAL vecThrust TO (SHIP:FACING:VECTOR * SHIP:thrust) / ship:mass. 
	LOCAL vecIsolated TO SHIP:SENSORS:ACC - vecThrust - vecGrav. 

	GLOBAL v_grav TO VECDRAWARGS(v(10,0,0), vecGrav * 100, YELLOW, "SHIP:SENSORS:GRAV", 1, TRUE).
	GLOBAL v_acc TO VECDRAWARGS(v(10,0,0), SHIP:SENSORS:ACC * 100, YELLOW, "SHIP:SENSORS:ACC", 1, TRUE).
	GLOBAL v_thrust TO VECDRAWARGS(v(0,0,0), vecThrust * 10, YELLOW, "vecThrust", 1, TRUE).	
	GLOBAL v_isolated TO VECDRAWARGS(v(0,0,0), vecIsolated * 100, YELLOW, "vecIsolated", 1, TRUE).

	LOCAL velAccel TO -vecGrav:mag. //VDOT(SHIP:sensors:acc, upVector). //vecGrav:mag.//VDOT(grav, BODY:UP:vector).
	LOCAL accelVert2 TO VDOT(vecIsolated, upVector). //vecGrav:mag.//VDOT(grav, BODY:UP:vector).
	// LOCAL accelVert TO grav:z. //acc:Z - grav:Z.  // Effective acceleration in Z direction
	LOCAL hAboveTerrain TO SHIP:ALTITUDE - max(0, _target:terrainheight).
	LOCAL velVert TO ship:verticalspeed. //vdot(SHIP:VELOCITY:orbit, BODY:UP:vector).

	// Calculate impact time (use only positive solution)
	LOCAL tImpact TO 0.
	IF velVert >= 0 {
		IF velAccel >= 0 {
			SET tImpact TO 0. // TWR >= 1: Rocket ascends infinitely
		}
		ELSE {
			// Calculate apoapsis height and additional fall time
			LOCAL hAdditional TO (velVert^2) / (2 * velAccel).
			LOCAL hTotal TO hAboveTerrain + hAdditional.
			LOCAL rooted to velVert^2 + 2 * velAccel * hTotal.
			IF rooted < 0 {
					SET tImpact TO 0.
			}
			ELSE {
					SET tImpact TO (-velVert + SQRT(rooted)) / velAccel.
			}
		}
	}
	ELSE {
		IF velVert^2 + 2 * velAccel * hAboveTerrain < 0 {
			SET tImpact TO 0.
		} ELSE if velAccel = 0 {
			SET tImpact TO hAboveTerrain / abs(velVert).
		} ELSE {
			SET tImpact TO (-velVert + SQRT(velVert^2 + 2 * velAccel * hAboveTerrain)) / velAccel.
		}
	}
		
	// LOCAL tImpact to (tTime + tStep) - time:Seconds.
	LOCAL posImpact TO (SHIP:VELOCITY:surface * tImpact).
	LOCAL geoImpact TO BODY:GEOPOSITIONOF(posImpact).
	LOCAL posGeoImpact to geoImpact:altitudeposition(max(0, geoImpact:terrainheight)).
	LOCAL posDiff to posGeoImpact - _target:position.
	LOCAL northDiff to VDOT(posDiff, SHIP:north:vector).
	LOCAL eastDiff to VDOT(posDiff, VCRS(ship:up:vector, ship:north:vector)).

	IF tImpact = 0 {
		debug_live("impact=0, twr=" + round(_twr) + ", hAboveTerrain=" + round(hAboveTerrain) + "   ", 7).
		debug_live("vVert=" + round(velVert, 2) + "  ", 8).
		debug_live("accelVert=" + round(velAccel, 2) + " accelVert2=" + round(accelVert2, 2) + "   ", 9).
		return.
	}
	debug_live("impact=" + round(tImpact, 1) + "s, twr=" + round(_twr) + ", hAboveTerrain=" + round(hAboveTerrain) + "   ", 7).
	debug_live("vVert=" + round(velVert, 2) + "  ", 8).
	debug_live("accelVert=" + round(velAccel, 2) + " accelVert2=" + round(accelVert2, 2) + "   ", 9).
	debug_live("northDiff=" + round(northDiff, 2) + " eastDiff=" + round(eastDiff, 2) + "   ", 10).

	GLOBAL v_impact_target1 TO VECDRAWARGS(posGeoImpact, upVector * 100, YELLOW, "posGeoImpact", 1, TRUE).
}