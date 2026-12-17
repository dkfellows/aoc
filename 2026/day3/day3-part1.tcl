package require Tcl 9.1

proc split-data {input} {
	global DATA W H
	set DATA [lmap r [split [string trim $input] "\n"] {split [string trim $r] ""}]
	set H [llength $DATA]
	set W [llength [lindex $DATA 0]]
}

proc square-at {x y size} {
	global DATA
	expr {
		[lindex $DATA $y $x] eq "#" &&
		[lindex $DATA [expr {$x + $size}] $y] eq "#" &&
		[lindex $DATA $x [expr {$y + $size}]] eq "#" &&
		[lindex $DATA [expr {$x + $size}] [expr {$y + $size}]] eq "#"
	}
}

proc count-squares {} {
	global W H
	set count 0
	foreach size [lseq [expr {min($H, $W)}] .. 1] {
		foreach y [lseq 0 .. [expr {$H - $size}]] {
			foreach x [lseq 0 .. [expr {$W - $size}]] {
				incr count [::square-at $x $y $size]
			}
		}
	}
	return $count
}

split-data [readFile [lindex $argv 0]]
puts [::count-squares]
