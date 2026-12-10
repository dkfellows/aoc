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
	lassign {} dx dy m
	lassign $data D starts ends
	const MOTIONS {
		U {-1 0}
		D {1 0}
		L {0 -1}
		R {0 1}
	}
	set pathlen [dict create]

	foreach pos $starts {
		lassign $pos ri y x
		set seen($y,$x) 0

		set todo [lmap m [dict keys $MOTIONS] {list $y $x $m}]
		while {[llength $todo]} {
			lassign [lpop todo 0] y x m
			set depth [expr {$seen($y,$x) + 1}]
			lassign [dict get $MOTIONS $m] dy dx
			incr x $dx
			incr y $dy
			if {[info exist seen($y,$x)]} continue
			switch [lindex $D $ri $y $x] {
				"#" continue
				S {
					dict set pathlen $pos $depth
					break
				}
				default {
					lappend todo {*}[lmap m [dict keys $MOTIONS] {list $y $x $m}]
					set seen($y,$x) $depth
				}
			}
		}
		unset seen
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
