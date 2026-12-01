run once "system.ks".
//taken from https://raw.githubusercontent.com/LeonardMH/kos-scripts/refs/heads/master/source/actions/execute-node.ks

print "execute-next-node started.".
if not hasnode {
  print "Node missing! Returning...".
}
else if ship:maxthrust = 0 {
	print "No thrust available! Returning...".
}
else if stage:deltav:current < nextNode:deltav:mag {
	print "Not enough delta-v to execute node! Returning...".
}
else {		
	print "Node in: " + round(nextNode:eta) + "s, dV: " + round(nextNode:deltav:mag) + "m/s".

	local max_acc to ship:maxthrust / ship:mass.
	local burn_duration to nextNode:deltav:mag / max_acc.
	print "Rough burn estimate: " + round(burn_duration) + "s".

	// wait until we are at the halfway burn point
	kuniverse:timewarp:warpto(time:seconds + nextNode:eta - (burn_duration / 2) - 30).
	wait until nextNode:eta <= ((burn_duration / 2) + 25).

	local np to nextNode:deltav.
	lock steering to np.

	// wait until burn vector and ship steering are aligned
	wait until vang(np, ship:facing:vector) < 0.25.

	// the ship is facing in the right direction, wait for burn time
	wait until nextNode:eta <= (burn_duration / 2).

	// initial deltav
	local dv0 to nextNode:deltav.

	until false
	{
		if ship:maxthrust = 0 {
			print "No thrust available! Returning...".
			break.
		}

		// recalculate current max_acceleration, as it changes while we burn through fuel
		set max_acc to ship:maxthrust / ship:mass.

		// throttle is 100% until there is less than 1 second of time left to burn
		// when there is less than 1 second - decrease the throttle linearly
		lock throttle to min(nextNode:deltav:mag / max_acc, 1).

		// here's the tricky part, we need to cut the throttle as soon as our
		// nextNode:deltav and initial deltav start facing opposite directions
		// this check is done via checking the dot product of those 2 vectors
		if vdot(dv0, nextNode:deltav) < 0 {
			print "End Burn:".
			print "dV " + round(nextNode:deltav:mag, 1) + "m/s".
			print "vdot: " + round(vdot(dv0, nextNode:deltav), 1).

			lock throttle to 0.

			break.
		}

		// we have very little left to burn, less than 0.1m/s
		if nextNode:deltav:mag < 0.1 {
			print "Finalizing Burn:".
			print "dV " + round(nextNode:deltav:mag, 1) + "m/s".
			print "vdot: " + round(vdot(dv0, nextNode:deltav), 1).

			// burn slowly until our node vector starts to drift significantly from
			// initial vector this usually means we are on point
			wait until vdot(dv0, nextNode:deltav) < 0.5.

			lock throttle to 0.

			print "End Burn:".
			print "dV " + round(nextNode:deltav:mag, 1) + "m/s".
			print "vdot: " + round(vdot(dv0, nextNode:deltav), 1).

			break.
		}
	}

	// we no longer need the maneuver node
	remove nextNode.
	lock throttle to 0. set ship:control:pilotmainthrottle to 0.
}
