//https://github.com/LeonardMH/kos-scripts/blob/master/source/actions/circularize-at-current.ksx
// circularize the active vessel at its current altitude
//
// Pulled almost directly from this comment:
// https://www.reddit.com/r/Kos/comments/77ecte/formula_for_circularization_into_kos/dolaodt?utm_source=share&utm_medium=web2x
clearScreen.
print "Circularizing at current altitude.".

lock desired_obt_speed to sqrt(ship:body:mu / (ship:altitude + ship:body:radius)).
lock desired_obt_vector to vxcl(-ship:body:position, ship:velocity:orbit):normalized.
lock desired_obt_vel to desired_obt_vector * desired_obt_speed.
lock correction_vector to desired_obt_vel - ship:velocity:orbit.
local correction_vector_initial to correction_vector.

local burn_duration to correction_vector_initial:mag / (ship:maxthrust / ship:mass).
print "Burn estimate: " + round(burn_duration) + "s".

lock steering to correction_vector.

until false {
  if vang(correction_vector, ship:facing:forevector) < 2 {
    lock throttle to Clamp(0.001, 1, correction_vector:mag * ship:mass / ship:availablethrust).
  }
	else {
    lock throttle to 0.
  }

	// correction vector reversed direction
	if vdot(correction_vector_initial, correction_vector) < 0 {
		print "Cut Burn:".
		print "dV " + round(correction_vector:mag, 1) + "m/s".
		print "vdot: " + round(vdot(correction_vector_initial, correction_vector), 1).
		print "final throttle:" + round(throttle, 3).

		lock throttle to 0.
		break.
	}
	// correction vector is almost reached
	else if correction_vector:mag < 0.1 {
		print "Finalizing Burn:".
		print "dV " + round(correction_vector:mag, 1) + "m/s".
		print "vdot: " + round(vdot(correction_vector_initial, correction_vector), 1).
		print "final throttle:" + round(throttle, 3).

		// burn slowly until our vector starts to drift significantly
		local t0 to time:seconds.
		wait until vdot(correction_vector_initial, correction_vector) < 0.5.
		local dt0 to time:seconds - t0.

		print "End Burn (took " + round(dt0, 1) + "s):".
		print "dV " + round(correction_vector:mag, 1) + "m/s".
		print "vdot: " + round(vdot(correction_vector_initial, correction_vector), 1).
		print "final throttle:" + round(throttle, 3).

		lock throttle to 0.
		break.
	}

  // print some diagnostics info
  print "correction:magnitude: " + round(correction_vector:mag, 2) + "    " at (40, 2).

  // wait a physics tick
  wait until true.
}

// return everything to good state
unlock throttle. unlock steering.
set ship:control:pilotmainthrottle to 0.0.
