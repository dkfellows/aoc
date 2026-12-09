package require Tcl 9.1

source [file join [file dirname [info script]] day9-support.tcl]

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
}
Direction create up 0 -1 {| F 7}
Direction create down 0 1 {| L J}
Direction create left -1 0 {- F L}
Direction create right 1 0 {- J 7}

# Do a pass of all undetermined cells and fill in ones we can know.
# Return the number of places we filled in.
proc fill-in {} {
	global grid undetermined
	# For each character we can fill, what two things imply it if present,
	# and what two things imply it if absent.
	const FILLS {
		|   up   down  left right
		-   left right up   down
		F   down right up   left
		7   down left  up   right
		L   up   right down left
		J   up   left  down right
	}
	set remove [list]
	foreach {x y} $undetermined i [lseq 0 to [expr {[llength $undetermined] - 1}] by 2] {
		foreach {add dp1 dp2 dn1 dn2} $FILLS {
			if {[$dp1 yes $x $y] && [$dp2 yes $x $y] || [$dn1 no $x $y] && [$dn2 no $x $y]} {
				lappend remove $i [incr i]
				lset grid $y $x $add
				break
			}
		}
	}
	set undetermined [lremove $undetermined {*}$remove]
	return [expr {[llength $remove] / 2}]
}

::parse-input-maze [lindex $argv 0]
# Iterate until the result stabilises.
while {[::fill-in]} {puts -nonewline stderr .}
puts stderr ""
puts [::evaluate-maze]
