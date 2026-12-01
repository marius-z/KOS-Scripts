run once "descent.ks".
run once "airbrakes.ks".

LOCAL DebugLine is 36.
LOCAL DebugLines is 12.
LOCAL DebugColumn is 42.

function debug_live {
	parameter string to "".
	parameter pos to 0.
	set pos to max(0, min(DebugLines, pos)).
	print string + "       " at(0, DebugLine + pos).
}

function debug_clean {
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

LOCAL log_level is 1. // 0: error, 1: info, 2: trace
local log_shows_level to true.
function Trace {
  parameter string to "".

  if log_level < 2 {
    return.
  }
  if log_shows_level {
    set string to "TRC: " + string.
  }

  print string.
}

function Info {
  parameter string to "".

  if log_level < 1 {
    return.
  }
  if log_shows_level {
    set string to "INF: " + string.
  }
  
  print string.
}

function Error {
  parameter string to "".

  if log_level < 0 {
    return.
  }
  if log_shows_level {
    set string to "ERR: " + string.
  }

  print string.
}

function hud_success {
	parameter string to "".
  parameter log_to_console to true.

	HUDTEXT(string, 15, 4, 15, green, false).
	if log_to_console {
		Info(string).
	}
}

function hud_error {
	parameter string to "".
  parameter log_to_console to true.

	HUDTEXT(string, 15, 4, 15, red, false).
	if log_to_console {
		Error(string).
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
	else if _value > _max {
		return _max.
	}
	else {
		return _value.
	}
}

function Clamp01 {
	parameter _value.
	return Clamp(0, 1, _value).
}

function Clamp1Minus1 {
	parameter _value.
	return Clamp(-1, 1, _value).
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

function AERO_VECTOR {
	LOCAL vecThrust TO (SHIP:FACING:VECTOR * SHIP:thrust) / ship:mass.
	return ship:sensors:acc - vecThrust.
}
	// LOCAL vecPrediction to positionAt(SHIP, time:seconds + tImpact).
	// GLOBAL vDescentTarget2 TO VECDRAWARGS(posImpact, upVector * 100, YELLOW, "posImpact", 1, TRUE).
	// GLOBAL vDescentTarget3 TO VECDRAWARGS(vecPrediction, upVector * 100, YELLOW, "prediction", 1, TRUE).

	// GLOBAL vDescentTarget12 to vecdrawargs(v(0,0,0), (ship:position - targetVector), YELLOW, "ship-target", 1, true).
	// GLOBAL vDescentTarget22 to vecdrawargs(v(0,0,0), posImpact, YELLOW, "ship-target2", 1, true).

FUNCTION ROTATE_IN_PLANE {
  PARAMETER vecA, vecB, angleFactor.

  // 1. Normal to AB plane
  LOCAL N IS VCRS(vecA, vecB):vec():normalized().
  DRAW_PLANE(N).

  // 2. Angle between A and B
  LOCAL crossMag IS VCRS(vecA, vecB):MAG().
  LOCAL dotProd IS VDOT(vecA, vecB).
  LOCAL angle IS ARCTAN2(crossMag, dotProd).

  // 3. Rotation angle inside the AB plane
  LOCAL rotAngle IS angleFactor * angle.

  // 4. Rodrigues' rotation
  LOCAL cosT IS COS(rotAngle).
  LOCAL sinT IS SIN(rotAngle).

  LOCAL term1 IS vecB * cosT.
  LOCAL term2 IS VCRS(N, vecB) * sinT.
  LOCAL term3 IS N * (VDOT(N, vecB) * (1 - cosT)).

  RETURN term1 + term2 + term3.
}

FUNCTION PROJECT_TO_HORIZONTAL {
  PARAMETER vecA.

  LOCAL vecNormal IS SHIP:UP:VECTOR.
  LOCAL projected IS vecA - VDOT(vecA, vecNormal) * vecNormal.
  RETURN projected:NORMALIZED().
}

FUNCTION PROJECT_TO_PLANE {
  PARAMETER vecA, vecB.

  LOCAL vecNormal IS VCRS(vecA, vecB):NORMALIZED().
  LOCAL projected IS vecA - VDOT(vecA, vecNormal) * vecNormal.
  RETURN projected:NORMALIZED().
}

FUNCTION TIMEWARP_STOP {
  IF KUNIVERSE:TIMEWARP:RATE > 1 {
    SET KUNIVERSE:TIMEWARP:RATE TO 1.
  }
}

FUNCTION DRAW_PLANE {
  PARAMETER normal.
  parameter origin to v(0, 0, 0).
  parameter size to 50.
  parameter color to rgb(1, 0.75, 1).

  LOCAL normalUnit IS normal:NORMALIZED.

  // Create two perpendicular vectors in the plane
  // Find a vector that's not parallel to the normal
  LOCAL tempVec IS V(1, 0, 0).
  IF ABS(VDOT(normalUnit, tempVec)) > 0.9 {
    SET tempVec TO V(0, 1, 0).
  }

  // Create first vector in plane (perpendicular to normal)
  LOCAL vec1 IS VCRS(normalUnit, tempVec):NORMALIZED * size.
  LOCAL vec2 IS VCRS(normalUnit, vec1):NORMALIZED * size.

  // Draw the normal vector
  LOCAL normalDraw IS VECDRAW(
    origin,
    normalUnit * size,
    RGB(1, 0.5, 1),
    "Normal",
    1,
    TRUE
  ).

  // Draw plane outline as a square
  LOCAL corner1 IS origin + vec1 + vec2.
  LOCAL corner2 IS origin + vec1 - vec2.
  LOCAL corner3 IS origin - vec1 - vec2.
  LOCAL corner4 IS origin - vec1 + vec2.

  // Draw the four edges of the plane
  LOCAL edge1 IS VECDRAW(corner1, corner2 - corner1, color, "", 1, TRUE).
  LOCAL edge2 IS VECDRAW(corner2, corner3 - corner2, color, "", 1, TRUE).
  LOCAL edge3 IS VECDRAW(corner3, corner4 - corner3, color, "", 1, TRUE).
  LOCAL edge4 IS VECDRAW(corner4, corner1 - corner4, color, "", 1, TRUE).

  // Draw diagonals to make it clearer
  LOCAL diag1 IS VECDRAW(corner1, corner3 - corner1, color, "", 1, TRUE).
  LOCAL diag2 IS VECDRAW(corner2, corner4 - corner2, color, "", 1, TRUE).

  // Return list of all drawn vectors so they can be cleared later
  RETURN LIST(normalDraw, edge1, edge2, edge3, edge4, diag1, diag2).
}

// Helper function to clear drawn plane
FUNCTION CLEAR_PLANE_DRAWING {
  PARAMETER drawingList.
  
  FOR vecDraw IN drawingList {
    SET vecDraw:SHOW TO FALSE.
  }
}

function DRAG_GET {
  parameter _alt is ship:altitude.
  lock density_1 to _alt / ((-1)*5000).
  lock density to 1.221 * (2.7183^density_1).
  local surfSpeed to ((velocity:surface:x^2)+(velocity:surface:y^2)+(velocity:surface:z^2))^.5.
  local dynamicPressure to .5*density*(surfSpeed^2).
  local surfaceArea to ship:mass*.008.

  local drag to surfaceArea * dynamicPressure.
  // print "Drag: " + round(drag) + "=" + round(surfaceArea, 2) + "*" + round(dynamicPressure) + "  @" + round(surfSpeed) + "=" + round(ship:groundspeed) + "    " at (0, 33).
  return drag.
}