run once "engines.ks".
run once "system.ks".
run once "DebugList.ks".

function geo_lat_velocity {
	local northUnitVec to (LATLNG(SHIP:LATITUDE + 1, SHIP:LONGITUDE):altitudeposition(ship:altitude)):normalized.
	local latSpeed to VDOT(SHIP:VELOCITY:orbit, northUnitVec).
	return latSpeed.
}

function geo_lng_velocity {
	local eastUnitVec to (LATLNG(SHIP:LATITUDE, SHIP:LONGITUDE + 1):altitudeposition(ship:altitude)).
	local lngSpeed to VDOT(SHIP:VELOCITY:orbit-SHIP:geoposition:altitudevelocity(ship:altitude):orbit, eastUnitVec:normalized).
	return lngSpeed.
}

function geo_debug_vecdraw {
  parameter enable is true.
  if enable {
  	GLOBAL vSrfPrograde TO VECDRAWARGS(v(0, 0, 0), { return ship:srfprograde:forevector * 50. }, green, "srfprograde", 1, true).
  	GLOBAL vPrograde TO VECDRAWARGS(v(0, 0, 0), { return ship:prograde:forevector * 50. }, green, "prograde", 1, true).
  	GLOBAL vUpByGeoPosition to VECDRAWARGS(v(0, 0, 0), { return ship:geoposition:altitudeposition(ship:altitude + 50). }, green , "upByGeoPosition", 1, true).
  	GLOBAL vUpByBody to VECDRAWARGS(v(0, 0, 0), { return ship:body:up:forevector * 50. }, green , "upByBody", 1, true).
  	GLOBAL vUpByShip to vecDrawArgs(v(0, 0, 0), ship:up:forevector * 50, green, "upByShip", 1, true).
  	GLOBAL vNorthByShip to vecDrawArgs(v(0, 0, 0), ship:north:forevector * 50, green, "northByShip", 1, true).
  	GLOBAL vEastByShip to vecDrawArgs(v(0, 0, 0), VCRS(ship:up:forevector, ship:north:forevector) * 50, green, "eastByShip", 1, true).
  }
  else {
    GLOBAL vSrfPrograde to 0.
    GLOBAL vPrograde to 0.
    GLOBAL vUpByGeoPosition to 0.
    GLOBAL vUpByBody to 0.
    GLOBAL vUpByShip to 0.
    GLOBAL vNorthByShip to 0.
    GLOBAL vEastByShip to 0.
  }
}

function geo_debug_print {
	parameter geopos is ship:geoposition.
	
	LOCAL latMsg to "Lat: ".
	LOCAL lngMsg to "Lng: ".	
	if(geopos:lng = ship:geoposition:lng and geopos:lat = ship:geoposition:lat) {
		SET latMsg to latMsg + round(ship:geoposition:lat, 1) + " " + round(geo_lat_velocity(), 1).
		SET lngMsg to lngMsg + round(ship:geoposition:lng, 1) + " " + round(geo_lng_velocity(), 1).
	} else {
		LOCAL latDiff to ship:geoposition:lat - geopos:lat.
		LOCAL lngDiff to ship:geoposition:lng - geopos:lng.
		SET latMsg to latMsg + round(ship:geoposition:lat, 1) + "(" + round(latDiff, 1) + ") " + round(geo_lat_velocity(), 1).
		SET lngMsg to lngMsg + round(ship:geoposition:lng, 1) + "(" + round(lngDiff, 1) + ") " + round(geo_lng_velocity(), 1).
	}

	DebugList:debug("geo_debug_print","Geo: current(target) speed").
	DebugList:debug("lat", latMsg).
	DebugList:debug("lng", lngMsg).
}
