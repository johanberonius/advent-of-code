#!/usr/bin/perl
use strict;

my ($s) = <> =~ /Seed: (\w+)/ or die;
my ($i) = <> =~ /start: (\d+)/ or die;
my ($l) = <> =~ /length: (\d+)/ or die;

$i += 100_000_000_000_000;
print "Seed: $s, start: $i,length: $l\n";

my $n = 0;
my $ls = length $s;
while ($ls < $i + $l - 1) {
  $n++;
  $ls += $n;
}

print "$n: l: $ls\n";
my $p = '';
for my $j ($i..$i+$l-1) {
  print "nth char: $j\n";

  my $m = $n;
  my $cl = $ls;
  while ($m > 0) {

    if ($j > $cl - $m) {
      $j = $m + $cl - $j;
    }

    $cl -= $m;
    $m--;
  }
  my $c = substr $s, $j-1, 1;
  $p .= $c;
  print "$m: l: $cl, nth char: $j, char: $c\n";


}

print "Password: $p\n";
