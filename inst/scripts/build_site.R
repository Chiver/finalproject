# Build the pkgdown site and repair the interactive tables.
#
# Run from the package root:  Rscript inst/scripts/build_site.R
#
# pkgdown removes every <script> whose file name contains "jquery" from Quarto
# articles, because the site template already loads jQuery. That also removes
# jquery.dataTables.min.js and jquery.nouislider.min.js, which the DT tables
# need, and the page then stops before drawing any widget. patch_widgets() puts
# the two scripts back in front of the DT binding.

patch_widgets <- function(docs = "docs") {
  for (f in list.files(file.path(docs, "articles"), pattern = "\\.html$", full.names = TRUE)) {
    html <- paste(readLines(f, warn = FALSE), collapse = "\n")
    m <- regmatches(html, regexpr('<script src="[^"]*_files/libs/datatables-binding-[^"]*"></script>', html))
    if (length(m) == 0 || grepl("jquery.dataTables.min.js", html, fixed = TRUE)) next
    libs <- sub('^<script src="(.*/libs)/datatables-binding.*$', "\\1", m)
    dirs <- list.files(file.path(dirname(f), libs))
    core <- grep("^dt-core-", dirs, value = TRUE)[1]
    noui <- grep("^nouislider-", dirs, value = TRUE)[1]
    add <- sprintf('<script src="%s/%s/js/jquery.dataTables.min.js"></script>', libs, core)
    if (!is.na(noui))
      add <- paste0(add, sprintf('<script src="%s/%s/jquery.nouislider.min.js"></script>', libs, noui))
    html <- sub(m, paste0(add, m), html, fixed = TRUE)
    writeLines(html, f)
    message("patched ", f)
  }
}

if (!interactive() && !nzchar(Sys.getenv("PATCH_ONLY"))) pkgdown::build_site(preview = FALSE)
patch_widgets()
