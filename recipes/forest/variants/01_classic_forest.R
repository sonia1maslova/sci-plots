register_recipe("forest","01_classic_forest","Grouped effect estimates",145,88,.rose_cyan,
  default=TRUE,draw=function(data,width_mm,xlab="Standardized effect") {
    d <- .forest_data(data)
    d <- d[order(match(d$group,unique(d$group))),]
    first <- !duplicated(d$group)
    d$y <- -(seq_len(nrow(d))+cumsum(first))
    headers <- d[first,]
    yr <- c(min(d$y)-.6,max(d$y)+1.65)
    t <- compute_typo_tokens(width_mm)
    yscale <- function() scale_y_continuous(breaks=c(d$y,headers$y+1),labels=c(paste0("  ",d$label),as.character(headers$group)),
                                            limits=yr,expand=c(0,0))
    left <- ggplot(d,aes(beta,y)) + geom_vline(xintercept=0,linetype=2,colour="#838D96",linewidth=.36) +
      geom_errorbar(aes(xmin=lower,xmax=upper),orientation="y",width=.16,linewidth=.55) +
      geom_point(aes(fill=p<.05),shape=21,size=2.6,stroke=.6) +
      scale_fill_manual(values=c("FALSE"="white","TRUE"="#45AECF"),guide="none") +
      yscale() + labs(x=xlab,y=NULL) + theme_yuhdua(width_mm,axis.line.y=element_blank(),
        axis.ticks.y=element_blank(),axis.text.y=element_text(hjust=0),
        plot.margin=margin(2,1,2,2,unit="mm"))
    d$text <- fmt_beta_ci(d$beta,d$lower,d$upper,d$p)
    right <- ggplot(d,aes(x=1,y=y,label=text)) +
      geom_text(hjust=1,family=resolve_font_family(),fontface="bold",size=t$annot_mm) +
      annotate("text",x=1,y=max(d$y)+1,label='bolditalic(beta) * bold(" [95% CI]")',parse=TRUE,hjust=1,
               family=resolve_font_family(),fontface="bold",size=t$annot_mm) +
      yscale() + scale_x_continuous(limits=c(0,1.02),expand=c(0,0)) +
      theme_yuhdua(width_mm,axis.text=element_blank(),axis.title=element_blank(),axis.line=element_blank(),
        axis.ticks=element_blank(),plot.margin=margin(2,2,2,0,unit="mm"))
    patchwork::wrap_plots(left,right,nrow=1,widths=c(1,.59))
  })
