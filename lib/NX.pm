package NX;

use strict;
use warnings;
use 5.010001;
use autodie;
use File::HomeDir;
use Path::Class qw( file dir );

# ABSTRACT: NX
# VERSION

BEGIN {
  eval {
    require NX::Blog;
    NX::Blog->import(qw( 
      nx_config
      nx_system_db
      nx_cache
      nx_hash_config
    ))
  }
}

sub nx_home
{
  state $home;
  
  unless(defined $home)
  {
    if(defined($ENV{NX_HOME}))
    {
      $home = dir($ENV{NX_HOME});
    }
    else
    {
      $home = dir(File::HomeDir->my_home, '.nx');
      $home->mkpath(0,0700);
    }
  }
  
  $home;
}

sub nx_user_db
{
  state $dbh;
  
  unless(defined $dbh)
  {
    my $file = __PACKAGE__->nx_home->file('settings.sqlite');
    require DBI;
    $dbh = DBI->connect("dbi:SQLite:dbname=$file", '', '', { RaiseError => 1, AutoCommit => 1 });
    $dbh->do(qq{
      CREATE TABLE IF NOT EXISTS "settings" (
        "key" NOT NULL PRIMARY KEY UNIQUE,
        "value" NOT NULL
      )
    });
  }
  
  $dbh;
}

sub nxrun
{
  say "% nx @_";
  require NX::Cmd;
  NX::Cmd::run(@_);
}

sub nx_run
{
  my $class = shift;
  require NX::Cmd;
  say "% nx @_";
  NX::Cmd::run(@_);
}

1;
