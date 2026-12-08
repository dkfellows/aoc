package require Tcl 9.1

proc parse-d8-instructions {filename} {
	set instructions [dict create]
	foreachLine line $filename {
		if {[regexp {^Seed: (\w+)$} $line -> seed]} {
			dict set instructions init $seed
		} elseif {[regexp {^Password start: (\d+)$} $line -> start]} {
			dict set instructions start $start
		} elseif {[regexp {^Password length: (\d+)$} $line -> len]} {
			dict set instructions length $len
		} elseif {$line ne ""} {
			error "bad input: $line"
		}
	}
	set ::instructions $instructions
}

proc generate-sequence {} {
	global instructions
	set state [dict get $instructions init]
	set targetlen [expr {[dict get $instructions start] + [dict get $instructions length]}]
	for {set n 1} {[string length $state] < $targetlen} {incr n} {
		set chunk [string range $state [expr {$n - 1}] [expr {$n -2 + $n}]]
		append state [string reverse $chunk]
	}
	return $state
}

proc select-password {sequence} {
	global instructions
	dict with instructions {
		return [string range $sequence [expr {$start - 1}] [expr {$start - 2 + $length}]]
	}
}

::parse-d8-instructions [lindex $argv 0]
puts [::select-password [::generate-sequence]]
