#!/usr/bin/perl
use strict;
use Term::ANSIColor;
use Time::HiRes qw(time sleep);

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

my $m = 1;
while ($m) {
    $m = 0;

    for my $y (0..$height-1) {
        for my $x (0..$width-1) {
            my $g = $g{"$x,$y"};
            next unless $g eq '.';

            my ($wx, $ex) = ($x-1, $x+1);
            my ($ny, $sy) = ($y-1, $y+1);

            my ($w, $e) = ($g{"$wx,$y"}, $g{"$ex,$y"});
            my ($n, $s) = ($g{"$x,$ny"}, $g{"$x,$sy"});

            if ($e{n}{$n} &&
                $e{s}{$s} or

                $c{n}{$n} &&
                 $c{s}{$s} &&
                !$c{w}{$w} &&
                !$c{e}{$e}) {
                $g{"$x,$y"} = '|';
                $m++;
            } elsif ($e{w}{$w} &&
                     $e{e}{$e} or

                     !$c{n}{$n} &&
                     !$c{s}{$s} &&
                      $c{w}{$w} &&
                      $c{e}{$e}) {
                    $g{"$x,$y"} = '-';
                    $m++;
            } elsif ($e{e}{$e} &&
                     $e{s}{$s} or

                     !$c{n}{$n} &&
                      $c{s}{$s} &&
                     !$c{w}{$w} &&
                      $c{e}{$e}) {
                    $g{"$x,$y"} = 'F';
                    $m++;
            } elsif ($e{w}{$w} &&
                     $e{s}{$s} or

                     !$c{n}{$n} &&
                      $c{s}{$s} &&
                      $c{w}{$w} &&
                     !$c{e}{$e}) {
                    $g{"$x,$y"} = '7';
                    $m++;
            } elsif ($e{e}{$e} &&
                     $e{n}{$n} or

                      $c{n}{$n} &&
                     !$c{s}{$s} &&
                     !$c{w}{$w} &&
                      $c{e}{$e}) {
                    $g{"$x,$y"} = 'L';
                    $m++;
            } elsif ($e{w}{$w} &&
                     $e{n}{$n} or

                      $c{n}{$n} &&
                     !$c{s}{$s} &&
                      $c{w}{$w} &&
                     !$c{e}{$e}) {
                    $g{"$x,$y"} = 'J';
                    $m++;
            }
        }
    }
}


$empty = grep $_ eq '.', values %g;
print "Empty: $empty\n";
print "\n";

print "\n" x $lines;
draw();
print "\n" x $lines;




my $i = 0;
my @q = ([0, 0, { "1,0" => '7' }]);
while (@q) {
  my $q = pop @q;
  my ($x, $y, $o) = @$q;
  my $xy = "$x,$y";

  die "Unexpected step: $xy\n" if $o->{$xy};

  my $g = $o->{$xy} = $g{$xy};

  unless (++$i % 100_000) {
    print "$i: x,y: $xy\n";
  }

  if (keys %$o == $traces) {
    $g{$_} = $o->{$_} for keys %$o;
    last;
  }

  my ($wx, $ex) = ($x-1, $x+1);
  my ($ny, $sy) = ($y-1, $y+1);

  if ($g eq '|') {
    push @q => [$x, $ny, $o] unless $o->{"$x,$ny"};
    push @q => [$x, $sy, $o] unless $o->{"$x,$sy"};
  } elsif ($g eq '-') {
    push @q => [$wx, $y, $o] unless $o->{"$wx,$y"};
    push @q => [$ex, $y, $o] unless $o->{"$ex,$y"};
  } elsif ($g eq 'F') {
    push @q => [$x, $sy, $o] unless $o->{"$x,$sy"};
    push @q => [$ex, $y, $o] unless $o->{"$ex,$y"};
  } elsif ($g eq '7') {
    push @q => [$x, $sy, $o] unless $o->{"$x,$sy"};
    push @q => [$wx, $y, $o] unless $o->{"$wx,$y"};
  } elsif ($g eq 'L') {
    push @q => [$x, $ny, $o] unless $o->{"$x,$ny"};
    push @q => [$ex, $y, $o] unless $o->{"$ex,$y"};
  } elsif ($g eq 'J') {
    push @q => [$x, $ny, $o] unless $o->{"$x,$ny"};
    push @q => [$wx, $y, $o] unless $o->{"$wx,$y"};
  } elsif ($g eq '.') {
    my ($w, $e) = ($o->{"$wx,$y"}||$g{"$wx,$y"}, $o->{"$ex,$y"}||$g{"$ex,$y"});
    my ($n, $s) = ($o->{"$x,$ny"}||$g{"$x,$ny"}, $o->{"$x,$sy"}||$g{"$x,$sy"});

    my ($ow, $oe) = ($o->{"$wx,$y"}, $o->{"$ex,$y"});
    my ($on, $os) = ($o->{"$x,$ny"}, $o->{"$x,$sy"});



    if ($e{n}{$n} && $e{s}{$s} or
        $c{n}{$n} && $c{s}{$s} && !$c{w}{$w} && !$c{e}{$e}) {
        $o->{$xy} = '|';
        push @q => [$x, $ny, $o] if !$o->{"$x,$ny"};
        push @q => [$x, $sy, $o] if !$o->{"$x,$sy"};
    } elsif ($e{w}{$w} && $e{e}{$e} or
        !$c{n}{$n} && !$c{s}{$s} && $c{w}{$w} && $c{e}{$e}) {
        $o->{$xy} = '-';
        push @q => [$wx, $y, $o] if !$o->{"$wx,$y"};
        push @q => [$ex, $y, $o] if !$o->{"$ex,$y"};
    } elsif ($e{e}{$e} && $e{s}{$s} or
        !$c{n}{$n} && $c{s}{$s} && !$c{w}{$w} && $c{e}{$e}) {
        $o->{$xy} = 'F';
        push @q => [$ex, $y, $o] if !$o->{"$ex,$y"};
        push @q => [$x, $sy, $o] if !$o->{"$x,$sy"};
    } elsif ($e{w}{$w} && $e{s}{$s} or
        !$c{n}{$n} && $c{s}{$s} && $c{w}{$w} && !$c{e}{$e}) {
        $o->{$xy} = '7';
        push @q => [$wx, $y, $o] if !$o->{"$wx,$y"};
        push @q => [$x, $sy, $o] if !$o->{"$x,$sy"};
    } elsif ($e{e}{$e} && $e{n}{$n} or
        $c{n}{$n} && !$c{s}{$s} && !$c{w}{$w} && $c{e}{$e}) {
        $o->{$xy} = 'L';
        push @q => [$ex, $y, $o] if !$o->{"$ex,$y"};
        push @q => [$x, $ny, $o] if !$o->{"$x,$ny"};
    } elsif ($e{w}{$w} && $e{n}{$n} or
        $c{n}{$n} && !$c{s}{$s} && $c{w}{$w} && !$c{e}{$e}) {
        $o->{$xy} = 'J';
        push @q => [$wx, $y, $o] if !$o->{"$wx,$y"};
        push @q => [$x, $ny, $o] if !$o->{"$x,$ny"};
    } else {
      push @q => [$x, $ny, { %$o, $xy => '|' }] if !$o->{"$x,$ny"} && $c{n}{$n} && $e{s}{$os};
      push @q => [$x, $ny, { %$o, $xy => 'L' }] if !$o->{"$x,$ny"} && $c{n}{$n} && $e{e}{$oe};
      push @q => [$x, $ny, { %$o, $xy => 'J' }] if !$o->{"$x,$ny"} && $c{n}{$n} && $e{w}{$ow};

      push @q => [$x, $sy, { %$o, $xy => '|' }] if !$o->{"$x,$sy"} && $c{s}{$s} && $e{n}{$on};
      push @q => [$x, $sy, { %$o, $xy => 'F' }] if !$o->{"$x,$sy"} && $c{s}{$s} && $e{e}{$oe};
      push @q => [$x, $sy, { %$o, $xy => '7' }] if !$o->{"$x,$sy"} && $c{s}{$s} && $e{w}{$ow};

      push @q => [$wx, $y, { %$o, $xy => '-' }] if !$o->{"$wx,$y"} && $c{w}{$w} && $e{e}{$oe};
      push @q => [$wx, $y, { %$o, $xy => 'J' }] if !$o->{"$wx,$y"} && $c{w}{$w} && $e{n}{$on};
      push @q => [$wx, $y, { %$o, $xy => '7' }] if !$o->{"$wx,$y"} && $c{w}{$w} && $e{s}{$os};

      push @q => [$ex, $y, { %$o, $xy => '-' }] if !$o->{"$ex,$y"} && $c{e}{$e} && $e{w}{$ow};
      push @q => [$ex, $y, { %$o, $xy => 'L' }] if !$o->{"$ex,$y"} && $c{e}{$e} && $e{n}{$on};
      push @q => [$ex, $y, { %$o, $xy => 'F' }] if !$o->{"$ex,$y"} && $c{e}{$e} && $e{s}{$os};
    }
  } else {
    die "Unexpected path: $xy: $g\n";
  }

#   draw($o);

}


$empty = grep $_ eq '.', values %g;
print "Empty: $empty\n";
print "\n";

print "\n" x $lines;
draw();

print "Interations: $i\n";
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
    print "\x1B[", $lines, "A" if $lines;
    $lines = 0;
    for my $y (0..$height-1) {
        for my $x (0..$width-1) {
            my $g = $o->{"$x,$y"} || $g{"$x,$y"};

            print color('rgb300') if $o->{"$x,$y"};

            my $bg = ($x + $y) % 2 ? 'on_rgb333' : 'on_rgb444';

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
                print color($bg), " • ", color('reset');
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
