package require Tcl

source [file join [file dirname [info script]] day4-analyse.tcl]

puts [::analyse-barcode [join [readFile [lindex $argv 0]] ""]]
