# Adapted from Mac::PropertyList (by comdog) for use in
# Mac::PropertyList::SAX and Mac::PropertyList::XS (by kulp)

use Digest::MD5 qw(md5_hex);

use Test::More;

my $class = $ENV{MAC_PROPERTYLIST_TEST_MODULE}
    || ( -e 'lib/Mac/PropertyList/XS.pm' ? 'Mac::PropertyList::XS'
                                         : 'Mac::PropertyList::SAX' );
use_ok( $class ) or BAIL_OUT( "$class did not compile\n" );
my $type_ns = $class eq 'Mac::PropertyList::XS' ? 'Mac::PropertyList::SAX' : $class;

my $parse_file_fq = $class . '::parse_plist_file';

my $file = "plists/com.apple.iTunes.plist";

ok( -e $file, "Sample plist file exists" );

{
    ok( open( my $fh, $file ), "Opened $file" );

    my $plist = &{$parse_file_fq}( $fh );

    isa_ok( $plist, "${type_ns}::dict" );
    is( $plist->type, 'dict', 'type key has right value for nested dict' );
    my $data = $plist->as_basic_data;
    is( md5_hex( $data->{"AppleNavServices:ChooseFolder:0:Position"} ),
        "ade49c085386a4e1eeec3df70b3f085a" );
    is( md5_hex( $data->{"RDoc:130:Documents"} ),
        "ac0b29ccf985318d8f9ddbd6ad990dd1" );
}

done_testing();
