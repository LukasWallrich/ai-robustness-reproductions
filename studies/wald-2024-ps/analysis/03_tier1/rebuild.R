# Vectorise the wide year loops and candidate scans. Apply the notebook's
# role dictionary, manual corrections and election collapse directly.
suppressPackageStartupMessages({library(dplyr);library(stringr)})
r1 <- readLines("original/Study 1/study1_code.Rmd",warn=FALSE)
original <- function(lines) eval(parse(text=r1[lines]),envir=parent.frame())
read_input <- function(name) as.data.frame(readr::read_csv(file.path("data/raw",paste0(name,".csv")),
                                                           show_col_types=FALSE))
service_history <- function() {
  riskpoolraw.df <- read_input("RiskPoolData")
  rolenames <- read_input("RoleNames")
  original(c(56:63,68:79))
  r <- riskpoolraw.df
  n <- r$End-r$Start+1
  stopifnot(all(n>0))
  h <- r[rep(seq_len(nrow(r)),n),]
  h$Year <- h$Start+sequence(n)-1
  h$InOffice <- with(h,ifelse(Year==End & LameDuck==1,paste(Office,"LameDuck"),
    ifelse(Year==Start & Year!=End & EarlyBird==1,paste(Office,"EarlyBird"),Office)))
  # As in R1 244-382, take the first descriptor and concatenate unique
  # office strings in source order, before stripping punctuation from names.
  info <- r[!duplicated(r$CandOneState),c("CandOneState","Name","State","Gender","isMinority","BirthYear")]
  h <- h |> group_by(CandOneState,Year) |>
    summarise(InOffice=paste(unique(InOffice),collapse=""),.groups="drop") |>
    left_join(info,by="CandOneState") |> arrange(Year,match(CandOneState,info$CandOneState))
  h$NameNorm <- gsub("[[:punct:]]","",gsub(" ","",str_trim(h$Name)))
  h$NameNormState <- paste(h$NameNorm,h$State)
  riskpoollong.df <- as.data.frame(h)
  riskpoollong.df$office <- ""
  original(412:463)
  h <- riskpoollong.df.rem
  # R1 468-498 compares the adjacent calendar year within normalised name and state.
  key <- paste(h$NameNormState,h$Year)
  adjacent <- function(offset,flag) {
    j <- match(paste(h$NameNormState,h$Year+offset),key)
    flag==1 & (is.na(j) | h$office!=h$office[j])
  }
  stopifnot(!anyDuplicated(key))
  only <- adjacent(1,h$EarlyBird)+adjacent(-1,h$LameDuck)==1
  h$EarlyBird[only] <- h$LameDuck[only] <- 0
  for(k in offices) h[[sub("^is","Was",k)]] <- ave(h[[k]],h$NameNormState,
    FUN=function(x) lag(cummax(x),default=0))
  h
}
rebuild <- function(h,remove_flags=FALSE) {
  if(remove_flags) h$EarlyBird <- 0
  h <- h |> group_by(NameNormState) |>
    mutate(TotalYearsService=row_number(),TotalYearsServiceNoEBLD=cumsum(EarlyBird==0 & LameDuck==0)) |>
    ungroup() |> select(Name=NameNorm,NameState=NameNormState,State=StateNoSpace,Gender,
      isMinority,Year,all_of(offices),starts_with("Was"),EarlyBird,LameDuck,TotalYearsService,
      TotalYearsServiceNoEBLD,BirthYear)
  candidate.df <- read_input("CandidateData")
  opinions.df <- read_input("Polls")
  candidates <- candidate.df |>
    transmute(State=gsub(" ","",State),Year,Name=gsub("[[:punct:]]","",gsub(" ","",Candidate)),
              GovEvent1SenEvent0=Gov1Sen0,RaceIDType=paste(RaceID,Type),TypeOfEvent=Type,Incumbent)
  race <- c("State","Year","GovEvent1SenEvent0","RaceIDType","TypeOfEvent")
  elections <- candidates |> group_by(across(all_of(race))) |>
    summarise(inc=sum(Incumbent==1),.groups="drop")
  people <- candidates |> group_by(across(all_of(c(race,"Name")))) |>
    summarise(WasCandidate=n(),Incumbent=sum(Incumbent==1),.groups="drop")
  prior <- candidates |> filter(!TypeOfEvent %in% c("Succession","Appointment")) |>
    group_by(Name,State) |> summarise(first=min(Year),.groups="drop")
  sengov.df <- h |> inner_join(elections,by=c("State","Year"),relationship="many-to-many") |>
    left_join(people,by=c(race,"Name")) |> left_join(prior,by=c("Name","State")) |>
    left_join(opinions.df,by="Year") |>
    mutate(WasCandidate=coalesce(WasCandidate,0L),Incumbent=coalesce(Incumbent,0L),
      WouldBeAgainstIncumbent=inc-Incumbent,PriorRuns=as.numeric(!is.na(first)&first<Year)) |>
    arrange(GovEvent1SenEvent0,match(RaceIDType,candidates$RaceIDType)) |> as.data.frame()
  original(c(738:741,755:795,801,807,864:871,910:923))
  # Carry the inclusive clock through the same join for X-03.
  merged_test <- right_join(sengov.df.main.unique,test,by=c("NameState","Year"))
  original(932:940)
  as.data.frame(merged_test_first_only)
}
panel_key <- function(x) paste(x$NameState,x$Year)
service_results <- function(d,h) {
  a <- rebuild(h)
  b <- rebuild(h,TRUE)
  i <- match(panel_key(d),panel_key(a))
  j <- match(panel_key(a),panel_key(b))
  fields <- unique(c("Name","NameState","isHouse",all.vars(m1)))
  matches <- setNames(vapply(fields,function(k)
    isTRUE(all(d[[k]][!is.na(i)]==a[[k]][i[!is.na(i)]])),logical(1)),fields)
  gates <- list(rows=nrow(a)==25646,names=length(unique(a$Name))==6439,
    unique_anchor=!anyDuplicated(panel_key(a)),unique_after=!anyDuplicated(panel_key(b)),
    exact_keys=!anyNA(i),fields_on_common_keys=as.list(matches),no_lost_keys=!anyNA(j),
    outcomes=isTRUE(all(a$WasCandidateEither==b$WasCandidateEither[j])),
    clock=isTRUE(all(a[[E]]<=b[[E]][j])))
  # Retain the numerical fits for audit even if a key mismatch disqualifies
  # the check. These estimates then carry no evidentiary weight.
  x <- person_fit(a); y <- person_fit(b)
  gates$anchor <- fit_gates(x,a); gates$alternative <- fit_gates(y,b)
  one <- summarise_link(x); two <- summarise_link(y)
  clock <- a
  clock[[E]] <- a$TotalYearsService
  clock[[paste0(E,"_sq")]] <- clock[[E]]^2
  b$old <- a[[E]][match(panel_key(b),panel_key(a))]
  movement <- b |> mutate(office=office(b),added=is.na(old),
    shifted=!added & old<TotalYearsServiceNoEBLD) |> group_by(Gender,office) |>
    summarise(restored=sum(added),events=sum(added*WasCandidateEither),shifted_rows=sum(shifted),
      shifted_events=sum(shifted*WasCandidateEither),
      across_1=sum(!added & old<=1 & TotalYearsServiceNoEBLD>1),
      across_5=sum(!added & old<=5 & TotalYearsServiceNoEBLD>5),
      across_9=sum(!added & old<=9 & TotalYearsServiceNoEBLD>9),.groups="drop")
  ok <- all(unlist(gates))
  reason <- if(!gates$exact_keys)
    "The source and released panels have different name-state-year keys under the notebook punctuation rule." else
    "The panel or fit failed a model-field, eligibility or estimability gate."
  list(n=nrow(a),cells=list(female_gap_eb0=cell(one$female_gap,two$female_gap,ok,reason=reason),
    fxe_eb0=cell(one$fxe,two$fxe,ok,reason=reason)),diagnostics=gates,original_flags=sum(h$EarlyBird),
    unmatched_released=sum(is.na(i)),unmatched_rebuilt=sum(!panel_key(a) %in% panel_key(d)),
    unmatched_names=length(unique(d$Name[is.na(i)])),unmatched_years=d$Year[is.na(i)],
    anchor=one,eb0=two,changes=movement,clock_all_service=summarise_link(person_fit(clock)))
}
service_check <- function(d) {
  save_check(4)
  do.call(save_check,c(list(i=4),service_results(d,service_history())))
}
