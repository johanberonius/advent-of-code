#!/usr/bin/perl
use strict;
use Term::ANSIColor;
use Time::HiRes qw(sleep);

my %g;
my ($x, $y) = (0, 0);
my ($width, $height);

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
print "\n";



draw();

my %e = (
    "n" => { 'F' => 1, '|' => 1, '7' => 1 },
    "s" => { 'L' => 1, '|' => 1, 'J' => 1 },
    "w" => { 'F' => 1, '-' => 1, 'L' => 1 },
    "e" => { '7' => 1, '-' => 1, 'J' => 1 },
);

my %c = (
    "n" => { 'F' => 1, '|' => 1, '7' => 1, '.' => 1 },
    "s" => { 'L' => 1, '|' => 1, 'J' => 1, '.' => 1 },
    "w" => { 'F' => 1, '-' => 1, 'L' => 1, '.' => 1 },
    "e" => { '7' => 1, '-' => 1, 'J' => 1, '.' => 1 },
);

my $i = 0;
my $m = 1;
while ($m) {
    $m = 0;
    $i++;
    # print "$i\n";
    for my $y (0..$height-1) {
        for my $x (0..$width-1) {
            my $g = $g{"$x,$y"};
            next unless $g eq '.';

            my ($wx, $ex) = ($x-1, $x+1);
            my ($ny, $sy) = ($y-1, $y+1);

            my ($w, $e) = ($g{"$wx,$y"}, $g{"$ex,$y"});
            my ($n, $s) = ($g{"$x,$ny"}, $g{"$x,$sy"});

    # print "$x,$y: $g, w:$w, e:$e, n:$n, s:$s\n";
            my $tm = 0;
            if ($e{n}{$n} &&
                $e{s}{$s} or

                $c{n}{$n} &&
                 $c{s}{$s} &&
                !$c{w}{$w} &&
                !$c{e}{$e}) {
                $g{"$x,$y"} = '|';
                $tm++;
            } elsif ($e{w}{$w} &&
                     $e{e}{$e} or

                     !$c{n}{$n} &&
                     !$c{s}{$s} &&
                      $c{w}{$w} &&
                      $c{e}{$e}) {
                    $g{"$x,$y"} = '-';
                    $tm++;
            } elsif ($e{e}{$e} &&
                     $e{s}{$s} or

                     !$c{n}{$n} &&
                      $c{s}{$s} &&
                     !$c{w}{$w} &&
                      $c{e}{$e}) {
                    $g{"$x,$y"} = 'F';
                    $tm++;
            } elsif ($e{w}{$w} &&
                     $e{s}{$s} or

                     !$c{n}{$n} &&
                      $c{s}{$s} &&
                      $c{w}{$w} &&
                     !$c{e}{$e}) {
                    $g{"$x,$y"} = '7';
                    $tm++;
            } elsif ($e{e}{$e} &&
                     $e{n}{$n} or

                      $c{n}{$n} &&
                     !$c{s}{$s} &&
                     !$c{w}{$w} &&
                      $c{e}{$e}) {
                    $g{"$x,$y"} = 'L';
                    $tm++;
            } elsif ($e{w}{$w} &&
                     $e{n}{$n} or

                      $c{n}{$n} &&
                     !$c{s}{$s} &&
                      $c{w}{$w} &&
                     !$c{e}{$e}) {
                    $g{"$x,$y"} = 'J';
                    $tm++;
            }

            if ($tm) {
                $m++;
                # draw();
            }
        }
    }
}


print "\n";




my %t = (
  '|' => 2,
  '-' => 3,
  'F' => 5,
  '7' => 7,
  'L' => 11,
  'J' => 13 ,
);
my $t = 0;
for my $y (0..$height-1) {
  for my $x (0..$width-1) {
      my $g = $g{"$x,$y"};
      my $p = 1 + $y + 1000 * $x;
      $t += $t{$g} * $p;
    #   print "$x,$y: $g, $t{$g}, $p, ", $t{$g} * $p, ", $t\n";
  }
}

print "Print time: $t\n";


my $lines;
sub draw {
    print "\x1B[", $lines, "A" if $lines;
    $lines = 0;
    for my $y (0..$height-1) {
        for my $x (0..$width-1) {
            my $g = $g{"$x,$y"};

            if ($g eq '7') {
                print color('on_rgb333'), "━┓ ", color('reset');
            } elsif ($g eq 'F') {
                print color('on_rgb333'), " ┏━", color('reset');
            } elsif ($g eq '|') {
                print color('on_rgb333'), " ┃ ", color('reset');
            } elsif ($g eq '-') {
                print color('on_rgb333'), "━━━", color('reset');
            } elsif ($g eq 'L') {
                print color('on_rgb333'), " ┗━", color('reset');
            } elsif ($g eq 'J') {
                print color('on_rgb333'), "━┛ ", color('reset');
            } elsif ($g eq '.') {
                print color('on_rgb333'), " • ", color('reset');
            } elsif ($g eq '#') {
                print color('on_rgb000'), "   ", color('reset');
            } else {
                print color('on_rgb333'), " $g ", color('reset');
            }
        }
        print "\n";
        $lines++;
    }
    print "\n";
    $lines++;
    sleep 0.2;
}
