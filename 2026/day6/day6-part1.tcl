package require Tcl 9.1

proc parse-connections {input} {
	set connections [dict create]
	foreach line [split $input "\n"] {
		if {![llength $line]} {continue}
		lassign [split $line "-"] from to
		set to [split $to ","]
		foreach item $to {
			dict set connections $from $item 1
			dict set connections $item $from 1
		}
	}
	return $connections
}

proc classify {connections} {
	set buckets [lrepeat 5 [list]]
	dict for {node items} $connections {
		lset buckets [dict size $items] end+1 $node
	}
	lrange $buckets 2 end
}

proc manhattan-distances {connections source} {
	set item [set nextitem {}]
	set seen [dict create $source 0]
	for {set current [list $source]} {[llength $current]} {set current $next} {
		incr distance
		set next [list]
		foreach item $current {
			foreach nextitem [dict keys [dict get $connections $item]] {
				if {![dict exists $seen $nextitem]} {
					lappend next $nextitem
					dict set seen $nextitem $distance
				}
			}
		}
	}
	return $seen
}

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
