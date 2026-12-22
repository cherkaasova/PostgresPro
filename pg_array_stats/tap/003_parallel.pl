use strict;
use warnings;
use Test::More;

my $psql = $ENV{PSQL} || 'psql';
my $dbname = $ENV{PGDATABASE} || 'postgres';

sub query {
    my ($sql) = @_;
    my $out = `$psql -d $dbname -tAc "$sql" 2>&1`;
    chomp $out;
    return $out;
}

my $cmd1 = "$psql -d $dbname -tAc \"SELECT array_mean(ARRAY[10,20,30])::numeric(10,2)\"";
my $cmd2 = "$psql -d $dbname -tAc \"SELECT array_median(ARRAY[5,1,9])::numeric(10,2)\"";

my ($out1, $out2);
{
    open(my $fh1, '-|', $cmd1);
    open(my $fh2, '-|', $cmd2);
    chomp($out1 = <$fh1> // '');
    chomp($out2 = <$fh2> // '');
    close($fh1);
    close($fh2);
}

is($out1, '20.00', 'array_mean works in first parallel session');
is($out2, '5.00', 'array_median works in second parallel session');

done_testing();