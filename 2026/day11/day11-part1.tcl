package require Tcl 9.1

source [file join [file dirname [info script]] day11-support.tcl]

# Forward implementation of instructions. Trivial transcription of problem.
oo::class create FwdInst {
	superclass Inst
	variable x y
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

# Apply an instruction sequence in the forward direction.
proc forward-instructions {insts} {
	set acc 2026
	foreach i $insts {
		set acc [$i apply-op $acc]
	}
	return $acc
}

set insts [::parse-d11-input [lindex $argv 0] FwdInst]
puts [::forward-instructions $insts]
