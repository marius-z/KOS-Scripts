run once "System.ks".
run once "QuickSort.ks".
run once "DebugList.ks".

FUNCTION FuelJuggler {
  local _comOffsetTolerance to 0.5.
  local _comTargetUnchangedTolerance to 0.05.

	parameter _fuelTankNames is list().
	parameter _shipBounds is ship:bounds.

	local _fuelTanksSorted to lexicon().
	local _transfersReverse to list().
	local _transfersForward to list().

	Initialize().

	function Initialize {
		if HasActiveTransfers() {
			EndForward().
			EndReverse().
		}
		set _fuelTanksSorted to lexicon().
		set _transfersReverse to list().
		set _transfersForward to list().
		// Create a list to store tank information
    local tankOffsetAndPart is lexicon().
    for tankName in _fuelTankNames {
			for tankPart in SHIP:PARTSDUBBED(tankName) {
				local tankBounds to tankPart:bounds.
				local tankOffset to VDOT(tankBounds:abscenter, SHIP:FACING:VECTOR).
				tankOffsetAndPart:add(tankOffset, tankPart).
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
  local _comTransfer to 0. // -1 for reverse, 1 for forward, 0 for none.

  function BalanceStep {
		parameter comTarget to 0.

		local com to -VDOT(_shipBounds:ABSCENTER, SHIP:FACING:VECTOR).
    local comDelta to com - _comLast.
		local comOffset to comTarget - com.
		local comOffsetTolerated to abs(comOffset) < _comOffsetTolerance.

    if _comTransfer = 0 { // No transfer in progress
      if comOffsetTolerated {
        return.
      }
      if comTarget > com {
        StartForwardAsync().
        set _comTransfer to 1.
      }
      else if comTarget < com {
        StartReverseAsync().
        set _comTransfer to -1.
      }
    }
    else if _comTransfer = 1 { // Forward
      if comOffset < abs(comDelta/1.5) {
        EndForward().
        set _comTransfer to 0.
      }
    }
    else if _comTransfer = -1 { // Reverse
      if comOffset > -abs(comDelta/1.5) {
        EndReverse().
        set _comTransfer to 0.
      }
    }

		set _comLast to com.
		set _comTarget to comTarget.
  }

	function BalanceAsync {
		parameter comTarget to 0.

		local centerOfMass to -VDOT(_shipBounds:ABSCENTER, SHIP:FACING:VECTOR).
		local comOffset to comTarget - centerOfMass.
		local comOffsetTolerated to abs(comOffset) < _comOffsetTolerance.
    local comTargetDelta to comTarget - _comTarget.
    local comTargetUnchanged to abs(comTargetDelta) < _comTargetUnchangedTolerance.
		if comTargetUnchanged and comOffsetTolerated {
			return.
		}
		set _comLast to centerOfMass.
		set _comTarget to comTarget.
    
    if comOffset > 0 {
			StartForwardAsync().
		}
		else {
			StartReverseAsync().
		}
	}
	
	function EndFuelTransferCheck {
		local centerOfMass to -VDOT(_shipBounds:ABSCENTER, SHIP:FACING:VECTOR).
		local comDelta to _comLast - centerOfMass.
		local comOffset to _comTarget - centerOfMass.
		set _comLast TO centerOfMass.

		if IsForwardActive() {
			if comOffset < abs(comDelta/1.5) {
				return true.
			}
		}
		else if IsReverseActive() {
			if comOffset > -abs(comDelta/1.5) {
				return true.
			}
		}
		return false.
	}
	
  /// Forwared
	function StartForwardAsync {
		if IsForwardActive() {
			return.
		}
		else if IsReverseActive() {
			EndReverse().
		}

		for fuelTransfer in _transfersForward {
			set fuelTransfer:active to true.
		}
		when EndFuelTransferCheck() then {
			EndForward().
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

  /// Reverse
	function StartReverseAsync {
		if IsReverseActive() {
			return.
		}
		else if IsForwardActive() {
			EndForward().
		}

		for fuelTransfer in _transfersReverse {
			set fuelTransfer:active to true.
		}
		when EndFuelTransferCheck() then {
			EndReverse().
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
		"BalanceAsync", { parameter offsetTarget. BalanceAsync(offsetTarget). },
		"BalanceStep", { parameter offsetTarget. BalanceStep(offsetTarget). },
		"Initialize", { Initialize(). },
		"SetBounds", { parameter newBounds. set _shipBounds to newBounds. },
		"GetBounds", { return _shipBounds. },
		"HasActiveTransfers", { return HasActiveTransfers(). }
	).
}