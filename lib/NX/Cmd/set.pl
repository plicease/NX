use strict;
use warnings;
use NX::Settings;

tie my %SET, 'NX::Settings';

my $key = shift @ARGV;
my $value = shift @ARGV;

unless(defined $key && defined $value)
{
  print STDERR "usage: nx set key value\n";
  exit 1;
}

$SET{$key} = $value;
