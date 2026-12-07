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

proc process-instructions-find {instrs target} {
	foreach i $instrs {
		if {[lindex $i 1] ne $target} {continue}
		switch [lindex $i 0] {
			at {
				return [lrange $i 2 end]
			}
			delta {
				lassign $i - - dx dy from
				lassign [::process-instructions-find $instrs $from] x y
				return [list [expr {$x + $dx}] [expr {$y + $dy}]]
			}
			mid {
				lassign $i - - a b
				lassign [::process-instructions-find $instrs $a] x1 y1
				lassign [::process-instructions-find $instrs $b] x2 y2
				return [list [expr {($x1 + $x2) / 2}] [expr {($y1 + $y2) / 2}]]
			}
			default {error unreachable}
		}
	}
	error "no instruction for $target"
}

set instrs [::parse-loc-instructions [lindex $argv 0]]
puts "SHOVEL = [join [::process-instructions-find $instrs SHOVEL] "\,"]"
