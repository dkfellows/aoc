package require Tcl 9.1

const INF 1_000_000_000; # Big enough
const MOTIONS {
	-1 0
	1 0
	0 -1
	0 1
}

proc parse-d10-input {filename} {
	set data [string trim [readFile $filename]]
	set regions [split [regsub -all {\n{2,}} $data \u0080] \u0080]
	set regions [lmap region $regions {
		lmap line [split [string trim $region] "\n"] {
			split [string trim $line] ""
		}
	}]
	set starts [lrepeat [llength $regions] [list]]
	set ends [lrepeat [llength $regions] [list]]
	foreach region $regions ri [lseq [llength $regions]] {
		foreach row $region y [lseq [llength $region]] {
			foreach col $row x [lseq [llength $row]] {
				switch $col {
					@ {lset starts $ri end+1 [list $y $x]}
					S {lset ends $ri end+1 [list $y $x]}
				}
			}
		}
	}
	return [list $regions $starts $ends]
}

proc generate-distance-map {data} {
	global MOTIONS
	lassign {} e1
	lassign $data D - ends
	lmap d $D es $ends {
		set dmap [lrepeat [llength $d] [lrepeat [llength [lindex $d 0]] -1]]
		foreach e $es {
			lset dmap $e 0
			set process [list $e]
			while {[llength $process]} {
				lassign [set e [lpop process 0]] y x
				set dist [expr {[lindex $dmap $e] + 1}]
				foreach {dy dx} $MOTIONS {
					set e1 [list [expr {$y + $dy}] [expr {$x + $dx}]]
					if {[lindex $dmap $e1] < 0 && [lindex $d $e1] ne "#"} {
						lappend process $e1
						lset dmap $e1 $dist
					}
				}
			}
		}
		set dmap
	}
}

proc cost {dmap node currentSteps} {
	expr {$currentSteps + [tcl::mathfunc::max {*}[
		lmap xy $node {lindex $dmap $xy}
	]]}
}

proc move {d node dy dx} {
	lmap xy $node {
		lassign $xy y x
		if {[lindex $d [expr {$y + $dy}] [expr {$x + $dx}]] eq "#"} {set xy} else {list [expr {$y + $dy}] [expr {$x + $dx}]}
	}
}

# Priority Queue, based on description in Sedgewick (2nd ed).
oo::class create PrioQueue {
	variable items n pos
	constructor {{capacity 2048}} {
		set items [lrepeat $capacity {}]
		set pos [dict create]
		set n 0
	}
	method Upheap k {
		global INF
		set v [lindex $items $k]
		lset items 0 $INF
		while {[lindex $items [set k1 [expr {$k >> 1}]] 1] >= [lindex $v 1]} {
			lset items $k [lindex $items $k1]
			dict set pos [lindex $items $k 0] $k
			set k $k1
		}
		lset items $k $v
		dict set pos [lindex $v 0] $k
	}
	method Downheap k {
		set v [lindex $items $k]
		while {$k <= $n >> 1} {
			set j [expr {$k + $k}]
			if {$j < $n && [lindex $items $j 1] > [lindex $items [expr {$j + 1}] 1]} {
				incr j
			}
			if {[lindex $v 1] <= [lindex $items $j 1]} {
				break
			}
			lset items $k [lindex $items $j]
			dict set pos [lindex $items $k 0] $k
			set k $j
		}
		lset items $k $v
		dict set pos [lindex $v 0] $k
	}
	method add {item cost} {
		incr n
		lset items $n [list $item $cost]
		dict set pos $item $n
		my Upheap $n
		return
	}
	method remove {} {
		set result [lindex $items 1 0]
		dict unset pos $result
		lset items 1 [lindex $items $n]
		incr n -1
		my Downheap 1
		return $result
	}
	method change {item cost} {
		set k [dict get $pos $item]
		set oldcost [lindex $items $k 1]
		lset items $k 1 $cost
		if {$oldcost < $cost} {
			my Upheap $k
		} elseif {$oldcost > $cost} {
			my Downheap $k
		}
		return
	}
	method present {item} {
		dict exists $pos $item
	}
	method empty {} {
		expr {$n < 1}
	}
}

proc a-star {d dmap start goal} {
	global MOTIONS INF
	set pq [PrioQueue new]
	$pq add $start [::cost $dmap $start 0]
	set cameFrom [dict create]
	set gScore [dict create $start 0]
	while {![$pq empty]} {
		set current [$pq remove]
		if {[incr count] % 256 == 0} {puts -nonewline stderr .}
		if {$current eq $goal} {
			puts stderr ""
			# No longer needed
			$pq destroy
			set total_path [list $current]
			while {[dict exists $cameFrom $current]} {
				set current [dict get $cameFrom $current]
				lappend total_path $current
			}
			return [lreverse $total_path]
		}
		foreach {dy dx} $MOTIONS {
			set neighbour [::move $d $current $dy $dx]
			set tent_g [expr {[dict getdef $gScore $current $INF] + 1}]
			if {$tent_g < [dict getdef $gScore $neighbour $INF]} {
				dict set cameFrom $neighbour $current
				dict set gScore $neighbour $tent_g
				set fScore [expr {$tent_g + [::cost $dmap $neighbour $tent_g]}]
				if {![$pq present $neighbour]} {
					$pq add $neighbour $fScore
				} else {
					$pq change $neighbour $fScore
				}
			}
		}
	}
	error "failed"
}

proc find-broadcast-path-lengths {data dmap} {
	lassign $data D starts ends
	tcl::mathop::* {*}[lmap region $D startlist $starts endlist $ends distmap $dmap {
		expr {[llength [::a-star $region $distmap $startlist $endlist]] - 1}
	}]
}

set data [::parse-d10-input [lindex $argv 0]]
set dmap [::generate-distance-map $data]
puts [::find-broadcast-path-lengths $data $dmap]
