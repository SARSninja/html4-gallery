#!/usr/bin/perl

use strict;
use warnings;
use File::Find;

# Configuration
my $input_dir = @ARGV > 0 ? $ARGV[0] : '.';
my $output_file = "gallery.html";
my @images;

die "Input directory not found: $input_dir\nusage: $0 <image-dir>\n" unless -d $input_dir;

# Remove gallery pages from previous runs
unlink("gallery.html", grep { /^gallery_\d+\.html$/ } glob("gallery_*.html"));

print "Scanning directory: $input_dir\n";
print "Output file: $output_file\n";

# Find all image files (.jpg, .jpeg, .png, .gif)
find({
    wanted => sub {
        return if !-f $_;
        push @images, $File::Find::name if /\.(jpg|jpeg|png|gif)$/i;
    },
    no_chdir => 1,
}, $input_dir);

# Sort images for consistent output
@images = sort @images;

my $num_images = scalar(@images);
if ($num_images == 0) {
    print STDERR "ERROR: No images found in the specified directory!\n";
    exit 1;
} else {
    # Start building the HTML 4.01 Transitional document
    # Note: No <style> blocks allowed. All styling via deprecated attributes

    my $per_page = 24;
    my $per_row  = 4;
    my $num_pages = int(($num_images + $per_page - 1) / $per_page);
    my $datetime = localtime();

    for my $page (1 .. $num_pages) {
        my @page_images = @images[($page - 1) * $per_page .. $page * $per_page - 1];
        @page_images = grep { defined } @page_images;  # trim the short last page

        my $file = $page == 1 ? $output_file : "gallery_$page.html";
        open(my $fh, ">", $file) or die "Cannot open $file for writing: $!\n";
        print $fh "<!DOCTYPE HTML PUBLIC \"-//W3C//DTD HTML 4.01 Transitional//EN\">\n";
        print $fh "<html>\n";
        print $fh "<head>\n";
        print $fh "<meta http-equiv=\"Content-Type\" content=\"text/html; charset=UTF-8\">\n";
        print $fh "<title>HTML4 Image Gallery</title>\n";
        print $fh "</head>";
        print $fh "<body bgcolor=\"#FFFFFF\" text=\"#000000\" link=\"#0000FF\" vlink=\"#800080\" alink=\"#FF0000\">\n";
        print $fh "<h1>Photo Gallery</h1>\n";
        print $fh "<p>This gallery is generated automatically using Perl. It uses HTML 4.01 Transitional.</p>\n";
		print $fh "<hr>\n";
		
		print $fh "<p>";
        if ($page > 1) {
            my $prev = $page - 1 == 1 ? $output_file : "gallery_" . ($page - 1) . ".html";
            print $fh "<a href=\"$prev\">Previous</a> ";
        }
        if ($page < $num_pages) {
            print $fh "<a href=\"gallery_" . ($page + 1) . ".html\">Next</a>";
        }
        print $fh "</p>\n";
		
		
		
        print $fh "<table border=\"1\" cellpadding=\"5\" cellspacing=\"0\" width=\"100%\" bgcolor=\"#EEEEEE\">\n";

        # Generate the table: 4 pictures per row
        for my $i (0 .. $#page_images) {
            print $fh "<tr>" if $i % $per_row == 0;
            print $fh sprintf(
                '<td align="center"><a href="%s"><img src="%s" alt="%s" border="2" width="300"></a></td>',
                $page_images[$i],
                $page_images[$i],
                $page_images[$i]
            );
            print $fh "</tr>\n" if ($i + 1) % $per_row == 0 || $i == $#page_images;
        }

        print $fh "</table>\n";
        print $fh "<hr>\n";
        print $fh "<p>Page $page of $num_pages</p>\n";
        print $fh "<p>";
        if ($page > 1) {
            my $prev = $page - 1 == 1 ? $output_file : "gallery_" . ($page - 1) . ".html";
            print $fh "<a href=\"$prev\">Previous</a> ";
        }
        if ($page < $num_pages) {
            print $fh "<a href=\"gallery_" . ($page + 1) . ".html\">Next</a>";
        }
        print $fh "</p>\n";
		print $fh "<hr>\n";
        print $fh "<p>Generated on " . $datetime . "</p>\n";
		print $fh "<a href=\"https://github.com/SARSninja/html4-gallery\">https://github.com/SARSninja/html4-gallery</a>";
        print $fh "</body>\n";
        print $fh "</html>";
        close($fh);

        print "Gallery successfully created: $file\n";
    }
}

exit 0;
