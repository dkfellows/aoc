package require Tcl 9.1

source [file join [file dirname [info script]] day6-support.tcl]

proc find-centre {connections} {
	lassign [::classify $connections] corners - mids
	set dists [lmap c $corners {::manhattan-distances $connections $c}]
	foreach m $mids {
		if {[tcl::mathop::== {*}[lmap dist $dists {dict get $dist $m}]]} {
			return $m
		}
	}
	error "none found"
}

puts [::find-centre [::parse-connections [readFile [lindex $argv 0]]]]
