use strict;
use warnings;
use 5.010;
use File::HomeDir::Test;
use Test::More tests => 6;
use NX;
use NX::Settings;

my %SET;
tie %SET, 'NX::Settings';

is_deeply get_hash(), {}, "SET = {}";

$SET{foo} = 'bar';

is_deeply get_hash(), { foo => 'bar' }, "SET = { foo => 'bar' }";

$SET{one} = 'two';

is_deeply get_hash(), { foo => 'bar', one => 'two'}, "SET = { foo => 'bar', one => 'two'}";

$SET{foo} = 'baz';

is_deeply get_hash(), { foo => 'baz', one => 'two'}, "SET = { foo => 'baz', one => 'two'}";

delete $SET{one};

is_deeply get_hash(), { foo => 'baz' }, "SET = { foo => 'baz' }";

%SET = ();

is_deeply get_hash(), {}, "SET = {}";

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
