
function HasFlameout {
    local isFlameout to false.
	FOR eng IN ship:engines {
		if eng:flameout {
			set isFlameout to true.
		}
	}.
    return isFlameout.
}

function GetThrust {
    local sumThrust to 0.
	FOR eng IN ship:engines {
		if eng:thrust > 0 {
			set sumThrust to sumThrust + eng:thrust.
		}
	}.
    return sumThrust.
}

function GetMaxThrust {
    local sumThrust to 0.
	FOR eng IN ship:engines {
		if eng:maxthrust > 0 {
			set sumThrust to sumThrust + eng:maxthrust.
		}
	}.
    return sumThrust.
}

function GetSolidThrust {
    local sumThrust to 0.
	FOR eng IN ship:engines {
		if not eng:allowshutdown and eng:thrust > 0 {
			set sumThrust to sumThrust + eng:thrust.
		}
	}.
    return sumThrust.
}

function HasSolidThrust {
    return GetSolidThrust() > 0.
}

function GetSolidMaxThrust {
    local sumThrust to 0.
	FOR eng IN ship:engines {
		if not eng:allowshutdown and eng:maxthrust > 0 {
			set sumThrust to sumThrust + eng:maxthrust.
		}
	}.
    return sumThrust.
}

function HasSolidMaxThrust {
    return GetSolidMaxThrust() > 0.
}

