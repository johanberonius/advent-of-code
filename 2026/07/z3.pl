#!/usr/bin/perl
use strict;

my %d;
my @a;
my @r;
my @b;
while (<>) {
  if (/([A-Z]+) is at (\d+),(\d+)/) {
    $d{$1}++;
    push @a => [$1, 0+$2, 0+$3];
  } elsif (/([A-Z]+) is ([+-])(\d+),([+-])(\d+) from ([A-Z]+)/) {
    $d{$1}++;
    $d{$6}++;
    push @r => [$1, $2, 0+$3, $4, 0+$5, $6];
  } elsif (/([A-Z]+) is between ([A-Z]+) and ([A-Z]+)/) {
    $d{$1}++;
    $d{$2}++;
    $d{$3}++;
    push @b => [$1, $2, $3];
  } else {
    die "Unrecognized input: $_\n";
  }
}

print "(set-logic QF_LIRA)\n\n";

for (sort keys %d) {
  print "(declare-const ${_}x Real)\n";
  print "(declare-const ${_}y Real)\n";
}

print "\n";

for (@a) {
  my ($n, $x, $y) = @$_;
  print "(assert (= ${n}x $x))\n";
  print "(assert (= ${n}y $y))\n";
}

print "\n";

for (@r) {
  my ($n, $sx, $x, $sy, $y, $r) = @$_;
  print "(assert (= ${n}x ($sx ${r}x $x)))\n";
  print "(assert (= ${n}y ($sy ${r}y $y)))\n";
}

print "\n";

print <<END;
(define-fun midpoint ((ax Real) (ay Real)
                     (bx Real) (by Real)
                     (cx Real) (cy Real)) Bool
(and (= (* 2 ax) (+ bx cx))
      (= (* 2 ay) (+ by cy))))

END

for (@b) {
  my ($n, $r1, $r2) = @$_;
  print "(assert (midpoint ${n}x ${n}y ${r1}x ${r1}y ${r2}x ${r2}y))\n";
}

print <<END;

(check-sat)
(get-value (Xx Xy))
END