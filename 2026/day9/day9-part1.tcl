package require Tcl 9.1

source [file join [file dirname [info script]] day9-support.tcl]

# Positive and negative assertions about cells in each direction
proc up.yes {x y} {expr {[lindex $::grid [expr {$y-1}] $x] in {| F 7}}}
proc up.no {x y} {expr {[lindex $::grid [expr {$y-1}] $x] ni {. | F 7}}}

proc down.yes {x y} {expr {[lindex $::grid [expr {$y+1}] $x] in {| L J}}}
proc down.no {x y} {expr {[lindex $::grid [expr {$y+1}] $x] ni {. | L J}}}

proc left.yes {x y} {expr {[lindex $::grid $y [expr {$x-1}]] in {- F L}}}
proc left.no {x y} {expr {[lindex $::grid $y [expr {$x-1}]] ni {. - F L}}}

proc right.yes {x y} {expr {[lindex $::grid $y [expr {$x+1}]] in {- J 7}}}
proc right.no {x y} {expr {[lindex $::grid $y [expr {$x+1}]] ni {. - J 7}}}

# Do a pass of all undetermined cells and fill in ones we can know.
# Return the number of places we filled in.
proc fill-in {} {
	global grid undetermined
	# For each character we can fill, what two things imply it if present,
	# and what two things imply it if absent.
	set FILLS {
		|   up   down  left right
		-   left right up   down
		F   down right up   left
		7   down left  up   right
		L   up   right down left
		J   up   left  down right
	}
	set remove [list]
	foreach {x y} $undetermined i [lseq 0 to [expr {[llength $undetermined] - 1}] by 2] {
		if {[lindex $grid $y $x] ne "."} {continue}
		foreach {add dp1 dp2 dn1 dn2} $FILLS {
			if {[$dp1.yes $x $y] && [$dp2.yes $x $y] || [$dn1.no $x $y] && [$dn2.no $x $y]} {
				lappend remove $i [incr i]
				lset grid $y $x $add
				break
			}
		}
	}
	lremove undetermined {*}$remove
	return [expr {[llength $remove] / 2}]
}

::parse-input-maze [lindex $argv 0]
# Iterate until the result stabilises.
while {[::fill-in]} {puts -nonewline stderr .}
puts stderr ""
puts [::evaluate-maze]
