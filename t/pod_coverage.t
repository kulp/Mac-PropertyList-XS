#!/usr/bin/env perl

use Test::More;
eval "use Test::Pod::Coverage";

if( $@ ) {
	plan skip_all => "Test::Pod::Coverage required for testing POD";
	}
else {
	plan tests => 1;

	my $class = $ENV{MAC_PROPERTYLIST_TEST_MODULE}
	    || ( -e 'lib/Mac/PropertyList/XS.pm' ? 'Mac::PropertyList::XS'
	                                         : 'Mac::PropertyList::SAX' );
	pod_coverage_ok( $class, {
		trustme => [ qr/^read_/, qr/indent/, qr/^handle_/, 'constant' ],
		},
		);
	}
