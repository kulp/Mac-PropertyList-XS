use Test::More;

my $class = $ENV{MAC_PROPERTYLIST_TEST_MODULE}
    || ( -e 'lib/Mac/PropertyList/XS.pm' ? 'Mac::PropertyList::XS'
                                         : 'Mac::PropertyList::SAX' );
use_ok( $class ) or BAIL_OUT( "$class did not compile\n" );
my $type_ns = $class eq 'Mac::PropertyList::XS' ? 'Mac::PropertyList::SAX' : $class;
my $is_base = $class eq 'Mac::PropertyList';

my $create_fq    = $class . '::create_from';
my $parse_fq     = $class . '::parse_plist';
my $parse_file_fq = $class . '::parse_plist_file';
my $as_string_fq = $class . '::plist_as_string';

{
    my @input = (
        "<&>'",
        [ qw(& ' < > ") ],
        {
            c => [ '"', '"two"' ],
            f => {
                "'" => "${type_ns}::true"->new,
                '&&&amp;' => 1,
                '><' => [ { a => ' foo & bar << 3 ' } ],
            },
        },
    );

	# This is not a really robust test; it tests round-tripping, but doesn't
	# guarantee that the plist is actually valid in-between
    SKIP: {
        skip 'create_from round-trip is a SAX/XS feature', 3 if $is_base;
        while (defined(my $input = shift @input)) {
            my $string = &{$create_fq}($input);
            my $parsed = &{$parse_fq}($string);

            is_deeply($parsed, $input, "XML entity encoding");
        }
    }
}

{
    use Encode;
    my $parsed = &{$parse_file_fq}('plists/test2.plist');
    is_deeply($parsed, { 'only' => [ '< & >', '< & >', '< & >', decode("utf-8",'☹') ] }, 'XML entity encoding from file');

    local $/;
    open $fh, 'plists/test3.plist';
    my $plist_str = <$fh>;
    is(&{$as_string_fq}($parsed), $plist_str, 'XML entity re-encoding to string');
}

done_testing();
