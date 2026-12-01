run once "System.ks".
run once "DebugList.ks".

FUNCTION BalanceFuel {
	parameter shipBoundsParam is ship:bounds.
	parameter fuelTanks is list().
	
	// Set up tank names
	LOCAL frontTank IS "topTank".  // Tank at the front of the ship
	LOCAL rearTank IS "botTank".   // Tank at the rear of the ship

	LOCAL offsetInitial to VDOT(shipBoundsParam:ABSCENTER, SHIP:FACING:VECTOR).
	if abs(offsetInitial) < 0.25 {
		return.
	}
	
	// Determine source, destination based on offset direction
	LOCAL sourceTank to choose rearTank if offsetInitial > 0 else frontTank.
	LOCAL destTank IS choose frontTank if offsetInitial > 0 else rearTank.
	
	// Create fuel transfers
	LOCAL fuelTransfer IS TRANSFERALL("liquidfuel", SHIP:PARTSDUBBED(sourceTank), SHIP:PARTSDUBBED(destTank)).
	LOCAL oxidizerTransfer IS TRANSFERALL("oxidizer", SHIP:PARTSDUBBED(sourceTank), SHIP:PARTSDUBBED(destTank)).
	
	SET fuelTransfer:ACTIVE TO TRUE.
	SET oxidizerTransfer:ACTIVE TO TRUE.
	
	LOCAL offset IS offsetInitial.
	wait until true. //wait physics tick

	LOCAL balancedOrTransferComplete to false.
	UNTIL balancedOrTransferComplete {
		local offsetNew TO VDOT(shipBoundsParam:ABSCENTER, SHIP:FACING:VECTOR).
		local offsetDelta to offsetNew - offset.  
		set offset TO offsetNew.
		// DebugList:debugKeyValue("CoM Offset", ROUND(offset, 2) + "m").
		// DebugList:debugKeyValue("delta", ROUND(delta, 2) + "m/iteration").
				
		IF fuelTransfer:ACTIVE = FALSE
			or oxidizerTransfer:ACTIVE = FALSE
			or (offsetInitial > 0 and offset < -offsetDelta/2)
			or (offsetInitial < 0 and offset > -offsetDelta/2) {
			set fuelTransfer:ACTIVE to false.
			set oxidizerTransfer:ACTIVE to false.
			set balancedOrTransferComplete TO TRUE.
		}
		else {
			wait until true. //wait physics tick
		}
	}
}

FUNCTION BalanceFuelDebug {
	parameter shipBoundsParam is ship:bounds.
	local t0 to TIME:SECONDS.
	local i to 0.

	// Set up tank names
	LOCAL frontTank IS "topTank".  // Tank at the front of the ship
	LOCAL rearTank IS "botTank".   // Tank at the rear of the ship

	LOCAL offsetInitial to VDOT(shipBoundsParam:ABSCENTER, SHIP:FACING:VECTOR).
	if abs(offsetInitial) < 0.25 {
		PRINT "BalanceFuel: threshold > CoM=" + round(offsetInitial, 2) + "m".
		return.
	}
	PRINT "BalanceFuel: started - CoM=" + ROUND(offsetInitial, 2) + "m".
	
	// Determine source, destination based on offset direction
	LOCAL sourceTank to choose rearTank if offsetInitial > 0 else frontTank.
	LOCAL destTank IS choose frontTank if offsetInitial > 0 else rearTank.
	
	// Create fuel transfers
	LOCAL fuelTransfer IS TRANSFERALL("liquidfuel", SHIP:PARTSDUBBED(sourceTank), SHIP:PARTSDUBBED(destTank)).
	LOCAL oxidizerTransfer IS TRANSFERALL("oxidizer", SHIP:PARTSDUBBED(sourceTank), SHIP:PARTSDUBBED(destTank)).
	
	SET fuelTransfer:ACTIVE TO TRUE.
	SET oxidizerTransfer:ACTIVE TO TRUE.
	
	LOCAL offset IS offsetInitial.
	wait until true. //wait physics tick

	LOCAL balancedOrTransferComplete to false.
	UNTIL balancedOrTransferComplete {
		local offsetNew TO VDOT(shipBoundsParam:ABSCENTER, SHIP:FACING:VECTOR).
		local offsetDelta to offsetNew - offset.  
		set offset TO offsetNew.
		DebugList:debugKeyValue("CoM Offset", ROUND(offset, 2) + "m").
		DebugList:debugKeyValue("delta", ROUND(offsetDelta, 2) + "m/iteration").
				
		IF fuelTransfer:ACTIVE = FALSE
			or oxidizerTransfer:ACTIVE = FALSE
			or (offsetInitial > 0 and offset < -offsetDelta/2)
			or (offsetInitial < 0 and offset > -offsetDelta/2) {
			set fuelTransfer:ACTIVE to false.
			set oxidizerTransfer:ACTIVE to false.
			set balancedOrTransferComplete TO TRUE.
		}
		else {
			wait until true. //wait physics tick
			set i to i + 1.
		}
	}
	
	set offset to VDOT(shipBoundsParam:ABSCENTER, SHIP:FACING:VECTOR).
	PRINT "BalanceFuel: i=" + round(i) + " t=" + round(TIME:SECONDS - t0, 1) + "s CoM=" + ROUND(offset, 2) + "m".
}