package require Tcl 9.1

proc prep-pattern {pattern} {
	global NEXT
	foreach c [split $pattern ""] {
		lassign [split $pattern $c] before after
		set NEXT($c) "-$after$before$c"
	}
}

proc process-instructions {instructions {initial "r"}} {
	global NEXT
	set state $initial
	set distance 0
	foreach c [split $instructions ""] {
		# Skip any invalid characters (newlines, etc)
		if {![info exist NEXT($c)]} continue
		incr distance [string first $c $NEXT($state)]
		set state $c
	}
	return $distance
}

prep-pattern roygbv
puts [::process-instructions [readFile [lindex $argv 0]]]

# The test cases

# puts obbvb->[process-instructions obbvb]
# puts roygbv->[process-instructions roygbv]
# puts vbgyor->[process-instructions vbgyor]
# puts vvvvvv->[process-instructions vvvvvv]
