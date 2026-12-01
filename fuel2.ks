run once "System.ks".
run once "DebugList.ks".
run once "FuelManager.ks".
run once "QuickSort.ks".

FUNCTION BalanceFuel2 {
	parameter _fuelTankNames is list().
	parameter _shipBounds is ship:bounds.

	LOCAL _frontTank IS ship:parts[0].  // Tank at the front of the ship
	LOCAL _rearTank IS ship:parts[0].   // Tank at the rear of the ship
	local _fuelTankBounds is lexicon().
	local _fuelTanksSorted is lexicon().
	local _transfersReverse to list().
	local _transfersForward to list().

	Initialize().

	function Initialize {
		// Create a list to store tank information
    local tankOffsetAndPart is lexicon().
    for tankName in _fuelTankNames {
			for tankPart in SHIP:PARTSDUBBED(tankName) {
				local tankBounds to tankPart:bounds.
				local tankOffset to VDOT(tankBounds:abscenter, SHIP:FACING:VECTOR).
				tankOffsetAndPart:add(tankOffset, tankPart).
				_fuelTankBounds:add(tankPart:cid, tankBounds).
			}
    }

    // Sort the offsets to create an ordered list of tanks
		local sortedKeys to sortAscending(tankOffsetAndPart:keys).
    for key in sortedKeys {
			local tankPart to tankOffsetAndPart[key].
			_fuelTanksSorted:add(tankPart:cid, tankPart).
    }
		
		{//_transfersForward
			local forwardIterator to _fuelTanksSorted:keys:iterator.
			forwardIterator:next.
			local lastPart to _fuelTanksSorted[forwardIterator:value].
			until not forwardIterator:next {
				local thisPart to _fuelTanksSorted[forwardIterator:value].
				_transfersForward:add(TRANSFERALL("LiquidFuel", lastPart, thisPart)).
				_transfersForward:add(TRANSFERALL("Oxidizer", lastPart, thisPart)).
				set lastPart to thisPart.
			}
		}
		{//_transfersReverse
			local reverseIterator to _fuelTanksSorted:keys:reverseIterator.
			reverseIterator:next.
			local lastPart to _fuelTanksSorted[reverseIterator:value].
			until not reverseIterator:next {
				local thisPart to _fuelTanksSorted[reverseIterator:value].
				_transfersReverse:add(TRANSFERALL("LiquidFuel", lastPart, thisPart)).
				_transfersReverse:add(TRANSFERALL("Oxidizer", lastPart, thisPart)).
				set lastPart to thisPart.
			}
		}
	}

	local _comTarget to 0.
	local _comLast to 0.
	local _deltaLast to 0.

	function BalanceSync {
		parameter offsetTarget to 0.
		set _comTarget to offsetTarget.

		set _deltaLast to _comTarget - VDOT(_shipBounds:ABSCENTER, SHIP:FACING:VECTOR).
		if abs(_deltaLast) < 0.25 {
			return.
		}
		// Determine source, destination based on offset direction
		LOCAL sourceTank to choose _rearTank if _deltaLast > 0 else _frontTank.
		LOCAL destTank IS choose _frontTank if _deltaLast > 0 else _rearTank.

		local sourcePart to _fuelTanksSorted[sourceTank:cid].
		local destPart to _fuelTanksSorted[destTank:cid].
		local i to 0.

		until getResouceAmt(sourcePart, "LiquidFuel") > 0.1 and getResouceAmt(sourcePart, "Oxidizer") > 0.1 {
			if i >= _centerTanks:length {
				PRINT "BalanceSync: Source tanks already empty.".
				return.
			}
			set sourcePart to _centerTanks[i].
			set i to i + 1.
		}
		
		set _fuelManager to FuelManager().
		local fuelingTransfers to _fuelManager:TransferFuel(sourcePart:tag, destPart:tag).
		
		set _deltaLast to _deltaLast.
		wait until true. //wait physics tick

		PRINT "BalanceSync: started - CoM=" + ROUND(VDOT(_shipBounds:ABSCENTER, SHIP:FACING:VECTOR), 2) + "m".
		LOCAL balancedOrTransferComplete to false.
		UNTIL balancedOrTransferComplete {
			if BalanceTick() = FALSE {
				set balancedOrTransferComplete to true.
			}
			else {
				wait until true. //wait physics tick
			}
		}
		PRINT "BalanceSync: completed - CoM=" + ROUND(VDOT(_shipBounds:ABSCENTER, SHIP:FACING:VECTOR), 2) + "m".
	}

	function BalanceTick {
		local deltaNew TO _comTarget - VDOT(_shipBounds:ABSCENTER, SHIP:FACING:VECTOR).
		local deltaDelta to deltaNew - _deltaLast.  
		set _deltaLast TO deltaNew.
				
		IF _fuelManager:hasActiveTransfers() = FALSE {
			return false.
		}
		else if (_deltaLast > 0 and _deltaLast < -deltaDelta/2)
			or (_deltaLast < 0 and _deltaLast > -deltaDelta/2) {
			_fuelManager:stopAllTransfers().
			return false.
		}
		return true.
	}
	
	function BalanceAsync {
		parameter offsetTarget to 0.
		set _comTarget to offsetTarget.

		set _deltaLast to _comTarget - VDOT(_shipBounds:ABSCENTER, SHIP:FACING:VECTOR).
		if abs(_deltaLast) < 0.25 {
			return.
		}
		
		// Determine source, destination based on offset direction
		LOCAL sourceTank to choose _rearTank if _deltaLast > 0 else _frontTank.
		LOCAL destTank IS choose _frontTank if _deltaLast > 0 else _rearTank.

		local sourcePart to _fuelTanksSorted[sourceTank:cid].
		local destPart to _fuelTanksSorted[destTank:cid].
		local i to 0.

		until getResouceAmt(sourcePart, "Oxidizer") > 0.01 and getResouceAmt(sourcePart, "LiquidFuel") > 0.01 {
			if i >= _centerTanks:length {
				PRINT "BalanceAsync: Source tanks already empty.".
				return.
			}
			set sourcePart to _centerTanks[i].
			set i to i + 1.
		}
		
		set _fuelManager to FuelManager().
		local fuelingTransfers to _fuelManager:TransferFuel(sourcePart:tag, destPart:tag).
		PRINT "BalanceAsync: started - CoM=" + ROUND(VDOT(_shipBounds:ABSCENTER, SHIP:FACING:VECTOR), 2) + "m".
		when BalanceTick() = FALSE then {
			PRINT "BalanceAsync: completed - CoM=" + ROUND(VDOT(_shipBounds:ABSCENTER, SHIP:FACING:VECTOR), 2) + "m".
		}
	}

	function getResouceAmt {
		parameter part, resName.
		for res in part:RESOURCES {
			if res:NAME = resName {
				return res:AMOUNT.
			}
		}
		return 0.
	}

	function UpdateTarget {
		parameter targetOffset.
		if abs(targetOffset - _comTarget) > 0.1 {
			PRINT "BalanceFuel: target offset threshold not reached".
			return.
		}

		set _comTarget to targetOffset.
	}
	
	function BalanceTargetStep {
		parameter comTarget to 0.
		local centerOfMass to -VDOT(_shipBounds:ABSCENTER, SHIP:FACING:VECTOR).
		DebugList:debugKeyValue("CoM", centerOfMass).
		DebugList:debugKeyValue("_offsetTarget", _comTarget).

		if abs(comTarget - _comTarget) < 0.01 { //no change in target
			return.
		} 
		set _comLast to centerOfMass.
		set _comTarget to comTarget.
		set delta to _comTarget - centerOfMass.
		if abs(delta) < 0.025 { 
			print "BalanceTargetStep: deltaNew offset threshold not reached".
			return.
		}
		DebugList:debugKeyValue("delta", delta).
		if delta > 0 {
			StartForward().
		}
		else {
			StartReverse().
		}
	}
	
	function BalanceCheck {
		local centerOfMass to -VDOT(_shipBounds:ABSCENTER, SHIP:FACING:VECTOR).
		local comDelta to _comLast - centerOfMass.
		set _comLast TO centerOfMass.

		if IsForwardActive() {
			if centerOfMass > _comTarget - abs(comDelta) {
				return true.
			}
			return false.
		}
		else if IsReverseActive() {
			if centerOfMass < _comTarget + abs(comDelta) {
				return true.
			}
			return false.
		}
	}
	
	function StartForward {
		if IsForwardActive() {
			return.
		}
		//PRINT "StartForward: target=" + _comTarget + " - CoM=" + ROUND(-VDOT(_shipBounds:ABSCENTER, SHIP:FACING:VECTOR), 2) + "m".
		if IsReverseActive() {
			EndReverse().
		}
		for fuelTransfer in _transfersForward {
			set fuelTransfer:active to true.
		}
		when BalanceCheck() then {
			EndForward().
			//PRINT "StartForward: completed - CoM=" + ROUND(-VDOT(_shipBounds:ABSCENTER, SHIP:FACING:VECTOR), 2) + "m".
		}
	}
	function EndForward {
		for fuelTransfer in _transfersForward {
			set fuelTransfer:active to false.
		}
	}
	function IsForwardActive {
		for fuelTransfer in _transfersForward {
			if fuelTransfer:active {
				return true.
			}
		}
		return false.
	}

	function StartReverse {
		if IsReverseActive() {
			return.
		}
		//PRINT "StartReverse: target=" + _comTarget + "  - CoM=" + ROUND(-VDOT(_shipBounds:ABSCENTER, SHIP:FACING:VECTOR), 2) + "m".
		if IsForwardActive() {
			EndForward().
		}
		for fuelTransfer in _transfersReverse {
			set fuelTransfer:active to true.
		}
		when BalanceCheck() then {
			EndReverse().
			//PRINT "StartReverse: completed - CoM=" + ROUND(-VDOT(_shipBounds:ABSCENTER, SHIP:FACING:VECTOR), 2) + "m".
		}
	}
	function EndReverse {
		for fuelTransfer in _transfersReverse {
			set fuelTransfer:active to false.
		}
	}
	function IsReverseActive {
		for fuelTransfer in _transfersReverse {
			if fuelTransfer:active {
				return true.
			}
		}
		return false.
	}

	function HasActiveTransfers {
		return IsForwardActive() or IsReverseActive().
	}

	return lexicon(
		"BalanceTargetStep", { parameter offsetTarget. BalanceTargetStep(offsetTarget). },
		"UpdateTarget", { parameter targetOffset. UpdateTarget(targetOffset). },
		"ReInitalize", { Initialize(). },
		"BalanceSync", { parameter targetOffset. BalanceSync(targetOffset). },
		"BalanceAsync", { parameter targetOffset. BalanceAsync(targetOffset). },
		"BalanceTick", { return BalanceTick(). },
		"SetBounds", { parameter newBounds. set _shipBounds to newBounds. },
		"GetBounds", { return _shipBounds. }
	).
}

