package require Tcl 9.1

proc split-data {input} {
	global DATA W H
	set DATA [lmap r [split [string trim $input] "\n"] {split [string trim $r] ""}]
	set H [llength $DATA]
	set W [llength [lindex $DATA 0]]
}

proc square-at {x y dx dy} {
	global DATA
	expr {
		[lindex $DATA $x $y] eq "#" &&
		[lindex $DATA [expr {$x + $dx}] [expr {$y + $dy}]] eq "#" &&
		[lindex $DATA [expr {$x + $dx - $dy}] [expr {$y + $dy + $dx}]] eq "#" &&
		[lindex $DATA [expr {$x - $dy}] [expr {$y + $dx}]] eq "#"
	}
}

proc count-squares-rotated {} {
	global W H
	set count 0
	set limit [expr {min($H, $W)}]
	for {set size $limit} {$size > 0} {incr size -1} {
		for {set size2 0} {$size2 < $limit} {incr size2} {
			for {set y 0} {$y+$size+$size2 < $H} {incr y} {
				for {set x 0} {$x+$size < $W} {incr x} {
					if {[::square-at $x $y $size $size2]} {
						incr count
					}
				}
			}
		}
	}
	return $count
}

split-data [readFile [lindex $argv 0]]
puts [::count-squares-rotated]
