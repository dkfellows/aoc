package require Tcl 9.1

proc split-data {input} {
	global DATA W H
	set DATA [lmap r [split [string trim $input] "\n"] {split [string trim $r] ""}]
	set H [llength $DATA]
	set W [llength [lindex $DATA 0]]
}

proc tree-at {x y} {
	global DATA
	expr {[lindex $DATA $y $x] eq "#"}
}

proc count-squares {} {
	global W H
	set count 0
	for {set size [expr {min($H, $W)}]} {$size > 0} {incr size -1} {
		for {set y 0} {$y + $size < $H} {incr y} {
			for {set x 0} {$x + $size < $W} {incr x} {
				if {
					[::tree-at $x $y] &&
					[::tree-at [expr {$x + $size}] $y] &&
					[::tree-at $x [expr {$y + $size}]] &&
					[::tree-at [expr {$x + $size}] [expr {$y + $size}]]
				} then {
					incr count
				}
			}
		}
	}
	return $count
}

split-data [readFile [lindex $argv 0]]
puts [::count-squares]
