#!/usr/bin/perl
use strict;
use Term::ANSIColor;
use Time::HiRes qw(time sleep);

my $t1 = time();


my %g;
my %v;
my %r;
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



for my $ry (0..$height-1) {
    for my $rx (0..$width-1) {
        next unless $g{"$rx,$ry"} eq 'S';

        my @q = ([0, $rx, $ry]);
        while (@q) {
          my $q = shift @q;
          my ($l, $x, $y) = @$q;

          $r{"$x,$y"} = $l;
          my $g = $g{"$x,$y"};

          my ($wx, $ex) = ($x-1, $x+1);
          my ($ny, $sy) = ($y-1, $y+1);
          my ($w, $e) = ($g{"$wx,$y"}, $g{"$ex,$y"});
          my ($n, $s) = ($g{"$x,$ny"}, $g{"$x,$sy"});

          $l++;
          push @q => [$l, $x, $ny] if !exists($r{"$x,$ny"}) && $n ne '#';
          push @q => [$l, $x, $sy] if !exists($r{"$x,$sy"}) && $s ne '#';
          push @q => [$l, $wx, $y] if !exists($r{"$wx,$y"}) && $w ne '#';
          push @q => [$l, $ex, $y] if !exists($r{"$ex,$y"}) && $e ne '#';

        #   draw();
        }
    }
}



my $t = 0;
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
        my @q = ([[0, @r]]);
        my $ql = 0;
        que: while ($ql < @q) {
            while ($q[$ql] && @{$q[$ql]}) {
                my $q = shift @{$q[$ql]};
                my ($l, @r) = @$q;

                my $k = join ',', map { @$_ } @r;
                next if $m{$k};
                $m{$k} = $l;

                $t++;
                $i++;
                # unless ($i % 10_000) {
                #   print "$i: steps: $l, ql:", 0+@q, "\n";
                # }

                my $d = 1;
                for (@r) {
                    my ($x, $y) = @$_;
                    my $g = $g{"$x,$y"};
                    $v{"$x,$y"} = $l;
                    $d &&= $g eq 'S';
                }

                if ($d) {
                    $m = $l;
                    print "$i: Found shortest path: $m\n";
                    # draw();
                    last que;
                }


                my $mn = 0;
                my $rn = 0;
                my @n = map {
                    my ($x, $y) = @$_;
                    my $ny = $y - 1;
                    my $cm = $g{"$x,$ny"} ne '#';
                    $y = $ny if $cm;
                    $mn ||= $cm;
                    $rn = $r{"$x,$y"} if $rn < $r{"$x,$y"};
                    [$x, $y];
                } @r;
                my $nk = join ',', map { @$_ } @n;

                my $ms = 0;
                my $rs = 0;
                my @s = map {
                    my ($x, $y) = @$_;
                    my $sy = $y + 1;
                    my $cm = $g{"$x,$sy"} ne '#';
                    $y = $sy if $cm;
                    $ms ||= $cm;
                    $rs = $r{"$x,$y"} if $rs < $r{"$x,$y"};
                    [$x, $y];
                } @r;
                my $sk = join ',', map { @$_ } @s;

                my $mw = 0;
                my $rw = 0;
                my @w = map {
                    my ($x, $y) = @$_;
                    my $wx = $x - 1;
                    my $cm = $g{"$wx,$y"} ne '#';
                    $x = $wx if $cm;
                    $mw ||= $cm;
                    $rw = $r{"$x,$y"} if $rw < $r{"$x,$y"};
                    [$x, $y];
                } @r;
                my $wk = join ',', map { @$_ } @w;

                my $me = 0;
                my $re = 0;
                my @e = map {
                    my ($x, $y) = @$_;
                    my $ex = $x + 1;
                    my $cm = $g{"$ex,$y"} ne '#';
                    $x = $ex if $cm;
                    $me ||= $cm;
                    $re = $r{"$x,$y"} if $re < $r{"$x,$y"};
                    [$x, $y];
                } @r;
                my $ek = join ',', map { @$_ } @e;

                $l++;
                push @{$q[$l + $rn]} => [$l, @n] if $mn && !exists $m{$nk};
                push @{$q[$l + $rs]} => [$l, @s] if $ms && !exists $m{$sk};
                push @{$q[$l + $rw]} => [$l, @w] if $mw && !exists $m{$wk};
                push @{$q[$l + $re]} => [$l, @e] if $me && !exists $m{$ek};

                # draw();
            }
            $ql++;
        }

      $p *= $m;
    }

}

print "Product: $p\n";
print "Total iterations: $t\n";
print "Time: ", time() - $t1, "\n";


my $lines;
sub draw {
    print "\x1B[", $lines, "A" if $lines;
    $lines = 0;
    for my $y (0..$height-1) {
        for my $x (0..$width-1) {
            my $g = $g{"$x,$y"};
            my $v = $v{"$x,$y"};
            my $r = $r{"$x,$y"};
            my $bg = ($x + $y) % 2 ? 'on_rgb333' : 'on_rgb444';
            my $bg2 = ($x + $y) % 2 ? 'on_rgb334' : 'on_rgb445';
            my $bg3 = ($x + $y) % 2 ? 'on_rgb533' : 'on_rgb544';

            if ($g eq '@') {
                print color($bg2), " $g ", color('reset');
            } elsif ($g eq 'S') {
                print color($bg3), " $g ", color('reset');
            } elsif ($v) {
                print color($bg2), sprintf("%3d", $v), color('reset');
            } elsif ($r) {
                print color($bg3), sprintf("%3d", $r), color('reset');
            } elsif ($g eq '.') {
                print color($bg), " • ", color('reset');
            } elsif ($g eq '#') {
                print color('on_rgb000'), "   ", color('reset');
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

