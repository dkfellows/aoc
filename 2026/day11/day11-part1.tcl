package require Tcl 9.1

# Forward implementation of instructions.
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
	method A+X {acc} {
		expr {$acc + $x}
	}
	method X-A {acc} {
		expr {$x - $acc}
	}
	method A+Xif>Y {acc} {
		expr {$acc>$y ? $acc+$x : $acc}
	}
	method A+Xif<Y {acc} {
		expr {$acc<$y ? $acc+$x : $acc}
	}
	method X-Aif>Y {acc} {
		expr {$acc>$y ? $x-$acc : $acc}
	}
	method X-Aif<Y {acc} {
		expr {$acc<$y ? $x-$acc : $acc}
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

proc apply-instructions {insts} {
	set acc 2026
	foreach i $insts {
		set acc [$i apply-op $acc]
	}
	return $acc
}

set insts [::parse-d11-input [lindex $argv 0]]
puts [::apply-instructions $insts]
