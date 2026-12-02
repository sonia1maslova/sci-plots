register_recipe("heatmap","03_split_triangle","Correlation and significance",180,148,"MPL_PiYG",
  draw=function(data,width_mm) {
    d <- .hm_input(data)
    cells <- .hm_cells(d)
    upper <- subset(cells,row<x)
    upper$label <- paste0(sprintf("%.2f",upper$value),"\n",ifelse(is.na(upper$p),"",p_to_stars(upper$p)))
    mid <- subset(cells,row==x)
    mid$label <- rownames(d$matrix)
    text_mm <- min(compute_typo_tokens(width_mm)$annot_mm, width_mm/nrow(d$matrix)*.22)
    ggplot(cells,aes(x,y)) +
      geom_tile(data=subset(cells,row>x),aes(fill=value),colour="white",linewidth=.13) +
      geom_tile(data=mid,fill="#F2F3F1",colour="white",linewidth=.15) +
      geom_text(data=upper,aes(label=label,colour=value>=0),family=resolve_font_family(),fontface="bold",
                size=text_mm,lineheight=.78) +
      scale_colour_manual(values=c("FALSE"="#812847","TRUE"="#24582A"),guide="none") +
      geom_text(data=mid,aes(label=label),size=text_mm,fontface="bold",family=resolve_font_family()) +
      .hm_scale(d,width_mm) + .hm_axes(d,width_mm)
  })
