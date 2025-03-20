run once "engines.ks".
run once "system.ks".
run once "wait.ks".
run once "staging.ks".
run once "geo.ks".
run once "steering.ks".

{
	local i to 0.
	FOR eng IN ship:ENGINES {
			print i + ": S" + eng:stage + "-" + eng:name + " " + round(eng:possiblethrust) + " (" + round(eng:visp) + ")".
			for res in eng:consumedresources:values {
					print " "  + res:name + " " + round(res:maxfuelflow) + "/s (" + round(res:density, 3) + ")".

			}
			set i to i+1.
	}.
}
AwaitAnyKey().

{
	LOCAL v0 to v(0,0,0).
	LOCAL v1 TO VECDRAWARGS(v0, R(0,0,0):forevector * 20, yellow, "0,0,0", 1, true).
	LOCAL v2 TO VECDRAWARGS(v0, R(90,0,0):forevector * 20, red, "90,0,0", 1, true).
	LOCAL v3 TO VECDRAWARGS(v0, R(0,90,0):forevector * 20, green, "0,90,0", 1, true).
	LOCAL v4 TO VECDRAWARGS(v0, R(0,0,90):forevector * 20, blue, "0,0,90", 1, true).
}
AwaitAnyKey().

{
	SET STEERINGMANAGER:showfacingvectors TO TRUE.
	// SET STEERINGMANAGER:showangularvectors TO TRUE.
	// SET STEERINGMANAGER:showsteeringstats TO TRUE.
	FOR pitchVal IN RANGE(0, 91, 15) {
		FOR angleVal IN RANGE(0, 361, 15) {
			SteerAnglePitch(angleVal, pitchVal).
			HUDTEXT(angleVal + ", " + pitchVal, 0.8, 4, 15, green, true).
			wait 0.2.
		}
		wait 0.4.
	}
}

print "Test complete".
AwaitAnyKey().