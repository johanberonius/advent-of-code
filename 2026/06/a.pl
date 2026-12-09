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

my %e;
$e{$_}++ for grep @{$n{$_}} == 3, keys %n;

my @i = grep @{$n{$_}} == 4, keys %n;

my %m;
for my $i (@i) {
  my %s;
  my @q = ([$i, 1]);
  while (@q) {
    my $q = shift @q;
    my ($n, $s) = @$q;

    next if $s{$n};
    $s{$n} = $s;

    if ($e{$n}) {
      $m{$i} = $s;
      last;
    }

    push @q => [$_, $s+1] for @{$n{$n}};
  }
}

print "$_: $m{$_}\n" for sort { $m{$a} <=> $m{$b} } keys %m;
