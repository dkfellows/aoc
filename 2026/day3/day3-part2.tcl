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
	foreach size [lseq $limit .. 1] {
		foreach size2 [lseq 0 .. [expr {$limit - 1}]] {
			foreach y [lseq 0 .. [expr {$H - $size - $size2}]] {
				foreach x [lseq 0 .. [expr {$W - $size}]] {
					incr count [::square-at $x $y $size $size2]
				}
			}
		}
	}
	return $count
}

split-data [readFile [lindex $argv 0]]
puts [::count-squares-rotated]
