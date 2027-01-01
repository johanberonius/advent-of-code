#!/usr/bin/perl
use strict;

my @rules;
while (<>) {
  /acc = (?:(-?\d+) - )?acc(?: \+ (-?\d+))?(?: if acc (<|>) (-?\d+))?/ or die $_;
  push @rules => [0+$1, 0+$2, $3, 0+$4];
}

my %ranges = ('-Inf,Inf' => 1);
my $i = 0;
for my $rule (@rules) {
  my ($minus, $plus, $condition, $breakpoint) = @$rule;
  $i++;

  print "$i: minus: $minus, plus: $plus, if $condition $breakpoint, ranges: ", 0+keys %ranges, "\n";

  my %next_ranges;
  while (my ($interval, $count) = each %ranges) {
    my ($from, $to) = map 0+$_, split ',', $interval;
    my ($next_from, $next_to, $next_breakpoint);

    if ($plus) {
      $next_from = $from + $plus;
      $next_to = $to + $plus;
      $next_breakpoint = $breakpoint + $plus;
    } elsif ($minus) {
      $next_from = $minus - $to;
      $next_to = $minus - $from;
      $next_breakpoint = $minus - $breakpoint;
    }

    print "  range: ($from,$to) => $count, next: ($next_from,$next_to), $breakpoint,$next_breakpoint, ";
    die "Invalid range ($from,$to) => $count\n" if $to < $from;
    die "Invalid transformed range ($next_from,$next_to) => $count\n" if $next_to < $next_from;

    if (!$condition) {
      $next_ranges{"$next_from,$next_to"} += $count;
      print "no condition, transform complete range\n";
    } elsif ($condition eq '<') {
      if ($to < $breakpoint) {
        $next_ranges{"$next_from,$next_to"} += $count;
        print "less than, transform complete range\n";
      } elsif ($from >= $breakpoint) {
        $next_ranges{"$from,$to"} += $count;
        print "less than, no transform range\n";
      } else {
        $next_ranges{"$next_from,". ($next_breakpoint-1)} += $count if $plus;
        $next_ranges{($next_breakpoint+1) .",$next_to"} += $count if $minus;
        $next_ranges{"$breakpoint,$to"} += $count;
        print "less than, split range\n";
      }
    } elsif ($condition eq '>') {
      if ($from > $breakpoint) {
        $next_ranges{"$next_from,$next_to"} += $count;
        print "greater than, transform complete range\n";
      } elsif ($to <= $breakpoint) {
        $next_ranges{"$from,$to"} += $count;
        print "greater than, no transform range\n";
      } else {
        $next_ranges{"$from,$breakpoint"} += $count;
        $next_ranges{($next_breakpoint+1) .",$next_to"} += $count if $plus;
        $next_ranges{"$next_from,". ($next_breakpoint-1)} += $count if $minus;
        print "greater than, split range\n";
      }
    }
  }

  %ranges = %next_ranges;
}

my $total = 0;
while (my ($interval, $count) = each %ranges) {
  my ($from, $to) = map 0+$_, split ',', $interval;
  if ($from <= 2026 && $to >= 2026) {
    $total += $count;
    print "$from - $to: $count\n";
  }
}

print "Total: $total\n";
