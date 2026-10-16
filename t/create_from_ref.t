# Adapted from Mac::PropertyList (by brian d foy) for use in
# Mac::PropertyList::SAX and Mac::PropertyList::XS (by kulp)

use Test::More;

my $class = $ENV{MAC_PROPERTYLIST_TEST_MODULE}
    || ( -e 'lib/Mac/PropertyList/XS.pm' ? 'Mac::PropertyList::XS'
                                         : 'Mac::PropertyList::SAX' );
use_ok( $class ) or BAIL_OUT( "$class did not compile\n" );
my $type_ns = $class eq 'Mac::PropertyList::XS' ? 'Mac::PropertyList::SAX' : $class;

# The recursive create_from (and its ref/string dispatcher) is a SAX/XS
# feature. Mac::PropertyList's create_from_hash is flat-only and its
# create_from dispatcher is broken, so these round-trip tests apply to SAX/XS.
my $is_base = $class eq 'Mac::PropertyList';

SKIP: {
    skip 'create_from recursion is a SAX/XS feature', 4 if $is_base;

    my $structure = {
        a => 'b',
        c => [ 'd', 'e' ],
        f => {
            g => "${type_ns}::true"->new,
            i => 1,
            j => [
                { a => 'b' },
                2,
                "x",
            ],
        },
    };

    my $create_fq   = $class . '::create_from';
    my $parse_fq    = $class . '::parse_plist';
    my $string      = &{$create_fq}($structure);
    my $parsed      = &{$parse_fq}($string);
    is_deeply($parsed, $structure, "recursive serialization / deserialization");
    my $str2        = &{$create_fq}($structure);
    is($string, $str2, "create_from dispatches a ref");
    my $p2          = &{$parse_fq}($str2);
    is_deeply($p2, $structure, "dispatched serialization / deserialization");
    my $string_only = &{$create_fq}("hello, world");
    my $expected    = Mac::PropertyList::create_from_string("hello, world");
    is($string_only, $expected);
}

done_testing();
