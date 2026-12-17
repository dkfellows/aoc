package require Tcl 9.1

# Convert input into a list of applicable instructions.
proc parse-instructions {input} {
	lmap val [split $input] {
		set v {}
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

# Apply a given instruction to an input value.
# The restriction on result length is from part 2, but part 1 works with it.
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
