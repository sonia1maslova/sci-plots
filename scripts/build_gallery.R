options(warn=2)
script <- sub("^--file=","",grep("^--file=",commandArgs(FALSE),value=TRUE)[1])
root <- dirname(dirname(normalizePath(script)))
source(file.path(root,"r_plotting_kit.R"),encoding="UTF-8")
gallery <- file.path(root,"gallery")
for (sub in c("figures","comparisons","palettes","colormaps"))
  dir.create(file.path(gallery,"assets",sub),recursive=TRUE,showWarnings=FALSE)

save_swatch <- function(key,cols,category,continuous=FALSE) {
  id <- gsub("/","__",key,fixed=TRUE)
  path <- file.path("assets",category,paste0(id,".png"))
  width <- if(continuous) 120 else 85
  draw <- as_rpk_draw_fn(function() {
    grid::grid.newpage()
    n <- length(cols)
    if (continuous) {
      grid::grid.raster(as.raster(matrix(cols,nrow=1)),width=1,height=1,interpolate=FALSE)
    } else {
      grid::grid.rect(x=(seq_len(n)-.5)/n,y=.5,width=1/n,height=1,
                      gp=grid::gpar(fill=cols,col=NA))
      grid::grid.text(sub("^#","",cols),x=(seq_len(n)-.5)/n,y=.22,
        gp=grid::gpar(col=ifelse(is_dark_hex(cols),"#FFFFFF","#111111"),fontface="bold",
                      fontfamily=resolve_font_family(),fontsize=if(n>4) 6.7 else 8.5))
    }
  })
  save_pub_plot(draw,file.path(gallery,path),width,if(continuous) 8 else 18,
                palette_ref=key,recipe_meta=list(kind=category))
  list(key=key,image=path,hex=I(cols),call=if(continuous) sprintf('load_colormap("%s")',key)
       else sprintf('load_palette("%s")',key))
}
catalogue <- list_recipes()
family_order <- c("heatmap","scatter","distribution","forest","circular","mediation_and_layout")
catalogue <- catalogue[order(match(catalogue$family,family_order),catalogue$variant),]
figures <- lapply(seq_len(nrow(catalogue)),function(i) {
  r <- catalogue[i,]
  path <- sprintf("assets/figures/%s__%s.png",r$family,r$variant)
  render_recipe(r$family,r$variant,out_path=file.path(gallery,path))
  meta_path <- sub("\\.png$",".meta.json",path)
  meta <- jsonlite::read_json(file.path(gallery,meta_path))
  cat(sprintf("FIG %02d/16  %s  %d x %d\n",i,path,meta$pixel_width,meta$pixel_height))
  c(as.list(r),list(image=path,metadata=meta_path,pixel_width=meta$pixel_width,
                    pixel_height=meta$pixel_height,bytes=unname(file.size(file.path(gallery,path))),
                    call=sprintf('render_recipe("%s", "%s")',r$family,r$variant)))
})
palettes <- lapply(list_palettes(),function(key) save_swatch(key,load_palette(key),"palettes"))
colormaps <- lapply(list_colormaps(),function(key) save_swatch(key,load_colormap(key,n=NULL),"colormaps",TRUE))
comparison <- list(family="heatmap",image="assets/comparisons/heatmap_tryon_compare.png",
                   metadata="assets/comparisons/heatmap_tryon_compare.meta.json",
                   width_mm=500,height_mm=119,
                   call='compare_variants("heatmap", ncol = 4, width_mm = 500, height_mm = 119)')
shared <- load_demo_data("heatmap")
invisible(compare_variants("heatmap",data=shared,ncol=4,width_mm=comparison$width_mm,
                           height_mm=comparison$height_mm,out_path=file.path(gallery,comparison$image)))
dims <- read_png_dims(file.path(gallery,comparison$image))
comparison$pixel_width <- unname(dims[1]); comparison$pixel_height <- unname(dims[2])
comparison$bytes <- unname(file.size(file.path(gallery,comparison$image)))
manifest <- list(version="1.0",figures=unname(figures),comparisons=list(comparison),
                 palettes=unname(palettes),colormaps=unname(colormaps))
payload <- jsonlite::toJSON(manifest,auto_unbox=TRUE,pretty=TRUE,null="null",na="null")
writeLines(enc2utf8(payload),file.path(gallery,"gallery_manifest.json"),useBytes=TRUE)
template <- readLines(file.path(root,"scripts","gallery_template.html"),encoding="UTF-8")
slot <- which(template=="<!-- MANIFEST -->")
stopifnot(length(slot)==1L)
template[slot] <- paste0('<script type="application/json" id="manifest">',gsub("<","\\\\u003c",payload,fixed=TRUE),'</script>')
writeLines(enc2utf8(template),file.path(gallery,"index.html"),useBytes=TRUE)
cat(sprintf("Gallery complete: %d figures, 1 comparison, %d palettes, %d colormap.\n",
            length(figures),length(palettes),length(colormaps)))
