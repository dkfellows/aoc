package require Tcl 9.1

# The reverse instruction. Works with ranges, as pairwise list.
oo::class create Inst {
	variable x y
	constructor {op delta {cond {}} {cmp 0}} {
		set x $delta
		set y $cmp
		# Delegate to right method implementation
		switch $op$cond {
			+  {oo::objdefine [self] forward apply-rev-op my A+X}
			-  {oo::objdefine [self] forward apply-rev-op my X-A}
			+> {oo::objdefine [self] forward apply-rev-op my A+Xif>Y}
			+< {oo::objdefine [self] forward apply-rev-op my A+Xif<Y}
			-> {oo::objdefine [self] forward apply-rev-op my X-Aif>Y}
			-< {oo::objdefine [self] forward apply-rev-op my X-Aif<Y}
			default {error "unrecognised operation"}
		}
	}

	# Merge adjacent and overlapping ranges. ESSENTIAL!
	method Merge accs {
		set newaccs [list]
		foreach {a1 a2} [lsort -stride 2 -integer -index 0 $accs] {
			if {[llength $newaccs] && $a1 <= [lindex $newaccs end] + 1} {
				lset newaccs end [expr {max([lindex $newaccs end], $a2)}]
			} else {
				lappend newaccs $a1 $a2
			}
		}
		return $newaccs
	}

	method apply-rev-op {accs} {error unimplemented}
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
		my Merge $result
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
		my Merge $result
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
		my Merge $result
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
		my Merge $result
	}
}

proc parse-d11-input {filename} {
	lassign {} v x y c
	set insts [list]
	foreachLine line $filename {
		switch -regexp -matchvar v $line {
			{^acc = acc \+ (-?\d+)$} {lappend insts [Inst new + [lindex $v 1]]}
			{^acc = (-?\d+) - acc$} {lappend insts [Inst new - [lindex $v 1]]}
			{^acc = acc \+ (-?\d+) if acc ([<>]) (-?\d+)$} {
				lassign $v - x c y
				lappend insts [Inst new + $x $c $y]
			}
			{^acc = (-?\d+) - acc if acc ([<>]) (-?\d+)$} {
				lassign $v - x c y
				lappend insts [Inst new - $x $c $y]
			}
			{^$} {
				# Skip blank lines
			}
			default {
				error "bad instruction: $line"
			}
		}
	}
	return $insts
}

proc reverse-instructions {insts} {
	set accs [list 2026 2026]
	foreach i [lreverse $insts] {
		set accs [$i apply-rev-op $accs]
	}
	set count 0
	foreach {a1 a2} $accs {
		incr count [expr {$a2 - $a1 + 1}]
	}
	return $count
}

set insts [::parse-d11-input [lindex $argv 0]]
puts [::reverse-instructions $insts]
