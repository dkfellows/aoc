package require Tcl

proc split-data {input} {
	global DATA W H
	set DATA [lmap r [split [string trim $input] "\n"] {split [string trim $r] ""}]
	set H [llength $DATA]
	set W [llength [lindex $DATA 0]]
}

proc tree-at {x y} {
	global DATA
	# Tcl trick: no bounds check required
	expr {[lindex $DATA $y $x] eq "#"}
}

proc square-at {x y dx dy} {
	expr {
		[::tree-at $x $y] &&
		[::tree-at [expr {$x + $dx}] [expr {$y + $dy}]] &&
		[::tree-at [expr {$x + $dx - $dy}] [expr {$y + $dy + $dx}]] &&
		[::tree-at [expr {$x - $dy}] [expr {$y + $dx}]]
	}
}

proc count-squares-rotated {} {
	global W H
	set count 0
	set limit [expr {min($H, $W)}]
	for {set size $limit} {$size > 0} {incr size -1} {
		for {set size2 0} {$size2 < $limit} {incr size2} {
			for {set y 0} {$y < $H} {incr y} {
				for {set x 0} {$x < $W} {incr x} {
					if {[::square-at $x $y $size $size2]} {
						incr count
					}
				}
			}
		}
	}
	return $count
}

split-data [read [open [lindex $argv 0]]]
puts [::count-squares-rotated]
