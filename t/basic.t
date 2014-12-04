use strict;
use warnings;
use 5.010;
use File::HomeDir::Test;
use NX;
use Test::More tests => 3;

my $home = eval { NX->nx_home };
diag $@ if $@;
ok -d $home, "home = $home";

my $dbh = eval { NX->nx_user_db };
diag $@ if $@;
ok defined $dbh, "dbh = $dbh";

$dbh->do(q{ CREATE TABLE foo (bar varchar) });
$dbh->do(q{ INSERT INTO foo (bar) VALUES ('hi there') });

do {
  my $sth = $dbh->prepare(q{ select * from foo });
  $sth->execute;
  my $h = $sth->fetchrow_hashref;

  is $h->{bar}, 'hi there', 'h.bar = hi there';
};
