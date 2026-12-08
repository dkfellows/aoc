package require Tcl 9.1

proc parse-d8-instructions {filename} {
	set instructions [dict create]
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
	set ::instructions $instructions
}

# https://github.com/fschatbot/Advent-Calendar-Python/blob/master/2026/8.py

# Reduce the index until it fits into the thing we index into.
proc make-index {i len} {
	while {$i >= $len} {
		set m [expr {$i - $len}]
		set n [expr {(1 + isqrt(1 + 8 * $m)) / 2}]
		set j [expr {$m - $n * ($n - 1) / 2}]
		set i [expr {2 * $n - 2 - $j}]
	}
	return $i
}

# Pick the string indices according to the instructions and build the result
proc generate-password {} {
	dict with ::instructions {
		join [lmap i [lseq [expr {$Start - 1}] .. [expr {$Start + $Length - 2}]] {
			string index $Init [::make-index $i [string length $Init]]
		}] ""
	}
}

::parse-d8-instructions [lindex $argv 0]
dict incr instructions Start 100_000_000_000_000
puts [::generate-password]
