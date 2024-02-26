

function GetTargetAgleDif {
    return ABS(VECTORANGLE(SHIP:FACING:FOREVECTOR, STEERINGMANAGER:TARGET:FOREVECTOR)).
}

function KillRotation {
    local t0 to time:seconds.
    until ship:angularvel:mag < 0.05 {
        DebugLive("KillRot1: " + round(GetTargetAgleDif(), 1) + " | " + round(ship:angularvel:mag,2)).
        wait 0.1.
    }
    local t1 to time:seconds.
    local d1 to t1 - t0.
    UnlockSteering().
	UnlockThrottle().
    sas on.
    until ship:angularvel:mag < 0.001 {
        DebugLive("KillRot2: " + round(GetTargetAgleDif(), 1) + " | " + round(ship:angularvel:mag)).
        wait 0.1.
    }
    local t2 to time:seconds.
    local d2 to t2 - t1.
    local dSum to t2 - t0.
    DebugLive("KillRot: " + round(d1, 1) + " | " + round(d2, 1)).
    sas off.
}

FUNCTION NeedStage {
    local flameout to HasFlameout().
	if flameout {
		PRINT "Staging: Engine Flameout: ".
	}
    local thrustZero to GetMaxThrust() <= 0.
	if thrustZero { 
		print "Staging: max Thrust 0...".
	}
	return flameout or thrustZero.
}


lock density_1 to ship:altitude / ((-1)*5000).
lock density to 1.221 * (2.7183^density_1).
lock surfSpeed to ((velocity:surface:x^2)+(velocity:surface:y^2)+(velocity:surface:z^2))^.5.

function CalculateDrag {
    // local speed to ((velocity:surface:x^2)+(velocity:surface:y^2)+(velocity:surface:z^2))^.5.
    local dynamicPressure to .5*density*(surfSpeed^2).
    local surfaceArea to ship:mass*.008.

    local drag to surfaceArea * dynamicPressure.
    print "Drag: " + round(drag) + "=" + round(surfaceArea, 2) + "*" + round(dynamicPressure) + "  @" + round(surfSpeed) + "=" + round(ship:groundspeed) + "    " at (0, 33).
    return drag.
}
