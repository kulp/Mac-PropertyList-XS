# Adapted from Mac::PropertyList (by comdog) for use in
# Mac::PropertyList::SAX and Mac::PropertyList::XS (by kulp)

use Test::More;

my $class = $ENV{MAC_PROPERTYLIST_TEST_MODULE}
    || ( -e 'lib/Mac/PropertyList/XS.pm' ? 'Mac::PropertyList::XS'
                                         : 'Mac::PropertyList::SAX' );
use_ok( $class ) or BAIL_OUT( "$class did not compile\n" );
my $type_ns = $class eq 'Mac::PropertyList::XS' ? 'Mac::PropertyList::SAX' : $class;

my $parse_file_fq = $class . '::parse_plist_file';

my $file = "plists/com.apple.systempreferences.plist";

ok( -e $file, "Sample plist file exists" );

########################################################################
{
    ok( open( my $fh, $file ), "Opened $file" );

    my $plist = &{$parse_file_fq}( $fh );

    ok( $plist, "return value is not false" );
    isa_ok( $plist, "${type_ns}::dict" );
    is( $plist->type, 'dict', 'type key has right value for nested dict' );
    test_plist( $plist );
}

########################################################################
{
    ok( open( FILE, $file ), "Opened $file" );

    my $plist = &{$parse_file_fq}( \*FILE );

    ok( $plist, "return value is not false" );
    isa_ok( $plist, "${type_ns}::dict" );
    is( $plist->type, 'dict', 'type key has right value for nested dict' );
    test_plist( $plist );
}

########################################################################
{
    my $plist = &{$parse_file_fq}( $file );

    ok( $plist, "return value is not false" );
    isa_ok( $plist, "${type_ns}::dict" );
    is( $plist->type, 'dict', 'type key has right value for nested dict' );
    test_plist( $plist );
}

########################################################################
{
    my $filename;
    1 while ( $filename = 1 + rand(100000) and -e $filename );

    my $plist = eval { &{$parse_file_fq}( $filename ) };
    my $at = $@;

    ok( !$plist, "return value is false for missing file" );
    like( $at, qr/does not exist/,
          'missing file produces the right error message' );
}

########################################################################

sub test_plist
	{
	my $plist = shift;

	my $value = eval { $plist->value->{NSColorPanelMode}->value };
	print STDERR $@ if $@;
	is( $value, 5, "NSColorPanelMode has the right value" );
	}

done_testing();
