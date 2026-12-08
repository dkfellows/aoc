package require Tcl 9.1

proc parse-d8-instructions {filename} {
	variable instructions [dict create]
	foreachLine line $filename {
		if {[regexp {^Seed: (\w+)$} $line -> seed]} {
			dict set instructions Init $seed
		} elseif {[regexp {^Password start: (\d+)$} $line -> start]} {
			dict set instructions Start $start
		} elseif {[regexp {^Password length: (\d+)$} $line -> len]} {
			dict set instructions Length $len
		} elseif {$line ne ""} {
			error "bad input: $line"
		}
	}
}

proc generate-sequence {} {
	dict with ::instructions {
		set state $Init
		set targetlen [expr {$Start + $Length}]
		for {set n 1} {[string length $state] < $targetlen} {incr n} {
			set chunk [string range $state [expr {$n - 1}] [expr {$n -2 + $n}]]
			append state [string reverse $chunk]
		}
		return $state
	}
}

proc select-password {sequence} {
	dict with ::instructions {
		return [string range $sequence [expr {$Start - 1}] [expr {$Start - 2 + $Length}]]
	}
}

::parse-d8-instructions [lindex $argv 0]
puts [::select-password [::generate-sequence]]
