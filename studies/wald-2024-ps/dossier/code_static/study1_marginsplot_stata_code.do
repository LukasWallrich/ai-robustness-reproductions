use gender_study1_cleaned_data.dta 

encode (Name), gen (id)
encode State, gen (Stateid)

cloglog WasCandidateEither Gender##c.TotalYearsServiceNoEBLD##c.TotalYearsServiceNoEBLD isLtGov isAG isSecState WasHouse WasLtGov WasAG WasSecState SenEvent TotalIncumbents NumberOpportunities Year i.Stateid, cluster (id)

margins, at(TotalYearsServiceNoEBLD =(1(1)22) Gender=(0 1)) atmeans
marginsplot

