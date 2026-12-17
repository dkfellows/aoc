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

# Positive and negative assertions about cells in each direction
oo::class create Direction {
	variable grid dx dy posSet negSet
	constructor {x y set} {
		const dx $x; const dy $y
		const posSet $set; const negSet [list . {*}$set]
		my eval {upvar 0 ::grid grid}
	}

	# Can there be a connection in this direction from the given cell?
	method yes {x y} {
		expr {[lindex $grid [expr {$y + $dy}] [expr {$x + $dx}]] in $posSet}
	}
	# Must there not be a connection in this direction from the given cell?
	method no {x y} {
		expr {[lindex $grid [expr {$y + $dy}] [expr {$x + $dx}]] ni $negSet}
	}
	# There might be a connection in this direction from the given cell?
	method maybe {x y} {
		expr {[lindex $grid [expr {$y + $dy}] [expr {$x + $dx}]] eq "."}
	}

	method delta {x y} {
		list [expr {$x + $dx}] [expr {$y + $dy}]
	}
}
Direction create up 0 -1 {| F 7}
Direction create down 0 1 {| L J}
Direction create left -1 0 {- F L}
Direction create right 1 0 {- J 7}
