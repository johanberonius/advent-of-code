#!/usr/bin/perl
use strict;

my ($s) = <> =~ /Seed: (\w+)/ or die;
my ($i) = <> =~ /start: (\d+)/ or die;
my ($l) = <> =~ /length: (\d+)/ or die;

print "Seed: $s, start: $i,length: $l\n";

my $n = 0;
while (length $s < $i + $l - 1) {
  $n++;
  $s .= reverse substr $s, $n-1, $n;
  print "$n: l: ", length($s), ", $s, \n";
}

my $p = substr $s, $i-1, $l;
print "Password: $p\n";
