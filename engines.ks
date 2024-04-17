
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
		if eng:allowshutdown {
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
		if not eng:allowshutdown and eng:thrust > 0 {
			set sumThrust to sumThrust + eng:thrust.
		}
	}.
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
		if eng:allowshutdown and eng:thrust > 0 {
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