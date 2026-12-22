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

my $res = query("BEGIN; SELECT array_mean(ARRAY[10,20,30])::numeric(10,2); ROLLBACK;");
like($res, qr/20\.00/, 'array_mean works inside transaction');

is(query("SELECT array_variance(ARRAY[1,2,3])::numeric(10,2)"), '1.00', 'array_variance works after rollback');

done_testing();