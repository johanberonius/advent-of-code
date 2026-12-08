#!/usr/bin/perl
use strict;
use List::Util qw(sum);

my @b = <> =~ /\[(.+?)\]/g;

print "Buttons: @b\n";

my %r = (0 => 1);
my $p = 0;
while (1) {
  $p++;
  my @v = keys %r;
  for my $v1 (@v) {
    for my $b1 (@b) {
      my $v = btn($b1, $v1);
      $r{$v}++;
    }
  }

  print "$p: Sum: ", sum(keys %r), "\n";
}


sub btn {
  my $b = shift;
  my $v = shift;
  my $o = $v;

  if ($b =~ /^(\d+)$/) {
    $v = 0+"$v$1";
  } elsif ($b =~ /^\*(\d+)$/) {
    $v *= $1;
  } elsif ($b =~ /^\/(\d+)$/) {
    $v /= $1;
    $v = int $v;
  } elsif ($b =~ /^(\d+)->(\d+)$/) {
    my $d = $2;
    $v =~ s/$1/$d/g;
    $v = 0+$v;
  } elsif ($b eq 'oct') {
    $v = 0+sprintf '%o', $v;
  } elsif ($b eq 'bksp') {
    $v =~ s/\d$//;
    $v = 0+$v;
  }

  $v = $o if $v > 9999;

  return $v;
}
