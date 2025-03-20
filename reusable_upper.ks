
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
	wait 0.2.
	LOCK throttle to 0.
	LOCK steering to heading(90, 0).
	wait 0.8.
	LOCK throttle to 1.
	until ship:apoapsis > 100 * 1000 {
		LOCK steering to heading(90, -90).
		PRINT "apoapsis: " + round(ship:apoapsis, 0) + "  " at(40, 0).
	}
} ELSE {
	PRINT "Unexpected message: " + RECEIVED:CONTENT.
}
PRINT "You can switch off the computer now.".
