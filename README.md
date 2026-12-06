# generate-html4-gallery

One Perl script that scans a folder for images and writes a static, paginated
HTML 4.01 gallery. No CSS and no dependencies beyond core Perl.

## Requirements

- Perl 5 (uses the core `File::Find` module).

## Usage

```
perl generate_html4_gallery.pl [image-folder]
```

- `image-folder` defaults to `.`.
- Files are written to the current working directory, so `src` and `href`
  values resolve against it. Run from the folder that should hold the pages,
  or pass a path that works from there.
- If the folder is missing, the script stops with a usage message.

## Output

- Finds `.jpg`, `.jpeg`, `.png` and `.gif` files (case-insensitive), including
  subfolders.
- **24 images per page, 4 per row.**
- Page 1 is `gallery.html`; later pages are `gallery_2.html`,
  `gallery_3.html`, and so on.
- Each page has `Previous` / `Next` links and a `Page N of M` line.
- Each image is shown 300px wide and links to its own full-size file.

## Exit status

- `0` — gallery written.
- `1` — no images found.
- other non-zero — folder missing or the output file cannot be opened.

## Notes

- The pages use HTML 4.01 Transitional with deprecated tag attributes instead
  of CSS, on purpose.
- File names are written into the HTML without escaping. Avoid `"`, `&`, `<`
  and `>` in image file names.
- Each run first deletes the previous gallery pages from the current folder:
  `gallery.html` and any `gallery_<number>.html`. Other `gallery_*.html` files
  are left alone. This also happens when no images are found.
