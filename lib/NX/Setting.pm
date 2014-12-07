package NX::Setting;

use strict;
use warnings;
use 5.010001;
use NX::Settings;
use Carp qw( croak );

# ABSTRACT: user setting for NX
# VERSION

my %SET;

sub TIESCALAR
{
  my $obclass = shift;
  my $name = shift;
  croak "no name provided" unless defined $name;
  my $class = ref($obclass) || $obclass;
  my $self = bless {name => $name}, $obclass;
  tie %SET, 'NX::Settings'
    unless tied %SET;
  return $self;
}

sub FETCH
{
  my $self = shift;
  my $name = $self->{name};
  return $SET{$name};
}

sub STORE
{
  my $self = shift;
  my $value = shift;
  my $name = $self->{name};
  #printf "%s=%s\n", $name, $value;
  $SET{$name} = $value;
}

sub DESTROY
{
  my $self = shift;
}

sub UNTIE
{
  my $self = shift;
}

1;
