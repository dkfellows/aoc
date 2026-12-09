package require Tcl 9.1

source [file join [file dirname [info script]] day9-support.tcl]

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
apply {{} {
	global FILLS DIRS
	foreach {add dp1 dp2 - -} $FILLS {
		set DIRS($add) [list $dp1 $dp2]
	}
}}

proc generate-groups {} {
	global grid DIRS

	set groups {}
	set groupmap {}
	set nextg -1
	foreach row $grid y [lseq [llength $grid]] {
		foreach ch $row x [lseq [llength $row]] {
			if {[info exists DIRS($ch)]} {
				set xy [list $x $y]
				set gs [list]
				foreach d $DIRS($ch) {
					if {[set g [dict getdef $groupmap [$d delta $x $y] -1]] >= 0} {
						lappend gs $g
					}
				}
				if {[llength $gs] < 1} {
					# Start new group
					set thisg [incr nextg]
					dict set groups $thisg [list $xy]
					dict set groupmap $xy $thisg
				} elseif {[llength $gs] == 1} {
					# Extend existing group
					set thisg [lindex $gs 0]
					dict lappend groups $thisg $xy
					dict set groupmap $xy $thisg
				} else {
					# Join two groups
					set thisg [tcl::mathfunc::min {*}$gs]
					set thatg [tcl::mathfunc::max {*}$gs]
					set sites [dict getdef $groups $thatg {}]
					dict lappend groups $thisg $xy {*}$sites
					foreach site [list $xy {*}$sites] {
						dict set groupmap $site $thisg
					}
					dict unset groups $thatg
				}
			}
		}
	}
	set groupends {}
	dict for {thisg members} $groups {
		foreach xy $members {
			foreach d $DIRS([lindex $grid {*}[lreverse $xy]]) {
				if {![dict exists $groupmap [$d delta {*}$xy]]} {
					dict lappend groupends $thisg $xy $d
				}
			}
		}
	}
	return $groupends
}

# Do a pass of all undetermined cells and fill in ones we can know.
# Return the number of places we filled in.
proc fill-in-1 {} {
	global grid undetermined FILLS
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

# Fills in unique extensions of runs of connections where those don't create small loops.
proc fill-in-2 {} {
	global grid undetermined FILLS
	set remove [list]
	set uindices [lseq 0 to [expr {[llength $undetermined] - 1}] by 2]
	dict for {groupid groupend} [::generate-groups] {
		set ends [lmap {ge d} $groupend {$d delta {*}$ge}]
		foreach xy $ends {
			set candidates [lfilter {add dp1 dp2 dn1 dn2} $FILLS {expr {
				[$dp1 yes {*}$xy] && [$dp2 maybe {*}$xy] && [$dp2 delta {*}$xy] ni $ends ||
				[$dp1 maybe {*}$xy] && [$dp2 yes {*}$xy] && [$dp1 delta {*}$xy] ni $ends
			}}]
			if {[llength $candidates] == 1} {
				lset grid {*}[lreverse $xy] [lindex $candidates 0]
				foreach {x y} $undetermined i $uindices {
					if {$xy eq [list $x $y]} {
						lappend remove $i [incr i]
						break
					}
				}
			}
		}
	}
	set undetermined [lremove $undetermined {*}$remove]
	return [expr {[llength $remove] / 2}]
}

::parse-input-maze [lindex $argv 0]

# Iterate until the result stabilises.
while {[::fill-in-1] || [::fill-in-2]} {puts -nonewline stderr .}
puts stderr ""
puts [::evaluate-maze]
