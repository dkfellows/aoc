package require Tcl 9.1

oo::class create Inst {
	variable x y
	constructor {op delta {cond {}} {cmp 0}} {
		set x $delta
		set y $cmp
		# Delegate to right method implementation
		switch $op$cond {
			+  {oo::objdefine [self] forward apply-op my A+X}
			-  {oo::objdefine [self] forward apply-op my X-A}
			+> {oo::objdefine [self] forward apply-op my A+Xif>Y}
			+< {oo::objdefine [self] forward apply-op my A+Xif<Y}
			-> {oo::objdefine [self] forward apply-op my X-Aif>Y}
			-< {oo::objdefine [self] forward apply-op my X-Aif<Y}
			default {error "unrecognised operation"}
		}
	}

	method apply-op {acc} {error unimplemented}
}

proc parse-d11-input {filename instImpl} {
	lassign {} v x y c
	set insts [list]
	foreachLine line $filename {
		switch -regexp -matchvar v $line {
			{^acc = acc \+ (-?\d+)$} {lappend insts [$instImpl new + [lindex $v 1]]}
			{^acc = (-?\d+) - acc$} {lappend insts [$instImpl new - [lindex $v 1]]}
			{^acc = acc \+ (-?\d+) if acc ([<>]) (-?\d+)$} {
				lassign $v - x c y
				lappend insts [$instImpl new + $x $c $y]
			}
			{^acc = (-?\d+) - acc if acc ([<>]) (-?\d+)$} {
				lassign $v - x c y
				lappend insts [$instImpl new - $x $c $y]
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
