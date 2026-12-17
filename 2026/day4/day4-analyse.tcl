package require Tcl 9.1

# For a barcode, report the minimum length of repeating code that can generate it.
proc analyse-barcode {code} {
	set code [split [string trim $code] ""]
	foreach len [lseq 1 .. [llength $code]] {
		set chunks [lseq 0 .. [expr {[llength $code] - 1}] by $len]
		set allowed true
		foreach idx [lseq $len] {
			set known ""
			foreach chunkpos $chunks {
				if {[set i [expr {$idx + $chunkpos}]] >= [llength $code]} continue
				if {[set ch [lindex $code $i]] eq "?"} continue
				if {$known ne "" && $known ne $ch} {
					set allowed false
					break
				}
				set known $ch
			}
		}
		if {$allowed} {
			return $len
		}
	}
	error "unreachable?"
}
