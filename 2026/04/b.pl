#!/usr/bin/perl
use strict;
use List::Util qw(all);

my @c;
while (<>) {
  chomp;
  push @c => split '';
}

my %c;
$c{$_}++ for grep $_ ne '?', @c;
my @u = keys %c;
@u = ('r') unless @u;

print "[@c] [@u], length: ", 0+@c, "\n";

my @q = ([0+@c]);

my $i = 0;
my $s = 0;
loop: while (@q) {
  my $q = shift @q;
  my ($r, @s) = @$q;

  for ($c[@s] eq '?' ? @u : $c[@s]) {
    my @ns = (@s, $_);

    my $nr = 0+@c;
    for (0..$#c) {
      if ($c[$_] eq '?' || $c[$_] eq $ns[$_ % @ns]) {
        $nr--;
      } else {
        last;
      }
    }

    unless (++$i % 100_000) {
      print "$i: ql: ", 0+@q, ", l: ", 0+@ns, ", r: $nr, l+r: ", @ns+$nr, ", s: [@ns]\n";
    }

    if ($nr == 0) {
      print "Match [@ns] length: ", 0+@ns, "\n";
      last loop;
    }

    push @q => [@ns+$nr, @ns];
  }

  unless (++$s % 1_000_000) {
    @q = sort { $a->[0] <=> $b->[0] } @q;
  }

}
