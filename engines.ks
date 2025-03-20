run once "system.ks".

function HasFlameout {
	local isFlameout to false.
	FOR eng IN ship:engines {
		if eng:flameout {
			set isFlameout to true.
		}
	}.
	return isFlameout.
}

//Engine Lists
function GetLiquidEngines {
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
function Get {
	local sumThrust to 0.
	FOR eng IN ship:engines {
		if eng:thrust > 0 {
			set sumThrust to sumThrust + eng:thrust.
		}
	}.
	return sumThrust.
}

function GetMax {
	local sumThrust to 0.
	FOR eng IN ship:engines {
		if eng:maxthrust > 0 {
			set sumThrust to sumThrust + eng:maxthrust.
		}
	}.
	return sumThrust.
}

function GetPossible {
	local sumThrust to 0.
	FOR eng IN ship:engines {
		if eng:possiblethrust > 0 {
			set sumThrust to sumThrust + eng:possiblethrust.
		}
	}.
	return sumThrust.
}


//SOLID
function GetSolid {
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

function HasSolid {
	return GetSolid() > 0.
}

function GetSolidMax {
	local sumThrust to 0.
	FOR eng IN ship:engines {
		if not eng:allowshutdown and eng:maxthrust > 0 {
			set sumThrust to sumThrust + eng:maxthrust.
		}
	}.
	return sumThrust.
}

function HasSolidMax {
	return GetSolidMax() > 0.
}

//
function GetLiquid {
	local sumThrust to 0.
	FOR eng IN ship:engines {
		if eng:liquidfuel > 0 and eng:thrust > 0 {
			set sumThrust to sumThrust + eng:thrust.
		}
	}.
	return sumThrust.
}

function HasLiquid {
	return GetLiquid() > 0.
}

function GetLiquidMax {
	local sumThrust to 0.
	FOR eng IN ship:engines {
		if eng:allowshutdown and eng:maxthrust > 0 {
			set sumThrust to sumThrust + eng:maxthrust.
		}
	}.
	return sumThrust.
}

function HasLiquidMax {
	return GetLiquidMax() > 0.
}

function ThrustForAllEngines {
	parameter pressure is body:atm:altitudepressure(ship:altitude).

	local totalThrust is 0.
	for engine in SHIP:ENGINES {
		set totalThrust to totalThrust + engine:possiblethrustat(pressure).
	}

	return totalThrust.
}
function ListThrust {
	parameter pressure is body:atm:altitudepressure(ship:altitude).

	for engine in SHIP:ENGINES {
		PRINT engine:name + ": " + engine:possiblethrustat(pressure) + "kN".
	}
}

function ThrustForStage {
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

function GetTwrForThrust {
	parameter _thrust.
	return _thrust / (ship:mass * ship:body:mu / (ship:body:radius + ship:altitude)^2).
}

FUNCTION GetThrottleForTwr {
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
		// DebugLive("Throttle: " + round(100*throttle) + " solid burn.").
		return 0.
	} else {
		LOCAL gravity to GetGravity().
		LOCAL massNeeded to (twrDesired * gravity * ship:mass).
		LOCAL liquidNeeded to massNeeded - solid.
		LOCAL liquidThrottle to choose (liquidNeeded / liquid) if pressure > 0.005 else 1.
		
		// DebugLive("Throttle: " + round(100*liquidThrottle) + " mass needed:" + round(massNeeded) + " S:" + round(solid) + " L:" + round(liquid) + " G:" + round(gravity, 2) + " P:" + round(airPressure, 2)).
		return liquidThrottle. 
	}.
}

function GetGravity {
	return ship:body:mu / (ship:body:radius + ship:altitude)^2.
}

function LockThrottleTwr {
	parameter _twr TO 1.75.
	LOCK throttle TO GetThrottleForTwr(_twr).
}

function SetEngineMode {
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