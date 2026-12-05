package require Tcl 9.1

proc parse-instructions {input} {
	set v {}
	lmap val [split $input] {
		switch -regexp -matchvar v $val {
			{^\[(\d+)\]$} {
				list add [lindex $v 1]
			}
			{^\[\*(\d+)\]$} {
				list mul [lindex $v 1]
			}
			{^\[/(\d+)\]$} {
				list div [lindex $v 1]
			}
			{^\[(\d+)->(\d+)\]$} {
				list map [lindex $v 1] [lindex $v 2]
			}
			{^\[oct\]$} {
				list oct
			}
			{^\[bksp\]$} {
				list del
			}
			default {
				error "bad input: $val"
			}
		}
	}
}

proc apply-instruction {instruction val} {
	lassign $instruction name a1 a2
	set val2 [expr {[switch $name {
		add {string cat $val $a1}
		mul {expr {$val * $a1}}
		div {expr {$val / $a1}}
		map {string map [list $a1 $a2] $val}
		oct {format %o $val}
		del {expr {[string length $val] > 1 ? [string range $val 0 end-1] : 0}}
	}]}]
	expr {$val2 > 9999 ? $val : $val2}
}

proc determine-reachable-* {instructions} {
	set reachable [dict create]
	set current [list 0]
	while true {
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
		if {![llength $next]} {break}
		set current $next
	}
	return [dict keys $reachable]
}

set INSTR [::parse-instructions [readFile [lindex $argv 0]]]
puts [tcl::mathop::+ {*}[::determine-reachable-* $INSTR]]
