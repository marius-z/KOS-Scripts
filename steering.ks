
FUNCTION SteerAnglePitch {
	parameter _angle, _pitch.
	local _debug to false.


	// LOCAL head to HEADING(90, 0).
	// SET vHeadAxis to vecDrawArgs(v(0, 0, 0), { return head:topvector * 100. }, magenta, "head:topvector", 1, true).
	// LOCAL angle to ANGLEAXIS(_angle, head:topvector).
	// LOCAL angled to angle * head.
	// SET vAngleAxis to vecDrawArgs(v(0, 0, 0), { return angled:starvector * 100. }, magenta, "angled:starvector", 1, true).
	// LOCAL steeringNew to ANGLEAXIS(_pitch, angled:starvector) * head:topvector.
	// LOCK STEERING to steeringNew.
	// SET vSteering to vecDrawArgs(v(0, 0, 0), { return steeringNew * 100. }, magenta, "STEERING", 1, true).

	// local upUnitVec to (LATLNG(SHIP:LATITUDE, SHIP:LONGITUDE):altitudeposition(ship:altitude + 100)):normalized.
	// set vUp to vecDrawArgs(v(1, 1, 0), upUnitVec * 40, magenta, "upUnitVec", 1, true).
	// // LOCAL newSteer to R(0, _pitch, _angle) * upUnitVec:direction.
	// LOCAL newSteer to R(cos(_angle) * _pitch, sin(_angle) * _pitch, 0) * upUnitVec.
	// LOCK STEERING to newSteer.
	// SET vSteering to vecDrawArgs(v(0, 0, 0), newSteer * 40, magenta, "STEERING", 1, true).

	LOCK STEERING TO heading(_angle, 90 + _pitch, -90).

	if _debug {
		debug_live("angle=" + round(_angle), 3).
		debug_live("pitch=" + round(_pitch), 4).
		debug_live("steer=" + STEERING, 5).
	}
}

FUNCTION SteerPitch {
	parameter _pitch.
	local _debug to true.

	LOCAL head to HEADING(90, 0).
	LOCK STEERING to ANGLEAXIS(_pitch, head:starvector) * head.

	if _debug {
		debug_live("pitch=" + round(_pitch), 5).
		debug_live("steer=" + STEERING, 6).
	}
}

FUNCTION SteerLatLon {
	parameter _lat, _lon, _pitch.
	local _debug to false.

	set _lat to Clamp1Minus1(_lat).
	set _lon to Clamp1Minus1(_lon).
	local angle to LinearToHeadingNormalized(_lat, _lon).
	
	LOCAL upUnitVec to ship:geoposition:altitudeposition(ship:altitude + 1).
	LOCAL northUnitVec to (LATLNG(SHIP:LATITUDE + 1, SHIP:LONGITUDE):altitudeposition(ship:altitude)):normalized.
	LOCAL upCopy to upUnitVec:vec.
	set upCopy:direction to upUnitVec:direction.
	LOCK STEERING to ANGLEAXIS(_pitch, northUnitVec) * upUnitVec:direction.

	LOCAL xDbg to 36.
	if _debug {
		PRINT "angle=" + round(angle) at(xDbg, 3).
		PRINT "pitch=" + round(_pitch) at(xDbg, 4).
		PRINT "steer=" + STEERING at(xDbg, 5).
		PRINT "lat=" + round(_lat, 2) + " lon=" + round(_lon, 2) at(xDbg, 6).
	}
}