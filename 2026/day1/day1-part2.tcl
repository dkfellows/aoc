package require Tcl 9.1

proc sort-by-frequency {items} {
	set count {}
	foreach item $items {dict incr count $item}
	return [lsort -stride 2 -index 1 -integer -decreasing $count]
}

proc gen-mult-smallest {items} {
	lassign [lreverse [sort-by-frequency $items]] - v1 - v2 - v3
	return [expr {$v1 * $v2 * $v3}]
}

puts [gen-mult-smallest [readFile [lindex $argv 0]]]
