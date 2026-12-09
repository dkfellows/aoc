package require Tcl 9.1

proc parse-input-maze {filename} {
	variable grid [list] undetermined [list]
	set y 0
	foreachLine line $filename {
		if {$line eq ""} {continue}
		lappend grid [set chars [split $line ""]]
		foreach ch $chars x [lseq [llength $chars]] {
			if {$ch eq "."} {
				lappend undetermined $x $y
			}
		}
		incr y
	}
}

proc print-out-maze {} {
	global grid
	puts [join [lmap row $grid {join $row ""}] \n]
}

proc evaluate-maze {} {
	global grid
	array set BASE {
		. 0
		# 0
		| 2
		- 3
		F 5
		7 7
		L 11
		J 13
	}
	set sum 0
	foreach row $grid y [lseq [llength $grid]] {
		foreach ch $row x [lseq [llength $row]] {
			incr sum [expr {$BASE($ch) * (1 + $y + 1000 * $x)}]
		}
	}
	return $sum
}
