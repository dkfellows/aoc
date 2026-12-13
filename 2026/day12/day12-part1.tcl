package require Tcl 9.1

const OUT {
	t {-1 0 b}
	b {1 0 t}
	l {0 -1 r}
	r {0 1 l}
}

proc parse-d12-input {filename} {
	variable recursive [dict create] mundane [dict create]
	global H EDGES
	foreach room [split [regsub -all {\n{3,}} [readFile $filename] \x01] \x01] {
		lassign [split [regsub -all {\n{2}} $room \x01] \x01] label rec mund
		scan $label "Room \"%\[a-zA-Z0-9]\":" label
		set r [lmap line [split $rec \n] {split $line ""}]
		dict set recursive $label $r
		set m [lmap line [split $mund \n] {split $line ""}]
		dict set mundane $label $m
		set h [llength $m]
		if {$h != [llength [lindex $m 0]]} {error "non-square cell for $label"}
		if {$h != [llength $r] || $h != [llength [lindex $r 0]]} {
			error "non-matched recursive definition for $label"
		}
	}
	const H $h
	const EDGES [list \
		t 0 [expr {$H / 2}] \
		l [expr {$H / 2}] 0 \
		b [expr {$H - 1}] [expr {$H / 2}] \
		r [expr {$H / 2}] [expr {$H - 1}]]
}

proc bfsdist {map x0 y0 xn yn} {
	global H
	lassign {} x y dx dy
	set known [lmap line $map {lmap cell $line {expr {$cell eq "." ? -1 : Inf}}}]
	lset known $y0 $x0 0
	set queue [list $x0 $y0]
	while {[llength $queue]} {
		set queue [lassign $queue x y]
		if {$x==$xn && $y==$yn} {
			return [lindex $known $y $x]
		}
		set cost [expr {[lindex $known $y $x] + 1}]
		foreach {dx dy} {0 1 1 0 0 -1 -1 0} {
			if {$x+$dx >= 0 && $x+$dx < $H && $y+$dy >= 0 && $y+$dy < $H && [lindex $known $y+$dy $x+$dx] < 0} {
				lset known [expr {$y+$dy}] [expr {$x+$dx}] $cost
				lappend queue [expr {$x+$dx}] [expr {$y+$dy}]
			}
		}
	}
	return Inf
}

proc mundane-costs {} {
	global mundane mundaneCost EDGES
	set mundaneCost [dict create]
	dict for {label map} $mundane {
		foreach {start starty startx} $EDGES {
			foreach {end endy endx} $EDGES {
				dict set mundaneCost $label $start,$end \
					[::bfsdist $map $startx $starty $endx $endy]
			}
		}
	}
	return $mundaneCost
}

proc add-queue {dist r c door} {
	global H
	upvar 1 dists dists queue queue
	if {
		$r >= 0 && $c >= 0 && $r <= $H - 1 && $c <= $H - 1 &&
		$dist < [dict getdef $dists $r,$c,$door Inf]
	} then {
		dict set dists $r,$c,$door $dist
		lappend queue $dist $r $c $door
	}
}

proc recursive-compute-distances {rec r0 c0 door} {
	global OUT
	upvar 2 solutions solutions
	lassign {} dist door1 door2 flipDoor r c
	set dists [dict create]
	set queue [list]
	::add-queue 0 $r0 $c0 $door
	while {[llength $queue]} {
		set queue [lassign [lsort -stride 4 -integer -index 0 -increasing $queue] \
			dist r c door1]
		if {$dist > [dict get $dists $r,$c,$door1]} {continue}
		set celldist [dict get $solutions [lindex $rec $r $c]]

		foreach door2 {t b l r} {
			if {$door2 ne $door1} {
				::add-queue [expr {$dist + [dict getdef $celldist $door1,$door2 Inf]}] $r $c $door2
			}
		}
		lassign [dict get $OUT $door1] dr dc flipDoor
		::add-queue [expr {$dist + 1}] [expr {$r + $dr}] [expr {$c + $dc}] $flipDoor
	}
	return $dists
}

proc solve-room-level {rec} {
	global EDGES
	set connectivity [dict create]
	foreach {id r c} $EDGES {
		set dists [::recursive-compute-distances $rec $r $c $id]
		foreach {id2 r2 c2} $EDGES {
			set v [dict getdef $dists $r2,$c2,$id2 Inf]
			# Remove the impossible connections.
			dict set connectivity $id,$id2 [expr {isinf($v) ? [continue] : $v}]
		}
	}
	return $connectivity
}

proc recursive-solve {{numExpansions 9}} {
	global mundaneCost recursive H

	set solutions $mundaneCost
	foreach - [lseq $numExpansions] {
		set solutions [dict map {room rec} $recursive {::solve-room-level $rec}]
	}
	return $solutions
}

::parse-d12-input [lindex $argv 0]
::mundane-costs
puts [dict get [::recursive-solve] T l,r]
