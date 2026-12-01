// Creates an object that manages fuel transfers between parts in a ship.
// It allows for transferring fuel and other resources between parts with
// specific tags, and keeps track of active transfers.

// Usage:
// GLOBAL FuelSystem IS FuelManager().
// FuelSystem:transferFuel("botTank", "topTank").
// FuelSystem:transferResource("monopropellant", "mpTank1", "mpTank2").
// FuelSystem:stopAllTransfers().

FUNCTION FuelManager {
	// Private variables
	LOCAL _activeTransfers IS LIST().
	
	// Helper function to create a new transfer
	FUNCTION CreateTransfer {
		PARAMETER resourceType, sourcePartList, destPartList.
		
		LOCAL fuelTransfer IS TRANSFERALL(resourceType, sourcePartList, destPartList).
		SET fuelTransfer:ACTIVE TO TRUE.
		_activeTransfers:ADD(fuelTransfer).
		
		RETURN fuelTransfer.
	}
	
	// Public interface
	RETURN LEXICON(
		"transferFuel", {
			PARAMETER sourceTag, destinationTag.
			
			LOCAL sourceParts IS SHIP:PARTSDUBBED(sourceTag).
			LOCAL destinationParts IS SHIP:PARTSDUBBED(destinationTag).
			print "TransferFuel from " + sourceTag + " to " + destinationTag.
			
			// Start transfers for both fuel types
			LOCAL liquidTransfer IS CreateTransfer("liquidfuel", sourceParts, destinationParts).
			LOCAL oxidizerTransfer IS CreateTransfer("oxidizer", sourceParts, destinationParts).
			
			RETURN LEXICON(
				"liquidTransfer", liquidTransfer,
				"oxidizerTransfer", oxidizerTransfer
			).
		},
		
		"transferResource", {
			PARAMETER resourceType, sourceTag, destinationTag.
			
			LOCAL sourceParts IS SHIP:PARTSDUBBED(sourceTag).
			LOCAL destinationParts IS SHIP:PARTSDUBBED(destinationTag).
			
			RETURN CreateTransfer(resourceType, sourceParts, destinationParts).
		},
		
		"stopAllTransfers", {
			FOR fuelTransfer IN _activeTransfers {
					IF fuelTransfer:ACTIVE {
							SET fuelTransfer:ACTIVE TO FALSE.
					}
			}
			SET _activeTransfers TO LIST().
		},
		
		"getActiveTransfers", {
			RETURN _activeTransfers.
		},

		"hasActiveTransfers", {
			for fuelTransfer in _activeTransfers {
				if fuelTransfer:ACTIVE {
					return true.
				}
			}
			return false.
		}
	).
}
