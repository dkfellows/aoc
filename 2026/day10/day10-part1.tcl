package require Tcl 9.1

proc parse-d10-input {filename} {
	set data [string trim [readFile $filename]]
	set regions [split [regsub -all {\n{2,}} $data \u0080] \u0080]
	set regions [lmap region $regions {
		lmap line [split [string trim $region] "\n"] {
			split [string trim $line] ""
		}
	}]
	set starts [list]
	set ends [list]
	foreach region $regions ri [lseq [llength $regions]] {
		foreach row $region y [lseq [llength $region]] {
			foreach col $row x [lseq [llength $row]] {
				switch $col {
					@ {lappend starts [list $ri $y $x]}
					S {lappend ends [list $ri $y $x]}
				}
			}
		}
	}
	return [list $regions $starts $ends]
}

proc find-path-lengths {data} {
	lassign {} dx dy
	lassign $data D starts ends
	const MOTIONS {
		-1 0
		1 0
		0 -1
		0 1
	}
	set pathlen [dict create]
	foreach pos $starts {
		lassign $pos ri y x
		dict set seen $pos 0

		set todo [lmap {dy dx} $MOTIONS {list $y $x $dy $dx}]
		while {[llength $todo]} {
			lassign [lpop todo 0] y x dy dx
			set depth [expr {[dict get $seen [list $ri $y $x]] + 1}]
			incr x $dx
			incr y $dy
			if {[dict exists $seen [list $ri $y $x]]} continue
			switch [lindex $D $ri $y $x] {
				"#" continue
				S {
					dict set pathlen $pos $depth
					break
				}
				default {
					lappend todo {*}[lmap {dy dx} $MOTIONS {list $y $x $dy $dx}]
					dict set seen [list $ri $y $x] $depth
				}
			}
		}
	}
	return $pathlen
}

proc compute-result {data lengths} {
	set accum [lrepeat [llength [lindex $data 0]] [list]]
	dict for {coords len} $lengths {
		lset accum [lindex $coords 0] end+1 $len
	}
	tcl::mathop::* {*}[lmap lens $accum {tcl::mathop::+ {*}$lens}]
}

set data [::parse-d10-input [lindex $argv 0]]
set lengths [::find-path-lengths $data]
puts [::compute-result $data $lengths]
