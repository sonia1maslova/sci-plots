register_recipe("distribution","02_paired_slope","Paired hemisphere scores",85,86,.rose_cyan,
  draw=function(data,width_mm,ylab="Behavioral score") {
    if (!all(c("id","condition","value") %in% names(data))) stop("Supply id, condition, value.")
    d <- data[!is.na(data$id) & !is.na(data$condition) & is.finite(data$value),]
    d$condition <- if(is.factor(d$condition)) droplevels(d$condition) else factor(d$condition,levels=unique(d$condition))
    if (nlevels(d$condition)!=2 || anyDuplicated(d[c("id","condition")])) stop("Need two conditions and one value per subject and condition.")
    tab <- table(d$id,d$condition)
    d <- d[as.character(d$id) %in% rownames(tab)[rowSums(tab)==2],]
    g <- lapply(split(d,d$condition),function(x) x$value[order(x$id)])
    if(length(g[[1]])<2) stop("At least two complete pairs required.")
    test <- stats::t.test(g[[1]],g[[2]],paired=TRUE)
    means <- vapply(g,mean,numeric(1))
    half <- vapply(g,function(z) stats::qt(.975,length(z)-1)*stats::sd(z)/sqrt(length(z)),numeric(1))
    s <- data.frame(x=c(.87,2.13),mean=means,lo=means-half,hi=means+half)
    yr <- range(d$value,s$lo,s$hi); span <- max(diff(yr),.01)
    d$x <- as.integer(d$condition)
    ggplot(d,aes(x,value)) + geom_line(aes(group=id),colour="#94A3B8",alpha=.38,linewidth=.28) +
      geom_point(aes(colour=condition),size=1.25,alpha=.7) + scale_color_yuhdua(guide="none") +
      geom_errorbar(data=s,aes(x=x,ymin=lo,ymax=hi),inherit.aes=FALSE,width=.065,linewidth=.62) +
      geom_point(data=s,aes(x=x,y=mean),inherit.aes=FALSE,shape=18,size=2.8) +
      .bracket(1,2,yr[2]+.09*span,.034*span,test$p.value,width_mm) +
      scale_x_continuous(breaks=1:2,labels=levels(d$condition),limits=c(.65,2.35)) +
      coord_cartesian(ylim=c(yr[1]-.05*span,yr[2]+.28*span),expand=FALSE) +
      labs(x=NULL,y=ylab) + theme_yuhdua(width_mm)
  })
