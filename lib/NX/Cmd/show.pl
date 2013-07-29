use strict;
use warnings;
use NX::Settings;

tie my %SET, 'NX::Settings';

my $arg = shift @ARGV;

if(defined $arg)
{
  print "$SET{$arg}\n" if defined $SET{$arg};
}
else
{
  foreach my $key (sort keys %SET)
  {
    print "$key=$SET{$key}\n";
  }
}
