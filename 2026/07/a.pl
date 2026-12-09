#!/usr/bin/perl
use strict;

my %l;
while (<>) {
  if (/([A-Z]+) is at (\d+),(\d+)/) {
    $l{$1} = [0+$2, 0+$3];
  } elsif (/([A-Z]+) is ([+-]\d+),([+-]\d+) from ([A-Z]+)/) {
    $l{$1} = [0+$2, 0+$3, $4];
  } elsif (/([A-Z]+) is between ([A-Z]+) and ([A-Z]+)/) {
    $l{$1} = [0, 0, $2, $3];
  } else {
    die "Unrecognized input: $_\n";
  }
}

my ($x, $y) = location('SHOVEL');
print "x,y: $x,$y\n";

sub location {
  my $i = shift;
  my ($x, $y, $r1, $r2) = @{$l{$i}};

  if ($r1 && $r2) {
    my ($x1, $y1) = location($r1);
    my ($x2, $y2) = location($r2);
    ($x, $y) = (($x1+$x2)/2, ($y1+$y2)/2);
    @{$l{$i}} = [$x, $y];
  } elsif ($r1) {
    my ($x1, $y1) = location($r1);
    ($x, $y) = ($x1+$x, $y1+$y);
    @{$l{$i}} = [$x, $y];
  }

  return ($x, $y);
}