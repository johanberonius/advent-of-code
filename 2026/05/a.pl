#!/usr/bin/perl
use strict;
use List::Util qw(sum);

my @b = <> =~ /\[(.+?)\]/g;

print "Buttons: @b\n";

my %r;
for my $b1 (@b) {
  my $v = btn($b1, 0);
  $r{$v} = "[$b1]";

  for my $b2 (@b) {
    my $v = btn($b2, btn($b1, 0));
    $r{$v} = "[$b1][$b2]";

    for my $b3 (@b) {
      my $v = btn($b3, btn($b2, btn($b1, 0)));
      $r{$v} = "[$b1][$b2][$b3]";
    }
  }
}


print "$_: $r{$_}\n" for sort { $a <=> $b } keys %r;

print "Sum: ", sum(keys %r), "\n";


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


  return $v;
}
