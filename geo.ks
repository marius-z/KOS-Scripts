run once "engines.ks".

function GetLatSpeed {
	local northUnitVec to (LATLNG(SHIP:LATITUDE + 1, SHIP:LONGITUDE):altitudeposition(ship:altitude)):normalized.
	local latSpeed to VDOT(SHIP:VELOCITY:orbit, northUnitVec).
	return latSpeed.
}

function GetLngSpeed {
	local eastUnitVec to (LATLNG(SHIP:LATITUDE, SHIP:LONGITUDE + 1):altitudeposition(ship:altitude)).
	local lonSpeed to VDOT(SHIP:VELOCITY:orbit-SHIP:geoposition:altitudevelocity(ship:altitude):orbit, eastUnitVec:normalized).
	return lonSpeed.
}


function EnableDebugVectors {
	SET vSrfPrograde TO VECDRAWARGS(v(0, 0, 0), { return ship:srfprograde:forevector * 50. }, green, "srfprograde", 1, true).
	// SET vPrograde TO VECDRAWARGS(v(0, 0, 0), { return ship:prograde:forevector * 50. }, green, "prograde", 1, true).
	// SET vUpByGeoPosition to VECDRAWARGS(v(0, 0, 0), { return ship:geoposition:altitudeposition(ship:altitude + 50). }, green , "upByGeoPosition", 1, true).
	// SET vUpByBody to VECDRAWARGS(v(0, 0, 0), { return ship:body:up:forevector * 50. }, green , "upByBody", 1, true).
	// SET vUpByShip to vecDrawArgs(v(0, 0, 0), ship:up:forevector * 50, green, "upByShip", 1, true).
	// SET vNorthByShip to vecDrawArgs(v(0, 0, 0), ship:north:forevector * 50, green, "northByShip", 1, true).
	// SET vEastByShip to vecDrawArgs(v(0, 0, 0), VCRS(ship:up:forevector, ship:north:forevector) * 50, green, "eastByShip", 1, true).
}

function DebugGeo {
	parameter geopos is ship:geoposition.
	
	LOCAL latMsg to "Lat: ".
	LOCAL lngMsg to "Lng: ".	
	if(geopos:lng = ship:geoposition:lng and geopos:lat = ship:geoposition:lat) {
		SET latMsg to latMsg + round(ship:geoposition:lat, 1) + " " + round(GetLatSpeed(), 1).
		SET lngMsg to lngMsg + round(ship:geoposition:lng, 1) + " " + round(GetLngSpeed(), 1).
	} else {
		LOCAL latDiff to ship:geoposition:lat - geopos:lat.
		LOCAL lngDiff to ship:geoposition:lng - geopos:lng.
		SET latMsg to latMsg + round(ship:geoposition:lat, 1) + "(" + round(latDiff, 1) + ") " + round(GetLatSpeed(), 1).
		SET lngMsg to lngMsg + round(ship:geoposition:lng, 1) + "(" + round(lngDiff, 1) + ") " + round(GetLngSpeed(), 1).
	}

	LOCAL xDbg to 36.
	PRINT latMsg at(xDbg, 0).
	PRINT lngMsg at(xDbg, 1).
	//additional
	PRINT "surf:v=" + round(geopos:velocity:surface:mag, 1) + " av=" + round(geopos:altitudevelocity(ship:altitude):surface:mag, 1) at(xDbg, 2).
	PRINT "orbt:v=" + round(geopos:velocity:orbit:mag, 1) + " av=" + round(geopos:altitudevelocity(ship:altitude):orbit:mag, 1) at(xDbg, 3).
	PRINT "acc:z=" + round(ship:sensors:acc:z,1) + " grav:z=" + round(ship:sensors:grav:z,1) at(xDbg, 4).
}

GLOBAL impact_duration IS false.
GLOBAL impact_geo IS false.
GLOBAL impact_vec IS false.

LOCAL _last_i to 0.
LOCAL _tStep to 3.2.
function CalcImpactGeo {
	parameter accelDuration is 5.
	parameter hImpactAboveTerrain is 0. // todo: handle this as absolute altitude
	local iMax to 40.
	LOCAL iGoal to 10.

	LOCAL tEstimate to EstimateImpactTime2(hImpactAboveTerrain, ship:sensors:acc, accelDuration).
	if tEstimate <= 0 {
		SET impact_duration TO -1.
		SET impact_geo TO 0.
		SET impact_vec TO 0.
		return.
	}
	
	LOCAL accelerationIterations is iGoal * (accelDuration / tEstimate).
	SET _tStep to max(0.1, tEstimate / iGoal). 

	clearVecDraws().

	LOCAL pos to ship:position.
	LOCAL vel to ship:velocity:surface.
	LOCAL geo to BODY:GEOPOSITIONOF(pos).
	LOCAL alti to BODY:altitudeof(pos).
	LOCAL srfPos to geo:altitudeposition(alti).

	///
	set posNext to POSITIONAT1(pos, vel, ship:sensors:acc, _tStep).
	set velNext to VELOCITYAT1(vel, ship:sensors:acc, _tStep).
	set geoNext to BODY:GEOPOSITIONOF(posNext).
	set altiNext to BODY:altitudeof(posNext).
	set srfPosNext to geo:altitudeposition(altiNext).
	vecDrawArgs(srfPos, srfPosNext - srfPos, red, "0", 1, true).
	

	LOCAL error to alti - max(0, geo:TerrainHeight) - hImpactAboveTerrain.
	local i to 0.
	Until error < 5 or i > iMax {
		if i < accelerationIterations {
			set posNext to POSITIONAT1(pos, vel, ship:sensors:acc, _tStep).
			set velNext to VELOCITYAT1(vel, ship:sensors:acc, _tStep).
			set geoNext to BODY:GEOPOSITIONOF(posNext).
			set altiNext to BODY:altitudeof(posNext).
			set srfPosNext to geo:altitudeposition(altiNext).
			vecDrawArgs(srfPos, srfPosNext - srfPos, red, i, 1, true).
		}
		else {
			set posNext to POSITIONAT1(pos, vel, ship:sensors:grav, _tStep).
			set velNext to VELOCITYAT1(vel, ship:sensors:grav, _tStep).
			set geoNext to BODY:GEOPOSITIONOF(posNext).
			set altiNext to BODY:altitudeof(posNext).
			set srfPosNext to geoNext:altitudeposition(altiNext).
			vecDrawArgs(srfPos, srfPosNext - srfPos, green, i, 1, true).
		}

		SET pos to posNext.
		SET vel to velNext.
		SET geo to geoNext.
		SET alti to altiNext.
		SET srfPos to srfPosNext.
		Set error to alti - max(0, geoNext:TerrainHeight) - hImpactAboveTerrain.
		Set i to i + 1.
	}
	SET _last_i to i.

	if i > iMax {
		SET impact_duration TO -1.
		SET impact_geo TO 0.
		SET impact_vec TO 0.
		return.
	}
	else {
		SET impact_duration TO (i) * _tStep. //(t + _tStep) - time:Seconds.
		LOCAL vecImpact TO (SHIP:VELOCITY:surface * impact_duration).
		SET impact_geo TO BODY:GEOPOSITIONOF(vecImpact).
		SET impact_vec TO impact_geo:altitudeposition(max(0, impact_geo:terrainheight)).
		vecDrawArgs(srfPos, ship:up:vector * 100, blue, "impact", 2, true).
	}

	DebugLive("impact=" + round(impact_duration, 1) +  "s i=" + round(i) + " ia" + round(accelerationIterations) + " step=" + round(_tStep,1) + "   ", 6).
}

FUNCTION POSITIONAT1 {
	PARAMETER shipPosition, shipVelocity, shipAcceleration, deltaT.
	
	// Basic physics equation: position = initial_position + velocity*time + 0.5*acceleration*time^2
	return shipPosition + (shipVelocity * deltaT) + (0.5 * shipAcceleration * deltaT^2).
}

FUNCTION VELOCITYAT1 {
	PARAMETER shipVelocity, shipAcceleration, deltaT.
	
	// Basic physics equation: velocity = initial_velocity + acceleration*time
	return shipVelocity + (shipAcceleration * deltaT).
}

function EstimateImpactTime2 {
	parameter hImpactAboveTerrain is 0.
	parameter accelerationVector is v(0,0,0).
	parameter accelerationDuration is 0.
	local grav to GetGravity().
	
	local currentAltitude to SHIP:ALTITUDE - hImpactAboveTerrain.
	local currentSpeedVertical to SHIP:VERTICALSPEED.
	
	local estimatedTimeToImpact to 0.
	if accelerationDuration > 0 {
		LOCAL accelVertical to vdot(accelerationVector, ship:up:vector).
		local adjustedVSpeed to currentSpeedVertical + accelVertical * accelerationDuration.
		local adjustedAltitude to currentAltitude + currentSpeedVertical * accelerationDuration + 0.5 * accelVertical * accelerationDuration^2.
		if adjustedAltitude < 0 {
			local discriminant to currentSpeedVertical^2 - 2*accelVertical*-currentAltitude.
			if discriminant >= 0 {
				set estimatedTimeToImpact to (-currentSpeedVertical + sqrt(discriminant)) / (accelVertical).
				PRINT "EstimateImpactTime2: " + round(estimatedTimeToImpact, 1) + "s" at (0, 0).
				return estimatedTimeToImpact.
			}
		}
		set currentAltitude to adjustedAltitude.
		set currentSpeedVertical to adjustedVSpeed.
	}
	
	if currentSpeedVertical < 0 {
		local gHalf to 0.5 * grav.
		local vel to currentSpeedVertical.    
		local discriminant to vel^2 - 4*gHalf*-currentAltitude.
		if discriminant >= 0 {
			set estimatedTimeToImpact to (-vel + sqrt(discriminant)) / (2*gHalf).
		}
	}
	else {
		local timeToApex to currentSpeedVertical / grav.
		local heightGained to currentSpeedVertical * timeToApex - 0.5 * grav * timeToApex^2.
		local apexHeight to currentAltitude + heightGained.
		local timeToFall to sqrt(2 * apexHeight / grav).
		set estimatedTimeToImpact to timeToApex + timeToFall.
	}
		
	return estimatedTimeToImpact.
}

function EstimateImpactTime {
  parameter hImpactAboveTerrain is 0.
  local grav to GetGravity().
  local currentAltitude to SHIP:ALTITUDE - hImpactAboveTerrain.
  local vSpeed to SHIP:VERTICALSPEED.
  
  local estimatedTimeToImpact to 0.
  if vSpeed < 0 {
    local gHalf to 0.5 * grav.
    local vel to vSpeed.    
    local discriminant to vel^2 - 4*gHalf*-currentAltitude.
    if discriminant >= 0 {
      set estimatedTimeToImpact to (-vel + sqrt(discriminant)) / (2*gHalf).
    }
  }
	else {
    local timeToApex to vSpeed / grav.
    local heightGained to vSpeed * timeToApex - 0.5 * grav * timeToApex^2.
    local apexHeight to currentAltitude + heightGained.
    local timeToFall to sqrt(2 * apexHeight / grav).
    set estimatedTimeToImpact to timeToApex + timeToFall.
  }
    
  return estimatedTimeToImpact.
}

	// LOCAL posDiff to vGeoImpact - _target:position.
	// LOCAL northDiff to VDOT(posDiff, SHIP:north:vector).
	// LOCAL eastDiff to VDOT(posDiff, VCRS(ship:up:vector, ship:north:vector)).

	///////////////////////////////

	// GLOBAL v_GeoImpact TO VECDRAWARGS(vecImpact, ship:up:vector * 100, YELLOW, "vecImpact", 1, TRUE).

	// LOCAL vGeoPositionAt to geoPositionAt:altitudeposition(max(0, geoPositionAt:terrainheight)).
	// GLOBAL v_GeoPositionAt TO VECDRAWARGS(vGeoPositionAt + ship:north:vector * 10, ship:up:vector * 100, red, "vGeoPositionAt", 1, TRUE).