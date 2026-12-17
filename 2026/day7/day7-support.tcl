package require Tcl 9.1

proc parse-loc-instructions {inputFile} {
	lassign "" v delta dx dy target from result
	foreachLine line $inputFile {
		if {$line eq ""} {continue}
		switch -regexp -matchvar v $line {
			{^(\w+) is at (\d+),(\d+)$} {
				lappend result [list at {*}[lrange $v 1 end]]
			}
			{^(\w+) is ([-+]?\d+,[-+]?\d+) from (\w+)$} {
				lassign $v - target delta from
				scan $delta "%d,%d" dx dy
				lappend result [list delta $target $dx $dy $from]
			}
			{^(\w+) is between (\w+) and (\w+)$} {
				lappend result [list mid {*}[lrange $v 1 end]]
			}
			default {
				error "unparsed line: $line"
			}
		}
	}
	return $result
}
