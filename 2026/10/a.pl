#!/usr/bin/perl
use strict;
use Term::ANSIColor;
use Time::HiRes qw(time sleep);

my $t1 = time();


my %g;
my %v;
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


my $p = 1;
for my $ry (0..$height-1) {

    my $c = 0;

    for my $rx (0..$width-1) {
        next unless $g{"$rx,$ry"} eq '@';

        # print "Found robot at $rx,$ry\n";

        my $m;
        my @q = ([0, $rx, $ry]);
        while (@q) {
          my $q = shift @q;
          my ($l, $x, $y) = @$q;

          $v{"$x,$y"} = $l;
          my $g = $g{"$x,$y"};

          if ($g eq 'S') {
            $m = $l;
            draw();
            last;
          }

          my ($wx, $ex) = ($x-1, $x+1);
          my ($ny, $sy) = ($y-1, $y+1);
          my ($w, $e) = ($g{"$wx,$y"}, $g{"$ex,$y"});
          my ($n, $s) = ($g{"$x,$ny"}, $g{"$x,$sy"});


          $l++;
          push @q => [$l, $x, $ny] if !exists($v{"$x,$ny"}) && $n ne '#';
          push @q => [$l, $x, $sy] if !exists($v{"$x,$sy"}) && $s ne '#';
          push @q => [$l, $wx, $y] if !exists($v{"$wx,$y"}) && $w ne '#';
          push @q => [$l, $ex, $y] if !exists($v{"$ex,$y"}) && $e ne '#';

          draw();
        }

        # print "Steps: $m\n";
        $c += $m;

    }
    $p *= $c if $c;
}

print "Product: $p\n";
print "Time: ", time() - $t1, "\n";


my $lines;
sub draw {
    print "\x1B[", $lines, "A" if $lines;
    $lines = 0;
    for my $y (0..$height-1) {
        for my $x (0..$width-1) {
            my $g = $g{"$x,$y"};
            my $v = $v{"$x,$y"};
            my $bg = ($x + $y) % 2 ? 'on_rgb333' : 'on_rgb444';
            my $bg2 = ($x + $y) % 2 ? 'on_rgb334' : 'on_rgb445';
            my $bg3 = ($x + $y) % 2 ? 'on_rgb533' : 'on_rgb544';

            if ($g eq '@') {
                print color($bg2), " $g ", color('reset');
            } elsif ($v) {
                print color($bg2), sprintf("%3d", $v), color('reset');
            } elsif ($g eq '.') {
                print color($bg), " • ", color('reset');
            } elsif ($g eq '#') {
                print color('on_rgb000'), "   ", color('reset');
            } elsif ($g eq 'S') {
                print color($bg3), " $g ", color('reset');
            } elsif ($g) {
                print color($bg), " $g ", color('reset');
            }
        }
        print "\n";
        $lines++;
    }
    print "\n";
    $lines++;
    sleep 0.05;
}

