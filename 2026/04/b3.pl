#!/usr/bin/perl
use strict;
use List::Util qw(all first min);

my @c;
while (<>) {
  chomp;
  push @c => split '';
}

print "[@c], length: ", 0+@c, "\n";

my %d;
for my $i (0..$#c-1) {
  my $c1 = $c[$i];
  next if $c1 eq '?';

  for my $j ($i+1..$#c) {
    my $c2 = $c[$j];
    next if $c2 eq '?';
    next if $c2 eq $c1;

    my $d = $j - $i;
    $d{$d}++;
  }
}

# print "$_\n" for sort { $a <=> $b } keys %d;

print "$_\n" for grep !$d{$_}, reverse 1..@c;