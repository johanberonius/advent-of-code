#!/usr/bin/perl
use strict;
use List::Util qw(all first min);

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

my @q = ([0]);

my $i = 0;
my $s = 0;

while (@q) {
  my $q = shift @q;
  my ($r, @s) = @$q;


  unless (++$i % 10_000) {
    print "$i: ql: ", 0+@q, ", l: ", 0+@s, ", r: $r, s: [@s]\n";
  }



  if (@s) {
    if (all { $c[$_] eq '?' || $c[$_] eq $s[$_ % @s] } @s..$#c) {
      print "Match [@s] length: ", 0+@s, "\n";
      last;
    }
  }


  for ($c[@s] eq '?' ? @u : $c[@s]) {

    my @ns = (@s, $_);

    my $nr = first {
      my $o = $_;
      all {
        $c[$o+$_] eq '?' || $c[$o+$_] eq $ns[$_ % @ns];
      } 0..min($#c-$o, $#ns);
    } @ns..$#c;

    push @q => [$nr, @ns];
  }


  unless (++$s % 100_000) {
    @q = sort { $a->[0] <=> $b->[0] } @q;
  }


}
