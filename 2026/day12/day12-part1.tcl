package require Tcl 9.1

const OUT {
	t {-1 0 b}
	b {1 0 t}
	l {0 -1 r}
	r {0 1 l}
}

# Establish constants built from the input file.
proc parse-d12-input {filename} {
	global H EDGES RECURSIVE MUNDANE
	lassign {} recursive mundane
	foreach room [split [regsub -all {\n{3,}} [readFile $filename] \x01] \x01] {
		lassign [split [regsub -all {\n{2}} $room \x01] \x01] label rec mund
		scan $label "Room \"%\[a-zA-Z0-9]\":" label
		set r [lmap line [split $rec \n] {split $line ""}]
		dict set recursive $label $r
		set m [lmap line [split $mund \n] {split $line ""}]
		dict set mundane $label $m
		set h [llength $m]
		# Validate for sanity
		if {$h != [llength [lindex $m 0]]} {
			error "non-square cell for $label"
		} elseif {$h != [llength $r] || $h != [llength [lindex $r 0]]} {
			error "non-matched recursive definition for $label"
		}
	}
	const H $h
	const EDGES [list \
		t 0 [expr {$H / 2}] \
		l [expr {$H / 2}] 0 \
		b [expr {$H - 1}] [expr {$H / 2}] \
		r [expr {$H / 2}] [expr {$H - 1}]]
	const RECURSIVE $recursive
	const MUNDANE $mundane
	return
}

# Worker for mundane-distances: enqueues a cell and its cost for consideration.
proc bfs-enqueue {x y cost} {
	global H
	upvar 1 known known queue queue
	if {$x >= 0 && $x < $H && $y >= 0 && $y < $H && [lindex $known $y $x] < 0} {
		lset known $y $x $cost
		lappend queue $x $y
	}
}

# Compute the distances between entrance points for a mundane map.
proc mundane-distances {map x0 y0 xn yn} {
	global OUT
	lassign {} queue x y out dx dy
	set known [lmap line $map {lmap cell $line {expr {$cell eq "." ? -1 : Inf}}}]
	::bfs-enqueue $x0 $y0 0
	while {[llength $queue]} {
		set queue [lassign $queue x y]
		if {$x == $xn && $y == $yn} {
			return [lindex $known $y $x]
		}
		set cost [expr {[lindex $known $y $x] + 1}]
		foreach out [dict values $OUT] {
			lassign $out dx dy
			::bfs-enqueue [expr {$x + $dx}] [expr {$y + $dy}] $cost
		}
	}
	# Not found; claim its infinite.
	return Inf
}

# Compute the costs of all mundane maps.
proc mundane-costs {} {
	global MUNDANE EDGES
	set mundaneCost [dict create]
	dict for {label map} $MUNDANE {
		foreach {start starty startx} $EDGES {
			foreach {end endy endx} $EDGES {
				dict set mundaneCost $label $start,$end \
					[::mundane-distances $map $startx $starty $endx $endy]
			}
		}
	}
	return $mundaneCost
}

# Worker for recursive-distances: enqueues a cell and its cost for consideration.
proc rec-enqueue {r c door dist} {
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

# Compute the distances between entrance points for the current level of a recursive map.
proc recursive-distances {rec r0 c0 door} {
	global OUT
	upvar 2 solutions solutions
	lassign {} dists queue dist door1 door2 flipDoor r c
	::rec-enqueue $r0 $c0 $door 0
	while {[llength $queue]} {
		set queue [lassign [lsort -stride 4 -integer -index 0 -increasing $queue] \
			dist r c door1]
		if {$dist > [dict get $dists $r,$c,$door1]} {continue}
		set celldist [dict get $solutions [lindex $rec $r $c]]

		foreach door2 {t b l r} {
			if {$door2 ne $door1} {
				::rec-enqueue $r $c $door2 \
					[expr {$dist + [dict getdef $celldist $door1,$door2 Inf]}]
			}
		}
		lassign [dict get $OUT $door1] dr dc flipDoor
		::rec-enqueue [expr {$r + $dr}] [expr {$c + $dc}] $flipDoor \
			[expr {$dist + 1}]
	}
	return $dists
}

# Compute the solutions for the current level of a recursive room.
proc solve-room-level {rec} {
	global EDGES
	set connectivity [dict create]
	foreach {id r c} $EDGES {
		set dists [::recursive-distances $rec $r $c $id]
		foreach {id2 r2 c2} $EDGES {
			set v [dict getdef $dists $r2,$c2,$id2 Inf]
			# Remove the impossible connections.
			dict set connectivity $id,$id2 [expr {isinf($v) ? [continue] : $v}]
		}
	}
	return $connectivity
}

# Solve all recursive maps to a given depth.
proc recursive-solve {{recursiveDepth 9}} {
	global RECURSIVE H

	set solutions [::mundane-costs]
	foreach - [lseq $recursiveDepth] {
		set solutions [dict map {room rec} $RECURSIVE {::solve-room-level $rec}]
	}
	return $solutions
}

::parse-d12-input [lindex $argv 0]
puts [dict get [::recursive-solve] T l,r]
