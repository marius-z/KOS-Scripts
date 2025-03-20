// Wrapper for the Trajectories addon.
// Assumes Trajectories 2.4+ is available.

function TR_HasImpact {
	return addons:tr:hasimpact.
}
function TR_HasImpactTarget {
	return addons:tr:hastarget.
}

function TR_TimeTillImpact {
	if TR_HasImpact() {
		return addons:tr:timetillimpact.
	}
	else {
		return -1.
	}
}

function TR_TimeAtImpact {
	LOCAL duration to TR_TimeTillImpact().
	if duration < 0 {
		return -1.
	}
	else {
		return TIME:SECONDS + duration.
	}
}

function TR_ImpactPos {
	if TR_HasImpact() {
		return addons:tr:impactpos.
	}
	else {
		return 0.
	}
}

function TR_SetTarget {
	parameter geo.
	addons:tr:settarget(geo).
}

function TR_GetCorrectedVector {
	if TR_HasImpact() and TR_HasImpactTarget() {
		return addons:tr:correctedvec.
	}
	else {
		return v(0,0,0).
	}
}

function TR_GetPlannedVector {
	if TR_HasImpact() and TR_HasImpactTarget() {
		return addons:tr:plannedvec.
	}
	else {
		return v(0,0,0).
	}
}

function TR_Debug {
	parameter enable to true.
	LOCAL geo to TR_ImpactPos().

	if enable {
		if geo:typename = "GeoCoordinates" {
			GLOBAL v_Target1 TO VECDRAWARGS(geo:altitudeposition(max(0, geo:terrainheight)), ship:up:vector * 100, purple, "TR_ImpactPos", 1, TRUE).
			GLOBAL v_Target2 to vecdrawargs(v(0,0,0), geo:altitudeposition(max(0, geo:terrainheight)), purple, "TR_ImpactPos", 1, true).
		}
		GLOBAL v_planned TO VECDRAWARGS(v(0,0,0), addons:tr:PLANNEDVEC * 50, purple, "PLANNEDVEC", 1, TRUE).
		GLOBAL v_corrected TO VECDRAWARGS(v(0,0,0), addons:tr:CORRECTEDVEC * 50, purple, "CORRECTEDVEC", 1, TRUE).
	}
	else {
		GLOBAL v_Target1 TO 0.
		GLOBAL v_Target2 TO 0.
		GLOBAL v_planned TO 0.
		GLOBAL v_corrected TO 0.
	}
}