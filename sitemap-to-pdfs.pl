#!/usr/bin/perl

use strict;
use warnings;
use LWP::Simple;
use XML::Simple;
use Log::Log4perl qw(:easy);
use WWW::Mechanize::Chrome;
Log::Log4perl->easy_init($ERROR);  # Set priority of root logger to ERROR
my $mech = WWW::Mechanize::Chrome->new();
my @files;
my $filename;

# Step 1: Fetch and parse the sitemap.xml
my $sitemap_url = "https://mohaveoutlet.store/w/sitemap.xml"; #"https://example.com/sitemap.xml";
$sitemap_url = "https://mohaveoutlet.store/w/product-sitemap.xml";

my $sitemap_content = get($sitemap_url);
my $sitemap = XMLin($sitemap_content);

# Step 2: Extract URLs from the sitemap
my @urls = map { $_->{loc} } @{$sitemap->{url}};

# Step 3: Crawl each URL and convert to PDF
foreach my $url (@urls) {
	$mech->get($url);
	my $png = $mech->content_as_png();
	my $filename = (split '/', $url)[-1] . ".png";
	open my $fh, '>', $filename or die "Could not open file '$filename' $!";
	binmode $fh;
	print $fh $png;
	close $fh;
	push @files, $filename;
}
my $ec = qqx(convert @files output.pdf);
if ($ec) {
	ERROR("Error during PDF conversion: $ec");
} else {
	print "PDF created successfully: output.pdf\n";
}