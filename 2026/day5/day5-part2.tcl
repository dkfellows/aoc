package require Tcl 9.1

source [file join [file dirname [info script]] day5-support.tcl]

proc determine-reachable-* {instructions} {
	set reachable [dict create]
	for {set current [list 0]} {[llength $current]} {set current $next} {
		set next [list]
		foreach start $current {
			foreach inst $instructions {
				set val [::apply-instruction $inst $start]
				if {![dict exists $reachable $val]} {
					dict set reachable $val 1
					lappend next $val
				}
			}
		}
	}
	return [dict keys $reachable]
}

const INSTR [::parse-instructions [readFile [lindex $argv 0]]]
puts [tcl::mathop::+ {*}[::determine-reachable-* $INSTR]]
