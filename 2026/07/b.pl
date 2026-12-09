#!/usr/bin/perl
use strict;

my %l;
while (<>) {
  if (/([A-Z]+) is at (\d+),(\d+)/) {
    $l{$1} = [0+$2, 0+$3];
  } elsif (/([A-Z]+) is ([+-]\d+),([+-]\d+) from ([A-Z]+)/) {
    $l{$1} = [0+$2, 0+$3, $4];
    # $l{$4} = [0-$2, 0-$3, $1];
  } elsif (/([A-Z]+) is between ([A-Z]+) and ([A-Z]+)/) {
    $l{$1} = [0, 0, $2, $3];
    # $l{$2} = [0, 0, $1, $3, -1];
    # $l{$3} = [0, 0, $2, $1,  1];
  } else {
    die "Unrecognized input: $_\n";
  }
}

my ($x, $y) = location('X');
print "x,y: $x,$y\n";

sub location {
  my $i = shift;
  $i or die "Missing location\n";
  $l{$i} or die "Unknown location: $i\n";
  my ($x, $y, $r1, $r2, $ex) = @{$l{$i}};

  print "Checking location $i\n";

  if ($ex == -1) { # '1 - (2-1)'
    my ($x1, $y1) = location($r1);
    my ($x2, $y2) = location($r2);
    ($x, $y) = ($x1 - ($x2-$x1), $y1 - ($y2-$y1));
    @{$l{$i}} = [$x, $y];
  } elsif ($ex == 1) { # '2 + (2-1)'
    my ($x1, $y1) = location($r1);
    my ($x2, $y2) = location($r2);
    ($x, $y) = ($x2 + ($x2-$x1), $y2 + ($y2-$y1));
    @{$l{$i}} = [$x, $y];
  } elsif ($r1 && $r2) {
    my ($x1, $y1) = location($r1);
    my ($x2, $y2) = location($r2);
    ($x, $y) = (($x1+$x2)/2, ($y1+$y2)/2);
    @{$l{$i}} = [$x, $y];
  } elsif ($r1) {
    my ($x1, $y1) = location($r1);
    ($x, $y) = ($x1+$x, $y1+$y);
    @{$l{$i}} = [$x, $y];
  }

  print "Location for $i is $x,$y\n";

  return ($x, $y);
}