#!/usr/bin/perl
use strict;

my @s;
while (<>) {
  /acc = (?:(-?\d+) - )?acc(?: \+ (-?\d+))?(?: if acc (<|>) (-?\d+))?/ or die $_;
  unshift @s => [0+$1, 0+$2, $3, 0+$4];
}


my @r = (2026);
my $s = 0;
for (@s) {
  my ($m, $p, $o, $b) = @$_;
  $s++;

  print "$s: $m, $p, $o, $b: ", 0+@r, " [@r]\n";


  my @o;
  for my $acc (@r) {
    my $next = $acc;

    if ($p) {
      $next -= $p;
    } elsif ($m) {
      $next = -$next + $m;
    }

    if (!$o) {
      push @o => $next;
    } elsif ($o eq '<') {
      push @o => $next if $next < $b;
      push @o => $acc unless $acc < $b;
    } elsif ($o eq '>') {
      push @o => $next if $next > $b;
      push @o => $acc unless $acc > $b;
    }
  }
  @r = @o;
}

print 0+@r, ": [", join ' ', sort({ $a <=> $b } @r), "]\n";
