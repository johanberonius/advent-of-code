#!/usr/bin/perl
use strict;

my %n;
while (<>) {
  my ($n, @n) = /(\d+)/g;
  print "Connect $n to @n\n";

  for my $n2 (@n) {
    push @{$n{$n}} => $n2;
    push @{$n{$n2}} => $n;
  }
}


my $c = values %n;
print "$c nodes\n";
my $c = grep @$_ == 2, values %n;
print "$c corners\n";
$c = grep @$_ == 3, values %n;
print "$c edges\n";
$c = grep @$_ == 4, values %n;
print "$c interior\n";


my @i = grep @{$n{$_}} == 4, keys %n;

my %m;
for my $i (1, 2, 3) {
  my %s;
  my @q = ([$i, 0]);
  while (@q) {
    my $q = shift @q;
    my ($n, $s) = @$q;

    next if exists $s{$n};
    $s{$n} = $s;

    if ($n == 2026) {
      $m{$i} = $s;
      last;
    }

    push @q => [$_, $s+1] for @{$n{$n}};
  }
}

print "1: 47,30 to x,y $m{1} steps\n";
print "2: 29,59 to x,y $m{2} steps\n";
print "3: 56,35 to x,y $m{3} steps\n";

# abs(47 - x) + abs(30 - y) = 35
# abs(29 - x) + abs(59 - y) = 16
# abs(56 - x) + abs(35 - y) = 39

# 47 + 30 = 77 - 35 = 42
# 29 + 59 = 88 - 16 = 72
# 56 + 35 = 91 - 39 = 52

for my $y (0..100) {
  for my $x (0..100) {
    if (
      abs(47 - $x) + abs(30 - $y) == $m{1} &&
      abs(29 - $x) + abs(59 - $y) == $m{2} &&
      abs(56 - $x) + abs(35 - $y) == $m{3}) {
        print "x,y: $x,$y\n";
      }
  }
}