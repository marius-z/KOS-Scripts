
// LOCK accvec TO SHIP:SENSORS:ACC - SHIP:SENSORS:GRAV.
// LOCK gforce TO accvec:MAG / (KERBIN:MU / KERBIN:RADIUS^2).
// // LOCAL PID TO PIDLOOP(1, 0.1, 0.02).
// LOCAL PID TO PIDLOOP(0.4, 0.5, 0.001, 0, 1).
// SET PID:SETPOINT TO twrDesired.
// LockThrottle(GetThrottleForTwr(twrDesired)).
// UNTIL altitude > 25000 {
// 	LOCAL throttleNew to PID:UPDATE(TIME:SECONDS, gforce).
// 	LockThrottle(throttleNew).
// 	DebugLive("g:" + round(gforce, 3) + " thr:" + round(100*throttleNew,2)).
// 	DebugLive("vLon:" + round(GetLngSpeed(), 3) + " vLat:" + round(GetLatSpeed(), 2), 1).
// 	if NeedStage() {
// 		DoStage().
// 		WAIT 0.001.
// 		LockThrottle(GetThrottleForTwr(twrDesired)).
// 	}
// 	WAIT 0.001.
// }