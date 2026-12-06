package require Tcl

source [file join [file dirname [info script]] day4-analyse.tcl]

puts [tcl::mathop::+ {*}[lmap input [readFile [lindex $argv 0]] {
	::analyse-barcode $input
}]]
