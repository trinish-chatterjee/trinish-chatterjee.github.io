# Generate a QR code pointing to the LittleLink page on my website.
#
# Outputs (in this folder):
#   links_qr.svg       - vector, scales cleanly to ANY size (best for posters)
#   links_qr_150dpi.png - 1500 x 1500 px = 10 in x 10 in at 150 DPI
#                         (shrinking it to 5 in or 3 in only raises effective DPI)
#
# Run from the repo root:   Rscript _qr/make_links_qr.R
# Needs:                    install.packages(c("qrcode", "ragg"))
#
# The "_qr" folder starts with an underscore so Quarto ignores it when
# rendering the site.

library(qrcode)

url      <- "https://trinish-chatterjee.github.io/links/"
out_dir  <- "_qr"
inches   <- 10    # printed size of the PNG
dpi      <- 150
quiet    <- 4     # blank border in modules (QR spec minimum is 4)

# Error-correction level "H" tolerates ~30% damage/obstruction, which is
# the safest choice for a printed poster.
qr <- qr_code(url, ecl = "H")
m  <- unclass(qr)                      # logical matrix, TRUE = dark module
n  <- nrow(m)
total <- n + 2 * quiet
cat(sprintf("QR for %s: %d x %d modules (+%d quiet zone)\n", url, n, n, quiet))

# ---- SVG (vector) -----------------------------------------------------------
rects <- character(0)
for (r in seq_len(n)) for (c in seq_len(n)) if (m[r, c]) {
  rects <- c(rects, sprintf('<rect x="%d" y="%d" width="1" height="1"/>',
                            c - 1 + quiet, r - 1 + quiet))
}
svg <- c(
  sprintf('<svg xmlns="http://www.w3.org/2000/svg" width="%gin" height="%gin" viewBox="0 0 %d %d" shape-rendering="crispEdges">',
          inches, inches, total, total),
  sprintf('<title>QR code: %s</title>', url),
  sprintf('<rect width="%d" height="%d" fill="#ffffff"/>', total, total),
  '<g fill="#000000">', rects, '</g>',
  '</svg>'
)
svg_path <- file.path(out_dir, "links_qr.svg")
writeLines(svg, svg_path)

# ---- PNG (raster, 150 DPI) --------------------------------------------------
px <- inches * dpi
padded <- matrix(FALSE, total, total)
padded[quiet + seq_len(n), quiet + seq_len(n)] <- m
img <- ifelse(padded, "#000000", "#ffffff")

png_path <- file.path(out_dir, sprintf("links_qr_%ddpi.png", dpi))
ragg::agg_png(png_path, width = inches, height = inches, units = "in", res = dpi)
grid::grid.newpage()
grid::grid.raster(img, interpolate = FALSE)
invisible(dev.off())

cat("Wrote:", svg_path, "and", png_path, sprintf("(%d x %d px, %d DPI)\n", px, px, dpi))
