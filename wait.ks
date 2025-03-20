run once "engines.ks".

function WaitFlameout {
    local solidBurning to true.
    until not solidBurning {
        if HasFlameout() {
            DoStage().
        }
        if not HasSolid() {
            set solidBurning to false.
        }
        wait 0.
    }
}

function WaitApoapsis {
    parameter verticalOffset to 50.
    parameter timeOffset to 10.
    set verticalOffset to max(2, verticalOffset).

		unlock throttle. unlock steering.
		set ship:control:pilotmainthrottle to 0.0.

		TimeWarpSeconds(eta:apoapsis - timeOffset).
		wait 0.
    until eta:apoapsis < timeOffset {
        LockPitch(-90).
        wait 0.
    }

		unlock throttle. unlock steering.
		set ship:control:pilotmainthrottle to 0.0.

    Success("Apoapsis imminent.").
}
