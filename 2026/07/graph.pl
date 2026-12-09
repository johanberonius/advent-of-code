#!/usr/bin/perl
use strict;

print "graph {\n";

while (<>) {
  if (/([A-Z]+) is at (\d+),(\d+)/) {

  } elsif (/([A-Z]+) is ([+-]\d+),([+-]\d+) from ([A-Z]+)/) {
    print "$1 -- $4;\n";
  } elsif (/([A-Z]+) is between ([A-Z]+) and ([A-Z]+)/) {
    print "$1 -- $2,$3;\n";
  } else {
    die "Unrecognized input: $_\n";
  }
}

print "}\n";
