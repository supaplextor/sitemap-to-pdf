#!/usr/bin/perl

use strict;
use warnings;
use LWP::Simple;
use XML::Simple;
use HTML::HTMLDoc;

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
	warn "Fetching $url";
	my $html_content = get($url);
	my $htmldoc = new HTML::HTMLDoc();
	# generate from a string of HTML:
	$htmldoc->set_html_content($html_content);
	my $pdf = $htmldoc->generate_pdf();
	my $filename = (split '/', $url)[-1] . ".pdf";
	push(@files,$filename);
	warn "Saving to $filename";
	$pdf->to_file($filename);
	print "Saved $filename\n";
}

# TODO: call gs with file list. Compile them all into one master pdf.
