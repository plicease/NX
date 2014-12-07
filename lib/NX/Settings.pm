package NX::Settings;

use strict;
use warnings;
use 5.010001;
use NX;

# ABSTRACT: User settings for NX
# VERSION

my %cache;

sub TIEHASH
{
  my $obclass = shift;
  my $table = shift // 'settings';
  my $dbh = shift // NX->nx_user_db;
  
  return $cache{$table} if defined $cache{$table};
  
  my $class = ref($obclass) || $obclass;

  unless($table eq 'settings')
  {
    $dbh->do(qq(
      CREATE TABLE IF NOT EXISTS "$table" (
        "key" NOT NULL PRIMARY KEY UNIQUE,
        "value" NOT NULL
      )
    ));
  }
  
  $cache{$table} = bless { 
    dbh => $dbh,
    table => $table,
    fetch => qq/ SELECT value FROM "$table" WHERE key = ? /,
    replace => qq/ REPLACE INTO "$table" ("key", "value") VALUES (?,?) /,
    delete => qq/ DELETE FROM "$table" WHERE "key" = ? /,
    cursor => qq/ SELECT "key" FROM "$table" /,
  }, $class;
}

sub FETCH
{
  my $self = shift;
  my $key = shift;
  my $fetch = $self->{dbh}->prepare($self->{fetch});
  $fetch->execute($key);
  my $h = $fetch->fetchrow_hashref;
  if(defined $h)
  {
    return $h->{value};
  }
  else
  {
    return undef;
  }
}

sub STORE
{
  my $self = shift;
  my $key = shift;
  my $value = shift;
  $self->{dbh}->prepare($self->{replace})->execute($key, $value);
}

sub DELETE
{
  my $self = shift;
  my $key = shift;
  $self->{dbh}->prepare($self->{delete})->execute($key);
}

sub CLEAR
{
  my $self = shift;
  my $table = $self->{table};
  $self->{dbh}->do(qq/ DELETE FROM "$table" /);
}

sub EXISTS
{
  my $self = shift; 
  my $key = shift;
  my $value = FETCH($self, $key);
  return defined $value;
}

sub FIRSTKEY
{
  my $self = shift;
  $self->{cursor_sth} = $self->{dbh}->prepare($self->{cursor});
  $self->{cursor_sth}->execute;
  NEXTKEY($self);
}

sub NEXTKEY
{
  my $self = shift;
  my $h = $self->{cursor_sth}->fetchrow_hashref;
  if(defined $h)
  {
    return $h->{key};
  }
  else
  {
    return undef;
  }
}

sub SCALAR
{
}

sub DESTROY
{
}

sub UNTIE
{
}

1;
