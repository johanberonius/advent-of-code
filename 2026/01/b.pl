#!/usr/bin/perl
use strict;

my %f;
$f{0+$_}++ for <>;
my ($i1, $i2, $i3) = sort { $f{$a} <=> $f{$b} } keys %f;
print map "$_: $f{$_}\n", ($i1, $i2, $i3);
print "Product: ", $i1 * $i2 * $i3, "\n";
