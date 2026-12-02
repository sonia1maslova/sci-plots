register_recipe("heatmap","02_circular_sectors","Network correspondence",228.6,228.6,"RColorBrewer sequential",
  draw = function(data,width_mm) {
    d <- .hm_input(data, square=FALSE)
    m <- d$matrix
    nr <- nrow(m)
    sectors <- levels(d$group)
    schemes <- rep(c("Blues","Purples","Greens","PuRd","Oranges"),length.out=length(sectors))
    colours <- matrix("#FFFFFF",nr,ncol(m),dimnames=dimnames(m))
    for (i in seq_along(sectors)) {
      sel <- d$group == sectors[i]
      ramp <- grDevices::colorRampPalette(RColorBrewer::brewer.pal(9,schemes[i]))(256)
      colours[,sel] <- ramp[1L+round(255*(m[,sel]-d$limits[1])/diff(d$limits))]
    }
    # circos.heatmap places its first matrix column in the outermost ring.
    heat <- t(colours[rev(seq_len(nr)),,drop=FALSE])
    lut <- unique(as.vector(heat))
    as_rpk_draw_fn(function() {
      circlize::circos.clear()
      on.exit(circlize::circos.clear(),add=TRUE)
      old <- graphics::par(mar=rep(0,4),family=resolve_font_family(),font=2,ps=12)
      on.exit(graphics::par(old),add=TRUE)
      ns <- length(sectors)
      gap <- c(rep(7,ns-1),22)
      if (sum(gap)>=360) stop("Too many sectors for the specified gaps.")
      circlize::circos.par(start.degree=90, gap.after=gap, track.margin=c(if (nr > 11) .035 else 0,0),
        cell.padding=rep(0,4), points.overflow.warning=FALSE,
        canvas.xlim=c(-1.04,1.04),canvas.ylim=c(-1.04,1.04))
      cex <- min(1,width_mm/185)
      track <- if (nr > 11) .36 else .036*nr
      circlize::circos.heatmap(heat, split=d$group, col=setNames(lut,lut), cluster=FALSE,
        cell.border="white",cell.lwd=.25,rownames.side="outside",rownames.font=2,
        rownames.cex=.60*cex,rownames.col="#111111",track.height=track)
      track_id <- circlize::get.current.track.index()
      for (sector in sectors) {
        idx <- which(d$group==sector)
        get_meta <- function(key) circlize::get.cell.meta.data(key,sector.index=sector,track.index=track_id)
        sig <- which(d$p[,idx,drop=FALSE]<.05,arr.ind=TRUE)
        if (nrow(sig)) {
          cols <- colours[cbind(sig[,1],idx[sig[,2]])]
          circlize::circos.text(sig[,2]-.5,sig[,1]-.5,rep("*",nrow(sig)),sector.index=sector,
            track.index=track_id, facing="inside",niceFacing=TRUE, font=2,
            col=ifelse(is_dark_hex(cols),"#FFFFFF","#111111"), cex=.55*cex, adj=c(.5,.35))
        }
        circlize::circos.text(get_meta("xcenter"),-.8,sector,sector.index=sector,track.index=track_id,
                             facing="bending.inside",niceFacing=TRUE,font=2,cex=.72*cex)
      }
      outer <- circlize::get.cell.meta.data("cell.top.radius",sectors[1],track_id)
      inner <- circlize::get.cell.meta.data("cell.bottom.radius",sectors[1],track_id)
      r <- inner + (seq_len(nr)-.5)/nr*(outer-inner)
      theta <- (90+tail(gap,1)/2)*pi/180
      graphics::text(r*cos(theta),r*sin(theta),rownames(m), srt=11,font=2,
                     cex=min(.47*cex,(outer-inner)/nr*par("pin")[2]*72/15),col="#111111")
    })
  })
