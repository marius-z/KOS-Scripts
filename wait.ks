run once "engines.ks".

function wait_flameout {
	local solidBurning to true.
	until not solidBurning {
		if engines_has_flameout() {
			stage_now().
		}
		if not thrust_has_solid() {
			set solidBurning to false.
		}
		wait 0.
	}
}

function wait_apoapsis {
	parameter timeOffset to 10.

	unlock throttle. unlock steering.
	set ship:control:pilotmainthrottle to 0.0.
	
	until eta:apoapsis < timeOffset {
		TimeWarpSeconds(eta:apoapsis - timeOffset).
		wait 0.
	}

	unlock throttle. unlock steering.
	set ship:control:pilotmainthrottle to 0.0.

	hud_success("Apoapsis imminent.").
}
