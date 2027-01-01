#!/usr/bin/perl
use strict;

my @i = (
  412,
  415, 416,
  421, 422, 423, 424,
  429, 430,
  433,
  438,
  441, 442,
  447, 448, 449, 450,
  455, 456,
  459, 460,
  463, 464,
  469, 470, 471, 472,
  477, 478,
  481,
  486,
  489, 490,
  495, 496, 497, 498,
  503, 504,
  507
);

print "graph {\n";

my $pre;
my %seen;

for my $acc (@i) {
  $pre = $acc;
  $acc = $acc + 48 if $acc < 460;
  print "l1_$pre -- l2_$acc;\n" unless $seen{"l1_$pre,l2_$acc"}++;

  $pre = $acc;
  $acc = 1538 - $acc;
  print "l2_$pre -- l3_$acc;\n" unless $seen{"l2_$pre,l3_$acc"}++;

  $pre = $acc;
  $acc = 2109 - $acc if $acc > 1055;
  print "l3_$pre -- l4_$acc;\n" unless $seen{"l3_$pre,l4_$acc"}++;

  $pre = $acc;
  $acc = $acc + 513;
  print "l4_$pre -- l5_$acc;\n" unless $seen{"l4_$pre,l5_$acc"}++;

  $pre = $acc;
  $acc = $acc + -8 if $acc > 1554;
  print "l5_$pre -- l6_$acc;\n" unless $seen{"l5_$pre,l6_$acc"}++;

  $pre = $acc;
  $acc = 3937 - $acc;
  print "l6_$pre -- l7_$acc;\n" unless $seen{"l6_$pre,l7_$acc"}++;

  $pre = $acc;
  $acc = 4773 - $acc if $acc > 2385;
  print "l7_$pre -- l8_$acc;\n" unless $seen{"l7_$pre,l8_$acc"}++;

  $pre = $acc;
  $acc = $acc + 1 if $acc > 2380;
  print "l8_$pre -- l9_$acc;\n" unless $seen{"l8_$pre,l9_$acc"}++;

  $pre = $acc;
  $acc = 4765 - $acc if $acc < 2382;
  print "l9_$pre -- l10_$acc;\n" unless $seen{"l9_$pre,l10_$acc"}++;

  $pre = $acc;
  $acc = $acc + -1 if $acc < 2384;
  print "l10_$pre -- l11_$acc;\n" unless $seen{"l10_$pre,l11_$acc"}++;

  $pre = $acc;
  $acc = 4769 - $acc if $acc < 2385;
  print "l11_$pre -- l12_$acc;\n" unless $seen{"l11_$pre,l12_$acc"}++;

  $pre = $acc;
  $acc = $acc + -359;
  print "l12_$pre -- l13_$acc;\n" unless $seen{"l12_$pre,l13_$acc"}++;
}

print "}\n";
