LOCAL DebugLine is 36.
LOCAL DebugLines is 12.
LOCAL DebugColumn is 42.

function DebugLive {
	parameter string to "".
	parameter pos to 0.
	set pos to max(0, min(DebugLines, pos)).
	print string + "       " at(0, DebugLine + pos).
}

function DebugClean {
	LOCAL pos to DebugLines.
		
	local spaces is "".
	for i in range(0, TERMINAL:WIDTH) {
	    set spaces to spaces + " ".
	}
	until pos = 0 {
		print spaces at(0, 32 + pos).
		set pos to pos - 1.
	}
}

local printOnly to false. //1. print or hud
local printAlso to true. //2. hud also prints

function Verbose {
	parameter string to "".
	HUDTEXT(string, 15, 4, 15, white, false).
}

function Alert {
	parameter string to "".
	if printOnly {
		print string.
	} else {
		HUDTEXT(string, 15, 4, 15, red, false).
		if printAlso {
			print string.
		}
	}
}

function Success {
	parameter string to "".
	DebugClean().

	if printOnly {
		print string.
	} else {
		HUDTEXT(string, 15, 4, 15, green, false).
		if printAlso {
			print string.
		}
	}
}

function AwaitAnyKey {
	parameter _message to "Press any key to continue...".
	DiscardInputBuffer().
	print _message.

	local userExit to false.
	until userExit {
		if terminal:input:haschar {
			terminal:input:getchar().
			set userExit to true.
		}
		wait 0.1.
	}
}

function DiscardInputBuffer {
	until not terminal:input:haschar {
		terminal:input:getchar().
	}
}.

function TimeWarpSeconds {
	parameter _seconds.

	if _seconds < 3 {
		return.
	}
	kuniverse:timewarp:warpto(time:seconds + (_seconds)).
	wait 2.
	until kuniverse:timewarp:warp = 0 {
		wait 0.
	}
}

function Clamp {
	parameter _min, _max, _value.

	if _value < _min {
		return _min.
	}
	if _value > _max {
		return _max.
	}
	return _value.
}	

function Clamp01 {
	parameter _value.

	if _value < 0 {
		return 0.
	}
	if _value > 1 {
		return 1.
	}
	return _value.
}

function Clamp1Minus1 {
	parameter _value.

	if _value < -1 {
		return -1.
	}
	if _value > 1 {
		return 1.
	}
	return _value.
}

function LinearToHeading {
    parameter lat, lng.

    local magnitude is sqrt(lat^2 + lng^2).
    local norm_lat is choose lat / magnitude if magnitude > 0 else 0.
    local norm_lng is choose lng / magnitude if magnitude > 0 else 0.

    local heading_rad is arctan2(norm_lng, norm_lat).
    local heading_deg is heading_rad * (180 / constant:PI).

    return heading_deg.
}

function LinearToHeadingNormalized {
    parameter lat, lng.
		set lat to Clamp01(lat).
		set lng to Clamp01(lng).

    local magnitude is sqrt(lat^2 + lng^2).
    local norm_lat is choose lat / magnitude if magnitude > 0 else 0.
    local norm_lng is choose lng / magnitude if magnitude > 0 else 0.

    local heading_rad is arctan2(norm_lng, norm_lat).
    local heading_deg is heading_rad * (180 / constant:PI).

    return heading_deg.
}

function EnableAirbrakes {
	parameter _enableAllControls to true.
	FOR airbrake IN ship:PARTSNAMED("airbrake1") {
		LOCAL module to airbrake:getmodule("ModuleAeroSurface").
	  module:doaction("extend", true).
		if _enableAllControls {
			module:doaction("activate all controls", true).
		}
	}.
	FOR airbrake IN ship:PARTSNAMED("Grid Fin S Titanium") {
		LOCAL module to airbrake:getmodule("ModuleControlSurface").
	  module:doaction("extend", true).
		if _enableAllControls {
			module:doaction("activate all controls", true).
		}
		set module to airbrake:getmodule("ModuleAnimateGeneric").
	  module:doaction("toggle fins", true).
	}.
	// print "Airbrakes engaged.".
}
function DisableAirbrakes {
	FOR airbrake IN ship:PARTSNAMED("airbrake1") {
		LOCAL moduleAeroSurface to airbrake:getmodule("ModuleAeroSurface").
	  moduleAeroSurface:doaction("retract", true).
		moduleAeroSurface:doaction("deactivate all controls", true).
	}.
	// print "Airbrakes disengaged.".
}

function EnableCamera {
	parameter _cameraName is "OnboardCamera".
	LOCAL camera to ship:partsnamed(_cameraName)[0].
	LOCAL cameraModule to camera:getmodule("PartCameraModule").
	// cameraModule:doaction("toggle camera", true).
	cameraModule:setfield("camera", true).
}

function PrintActions {
	parameter _part.

	LOCAL part to ship:PARTSNAMED(_part)[0].
	PRINT " ".
	PRINT part + " Actions:".
	FOR moduleName IN part:allmodules() {
		LOCAL module TO part:getmodule(moduleName).
		LOCAL moduleString to moduleName + ":|".
		FOR actionName IN module:allactionnames() {
			SET moduleString to moduleString + actionName + "|".
		}
		PRINT moduleString.
	}
	
	PRINT " ".
	PRINT part + " Fields:".
	FOR moduleName IN part:allmodules() {
		LOCAL module TO part:getmodule(moduleName).
		LOCAL moduleString to moduleName + ": ".
		FOR field IN module:allfieldnames() {
			LOCAL fieldValue to module:getfield(field).
			SET moduleString to moduleString + field + "=" + fieldValue + "|".
		}
		PRINT moduleString.
	}
}

function PrintResources {
	parameter _part.
	FOR part IN ship:PARTSNAMED(_part) {
		LOCAL partString to _part + ": ".
		FOR resource IN part:resources() {
			PRINT partString + resource:name + ": " + round(resource:amount, 2) + "/" + round(resource:maxamount, 2) + " ".
		}
	}.
}

function DebugDescent {
	parameter _target is SHIP:geoposition.
	parameter _twr is 0.

	// LOCAL lat to ship:geoposition:lat.
	// LOCAL lng to ship:geoposition:lng.
	// LOCAL latVel to GetLatSpeed().
	// LOCAL lngVel to GetLngSpeed().
	// LOCAL gravity TO GetGravity().
	// LOCAL heightAboveTerrain to SHIP:ALTITUDE - _target:terrainheight.
	// LOCAL vVert TO SHIP:VERTICALSPEED.

	// LOCAL accelVert TO gravity * (1 - _twr).

	// LOCAL tImpact TO 0.
	// IF vVert >= 0 {
	// 	IF accelVert >= 0 {
	// 		// TWR >= 1: Rakete steigt unendlich
	// 		SET tImpact TO 0.
	// 	}
	// 	else {
	// 		// Berechne Scheitelhöhe und zusätzliche Fallzeit
	// 		LOCAL hAdditional TO (vVert^2) / (2 * accelVert).
	// 		LOCAL hTotal TO heightAboveTerrain + hAdditional.
	// 		if vVert^2 + 2 * accelVert * hTotal < 0 {
	// 			SET tImpact TO 0.
	// 		}
	// 		ELSE {
	// 			SET tImpact TO (-vVert + SQRT(vVert^2 + 2 * accelVert * hTotal)) / accelVert.
	// 		}
	// 	}
	// }
	// ELSE {
	// 	if vVert^2 + 2 * accelVert * heightAboveTerrain < 0 {
	// 		SET tImpact TO 0.
	// 	}
	// 	else {
	// 		SET tImpact TO (-vVert + SQRT(vVert^2 + 2 * accelVert * heightAboveTerrain)) / accelVert.
	// 	}
	// }
	// LOCAL impactLat TO lat + (latVel * tImpact / SHIP:BODY:RADIUS) * (180 / CONSTANT:PI).
	// LOCAL impactLng TO lng + (lngVel * tImpact / (SHIP:BODY:RADIUS * COS(lat * CONSTANT:PI / 180))) * (180 / CONSTANT:PI).

	// LOCAL targetGeo to BODY:GEOPOSITIONLATLNG(impactLat, impactLng).
	// LOCAL targetVector to targetGeo:position.
	LOCAL upVector to ship:geoposition:altitudeposition(ship:altitude+1000):normalized - ship:position.
	LOCAL vecGrav TO SHIP:SENSORS:GRAV.
	GLOBAL vGrav TO VECDRAWARGS(v(10,0,0), vecGrav * 100, YELLOW, "SHIP:SENSORS:GRAV", 1, TRUE).

	GLOBAL vAcc TO VECDRAWARGS(v(10,0,0), SHIP:SENSORS:ACC * 100, YELLOW, "SHIP:SENSORS:ACC", 1, TRUE).
	
	LOCAL vecThrust TO (SHIP:FACING:VECTOR * SHIP:thrust) / ship:mass. 
	GLOBAL vThrust TO VECDRAWARGS(v(0,0,0), vecThrust * 10, YELLOW, "vecThrust", 1, TRUE).	
	LOCAL vecIsolated TO SHIP:SENSORS:ACC - vecThrust - vecGrav.  // Gravitation isolieren
	GLOBAL vIsolated TO VECDRAWARGS(v(0,0,0), vecIsolated * 100, YELLOW, "vecIsolated", 1, TRUE).

	LOCAL velAccel TO -vecGrav:mag. //VDOT(SHIP:sensors:acc, upVector). //vecGrav:mag.//VDOT(grav, BODY:UP:vector).
	LOCAL accelVert2 TO VDOT(vecIsolated, upVector). //vecGrav:mag.//VDOT(grav, BODY:UP:vector).
	// LOCAL accelVert TO grav:z. //acc:Z - grav:Z.  // Effektive Beschleunigung in Z-Richtung
	LOCAL hAboveTerrain TO SHIP:ALTITUDE - max(0, _target:terrainheight).
	LOCAL velVert TO ship:verticalspeed. //vdot(SHIP:VELOCITY:orbit, BODY:UP:vector).

	// Berechne die Einschlagzeit (nur positive Lösung verwenden)
	LOCAL tImpact TO 0.
	IF velVert >= 0 {
    IF velAccel >= 0 {
			SET tImpact TO 0. // TWR >= 1: Rakete steigt unendlich
		}
		ELSE {
			// Berechne Scheitelhöhe und zusätzliche Fallzeit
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
	// GLOBAL vGeoDiff to VECDRAWARGS(_target:position, posDiff, YELLOW, "geoDiff", 1, TRUE).
	LOCAL northDiff to VDOT(posDiff, SHIP:north:vector).
	LOCAL eastDiff to VDOT(posDiff, VCRS(ship:up:vector, ship:north:vector)).

	IF tImpact = 0 {
		DebugLive("impact=0, twr=" + round(_twr) + ", hAboveTerrain=" + round(hAboveTerrain) + "   ", 7).
		DebugLive("vVert=" + round(velVert, 2) + " i=" + round(1) + "  ", 8).
		DebugLive("accelVert=" + round(velAccel, 2) + " accelVert2=" + round(accelVert2, 2) + "   ", 9).
		return.
	}
	DebugLive("impact=" + round(tImpact, 1) + "s, twr=" + round(_twr) + ", hAboveTerrain=" + round(hAboveTerrain) + "   ", 7).
	DebugLive("vVert=" + round(velVert, 2) + " i=" + round(i) + "  ", 8).
	DebugLive("accelVert=" + round(velAccel, 2) + " accelVert2=" + round(accelVert2, 2) + "   ", 9).
	DebugLive("northDiff=" + round(northDiff, 2) + " eastDiff=" + round(eastDiff, 2) + "   ", 10).

	GLOBAL vDescentTarget1 TO VECDRAWARGS(posGeoImpact, upVector * 100, YELLOW, "posGeoImpact", 1, TRUE).
	GLOBAL vDescentTarget11 to vecdrawargs(v(0,0,0), posGeoImpact, YELLOW, "target", 1, true).
}
	// LOCAL vecPrediction to positionAt(SHIP, time:seconds + tImpact).
	// GLOBAL vDescentTarget2 TO VECDRAWARGS(posImpact, upVector * 100, YELLOW, "posImpact", 1, TRUE).
	// GLOBAL vDescentTarget3 TO VECDRAWARGS(vecPrediction, upVector * 100, YELLOW, "prediction", 1, TRUE).

	// GLOBAL vDescentTarget12 to vecdrawargs(v(0,0,0), (ship:position - targetVector), YELLOW, "ship-target", 1, true).
	// GLOBAL vDescentTarget22 to vecdrawargs(v(0,0,0), posImpact, YELLOW, "ship-target2", 1, true).