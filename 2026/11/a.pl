#!/usr/bin/perl
use strict;

print <<END;
#!/usr/bin/perl
use strict;

my \$acc = 2026;
END

while (<>) {
  chomp;
  s/acc/\$acc/g;
  print;
  print ";\n";
}

print <<END;
print "acc: \$acc\\n";
END
