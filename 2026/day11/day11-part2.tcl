package require Tcl 9.1

source [file join [file dirname [info script]] day11-support.tcl]

# Merge adjacent and overlapping ranges. ESSENTIAL!
proc Merge accs {
	set new [list]
	# Go through the ranges *in order*.
	foreach {a1 a2} [lsort -stride 2 -integer -index 0 $accs] {
		if {[llength $new] && $a1 <= [lindex $new end] + 1} {
			# Update current terminal range end.
			lset new end [expr {max([lindex $new end], $a2)}]
		} else {
			# Add a new range; this doesn't overlap with smaller ones.
			lappend new $a1 $a2
		}
	}
	return $new
}

# The reverse instructions. Works with ranges, as pairwise list.
# Each pair is strictly ordered so that $first<=$second.
# The list of pairs uses TWO elements per range.
oo::class create RevInst {
	superclass Inst
	variable x y

	method A+X {accs} {
		# Move both ends the same way
		lmap a $accs {expr {$a - $x}}
	}
	method X-A {accs} {
		set result {}
		foreach {a1 a2} $accs {
			lappend result [expr {$x - $a2}] [expr {$x - $a1}]
		}
		return $result
	}
	method A+Xif>Y {accs} {
		set result {}
		foreach {a1 a2} $accs {
			set x1 [expr {max($a1 - $x, $y + 1)}]
			set y1 [expr {$a2 - $x}]
			if {$x1 <= $y1} {
				lappend result $x1 $y1
			}
			set y2 [expr {min($a2, $y)}]
			if {$a1 <= $y2} {
				lappend result $a1 $y2
			}
		}
		Merge $result
	}
	method A+Xif<Y {accs} {
		set result {}
		foreach {a1 a2} $accs {
			set x1 [expr {$a1 - $x}]
			set y1 [expr {min($a2 - $x, $y - 1)}]
			if {$x1 <= $y1} {
				lappend result $x1 $y1
			}
			set x2 [expr {max($a1, $y)}]
			if {$x2 <= $a2} {
				lappend result $x2 $a2
			}
		}
		Merge $result
	}
	method X-Aif>Y {accs} {
		set result {}
		foreach {a1 a2} $accs {
			set y1 [expr {$x - $a1}]
			set x1 [expr {max($x - $a2, $y + 1)}]
			if {$x1 <= $y1} {
				lappend result $x1 $y1
			}
			set y2 [expr {min($a2, $y)}]
			if {$a1 <= $y2} {
				lappend result $a1 $y2
			}
		}
		Merge $result
	}
	method X-Aif<Y {accs} {
		set result {}
		foreach {a1 a2} $accs {
			set x1 [expr {$x - $a2}]
			set y1 [expr {$x - $a1}]
			set y1 [expr {min($y1, $y - 1)}]
			if {$x1 <= $y1} {
				lappend result $x1 $y1
			}
			set x2 [expr {max($a1, $y)}]
			if {$x2 <= $a2} {
				lappend result $x2 $a2
			}
		}
		Merge $result
	}
}

# Apply an instruction sequence in the reverse direction.
proc reverse-instructions {insts} {
	set accs [list 2026 2026]
	foreach i [lreverse $insts] {
		set accs [$i apply-op $accs]
	}
	# Convert list of ranges to total length of all ranges.
	tcl::mathop::+ {*}[lmap {a1 a2} $accs {expr {$a2 - $a1 + 1}}]
}

set insts [::parse-d11-input [lindex $argv 0] RevInst]
puts [::reverse-instructions $insts]
