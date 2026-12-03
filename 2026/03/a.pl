#!/usr/bin/perl
use strict;
use List::Util qw(min);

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

      print "x: $x, y: $y, ";

      for my $s (1..min(($height-1-$y), ($width-1-$x))) {
        print "s: $s, ";

        $c++ if $g{($x).','.($y)} eq '#' &&
                $g{($x+$s).','.($y)} eq '#' &&
                $g{($x).','.($y+$s)} eq '#' &&
                $g{($x+$s).','.($y+$s)} eq '#';
      }

      print "\n";
    }
}

print "$c squares.\n";
