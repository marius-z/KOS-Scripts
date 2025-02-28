// Wrapper for the Trajectories addon.
// Assumes Trajectories 2.4+ is available.

function HasImpact {
	return addons:tr:hasimpact.
}
function HasImpactTarget {
	return addons:tr:hastarget.
}

function TimeTillImpact {
	if HasImpact() {
		return addons:tr:timetillimpact.
	}
	else {
		return -1.
	}
}

function TimeOfImpact {
	LOCAL duration to TimeTillImpact().
	if duration < 0 {
		return -1.
	}
	else {
		return TIME:SECONDS + duration.
	}
}

function GeoOfImpact {
	if HasImpact() {
		return addons:tr:impactpos.
	}
	else {
		return 0.
	}
}

function SetImpactGeo {
	parameter _geo.
	addons:tr:settarget(_geo).
}

function GetCorrectedImpactVector {
	if HasImpact() and HasImpactTarget() {
		return addons:tr:correctedvec.
	}
	else {
		return v(0,0,0).
	}
}

function GetPlannedImpactVector {
	if HasImpact() and HasImpactTarget() {
		return addons:tr:plannedvec.
	}
	else {
		return v(0,0,0).
	}
}