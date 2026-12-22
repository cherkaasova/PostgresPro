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

is(query("SELECT array_mean(ARRAY[1,2,3,4,5])::numeric(10,2)"), '3.00', 'array_mean works');
is(query("SELECT array_median(ARRAY[1,2,3,100])::numeric(10,2)"), '2.50', 'array_median works');
is(query("SELECT array_variance(ARRAY[1,2,3])::numeric(10,2)"), '1.00', 'array_variance works');
is(query("SELECT array_stddev(ARRAY[1,2,3])::numeric(10,2)"), '1.00', 'array_stddev works');
is(query("SELECT array_percentile(ARRAY[1,2,3,4], 50)::numeric(10,2)"), '2.50', 'array_percentile works');
is(query("SELECT array_cov(ARRAY[1,2,3], ARRAY[2,4,6])::numeric(10,2)"), '2.00', 'array_cov works');
is(query("SELECT array_corrcoef(ARRAY[1,2,3], ARRAY[2,4,6])::numeric(10,2)"), '1.00', 'array_corrcoef works');

my $err = query("SELECT array_mean(ARRAY[]::int[])");
like($err, qr/Массив не может быть пустым/, 'empty array raises error');

done_testing();