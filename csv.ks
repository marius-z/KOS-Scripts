run once "file.ks".

// These functions are used to write data to a CSV file.
// TODO: headers might be initialized with a string
//      - split headers when using string
//			- check header & data length
//			- only allows one active file (_file) - could use lexicon to handle one file per instance
// HACK: headers are not checked
// USAGE:
// 			CsvInit("newfile").
// 			CsvWriteHeaderString("dLngFactor, vLngFactor, lngFactor").
// 			CsvWriteData(List(dLngFactor, vLngFactor, lngFactor)).

LOCAL _file IS false. // OpenOrCreateNew("kOS.csv").
LOCAL _headers IS false. // LIST("Col1", "Col2", "Col3").

function CsvInit {
	parameter filepath.
	parameter addCsvExtension is true.

	if addCsvExtension {
		SET filePath to filePath + ".csv".
	}
	SET _file to File_OpenOrCreate(filepath). //example
}

function CsvWriteHeaders {
	parameter headers.
		
	SET _headers to headers.
	LOCAL headerString is "".
	FOR header IN _headers {
		SET headerString to headerString + header + ", ".
	}
	
	CsvWriteHeaderString(headerString).
}

function CsvWriteHeaderString {
	parameter headerString.

	if not CsvFileValid() {
		return.
	}
	_file:WRITELN(headerString).
	SET _headers to true. // HACK: headers are not checked
	// TODO: headers might be initialized with a string
	// SET _headers TO headerString:split(", "). 
}

function CsvWriteData {
	parameter data.
	
	LOCAL dataString is "".
	FOR datum IN data {
		SET dataString to dataString + datum + ", ".
	}
	
	CsvWriteDataString(dataString).
}

function CsvWriteDataString {
	parameter dataString.

	if not CsvFileValid() or not CsvHeaderValid() {
		return.
	}
	_file:WRITELN(dataString).
}

function CsvFileValid {
	if _file:typename = "boolean" {
		PRINT "CSV file not initialized.".
		return false.
	}
	else {
		return true.
	}
}

function CsvHeaderValid {
	if _headers:typename = "boolean" and not _headers { // HACK: headers are not checked when true
		PRINT "CSV headers not initialized.".
		return false.
	}
	else {
		return true.
	}
}