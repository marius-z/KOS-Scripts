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

lock steering to correction_vector.

until (correction_vector:mag < 0.005) {
  if vang(correction_vector, ship:facing:forevector) < 2 {
    lock throttle to min(1, correction_vector:mag * ship:mass / ship:availablethrust).
  }
	else {
    // do not thrust until the ship has rotated to within 2 degrees of the target vector
    lock throttle to 0.
  }

  // print some diagnostics info
  print "V_correction: " + correction_vector + "    " at (0, 1).
  print "mag(V_correction): " + correction_vector:mag + "    " at (0, 2).
  print "desired_orbit_speed: " + desired_obt_speed + "    " at (0, 3).

  // wait a physics tick
  wait until true.
}

// return everything to good state
clearscreen.
unlock throttle. unlock steering.
set ship:control:pilotmainthrottle to 0.0.
