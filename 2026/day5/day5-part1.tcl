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
	expr {[switch $name {
		add {string cat $val $a1}
		mul {expr {$val * $a1}}
		div {expr {$val / $a1}}
		map {string map [list $a1 $a2] $val}
		oct {format %o $val}
		del {expr {[string length $val] > 1 ? [string range $val 0 end-1] : 0}}
	}]}
}

proc apply-instructions {i1 i2 i3} {
	set val [::apply-instruction $i1 0]
	set val [::apply-instruction $i2 $val]
	return [::apply-instruction $i3 $val]
}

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

set INSTR [::parse-instructions [readFile [lindex $argv 0]]]
puts [tcl::mathop::+ {*}[::determine-reachable-3 $INSTR]]
