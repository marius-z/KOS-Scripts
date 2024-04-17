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
    set verticalOffset to choose 2 if verticalOffset < 2 else verticalOffset.

    // LockPitch(-90).
    // wait .5.
    // Stabilize().
    UnlockBoth().

    until eta:apoapsis < timeOffset {
        LockPitch(-90).
        TimeWarpSeconds(eta:apoapsis - timeOffset).
        wait 0.
    }
    UnlockBoth().

    // wait until SHIP:verticalspeed < verticalOffset.

    Success("Apoapsis reached.").
}
