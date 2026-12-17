#!/usr/bin/perl
use strict;
use Term::ANSIColor;



my %g;
my ($x, $y) = (0, 0);
my ($width, $height);

while (<>) {
    chomp;

    $x = 0;
    for my $g (split '') {
        $g{"$x,$y"} = $g;
        $x++;
    }
    $width = $x if $x > $width;
    $y++;
}
$height = $y;

print "Width: $width\n";
print "Height: $height\n";
print "\n";

draw();

sub draw {
    for my $y (0..$height-1) {
        for my $x (0..$width-1) {
            my $g = $g{"$x,$y"};
            my $bg = ($x + $y) % 2 ? 'on_rgb333' : 'on_rgb444';
            my $bg2 = ($x + $y) % 2 ? 'on_rgb335' : 'on_rgb445';
            my $bg3 = ($x + $y) % 2 ? 'on_rgb533' : 'on_rgb544';

            if ($g eq '@') {
                print color($bg2), " $g ", color('reset');
            } elsif ($g eq '.') {
                print color($bg), " • ", color('reset');
            } elsif ($g eq '#') {
                print color('on_rgb000'), "   ", color('reset');
            } elsif ($g eq 'S') {
                print color($bg3), " $g ", color('reset');
            } elsif ($g) {
                print $g;
            }
        }
        print "\n";
    }
    print "\n";
}
