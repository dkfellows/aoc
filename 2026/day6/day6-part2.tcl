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
	set seen [dict create $source [set distance 0]]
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

set ANCHORS {
    1 {47 30}
    2 {29 59}
    3 {56 35}
}
set ORIENTATIONS {
	{coord {lassign $coord x y; list [expr { $x}] [expr { $y}]}}
	{coord {lassign $coord x y; list [expr {-$y}] [expr { $x}]}}
	{coord {lassign $coord x y; list [expr {-$x}] [expr {-$y}]}}
	{coord {lassign $coord x y; list [expr { $y}] [expr {-$x}]}}
	{coord {lassign $coord x y; list [expr {-$x}] [expr { $y}]}}
	{coord {lassign $coord x y; list [expr {-$y}] [expr {-$x}]}}
	{coord {lassign $coord x y; list [expr { $x}] [expr {-$y}]}}
	{coord {lassign $coord x y; list [expr { $y}] [expr { $x}]}}
}

proc apply-orientation {orient coords tx ty node} {
	lassign [apply $orient [dict get $coords $node]] x y
	list [expr {$x + $tx}] [expr {$y + $ty}]
}

proc find-at {connections {target 2026}} {
	global ANCHORS ORIENTATIONS
	lassign [::classify $connections] corners sides mids
	set size [expr {isqrt([dict size $connections])}]
	set side [expr {$size - 1}]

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

	foreach orient $ORIENTATIONS {
		lassign [apply $orient [dict get $coords 1]] x y
		lassign [dict get $ANCHORS 1] x1 y1
		set absolute [list $orient $coords [expr {$x1 - $x}] [expr {$y1 - $y}]]
		if {[tcl::mathop::& {*}[lmap node [dict keys $ANCHORS] {
			expr {[apply-orientation {*}$absolute $node] eq [dict get $ANCHORS $node]}
		}]]} {
			return [apply-orientation {*}$absolute $target]
		}
	}
	error "unmapped"
}

puts [join [::find-at [::parse-connections [readFile [lindex $argv 0]]]] ","]
