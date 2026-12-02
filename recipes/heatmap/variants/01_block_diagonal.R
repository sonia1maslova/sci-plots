register_recipe("heatmap","01_block_diagonal","Module correlations",145,122,"MPL_PiYG",
  default = TRUE, draw = function(data, width_mm) {
    d <- .hm_input(data)
    cells <- .hm_cells(d)
    ends <- cumsum(as.integer(table(d$group)))
    starts <- c(1L,head(ends,-1)+1L)
    n <- nrow(d$matrix)
    blocks <- data.frame(xmin = starts-.5, xmax = ends+.5, ymin = n-ends+.5, ymax = n-starts+1.5)
    # A second axis labels the centre of each diagonal module.
    ggplot(cells,aes(x,y)) + geom_tile(aes(fill=value), colour="white", linewidth=.13) +
      geom_rect(data=blocks,aes(xmin=xmin,xmax=xmax,ymin=ymin,ymax=ymax),
                inherit.aes=FALSE, fill=NA, colour="black", linewidth=.43) +
      .hm_scale(d,width_mm) + .hm_axes(d,width_mm,clip="off")[-1] +
      scale_x_continuous(breaks=seq_len(n),labels=colnames(d$matrix),expand=c(0,0),
        sec.axis=dup_axis(breaks=(ends+starts)/2,labels=levels(d$group),name=NULL)) +
      theme(axis.text.x.top=element_text(angle=0,hjust=.5,margin=margin(b=2,unit="mm")),axis.line.x.top=element_blank())
  })
