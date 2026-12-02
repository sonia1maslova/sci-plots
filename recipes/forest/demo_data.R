.demo_forest <- function(variant=NULL) .seeded(86,function() {
  beta <- c(.31,.18,-.13,.08,.24,-.05) + runif(6,-.02,.02)
  se <- c(.052,.068,.045,.062,.071,.047)
  data.frame(label=.domains,group=rep(c("Performance","Individual traits"),each=3),domain=.domains,
             beta=beta,lower=beta-1.96*se,upper=beta+1.96*se,p=2*stats::pnorm(-abs(beta/se)))
})
.forest_data <- function(d) {
  if(!all(c("label","beta","lower","upper","p") %in% names(d)) || !nrow(d)) stop("Need label, beta, lower, upper, p.")
  if(any(!is.finite(as.matrix(d[c("beta","lower","upper")]))) || any(d$lower>d$beta | d$upper<d$beta)) stop("Intervals must bracket the estimate.")
  .p_threshold(d$p)
  if(anyNA(d$p)) stop("Provide a p-value for each estimate.")
  if(is.null(d$group)) d$group <- "Estimates"
  d
}
