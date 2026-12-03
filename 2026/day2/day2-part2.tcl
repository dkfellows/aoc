package require Tcl 9.1

proc prep-pattern-distances {pattern} {
	global DISTANCES
	set chars [split $pattern ""]
	foreach c $chars {
		lassign [split $pattern $c] before after
		set d {}
		foreach c2 $chars {
			dict set d [string first $c2 "-$after$before$c"] $c2
		}
		set DISTANCES($c) [lsort -stride 2 -index 0 -integer -decreasing $d]
	}
}

proc rearrange {input {initial "r"}} {
	global DISTANCES
	set count [dict create]
	foreach c [split $input ""] {
		if {[info exist DISTANCES($c)]} {dict incr count $c}
	}
	set n [tcl::mathop::+ {*}[dict values $count]]
	set state $initial
	set distance 0
	for {set i 0} {$i < $n} {incr i} {
		foreach {d c} $DISTANCES($state) {
			if {[dict exists $count $c] && [dict get $count $c] > 0} {
				set state $c
				incr distance $d
				dict incr count $c -1
				break
			}
		}
	}
	return $distance
}

prep-pattern-distances roygbv

puts [rearrange [readFile [lindex $argv 0]]]

# The test cases

# puts rybryb->[::rearrange rybryb]
# puts vrvbvg->[::rearrange vrvbvg]
# puts groovyyoyo->[::rearrange groovyyoyo]
# puts roygbvroygbvroygbv->[::rearrange roygbvroygbvroygbv]
