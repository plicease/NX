use strict;
use warnings;
use 5.010;
use File::HomeDir::Test;
use Test::More tests => 3;
use NX;
use NX::Setting;

my $foo;
tie $foo, 'NX::Setting', 'foo';

is_deeply get_hash(), {}, 'SET = {}';

$foo = 'hi there';

is_deeply get_hash(), { foo => 'hi there' }, 'SET = { foo => "hi there" }';

$foo = 'something else';

is_deeply get_hash(), { foo => 'something else' }, 'SET = { foo => "hi there" }';

sub get_hash
{
  my %r;
  my $dbh = NX->nx_user_db;
  my $sth = $dbh->prepare(q{ SELECT * FROM settings });
  $sth->execute;
  while(my $h = $sth->fetchrow_hashref)
  {
    $r{$h->{key}} = $h->{value};
  }
  \%r;
}
