run once "system.ks".

function engines_has_flameout {
	local isFlameout to false.
	FOR eng IN ship:engines {
		if eng:flameout {
			set isFlameout to true.
		}
	}.
	return isFlameout.
}

//Engine Lists
function engines_get_liquid {
	local liquid to list().
	local solid to list().
	FOR eng IN ship:engines {
		if eng:liquidfuel > 0 {
			liquid:add(eng).
		}
		else {
			solid:add(eng).
		}
	}.
	return liquid.
}

//thrust
function thrust_get {
	local sumThrust to 0.
	FOR eng IN ship:engines {
		if eng:thrust > 0 {
			set sumThrust to sumThrust + eng:thrust.
		}
	}.
	return sumThrust.
}

function thrust_max {
	local sumThrust to 0.
	FOR eng IN ship:engines {
		if eng:maxthrust > 0 {
			set sumThrust to sumThrust + eng:maxthrust.
		}
	}.
	return sumThrust.
}

function thrust_possible {
	local sumThrust to 0.
	FOR eng IN ship:engines {
		if eng:possiblethrust > 0 {
			set sumThrust to sumThrust + eng:possiblethrust.
		}
	}.
	return sumThrust.
}


//SOLID
function thrust_get_solid {
	local sumThrust to 0.
	FOR eng IN ship:engines {
		if eng:ignition {
			if not eng:allowshutdown {
				set sumThrust to sumThrust + eng:possiblethrustat(body:atm:altitudepressure(ship:altitude)).
			}
		}
	}
	return sumThrust.
}

function thrust_has_solid {
	return thrust_get_solid() > 0.
}

function thrust_get_solid_max {
	local sumThrust to 0.
	FOR eng IN ship:engines {
		if not eng:allowshutdown and eng:maxthrust > 0 {
			set sumThrust to sumThrust + eng:maxthrust.
		}
	}.
	return sumThrust.
}

function thrust_has_solidMax {
	return thrust_get_solid_max() > 0.
}

//
function thrust_get_liquid {
	local sumThrust to 0.
	FOR eng IN ship:engines {
		if eng:liquidfuel > 0 and eng:thrust > 0 {
			set sumThrust to sumThrust + eng:thrust.
		}
	}.
	return sumThrust.
}

function thrust_has_liquid {
	return thrust_get_liquid() > 0.
}

function thrust_get_liquid_max {
	local sumThrust to 0.
	FOR eng IN ship:engines {
		if eng:allowshutdown and eng:maxthrust > 0 {
			set sumThrust to sumThrust + eng:maxthrust.
		}
	}.
	return sumThrust.
}

function thrust_has_liquid_max {
	return thrust_get_liquid_max() > 0.
}

function thrust_all_engines {
	parameter pressure is body:atm:altitudepressure(ship:altitude).

	local totalThrust is 0.
	for engine in SHIP:ENGINES {
		set totalThrust to totalThrust + engine:possiblethrustat(pressure).
	}

	return totalThrust.
}

function thrust_for_stage {
	parameter stageNumber is stage:number.
	parameter pressure is body:atm:altitudepressure(ship:altitude).

	local totalThrust is 0.
	for engine in SHIP:ENGINES {
		if engine:STAGE = stageNumber {
			set totalThrust to totalThrust + engine:possiblethrustat(pressure).
		}
	}

	return totalThrust.
}

function twr_from_thrust {
	parameter _thrust.
	return _thrust / (ship:mass * ship:body:mu / (ship:body:radius + ship:altitude)^2).
}

FUNCTION throttle_from_twr {
	parameter twrDesired is 2.
	parameter pressure is body:atm:altitudepressure(ship:altitude).

	LOCAL solid to 0.
	LOCAL liquid to 0.
	FOR eng IN ship:engines {
		if eng:ignition {
			if eng:allowshutdown {
				SET liquid to liquid + eng:possiblethrustat(pressure).
			} else {
				SET solid to solid + eng:possiblethrustat(pressure).
			}
		}
	}

	if liquid = 0 {
		// debug_live("Throttle: " + round(100*throttle) + " solid burn.").
		return 0.
	} else {
		LOCAL gravity to GetGravity().
		LOCAL massNeeded to (twrDesired * gravity * ship:mass).
		LOCAL liquidNeeded to massNeeded - solid.
		// LOCAL liquidThrottle to choose (liquidNeeded / liquid) if pressure > 0.005 else 1.
		LOCAL liquidThrottle to (liquidNeeded / liquid).
		
		// debug_live("Throttle: " + round(100*liquidThrottle) + " mass needed:" + round(massNeeded) + " S:" + round(solid) + " L:" + round(liquid) + " G:" + round(gravity, 2) + " P:" + round(airPressure, 2)).
		return liquidThrottle. 
	}.
}

function GetGravity {
	return ship:body:mu / (ship:body:radius + ship:altitude)^2.
}

function throttle_lock_twr {
	parameter _twr TO 1.75.
	LOCK throttle TO throttle_from_twr(_twr).
}

function engines_set_mode {
	parameter _allEngines is true.

	LOCAL engines1 is ship:partsnamed("BFRenginesB").
	LOCAL engines2 is ship:partsnamed("Falcon9cluster").
	LOCAL engines is list().

	if engines1:empty and engines2:empty {
		PRINT "Neither BFRenginesB nor Falcon9cluster found.".
		return.
	}
	else if not engines1:empty {
		set engines to engines1.
	}
	else if not engines2:empty {
		set engines to engines2.
	}
	
	LOCAL engine to engines[0].
	LOCAL module to engine:getmodule("MultiModeEngine").
	LOCAL mode to module:getfield("mode").
	if (mode = "AllEngines" and not _allEngines) or (mode <> "AllEngines" and _allEngines) {
		module:doaction("switch mode", true).
	}
	else {
		//correct mode
	}
}
