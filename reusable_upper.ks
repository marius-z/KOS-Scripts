run once "wait.ks".

LOCAL desiredOrbitalAltitude to 120 * 1000.

WAIT UNTIL NOT CORE:MESSAGES:EMPTY.
LOCAL RECEIVED TO CORE:MESSAGES:POP.
IF RECEIVED:CONTENT = "separate" {
	PRINT "Undocking from booster.".
	LOCK throttle to 0.
	LOCK steering to "kill".
	STAGE.
	LOCK throttle to 0.
	LOCK steering to "kill".
	wait 1.
	LOCK throttle to 0.1.
	wait 0.33.
	LOCK throttle to 0.
	LOCK steering to heading(90, 0).
	wait 0.66.
	LOCK throttle to 1.
	LOCK steering to heading(90, 0).
	until ship:apoapsis > desiredOrbitalAltitude {
		PRINT "ap: " + round(ship:apoapsis, 0) + "  " at(40, 0).
		wait 0.
	}
	PRINT "Apoapsis set.".

	wait_apoapsis().
	
	run "circularize-at-current.ks".
} ELSE {
	PRINT "Unexpected message: " + RECEIVED:CONTENT.
}
PRINT "You can switch off the computer now.".
