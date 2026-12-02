#!/usr/bin/perl
use strict;

chomp($_ = <>);
my @p = split '';

my %o = (
  r => 6,
  o => 1,
  y => 2,
  g => 3,
  b => 4,
  v => 5,
);

print "Program: ", @p, "\n";
@p = sort { $o{$b} <=> $o{$a} } @p;
print "Rearranged: ", @p, "\n";

my %d = (
  r => 0,
  o => 1,
  y => 2,
  g => 3,
  b => 4,
  v => 5,
);

my $p = 'r';
my $d = 0;
for my $i (@p) {
  my $s = 0;
  $s = 6 if $d{$i} <= $d{$p};
  $d += $s += $d{$i} - $d{$p};
  print "$p => $i: $s\n";
  $p = $i;
}

print "Total $d steps.\n";
