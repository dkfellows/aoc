package require Tcl 9.1
namespace path {tcl::mathfunc tcl::mathop}

source [file join [file dirname [info script]] day7-support.tcl]

# Stolen from https://www.reddit.com/r/adventofcode/s/PKtkfjH3Xu
# but heavily modified from there

set pivots [dict create]

proc reduce-equation {row x y} {
	dict for {pivot data} $::pivots {
		lassign $data other ox oy
		if {[set factor [dict getdef $row $pivot 0.0]]} {
			dict for {name coefficient} $other {
				set val [expr {[dict getdef $row $name 0] - $factor * $coefficient}]
				# If the row value is zero, remove it from further consideration; else store
				if {!$val} {dict unset row $name} {dict set row $name $val}
			}
			set x [expr {$x - $factor * $ox}]
			set y [expr {$y - $factor * $oy}]
		}
	}
	return [list $row $x $y]
}

proc add-equation {args} {
	set row [lrange $args 0 end-2]
	set x [lindex $args end-1]; set y [lindex $args end]
	lassign [::reduce-equation $row $x $y] row x y
	if {![dict size $row]} {
		if {$x || $y} {error "inconsistent equations"}
		return
	}
	lassign $row pivot factor
	# Better error than "domain error"
	if {!$factor} {error "bad factor for $pivot"}
	set row [dict map {name coefficient} $row {/ $coefficient $factor}]
	dict set ::pivots $pivot [list $row [/ $x $factor] [/ $y $factor]]
	return
}

proc solve-for-target {target} {
	foreach i $::instrs {
		switch [lindex $i 0] {
			at {
				lassign $i - name x y
				::add-equation $name 1. $x $y
			}
			delta {
				lassign $i - name dx dy reference
				::add-equation $name 1. $reference -1. $dx $dy
			}
			mid {
				lassign $i - name a b
				::add-equation $name 2. $a -1. $b -1. 0 0
			}
		}
	}
	lassign [::reduce-equation [dict create $target -1.] 0 0] row x y
	if {[dict size $row]} {error "X not uniquely determined"}
	list [int $x] [int $y]
}

const instrs [::parse-loc-instructions [lindex $argv 0]]
puts "X = [join [::solve-for-target X] "\,"]"
