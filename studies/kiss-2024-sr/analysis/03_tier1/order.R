# Separate, non-voting families use the original common participant draws.
order_cells <- list()
reverse <- list()
for(e in 1:2) {
  ex <- experiments[[e]]
  r <- results[[e]]
  for(y in endpoints) {
    s <- orientation(y)
    contrast <- function(f) {
      k <- paste(f,c("ser_ma","ser_am"),sep=".")
      a <- r$full[[y]][k]
      b <- r$initial[[y]][,k]
      limits(a[1]-a[2],b[,1]-b[,2],s)
    }
    a <- contrast("row"); b <- contrast("pool")
    key <- "pool.ser_am"
    am <- limits(r$full[[y]][key],r$initial[[y]][,key],s)
    order_cells[[ids(e,"order",y)]] <- cell(a,b,within=contrast("within"),arousal_first=am,
                                           ok=a$pass && b$pass)
    reverse[[ids(e,y)]] <- if(!am$pass) NA_integer_ else if(am$ci[1]>0) 1L else if(am$ci[2]<0) -1L else 0L
  }
  point <- lag_fit(ex$lag,seq_len(ex$n))
  sim <- run_draws(ex,streams_all[[e]],"lag",cache)$lag
  stat <- function(k,s=1) limits(point[k],sim[,k],s)
  absent <- list(status="No corresponding lagged model in the original analysis.")
  delta <- stat("delta"); ma <- stat("ma"); am <- stat("am")
  order_cells[[ids(e,"crosslag")]] <- cell(absent,delta,ma=ma,am=am,
      unstandardised=list(ma=stat("raw_ma"),am=stat("raw_am")),pairs=nrow(ex$lag$pairs),
      ok=delta$pass && ma$pass && am$pass)
  for(y in endpoints) for(m in ratings) {
    fw <- stat(paste("forward",m,y,sep="_"),orientation(y))
    rev <- stat(paste("reverse",m,y,sep="_"))
    order_cells[[ids(e,"lag",m,y)]] <- cell(absent,fw,reverse=rev,
      reverse_excludes_zero=rev$pass && prod(rev$ci)>0,ok=fw$pass && rev$pass)
  }
}
write_result(5,order_cells,seeds=lapply(streams_all,"[[","seeds"),
  arousal_first=list(oriented_sign_if_excludes_zero=reverse,positive=sum(unlist(reverse)==1),
                     negative=sum(unlist(reverse)==-1),excludes=sum(unlist(reverse)!=0)),
  limitation="Within-person centring can bias both autoregressive coefficients downwards. A lag cannot establish causality.")
