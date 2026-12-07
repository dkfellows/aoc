package require Tcl 9.1
namespace path tcl::mathfunc

source [file join [file dirname [info script]] day7-support.tcl]

# Stolen from https://www.reddit.com/r/adventofcode/s/PKtkfjH3Xu

set pivots [dict create]

proc reduce-equation {row x y} {
	global pivots
	foreach {pivot data} $pivots {
		if {![dict exists $row $pivot]} {continue}
		lassign $data other ox oy
		set factor [dict get $row $pivot]
		dict for {name coefficient} $other {
			dict set row $name [expr {
				[dict getdef $row $name 0] - $factor * $coefficient
			}]
			# If the row is zero, remove it from further consideration
			if {![dict get $row $name]} {dict unset row $name}
		}
		set x [expr {$x - $factor * $ox}]
		set y [expr {$y - $factor * $oy}]
	}
	return [list $row $x $y]
}

proc add-equation {row x y} {
	global pivots
	set row [dict map {name coefficient} $row {
		if {!$coefficient} {continue}
		double $coefficient
	}]
	lassign [::reduce-equation $row [double $x] [double $y]] row x y
	if {![dict size $row]} {
		if {$x || $y} {error "inconsistent equations"}
		return
	}
	lassign $row pivot factor
	# Better error than "domain error"
	if {!$factor} {error "bad factor for $pivot"}
	set row [dict map {name coefficient} $row {expr {$coefficient / $factor}}]
	dict set pivots $pivot [list $row [expr {$x / $factor}] [expr {$y / $factor}]]
}

proc solve-for-target {target} {
	global instrs
	foreach i $instrs {
		switch [lindex $i 0] {
			at {
				lassign $i - name x y
				::add-equation [dict create $name 1] $x $y
			}
			delta {
				lassign $i - name dx dy reference
				::add-equation [dict create $name 1 $reference -1] $dx $dy
			}
			mid {
				lassign $i - name a b
				::add-equation [dict create $name 2 $a -1 $b -1] 0 0
			}
		}
	}
	lassign [::reduce-equation [dict create $target 1.] 0. 0.] remaining x y
	if {[dict size $remaining]} {error "X not uniquely determined"}
	list [expr {int(-$x)}] [expr {int(-$y)}]
}

const instrs [::parse-loc-instructions [lindex $argv 0]]
puts "X = [join [::solve-for-target X] "\,"]"
#X = 11005,11361