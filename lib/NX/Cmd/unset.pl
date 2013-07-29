use strict;
use warnings;
use NX::Settings;

tie my %SET, 'NX::Settings';

my $key = shift @ARGV;

unless(defined $key)
{
  print STDERR "usage: nx set key\n";
  exit 1;
}

delete $SET{$key};
