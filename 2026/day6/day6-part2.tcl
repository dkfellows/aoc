package require Tcl 9.1

source [file join [file dirname [info script]] day6-support.tcl]

proc apply-orientation {orient coords tx ty node} {
	lassign [apply $orient [dict get $coords $node]] x y
	list [expr {$x + $tx}] [expr {$y + $ty}]
}

# Note that these coords are possibly reflected and rotated from the real
# ones, and are definitely offset too.
proc generate-relative-coords {connections} {
	lassign [::classify $connections] corners
	set side [expr {isqrt([dict size $connections]) - 1}]

	# Arbitrary origin corner
	set a [lindex $corners 0]
	set da [::manhattan-distances $connections $a]
	set b [lindex [lfilter b $corners {expr {[dict get $da $b] == $side}}] 0]
	set db [::manhattan-distances $connections $b]

	set coords [dict create]
	foreach node [dict keys $connections] {
		set x [expr {([dict get $da $node] - [dict get $db $node] + $side) / 2}]
		set y [expr {[dict get $da $node] - $x}]
		dict set coords $node [list $x $y]
	}

	return $coords
}

proc find-at {connections {target 2026} {anchors {1 {47 30} 2 {29 59} 3 {56 35}}}} {
	# List of lambda terms for rotating/reflecting the coordinates.
	const ORIENTATIONS {
		{coord {lassign $coord x y; list [expr { $x}] [expr { $y}]}}
		{coord {lassign $coord x y; list [expr {-$y}] [expr { $x}]}}
		{coord {lassign $coord x y; list [expr {-$x}] [expr {-$y}]}}
		{coord {lassign $coord x y; list [expr { $y}] [expr {-$x}]}}
		{coord {lassign $coord x y; list [expr {-$x}] [expr { $y}]}}
		{coord {lassign $coord x y; list [expr {-$y}] [expr {-$x}]}}
		{coord {lassign $coord x y; list [expr { $x}] [expr {-$y}]}}
		{coord {lassign $coord x y; list [expr { $y}] [expr { $x}]}}
	}

	set coords [::generate-relative-coords $connections]
	foreach orient $ORIENTATIONS {
		# Define the actual orientation mapping rule.
		lassign [apply $orient [dict get $coords 1]] x y
		lassign [dict get $anchors 1] x1 y1
		set o [list $orient $coords [expr {$x1 - $x}] [expr {$y1 - $y}]]
		# If all anchors go to the right coordinates...
		if {[tcl::mathop::& {*}[lmap node [dict keys $anchors] {
			expr {[apply-orientation {*}$o $node] eq [dict get $anchors $node]}
		}]]} {
			# ... we can locate the target!
			return [apply-orientation {*}$o $target]
		}
	}
	error "unmapped"
}

puts [join [::find-at [::parse-connections [readFile [lindex $argv 0]]]] ","]
