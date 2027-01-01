#!/usr/bin/perl
use strict;

my @s;
while (<>) {
  /acc = (?:(-?\d+) - )?acc(?: \+ (-?\d+))?(?: if acc (<|>) (-?\d+))?/ or die $_;
  unshift @s => [0+$1, 0+$2, $3, 0+$4];
}

print "graph {\n";
my $key;
my %seen;

my @r = (2026);
my $s = 0;
for (@s) {
  my ($m, $p, $o, $b) = @$_;
  $s++;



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
      $key = "l". $s ."_$acc -- l". ($s+1) ."_$next";
      print "$key;\n" unless $seen{$key}++;
    } elsif ($o eq '<') {
      if ($next < $b) {
        $key = "l". $s ."_$acc -- l". ($s+1) ."_$next";
        print "$key;\n" unless $seen{$key}++;
        push @o => $next;
      }
      unless ($acc < $b) {
        $key = "l". $s ."_$acc -- l". ($s+1) ."_$acc";
        print "$key;\n" unless $seen{$key}++;
        push @o => $acc;
      }
    } elsif ($o eq '>') {
      if ($next > $b) {
        $key = "l". $s ."_$acc -- l". ($s+1) ."_$next";
        print "$key;\n" unless $seen{$key}++;
        push @o => $next;
      }
      unless ($acc > $b) {
        $key = "l". $s ."_$acc -- l". ($s+1) ."_$acc";
        print "$key;\n" unless $seen{$key}++;
        push @o => $acc;
      }
    }
  }
  @r = @o;
}

print "}\n";
