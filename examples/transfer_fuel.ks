
FUNCTION transfer_fuel {
	parameter sourceTag IS "botTank".
	parameter destinationTag IS "topTank".

	SET sourceParts to SHIP:partsdubbed(sourceTag).
	SET destinationParts to SHIP:PARTSDUBBED(destinationTag).
	GLOBAL foo TO TRANSFERALL("liquidfuel", sourceParts, destinationParts).
	SET foo:ACTIVE to TRUE.
	GLOBAL foo2 TO TRANSFERALL("oxidizer", sourceParts, destinationParts).
	SET foo2:ACTIVE to TRUE.
}