package require Tcl 9.1

oo::class create Inst {
	variable x y
	constructor {op delta {cond {}} {cmp 0}} {
		set x $delta
		set y $cmp
		switch $op$cond {
			+  {set impl A+X}
			-  {set impl X-A}
			+> {set impl A+Xif>Y}
			+< {set impl A+Xif<Y}
			-> {set impl X-Aif>Y}
			-< {set impl X-Aif<Y}
			default {error "unrecognised operation"}
		}
		# Delegate to right method implementation
		oo::objdefine [self] forward apply my $impl
	}

	method apply {acc} {error unimplemented}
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

proc apply-instructions {insts start} {
	set acc $start
	foreach i $insts {
		set acc [$i apply $acc]
	}
	return $acc
}

set insts [::parse-d11-input [lindex $argv 0]]
puts [::apply-instructions $insts [lindex $argv 1]]
