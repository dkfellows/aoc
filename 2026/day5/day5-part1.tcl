package require Tcl 9.1

source [file join [file dirname [info script]] day5-support.tcl]

# Apply a sequence of three instructions to the standard initial value.
proc apply-instructions {i1 i2 i3} {
	set val [::apply-instruction $i1 0]
	set val [::apply-instruction $i2 $val]
	return [::apply-instruction $i3 $val]
}

# Determine what values are reachable by applying an arbitrary sequence of
# exactly three instructions.
proc determine-reachable-3 {instructions} {
	set reachable [dict create]
	foreach i1 $instructions {
		foreach i2 $instructions {
			foreach i3 $instructions {
				dict set reachable [::apply-instructions $i1 $i2 $i3] 1
			}
		}
	}
	return [dict keys $reachable]
}

const INSTR [::parse-instructions [readFile [lindex $argv 0]]]
puts [tcl::mathop::+ {*}[::determine-reachable-3 $INSTR]]
