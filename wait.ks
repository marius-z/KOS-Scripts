
function WaitFlameout {
    local solidBurning to true.
    until not solidBurning {
        if HasFlameout() {
		    PRINT "Staging: Engine Flameout: ".
            DoStage().
        }
        if not HasSolidThrust() {
            set solidBurning to false.
        }
        wait 0.1.
    }
}

function WaitApoapsis {
    parameter verticalOffset to 50.
    set verticalOffset to choose 1 if verticalOffset < 1 else verticalOffset.

    // wait until ship:altitude >= ship:apoapsis*0.995.

    print "Waiting to reach Apoapsis.".
    local apoapsisReached to false.
    until apoapsisReached {
        if SHIP:verticalspeed < verticalOffset {
            set apoapsisReached to true.
        }
        wait .1.
    }
    print "Apoapsis reached.".
}