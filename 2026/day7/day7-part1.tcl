package require Tcl 9.1

source [file join [file dirname [info script]] day7-support.tcl]

proc process-instructions-find {instrs target} {
	foreach i $instrs {
		if {[lindex $i 1] ne $target} {continue}
		switch [lindex $i 0] {
			at {
				return [lrange $i 2 end]
			}
			delta {
				lassign $i - - dx dy from
				lassign [::process-instructions-find $instrs $from] x y
				return [list [expr {$x + $dx}] [expr {$y + $dy}]]
			}
			mid {
				lassign $i - - a b
				lassign [::process-instructions-find $instrs $a] x1 y1
				lassign [::process-instructions-find $instrs $b] x2 y2
				return [list [expr {($x1 + $x2) / 2}] [expr {($y1 + $y2) / 2}]]
			}
			default {error unreachable}
		}
	}
	error "no instruction for $target"
}

set instrs [::parse-loc-instructions [lindex $argv 0]]
puts "SHOVEL = [join [::process-instructions-find $instrs SHOVEL] "\,"]"
