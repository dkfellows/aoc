package require Tcl 9.1

source [file join [file dirname [info script]] day9-support.tcl]

# Describes for a direction, what its deltas are and what symbols must be there.
const DIRS {
	up     { 0 -1 {| F 7}}
	down   { 0  1 {| L J}}
	left   {-1  0 {- F L}}
	right  { 1  0 {- J 7}}
}

# For each character we can fill, what two things imply it if present, and what two things imply it if absent.
const FILLS {
	|   up   down  left right
	-   left right up   down
	F   down right up   left
	7   down left  up   right
	L   up   right down left
	J   up   left  down right
}

# Do a pass of all undetermined cells and fill in ones we can know.
# Return the number of places we filled in.
proc fill-in {} {
	global grid undetermined FILLS DIRS
	set remove [list]
	foreach {x y} $undetermined i [lseq 0 to [expr {[llength $undetermined] - 1}] by 2] {
		if {[lindex $grid $y $x] ne "."} {continue}
		foreach {add dp1 dp2 dn1 dn2} $FILLS {
			lassign [dict get $DIRS $dp1] dx1 dy1 in1
			lassign [dict get $DIRS $dp2] dx2 dy2 in2
			lassign [dict get $DIRS $dn1] dx3 dy3 in3; lappend in3 .
			lassign [dict get $DIRS $dn2] dx4 dy4 in4; lappend in4 .
			if {
				[lindex $grid [expr {$y+$dy1}] [expr {$x+$dx1}]] in $in1 &&
				[lindex $grid [expr {$y+$dy2}] [expr {$x+$dx2}]] in $in2 ||
				[lindex $grid [expr {$y+$dy3}] [expr {$x+$dx3}]] ni $in3 &&
				[lindex $grid [expr {$y+$dy4}] [expr {$x+$dx4}]] ni $in4
			} then {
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
fconfigure stdout -buffering none
while {[::fill-in]} {
	puts -nonewline .
}
puts ""
puts [::evaluate-maze]
