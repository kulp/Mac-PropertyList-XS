use Test::More;

my $class = $ENV{MAC_PROPERTYLIST_TEST_MODULE}
    || ( -e 'lib/Mac/PropertyList/XS.pm' ? 'Mac::PropertyList::XS'
                                         : 'Mac::PropertyList::SAX' );
use_ok( $class ) or BAIL_OUT( "$class did not compile\n" );
my $type_ns = $class eq 'Mac::PropertyList::XS' ? 'Mac::PropertyList::SAX' : $class;

my $parse_fq = $class . '::parse_plist';

my $string = do { local $/; open my($fh), 'plists/test1.plist'; <$fh> };
my $parsed = &{$parse_fq}($string);
# These first two aren't overload checks, but they ensure that overloads are
# being called on objects (rather than just checking scalars against other
# scalars)
isa_ok($parsed->{a},"${type_ns}::string","string type check");
isa_ok($parsed->{a},"Mac::PropertyList::string","ancestor string type check");
is("$parsed->{a}","b","string object stringification overload");
is("$parsed->{c}->[-1]","5","integer object stringification overload");
is("$parsed->{f}->{i}","true","boolean true stringification overload");
is(!!($parsed->{f}{i}),1,"boolean true boolification overload");
is("$parsed->{f}->{j}","false","boolean false stringification overload");
is(!!($parsed->{f}{j}),1,"boolean false boolification overload");

done_testing();
