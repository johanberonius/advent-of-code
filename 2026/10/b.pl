#!/usr/bin/perl
use strict;
use Term::ANSIColor;
use Time::HiRes qw(time sleep);
use List::Util qw(all any);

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

    my @r;

    for my $rx (0..$width-1) {
        next unless $g{"$rx,$ry"} eq '@';
        push @r => [$rx, $ry];
    }

    if (@r) {
        print "Found ", 0+@r, " robots at ", map("[@$_] ", @r), "\n";

        my $i = 0;
        my $m;
        my %m;
        my @q = ([0, @r]);

        while (@q) {
          my $q = shift @q;
          my ($l, @r) = @$q;

          my $k = join ',', map { @$_ } @r;
          next if $m{$k};
          $m{$k} = $l;

          unless (++$i % 100_000) {
            print "$i: steps: $l, ql:", 0+@q, "\n";
          }

          my $d = 1;
          for (@r) {
            my ($x, $y) = @$_;
            my $g = $g{"$x,$y"};
            $v{"$x,$y"} = $l;
            $d &&= $g eq 'S';
          }

          if ($d) {
            $m = $l;
            # draw();
            last;
          }


          my $mn = 0;
          my @n = map {
            my ($x, $y) = @$_;
            my $ny = $y - 1;
            my $cm = $g{"$x,$ny"} ne '#';
            $mn ||= $cm;
            [$x, $cm ? $ny : $y];
          } @r;
          my $nk = join ',', map { @$_ } @n;

          my $ms = 0;
          my @s = map {
            my ($x, $y) = @$_;
            my $sy = $y + 1;
            my $cm = $g{"$x,$sy"} ne '#';
            $ms ||= $cm;
            [$x, $cm ? $sy : $y];
          } @r;
          my $sk = join ',', map { @$_ } @s;

          my $mw = 0;
          my @w = map {
            my ($x, $y) = @$_;
            my $wx = $x - 1;
            my $cm = $g{"$wx,$y"} ne '#';
            $mw ||= $cm;
            [$cm ? $wx : $x, $y];
          } @r;
          my $wk = join ',', map { @$_ } @w;

          my $me = 0;
          my @e = map {
            my ($x, $y) = @$_;
            my $ex = $x + 1;
            my $cm = $g{"$ex,$y"} ne '#';
            $me ||= $cm;
            [$cm ? $ex : $x, $y];
          } @r;
          my $ek = join ',', map { @$_ } @e;

          $l++;
          push @q => [$l, @n] if $mn && !exists $m{$nk};
          push @q => [$l, @s] if $ms && !exists $m{$sk};
          push @q => [$l, @w] if $mw && !exists $m{$wk};
          push @q => [$l, @e] if $me && !exists $m{$ek};

          # draw();
        }

      print "Minimum steps: $m\n";

      $p *= $m;
    }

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
    # sleep 0.05;
}

