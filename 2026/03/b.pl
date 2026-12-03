#!/usr/bin/perl
use strict;
use List::Util qw(min max);

my %g;
my ($x, $y) = (0, 0);
my ($width, $height);
my ($sx, $sy);

while (<>) {
    chomp;
    $x = 0;
    for my $g (split '') {
        $g{"$x,$y"} = $g;
        $x++;
    }
    $width = $x if $x > $width;
    $y++;
}
$height = $y;

print "Width: $width\n";
print "Height: $height\n";

my $c = 0;
for my $y (0..$height-2) {
    for my $x (0..$width-2) {

      # print "x: $x, y: $y, ";

      for my $s2 (0..max(($height-1-$y), ($width-1-$x))) {
        for my $s1 (1..min(($height-1-$y), ($width-1-$x))) {

          # print "s: $s1,$s2, ";

          if ($g{($x).','.($y)} eq '#' &&
              $g{($x+$s1).','.($y+$s2)} eq '#' &&
              $g{($x-$s2).','.($y+$s1)} eq '#' &&
              $g{($x+$s1-$s2).','.($y+$s1+$s2)} eq '#') {
                $c++;
                # print "X ";
              }
        }
      }

      # print "\n";
    }
}

print "$c squares.\n";
