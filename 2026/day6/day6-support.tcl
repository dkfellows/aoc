package require Tcl 9.1

# Parse the input format for the day to make a connectivity matrix dict.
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

# Classify the nodes of the graph: corners, edges, interior.
proc classify {connections} {
	set buckets [lrepeat 5 [list]]
	dict for {node items} $connections {
		lset buckets [dict size $items] end+1 $node
	}
	lrange $buckets 2 end
}

# Compute the manhattan distance to all nodes from a source node.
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
