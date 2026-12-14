#!/usr/bin/perl
use strict;
use Term::ANSIColor;
use Time::HiRes qw(time sleep);
use List::Util qw(first);

my $t1 = time();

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

my $empty = grep $_ eq '.', values %g;
my $traces = grep /[.F7LJ|-]/, values %g;

print "Width: $width\n";
print "Height: $height\n";
print "Empty: $empty\n";
print "Traces: $traces\n";
print "\n";



my $lines;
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

sub fill {
    my $g = shift;
    my $m = 1;
    while ($m) {
        $m = 0;

        for my $y (0..$height-1) {
            for my $x (0..$width-1) {
                next unless $g->{"$x,$y"} eq '.';

                my ($wx, $ex) = ($x-1, $x+1);
                my ($ny, $sy) = ($y-1, $y+1);

                my ($w, $e) = ($g->{"$wx,$y"}, $g->{"$ex,$y"});
                my ($n, $s) = ($g->{"$x,$ny"}, $g->{"$x,$sy"});

                if ($e{n}{$n} &&
                    $e{s}{$s} or

                    $c{n}{$n} &&
                    $c{s}{$s} &&
                    !$c{w}{$w} &&
                    !$c{e}{$e}) {
                    $g->{"$x,$y"} = '|';
                    $m++;
                } elsif ($e{w}{$w} &&
                        $e{e}{$e} or

                        !$c{n}{$n} &&
                        !$c{s}{$s} &&
                        $c{w}{$w} &&
                        $c{e}{$e}) {
                        $g->{"$x,$y"} = '-';
                        $m++;
                } elsif ($e{e}{$e} &&
                        $e{s}{$s} or

                        !$c{n}{$n} &&
                        $c{s}{$s} &&
                        !$c{w}{$w} &&
                        $c{e}{$e}) {
                        $g->{"$x,$y"} = 'F';
                        $m++;
                } elsif ($e{w}{$w} &&
                        $e{s}{$s} or

                        !$c{n}{$n} &&
                        $c{s}{$s} &&
                        $c{w}{$w} &&
                        !$c{e}{$e}) {
                        $g->{"$x,$y"} = '7';
                        $m++;
                } elsif ($e{e}{$e} &&
                        $e{n}{$n} or

                        $c{n}{$n} &&
                        !$c{s}{$s} &&
                        !$c{w}{$w} &&
                        $c{e}{$e}) {
                        $g->{"$x,$y"} = 'L';
                        $m++;
                } elsif ($e{w}{$w} &&
                        $e{n}{$n} or

                        $c{n}{$n} &&
                        !$c{s}{$s} &&
                        $c{w}{$w} &&
                        !$c{e}{$e}) {
                        $g->{"$x,$y"} = 'J';
                        $m++;
                }
            }
        }
    }
}

fill(\%g);

$empty = grep $_ eq '.', values %g;
print "Empty: $empty\n";
print "\n";

draw();



for (0..1) {
    for my $y (0..$height-1) {
        for my $x (0..$width-1) {
            next unless $g{"$x,$y"} eq '.';

            my ($wx, $ex) = ($x-1, $x+1);
            my ($ny, $sy) = ($y-1, $y+1);

            my ($w, $e) = ($g{"$wx,$y"}, $g{"$ex,$y"});
            my ($n, $s) = ($g{"$x,$ny"}, $g{"$x,$sy"});

            my @o;
            push @o => '|' if $c{n}{$n} && $e{s}{$s};
            push @o => '|' if $c{s}{$s} && $e{n}{$n};

            push @o => '-' if $c{w}{$w} && $e{e}{$e};
            push @o => '-' if $c{e}{$e} && $e{w}{$w};

            push @o => 'F' if $c{s}{$s} && $e{e}{$e};
            push @o => 'F' if $c{e}{$e} && $e{s}{$s};

            push @o => '7' if $c{s}{$s} && $e{w}{$w};
            push @o => '7' if $c{w}{$w} && $e{s}{$s};

            push @o => 'L' if $c{n}{$n} && $e{e}{$e};
            push @o => 'L' if $c{e}{$e} && $e{n}{$n};

            push @o => 'J' if $c{n}{$n} && $e{w}{$w};
            push @o => 'J' if $c{w}{$w} && $e{n}{$n};

            # print "$x,$y, Options: ", 0+@o, ", @o\n";
            next unless @o == 2;

            my %h0 = %g;
            $h0{"$x,$y"} = $o[0];
            fill(\%h0);
            my $f0 = flood(\%h0);

            my %h1 = %g;
            $h1{"$x,$y"} = $o[1];
            fill(\%h1);
            my $f1 = flood(\%h1);

            if ($f0 && !$f1) {
                %g = %h0;
                $empty = grep $_ eq '.', values %g;
                print "$x,$y, Empty: $empty\n";
                # draw();
            } elsif ($f1 && !$f0) {
                %g = %h1;
                $empty = grep $_ eq '.', values %g;
                print "$x,$y, Empty: $empty\n";
                # draw();
            }
        }
    }

    $empty = grep $_ eq '.', values %g;
    print "Empty: $empty\n";
    print "\n";
    draw();
}


sub flood {
    my $g = shift;
    my %v;

    my @q = ([0, 0]);
    while (@q) {
        my $q = shift @q;
        my ($x, $y) = @$q;

        next if $v{"$x,$y"}++;

        my $t = $g->{"$x,$y"};
        my ($wx, $ex) = ($x-1, $x+1);
        my ($ny, $sy) = ($y-1, $y+1);
        my ($w, $e) = ($g->{"$wx,$y"}, $g->{"$ex,$y"});
        my ($n, $s) = ($g->{"$x,$ny"}, $g->{"$x,$sy"});

        push @q => [$x, $ny] if !$v{"$x,$ny"} && $c{s}{$t} && $c{n}{$n};
        push @q => [$x, $sy] if !$v{"$x,$sy"} && $c{n}{$t} && $c{s}{$s};
        push @q => [$wx, $y] if !$v{"$wx,$y"} && $c{e}{$t} && $c{w}{$w};
        push @q => [$ex, $y] if !$v{"$ex,$y"} && $c{w}{$t} && $c{e}{$e};
    }

    # print "Flood filled ", 0+keys %v, " of $traces traces.\n";

    return keys %v == $traces;
}




print "Time: ", time() - $t1, "\n";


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
  }
}

print "Print time: $t\n";



sub draw {
    my $o = shift || {};
    # print "\x1B[", $lines, "A" if $lines;
    $lines = 0;
    for my $y (0..$height-1) {
        for my $x (0..$width-1) {
            my $g = $o->{"$x,$y"} || $g{"$x,$y"};

            print color('rgb300') if $o->{"$x,$y"};

            my $bg = ($x + $y) % 2 ? 'on_rgb333' : 'on_rgb444';
            my $bg2 = ($x + $y) % 2 ? 'on_rgb433' : 'on_rgb544';

            if ($g eq '7') {
                print color($bg), "━┓ ", color('reset');
            } elsif ($g eq 'F') {
                print color($bg), " ┏━", color('reset');
            } elsif ($g eq '|') {
                print color($bg), " ┃ ", color('reset');
            } elsif ($g eq '-') {
                print color($bg), "━━━", color('reset');
            } elsif ($g eq 'L') {
                print color($bg), " ┗━", color('reset');
            } elsif ($g eq 'J') {
                print color($bg), "━┛ ", color('reset');
            } elsif ($g eq '.') {
                print color($bg2), " • ", color('reset');
            } elsif ($g eq '#') {
                print color('on_rgb000'), "   ", color('reset');
            } else {
                print color($bg), " $g ", color('reset');
            }
        }
        print "\n";
        $lines++;
    }
    print "\n";
    $lines++;
    # sleep 0.1;
}
