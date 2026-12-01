runPath("0:/boot/_boot_kos.ks", false).
clearScreen.

run once "system.ks".
run once "geo.ks".
run once "trajectories.ks".
run once "TargetAltitude.ks".

// geo_debug_vecdraw().
LOCAL geoStart to ship:geoposition.
TR_SetTarget(geoStart).

LOCAL ta to TargetAltitude(100).
until false {
	clearScreen.
	
	print "above=" + round(ta:above(), 1).

	LOCAL vecThrust TO (SHIP:FACING:VECTOR * SHIP:thrust) / ship:mass.
	LOCAL tAcc to ta:estimateImpact(ship:position, ship:velocity:surface, ship:sensors:acc).
	LOCAL tAero to ta:estimateImpact(ship:position, ship:velocity:surface, ship:sensors:acc-vecThrust).
	LOCAL tGrav to ta:estimateImpact(ship:position, ship:velocity:surface, ship:sensors:grav).
	print "impact estimate:".
	print "acc             = " + round(tAcc, 1) + "s".
	print "aero(acc-thrust)= " + round(tAero, 1) + "s".
	print "grav            = " + round(tGrav, 1) + "s".

	if tGrav <> 0 {
		print "acc/grav	=" + round(tAcc/tGrav, 1).
	}
	if tGrav <> 0 {
		print "aero/grav	=" + round(tAero/tGrav, 1).
	}
	if tAero <> 0 {
		print "acc/aero	=" + round(tAcc/tAero, 1).
	}
	// ImpactCalculateGeo().
	TR_Debug().

	wait 0.
}