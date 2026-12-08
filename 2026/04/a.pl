#!/usr/bin/perl
use strict;
use List::Util qw(all);

my $c = 0;
while (<>) {
  chomp;
  my @c = split '';
  my %c;
  $c{$_}++ for grep $_ ne '?', @c;
  my @u = keys %c;
  @u = ('r') unless @u;

  print "[@c] [@u]\n";

  my @q = map [$_], @u;

  while (@q) {
    my $q = shift @q;
    my @s = @$q;

    if (all { $c[$_] eq '?' || $c[$_] eq $s[$_ % @s] } 0..$#c) {

      print "Match [@s] length: ", 0+@s, "\n";
      $c += @s;
      last;
    }

    push @q => [@s, $_] for @u;
  }
}

print "Sum: $c\n";
