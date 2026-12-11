**CR Analysis
clear *
set more off
tempfile temp0 temp1 temp2 temp98 temp99
tempvar v1 v2 v3

insheet using "CR.csv", clear

**	0.	AUXILIARY VARIABLES AND FILE
	
	encode country, gen(Country)
		drop country
	rename Country country
		
	egen `v1' = rownonmiss(rating_*)
	tab `v1'
gen tookpart=`v1'>0 
gen complete=`v1'==20 

gen social=.
		replace social=1 if pass_screener2!=.
		replace social=0 if no==1
		
gen share=.
		replace share=1 if pass_screener2!=.
		replace share=0 if none==1

gen female=sex-1
gen numpassed=pass_attention1+pass_attention2
replace nfc=6-nfc	// originally reverse-coded
gen college=edu>5
	replace college=. if edu==.
recode vaccine1 (1=5) (2=4) (3=3) (4=2) (5=1) (6=5)

gen dummyminority=2-minority

gen guessvaccine2=vaccine2
		replace guessvaccine2=. if guessvaccine2>100

gen ageq=.
	replace ageq=1 if age>0&age<25
	replace ageq=2 if age>24&age<35
	replace ageq=3 if age>34&age<45
	replace ageq=4 if age>44&age<55
	replace ageq=5 if age>54&age<65
	replace ageq=6 if age>64&age!=.		
		
foreach y in nfc crt numpassed college imp_acc cues trust wvs250 wvs108 believe wvs106 wvs176 urbanrural risk dummyminority vaccine1 guessvaccine2 age ses female {
		egen M`y'=mean(`y') if pass_attention1!=. , by(country)
		egen S`y'=sd(`y') if pass_attention1!=. , by(country)
		gen z`y'=(`y'-M`y')/S`y'
		drop M`y' S`y'
	}

gen xwvs106 =abs(wvs106 -5.5)		// scale 1-10
gen xwvs176 =abs(wvs176 -5.5)		// scale 1-10
gen xwvs108 =abs(wvs108 -5.5)		// scale 1-10
gen xwvs250 =abs(wvs250 -5.5)		// scale 1-10
gen xnfc =abs(nfc -3)				// scale 1-5
gen ximp_acc =abs(imp_acc -3)		// scale 1-5
gen xcues =abs(cues -4)				// scale 1-7
gen xtrust =abs(trust -4)			// scale 1-7
gen xrisk =abs(trust -5)			// scale 0-10
gen xvaccine1 =abs(vaccine1 -3)		// scale 1-5
	
foreach y in xnfc ximp_acc xcues xtrust xwvs250 xwvs108 xwvs106 xwvs176 xrisk xvaccine1 {
	egen M`y'=mean(`y'), by(country)
	egen S`y'=sd(`y'), by(country)
	gen z`y'=(`y'-M`y')/S`y'
	drop M`y' S`y' `y'
}

gen Gini=country
	recode Gini (1=42.9) (2=34.4) (3=53.4) (4=38.5) (5=31.5) (6=34.7) (7=35.7) (8=35.9) (9=45.4) (10=35.1) (11=42.3) (12=37.5) (13=.) (14=35.1) (15=41.4) (16=63)
gen GDP_pc_PPP_2019=country
	recode GDP_pc_PPP_2019 (1=23040.3) (2=53378.4) (3=15300) (4=16804.4) (5=12283.8) (6=43443.6) (7=6996.6) (8=45719) (9=20944) (10=5362.8) (11=9302.4) (12=29181.4) (13=49040.3) (14=49930.2) (15=65297.5) (16=13034.2) 
gen PowerDistance=country
	recode PowerDistance (1=49) (2=38) (3=69) (4=80) (5=70) (6=57) (7=77) (8=50) (9=81) (10=80) (11=94) (12=93) (13=95) (14=35) (15=40) (16=49) 
gen corruption=country
	recode corruption (1=38) (2=73) (3=38) (4=45) (5=33) (6=61) (7=40) (8=56) (9=31) (10=24) (11=33) (12=29) (13=53) (14=78) (15=67) (16=44) 
gen HDI=country
	recode HDI (1=0.845) (2=0.944) (3=0.765) (4=0.761) (5=0.707) (6=0.904) (7=0.645) (8=0.892) (9=0.779) (10=0.539) (11=0.718) (12=0.824) (13=0.854) (14=0.932) (15=0.926) (16=0.709) 
gen freedom=country
	recode freedom (1=84) (2=95) (3=73) (4=9) (5=18) (6=90) (7=66) (8=90) (9=60) (10=43) (11=55) (12=19) (13=7) (14=93) (15=83) (16=79) 
gen Individualism=country
	recode Individualism (1=46) (2=90) (3=38) (4=20) (5=25) (6=51) (7=48) (8=76) (9=30) (10=30) (11=32) (12=39) (13=25) (14=89) (15=91) (16=65) 

preserve	
	keep if tookpart==1
	keep id country condition rating_* z* Gini-Individualism		
	reshape long rating_, i(id) j(item_num)
	rename rating_ rating
	drop if rating==.
	replace rating=(rating-1)/5	// rescale rating
	gen real=.
	replace real=0 if rating!=.
	replace real=1 if item_num>30 & rating!=.
	gen prompt=condition==2
	gen justacc=condition==3
	gen tips=condition==4
	gen rXprompt=real*prompt
	gen rXtips=real*tips
	gen rXjustacc=real*justacc
	save CRL, replace
restore

** 1.	MAIN TEXT

/*Abstract & Introduction*/	tab country if tookpart==1
/*Abstract & Introduction*/	preserve
/*Abstract & Introduction*/	use CRL, clear
/*Abstract & Introduction*/	tab country
/*Abstract & Introduction*/	restore

/*Figure 2*/	tab condition if tookpart==1
/*Figure 2*/	forvalues i = 0/1 {
/*Figure 2*/	preserve
/*Figure 2*/		use CRL, clear
/*Figure 2*/		keep if condition==3
/*Figure 2*/		keep country rating real id item_num
/*Figure 2*/		tabstat rating, by(country) stats(mean n)
/*Figure 2*/		xi: statsby _b _se, clear by(country): cluster2 rating if real==`i', fcluster(id) tcluster(item_num)
/*Figure 2*/		metan _b_cons _se_cons, label(namevar=country) sortby(country) nograph random
/*Figure 2*/	restore
/*Figure 2*/	}

/*Figure 3/S5*/foreach y in znfc zcrt znumpassed zimp_acc zcues ztrust zwvs250 zwvs108 zbelieve zwvs106 zwvs176  zurbanrural zrisk zdummyminority zvaccine1 zguessvaccine2 {
/*Figure 3*/	preserve
/*Figure 3*/		use CRL, clear
/*Figure 3*/			gen Xzcollege=zcollege 
/*Figure 3*/			gen Xzage=zage
/*Figure 3*/			gen X2zage=zage*zage
/*Figure 3*/			gen Xzfemale=zfemale
/*Figure 3*/			gen Xzses=zses
/*Figure 3*/			gen X2zses=zses*zses
/*Figure 3*/			keep if condition==3
/*Figure 3*/			xi:statsby _b _se, clear by(country): cluster2 rating i.real*`y' i.real*Xzcollege i.real*Xzage i.real*X2zage i.real*Xzfemale i.real*Xzses i.real*X2zses, fcluster(id) tcluster(item_num)
/*Figure 3*/			metan _b_IreaXz _se_IreaXz, label(namevar=country) sortby(country) title("`y'") random
/*Figure 3*/	restore
/*Figure 3*/}
//   for the variables that are also used as controls, we do them separately
// 		college
/*Figure 3*/	preserve
/*Figure 3*/		use CRL, clear
/*Figure 3*/			gen Xzage=zage
/*Figure 3*/			gen X2zage=zage*zage
/*Figure 3*/			gen Xzfemale=zfemale
/*Figure 3*/			gen Xzses=zses
/*Figure 3*/			gen X2zses=zses*zses
/*Figure 3*/			keep if condition==3
/*Figure 3*/			xi:statsby _b _se, clear by(country): cluster2 rating i.real*zcollege i.real*Xzage i.real*X2zage i.real*Xzfemale i.real*Xzses i.real*X2zses, fcluster(id) tcluster(item_num)
/*Figure 3*/			metan _b_IreaXz _se_IreaXz, label(namevar=country) sortby(country) title("College") random
/*Figure 3*/	restore
// 		age
/*Figure 3*/	preserve
/*Figure 3*/		use CRL, clear
/*Figure 3*/			gen Xzcollege=zcollege 
/*Figure 3*/			gen Xzfemale=zfemale
/*Figure 3*/			gen Xzses=zses
/*Figure 3*/			gen X2zses=zses*zses
/*Figure 3*/			keep if condition==3
/*Figure 3*/			xi:statsby _b _se, clear by(country): cluster2 rating i.real*zage i.real*Xzcollege i.real*Xzfemale i.real*Xzses i.real*X2zses, fcluster(id) tcluster(item_num)
/*Figure 3*/			metan _b_IreaXz _se_IreaXz, label(namevar=country) sortby(country) title("Age") random
/*Figure 3*/	restore
//		female
/*Figure 3*/	preserve
/*Figure 3*/		use CRL, clear
/*Figure 3*/			gen Xzcollege=zcollege 
/*Figure 3*/			gen Xzage=zage
/*Figure 3*/			gen X2zage=zage*zage
/*Figure 3*/			gen Xzses=zses
/*Figure 3*/			gen X2zses=zses*zses
/*Figure 3*/			keep if condition==3
/*Figure 3*/			xi:statsby _b _se, clear by(country): cluster2 rating i.real*zfemale i.real*Xzcollege i.real*Xzage i.real*X2zage i.real*Xzses i.real*X2zses, fcluster(id) tcluster(item_num)
/*Figure 3*/			metan _b_IreaXz _se_IreaXz, label(namevar=country) sortby(country) title("Female") random
/*Figure 3*/	restore
// 		ses
/*Figure 3*/	preserve
/*Figure 3*/		use CRL, clear
/*Figure 3*/			gen Xzcollege=zcollege 
/*Figure 3*/			gen Xzage=zage
/*Figure 3*/			gen X2zage=zage*zage
/*Figure 3*/			gen Xzfemale=zfemale
/*Figure 3*/			keep if condition==3
/*Figure 3*/			xi:statsby _b _se, clear by(country): cluster2 rating i.real*zses i.real*Xzcollege i.real*Xzage i.real*X2zage i.real*Xzfemale, fcluster(id) tcluster(item_num)
/*Figure 3*/			metan _b_IreaXz _se_IreaXz, label(namevar=country) sortby(country) title("SES") random
/*Figure 3*/	restore

/*Figure 4*/	tab condition if tookpart==1
/*Figure 4a*/foreach j in 3 1 {
/*Figure 4a*/	preserve
/*Figure 4a*/		use CRL, clear
/*Figure 4a*/		tab country if condition==3 | condition==1
/*Figure 4a*/		keep if condition==`j'
/*Figure 4a*/		egen Mr=mean(rating), by(country)
/*Figure 4a*/		egen Sr=sd(rating), by(country)
/*Figure 4a*/		gen zr=(rating-Mr)/Sr
/*Figure 4a*/		drop Mr Sr
/*Figure 4a*/		xi:statsby _b _se, clear by(country): cluster2 zr real, fcluster(id) tcluster(item_num)
/*Figure 4a*/		metan _b_real _se_real, label(namevar=country) name(disc_`j') sortby(country) title("Discernment") random
/*Figure 4a*/	restore
/*Figure 4a*/}
/*Figure 4b*/	preserve
/*Figure 4b*/		use CRL, clear
/*Figure 4b*/		keep if condition==3 | condition==1
/*Figure 4b*/		egen Mr3=mean(rating) if condition==3, by(country)
/*Figure 4b*/		egen Sr3=sd(rating) if condition==3, by(country)
/*Figure 4b*/		gen zr3=(rating-Mr3)/Sr3 if condition==3
/*Figure 4b*/		egen Mr1=mean(rating) if condition==1, by(country)
/*Figure 4b*/		egen Sr1=sd(rating) if condition==1, by(country)
/*Figure 4b*/		gen zr1=(rating-Mr1)/Sr1 if condition==1
/*Figure 4b*/		gen zr=zr3 if condition==3
/*Figure 4b*/		replace zr=zr1 if condition==1
/*Figure 4b*/		gen Accuracy=condition==3
/*Figure 4b*/		drop Mr* Sr* zr3 zr1
/*Figure 4b*/		xi:statsby _b _se, clear by(country): cluster2 zr i.real*Accuracy, fcluster(id) tcluster(item_num)
/*Figure 4b*/		metan _b_IreaX _se_IreaX, label(namevar=country) name(disc_A) sortby(country) title("Discernment") random
/*Figure 4b*/	restore
/*Figure 4c*/tab imp_acc
/*Figure 4c*/tab imp_sur
/*Figure 4c*/tab imp_int
/*Figure 4c*/tab imp_pol
/*Figure 4c*/tab imp_fun

/*Figure 5ad*/preserve		
/*Figure 5ad*/	use CRL, clear
/*Figure 5ad*/	tabstat rating, by(country) stats(mean n)
/*Figure 5ad*/	xi:statsby _b _se, clear by(country): cluster2 rating i.real*prompt i.real*tips i.real*justacc, fcluster(id) tcluster(item_num)
/*Figure 5ad*/	gen p_b_IreaXpromp_1 = _b_IreaXpromp_1/_b_Ireal_1
/*Figure 5ad*/	gen p_se_IreaXpromp_1 = _se_IreaXpromp_1/_b_Ireal_1
/*Figure 5ad*/	metan p_b_IreaXpromp_1 p_se_IreaXpromp_1, label(namevar=country ) name(paskacc_disc) sortby(country) title("Prompt Effect on Discernment (%)") random
/*Figure 5ad*/	gen p_b_IreaXtips_1 = _b_IreaXtips_1/_b_Ireal_1
/*Figure 5ad*/	gen p_se_IreaXtips_1 = _se_IreaXtips_1/_b_Ireal_1
/*Figure 5ad*/	metan p_b_IreaXtips_1 p_se_IreaXtips_1, label(namevar=country ) name(ptips_disc) sortby(country) title("Tips Effect on Discernment (%)") random
/*Figure 5ad*/restore
/*Figure 5b*/preserve
/*Figure 5b*/	use CRL, clear
/*Figure 5b*/	xi:	statsby _b _se, clear by(country ): cluster2 rating i.real*prompt i.real*tips i.real*justacc, fcluster(id) tcluster(item_num)
/*Figure 5b*/	gen p_b_IreaXpromp_1 = _b_IreaXpromp_1/_b_Ireal_1
/*Figure 5b*/	tabstat p_b_IreaXpromp_1, by(country)   //y axis values		
/*Figure 5b*/	tabstat _b_IreaXjusta_1, by(country)	//x axis values
/*Figure 5b*/	pwcorr _b_IreaXjusta_1 p_b_IreaXpromp_1, sig
/*Figure 5b*/	ci2 _b_IreaXjusta_1 p_b_IreaXpromp_1, corr
/*Figure 5b*/	//scatter p_b_IreaXpromp_1 _b_IreaXjusta_1 , ytitle("Prompt effect on Discernment") xtitle("Disconnect between accuracy and sharing") mlabel(country) name(asking_v_disconnect)
/*Figure 5b*/restore
/*Figure 5c*/preserve		
/*Figure 5c*/	use CRL, clear
/*Figure 5c*/	collapse (mean) rating real , by(item_num condition country)		
/*Figure 5c*/	gen IC=item_num +country*1000
/*Figure 5c*/	reshape wide rating , i(IC) j(condition )		
/*Figure 5c*/	gen tipsEffect=(rating4-rating1)/rating1
/*Figure 5c*/	gen promptEffect=(rating2-rating1)/rating1					
/*Figure 5c*/	gen perceivedAcc=rating3
/*Figure 5c*/	tabstat perceivedAcc, by(item_num)
/*Figure 5c*/	tabstat promptEffect, by(item_num)
/*Figure 5c*/	collapse (mean) promptEffect perceivedAcc, by(item_num)
/*Figure 5c*/	pwcorr promptEffect perceivedAcc, sig
/*Figure 5c*/	ci2 promptEffect perceivedAcc, corr
/*Figure 5c*/	//tabstat tipsEffect, by(item_num)
/*Figure 5c*/restore

/*in-text*/preserve
/*in-text*/	tab condition
/*in-text*/	keep if condition==2 | condition==4
/*in-text*/	xi:statsby _b _se, clear by(country): reg trhelp condition, beta
/*in-text*/	d
/*in-text*/	metan _b_condition _se_condition, label(namevar=country) name(`y') sortby(country) title("`y'") random
/*in-text*/restore
/*in-text*/tab trlike if condition==2
/*in-text*/tab trlike if condition==4

/*Figure 6 written in R*/

/*Methods*/ tab no
/*Methods*/ tab pass_screener1
/*Methods*/ tab pass_screener2
/*Methods*/ tab pass_attention1
/*Methods*/ tab tookpart if pass_attention1!=.
/*Methods*/ tab complete if pass_attention1!=.
/*Methods*/ tab country if complete==1
/*Methods*/ sum duration if complete==1, det
/*Methods*/ sum age female

/*Figure S1*/gen md=substr(start, 6,2) + substr(start, 9,2)
/*Figure S1*/	tab md country if tookpart==1
/*Figure S1*/	drop md	

/*Table S2*/bys country: gen Initial_N=_N
/*Table S2*/bys country: egen Mobile=sum(mobile)
/*Table S2*/bys country: egen Pass_filter1=sum(pass_screener1)
/*Table S2*/bys country: egen Pass_filter2=sum(pass_screener2)
/*Table S2*/bys country: egen Pass_filter3=sum(social)
/*Table S2*/bys country: egen Pass_filters=count(pass_attention1)
/*Table S2*/bys country: egen Pass_att1=sum(pass_attention1)
/*Table S2*/bys country: egen at_least_1=sum(tookpart)
/*Table S2*/bys country: egen complete_task=sum(complete)
/*Table S2*/bys country: egen minute=median(duration/60) if complete==1
/*Table S2*/bys country: egen complete_crt=count(pass_attention2)
/*Table S2*/bys country: egen Pass_att2=sum(pass_attention2)
/*Table S2*/bys country: egen complete_demo=count(minority)
/*Table S2*/tabstat Initial_N-complete_demo, by(country)
/*Table S2*/ drop Initial_N-complete_demo

/*Table S3*/ tabstat fb tw sn ig wh ti ot no political sports celebrity science business other none, by(country)

/*Table S4*/tabstat crt crti crtw vaccine1 vaccine2 nfc risk trust ses dummyminority believe cues tested urbanrural urchild, by(country)

/*Figure S2*/tab country imp_acc
/*Figure S2*/tab country imp_sur
/*Figure S2*/tab country imp_int
/*Figure S2*/tab country imp_pol
/*Figure S2*/tab country imp_fun

/*Figure S3*/bys country: tab ageq sex if tookpart==1

/*Table S5*/tabstat college if age>24 & age<65, by(country)

/*Figure S4*/ //partially generated with data from the wvs

/*Table S6a*/foreach i in 3 1 {	// first two columns
/*Table S6a*/preserve
/*Table S6a*/	tempfile temp10 temp11
/*Table S6a*/	use CRL, clear
/*Table S6a*/	keep if condition==`i'
/*Table S6a*/	xi:statsby _b _se, clear by(country): cluster2 rating i.real, fcluster(id) tcluster(item_num)
/*Table S6a*/	save "`temp11'", replace
/*Table S6a*/use CRL, clear 
/*Table S6a*/collapse Gini-Individualism, by(country)
/*Table S6a*/save "`temp10'", replace
/*Table S6a*/use "`temp11'", clear
/*Table S6a*/merge 1:1 country using "`temp10'"
/*Table S6a*/tab _merge
/*Table S6a*/drop _merge
/*Table S6a*/d
/*Table S6a*/keep _b_Ireal Gini-Indiv
/*Table S6a*/pwcorr *, sig
/*Table S6a*/restore
/*Table S6a*/}
/*Table S6a*/preserve	// combined model for the third column
/*Table S6a*/	tempfile temp10 temp11
/*Table S6a*/	use CRL, clear
/*Table S6a*/	sum rating
/*Table S6a*/	xi:statsby _b _se, clear by(country): cluster2 rating i.real*prompt i.real*tips i.real*justacc, fcluster(id) tcluster(item_num)
/*Table S6a*/	save "`temp11'", replace
/*Table S6a*/use CRL, clear 
/*Table S6a*/collapse Gini-Individualism, by(country)
/*Table S6a*/save "`temp10'", replace
/*Table S6a*/use "`temp11'", clear
/*Table S6a*/merge 1:1 country using "`temp10'"
/*Table S6a*/tab _merge
/*Table S6a*/drop _merge
/*Table S6a*/d
/*Table S6a*/keep _b_IreaXjusta Gini-Indiv
/*Table S6a*/pwcorr *, sig
/*Table S6a*/restore
/*Table S6bc generated in R studio*/

/*Table S7*/ // znfc zcrt znumpassed zcollege zimp_acc zcues zwvs250 zwvs108 zbelieve zwvs106 zwvs176 zage zurbanrural zses zfemale zrisk ztrust zdummyminority zvaccine1 zguessvaccine2
/*Table S7*/foreach y in znfc {
/*Table S7*/	preserve
/*Table S7*/		use CRL, clear
/*Table S7*/			gen q`y'=`y'*`y'
/*Table S7*/			gen Xzcollege=zcollege 
/*Table S7*/			gen Xzage=zage
/*Table S7*/			gen X2zage=zage*zage
/*Table S7*/			gen Xzfemale=zfemale
/*Table S7*/			gen Xzses=zses
/*Table S7*/			gen X2zses=zses*zses
/*Table S7*/			keep if condition==3
/*Table S7*/			//xi:statsby _b _se, clear by(country): cluster2 rating i.real*`y', fcluster(id) tcluster(item_num)	// linear without controls
/*Table S7*/			//xi:statsby _b _se, clear by(country): cluster2 rating i.real*`y' i.real*q`y', fcluster(id) tcluster(item_num)	// quadratic without controls
/*Table S7*/			//xi:statsby _b _se, clear by(country): cluster2 rating i.real*`y' i.real*Xzcollege i.real*Xzage i.real*X2zage i.real*Xzfemale i.real*Xzses i.real*X2zses, fcluster(id) tcluster(item_num)	// linear w controls
/*Table S7*/			xi:statsby _b _se, clear by(country): cluster2 rating i.real*`y' i.real*q`y' i.real*Xzcollege i.real*Xzage i.real*X2zage i.real*Xzfemale i.real*Xzses i.real*X2zses, fcluster(id) tcluster(item_num)	// quad w controls
/*Table S7*/			metan _b_IreaXz _se_IreaXz, label(namevar=country) sortby(country) nograph random // linear interaction
/*Table S7*/			metan _b_IreaXq _se_IreaXq, label(namevar=country) sortby(country) nograph random // quadratic interaction
/*Table S7*/	restore
/*Table S7*/}
//   for the relevant variables that are also used as controls, we do them separately
// 		age
/*Table S7*/	preserve
/*Table S7*/		use CRL, clear
/*Table S7*/			gen qzage=zage*zage
/*Table S7*/			gen Xzcollege=zcollege 
/*Table S7*/			gen Xzfemale=zfemale
/*Table S7*/			gen Xzses=zses
/*Table S7*/			gen X2zses=zses*zses
/*Table S7*/			keep if condition==3
/*Table S7*/			//xi:statsby _b _se, clear by(country): cluster2 rating i.real*zage, fcluster(id) tcluster(item_num)	// linear without controls
/*Table S7*/			//xi:statsby _b _se, clear by(country): cluster2 rating i.real*zage i.real*qzage, fcluster(id) tcluster(item_num)	// quadratic without controls
/*Table S7*/			//xi:statsby _b _se, clear by(country): cluster2 rating i.real*zage i.real*Xzcollege i.real*Xzfemale i.real*Xzses i.real*X2zses, fcluster(id) tcluster(item_num)	// linear w controls
/*Table S7*/			xi:statsby _b _se, clear by(country): cluster2 rating i.real*zage i.real*qzage i.real*Xzcollege i.real*Xzfemale i.real*Xzses i.real*X2zses, fcluster(id) tcluster(item_num)	// quad w controls
/*Table S7*/			metan _b_IreaXz _se_IreaXz, label(namevar=country) sortby(country) nograph random // linear interaction
/*Table S7*/			metan _b_IreaXq _se_IreaXq, label(namevar=country) sortby(country) nograph random // quadratic interaction
/*Table S7*/	restore
// 		ses
/*Table S7*/	preserve
/*Table S7*/		use CRL, clear
/*Table S7*/			gen qzses=zses*zses
/*Table S7*/			gen Xzcollege=zcollege
/*Table S7*/			gen Xzage=zage
/*Table S7*/			gen X2zage=zage*zage
/*Table S7*/			gen Xzfemale=zfemale
/*Table S7*/			keep if condition==3
/*Table S7*/			//xi:statsby _b _se, clear by(country): cluster2 rating i.real*zses, fcluster(id) tcluster(item_num)	// linear without controls
/*Table S7*/			//xi:statsby _b _se, clear by(country): cluster2 rating i.real*zses i.real*qzses, fcluster(id) tcluster(item_num)	// quadratic without controls
/*Table S7*/			//xi:statsby _b _se, clear by(country): cluster2 rating i.real*zses i.real*Xzcollege i.real*Xzage i.real*X2zage i.real*Xzfemale, fcluster(id) tcluster(item_num)	// linear w controls
/*Table S7*/			xi:statsby _b _se, clear by(country): cluster2 rating i.real*zses i.real*qzses i.real*Xzcollege i.real*Xzage i.real*X2zage i.real*Xzfemale, fcluster(id) tcluster(item_num)	// quad w controls
/*Table S7*/			metan _b_IreaXz _se_IreaXz, label(namevar=country) sortby(country) nograph random // linear interaction
/*Table S7*/			metan _b_IreaXq _se_IreaXq, label(namevar=country) sortby(country) nograph random // quadratic interaction
/*Table S7*/	restore

/*Figure S6*/ //generated with the results from Table S7

/*Figure S7*/foreach y in nfc imp_acc cues trust wvs250 wvs108 wvs106 wvs176 vaccine1 risk {
/*Figure S7*/	preserve
/*Figure S7*/		use CRL, clear
/*Figure S7*/			gen Xzcollege=zcollege 
/*Figure S7*/			gen Xzage=zage
/*Figure S7*/			gen X2zage=zage*zage
/*Figure S7*/			gen Xzfemale=zfemale
/*Figure S7*/			gen Xzses=zses
/*Figure S7*/			gen X2zses=zses*zses
/*Figure S7*/			keep if condition==3
/*Figure S7*/			xi:statsby _b _se, clear by(country): cluster2 rating i.real*z`y' i.real*zx`y' i.real*Xzcollege i.real*Xzage i.real*X2zage i.real*Xzfemale i.real*Xzses i.real*X2zses, fcluster(id) tcluster(item_num)
/*Figure S7*/			metan _b_IreaXzx _se_IreaXzx, label(namevar=country) sortby(country) nograph random
/*Figure S7*/	restore
/*Figure S7*/}

/*Figure S8*/ 	preserve
/*Figure S8*/ 		use CRL, clear
/*Figure S8*/ 		gen vaccine_fake_headline=0
/*Figure S8*/ 		replace vaccine_fake_headline=1 if (item_num==1 | item_num==3 | item_num==4 | item_num==5 | item_num==7 | item_num==12 | item_num==13 | item_num==18 | item_num==21 | item_num==28 | item_num==29) 
/*Figure S8*/ 		gen novaccine_fake_headline=vaccine_fake_headline==0 & real==0	
/*Figure S8*/ 		gen Xzcollege=zcollege 
/*Figure S8*/ 		gen Xzage=zage
/*Figure S8*/ 		gen X2zage=zage*zage
/*Figure S8*/ 		gen Xzfemale=zfemale
/*Figure S8*/ 		gen Xzses=zses
/*Figure S8*/ 		gen X2zses=zses*zses
/*Figure S8*/ 		keep if condition==3
/*Figure S8*/ 		replace rating=rating*-1
/*Figure S8*/ 		xi:statsby _b _se, clear by(country): cluster2 rating i.vaccine_fake_headline*zvaccine1 i.novaccine_fake_headline*zvaccine1 i.vaccine_fake_headline*Xzcollege i.vaccine_fake_headline*Xzage i.vaccine_fake_headline*X2zage i.vaccine_fake_headline*Xzfemale i.vaccine_fake_headline*Xzses i.vaccine_fake_headline*X2zses i.novaccine_fake_headline*Xzcollege i.novaccine_fake_headline*Xzage i.novaccine_fake_headline*X2zage i.novaccine_fake_headline*Xzfemale i.novaccine_fake_headline*Xzses i.novaccine_fake_headline*X2zses, fcluster(id) tcluster(item_num)
/*Figure S8*/ 		metan _b_IvacXzvacc_1 _se_IvacXzvacc_1, label(namevar=country) sortby(country) name(zvaccine1a) random // vac
/*Figure S8*/ 		metan _b_InovXzvacc_1 _se_InovXzvacc_1, label(namevar=country) sortby(country) name(zvaccine1b) random // novac
/*Figure S8*/ 	restore

/*Figure S9*/	forvalues i = 0/1 {
/*Figure S9*/	preserve
/*Figure S9*/		use CRL, clear
/*Figure S9*/		keep if condition==1
/*Figure S9*/		keep country rating real id item_num
/*Figure S9*/		tabstat rating, by(country) stats(mean n)
/*Figure S9*/		xi: statsby _b _se, clear by(country): cluster2 rating if real==`i', fcluster(id) tcluster(item_num)
/*Figure S9*/		metan _b_cons _se_cons, label(namevar=country) sortby(country) nograph random
/*Figure S9*/	restore
/*Figure S9*/	}

/*Figure S10*/foreach y in znfc zcrt znumpassed zimp_acc zcues ztrust zwvs250 zwvs108 zbelieve zwvs106 zwvs176 zurbanrural zrisk zdummyminority zvaccine1 zguessvaccine2 {
/*Figure S10*/	preserve
/*Figure S10*/		use CRL, clear
/*Figure S10*/			gen Xzcollege=zcollege 
/*Figure S10*/			gen Xzage=zage
/*Figure S10*/			gen X2zage=zage*zage
/*Figure S10*/			gen Xzfemale=zfemale
/*Figure S10*/			gen Xzses=zses
/*Figure S10*/			gen X2zses=zses*zses
/*Figure S10*/			keep if condition==1
/*Figure S10*/			xi:statsby _b _se, clear by(country): cluster2 rating i.real*`y' i.real*Xzcollege i.real*Xzage i.real*X2zage i.real*Xzfemale i.real*Xzses i.real*X2zses, fcluster(id) tcluster(item_num)
/*Figure S10*/			metan _b_IreaXz _se_IreaXz, label(namevar=country) sortby(country) nograph random
/*Figure S10*/	restore
/*Figure S10*/}
//   for the variables that are also used as controls, we do them separately
// 		college
/*Figure S10*/	preserve
/*Figure S10*/		use CRL, clear
/*Figure S10*/			gen Xzage=zage
/*Figure S10*/			gen X2zage=zage*zage
/*Figure S10*/			gen Xzfemale=zfemale
/*Figure S10*/			gen Xzses=zses
/*Figure S10*/			gen X2zses=zses*zses
/*Figure S10*/			keep if condition==1
/*Figure S10*/			xi:statsby _b _se, clear by(country): cluster2 rating i.real*zcollege i.real*Xzage i.real*X2zage i.real*Xzfemale i.real*Xzses i.real*X2zses, fcluster(id) tcluster(item_num)
/*Figure S10*/			metan _b_IreaXz _se_IreaXz, label(namevar=country) sortby(country) nograph random
/*Figure S10*/	restore
// 		age
/*Figure S10*/	preserve
/*Figure S10*/		use CRL, clear
/*Figure S10*/			gen Xzcollege=zcollege 
/*Figure S10*/			gen Xzfemale=zfemale
/*Figure S10*/			gen Xzses=zses
/*Figure S10*/			gen X2zses=zses*zses
/*Figure S10*/			keep if condition==1
/*Figure S10*/			xi:statsby _b _se, clear by(country): cluster2 rating i.real*zage i.real*Xzcollege i.real*Xzfemale i.real*Xzses i.real*X2zses, fcluster(id) tcluster(item_num)
/*Figure S10*/			metan _b_IreaXz _se_IreaXz, label(namevar=country) sortby(country) nograph random
/*Figure S10*/	restore
//		female
/*Figure S10*/	preserve
/*Figure S10*/		use CRL, clear
/*Figure S10*/			gen Xzcollege=zcollege 
/*Figure S10*/			gen Xzage=zage
/*Figure S10*/			gen X2zage=zage*zage
/*Figure S10*/			gen Xzses=zses
/*Figure S10*/			gen X2zses=zses*zses
/*Figure S10*/			keep if condition==1
/*Figure S10*/			xi:statsby _b _se, clear by(country): cluster2 rating i.real*zfemale i.real*Xzcollege i.real*Xzage i.real*X2zage i.real*Xzses i.real*X2zses, fcluster(id) tcluster(item_num)
/*Figure S10*/			metan _b_IreaXz _se_IreaXz, label(namevar=country) sortby(country) nograph random
/*Figure S10*/	restore
// 		ses
/*Figure S10*/	preserve
/*Figure S10*/		use CRL, clear
/*Figure S10*/			gen Xzcollege=zcollege 
/*Figure S10*/			gen Xzage=zage
/*Figure S10*/			gen X2zage=zage*zage
/*Figure S10*/			gen Xzfemale=zfemale
/*Figure S10*/			keep if condition==1
/*Figure S10*/			xi:statsby _b _se, clear by(country): cluster2 rating i.real*zses i.real*Xzcollege i.real*Xzage i.real*X2zage i.real*Xzfemale, fcluster(id) tcluster(item_num)
/*Figure S10*/			metan _b_IreaXz _se_IreaXz, label(namevar=country) sortby(country) nograph random
/*Figure S10*/	restore

/*Figure S11ab*/preserve
/*Figure S11ab*/	use CRL, clear
/*Figure S11ab*/	xi:statsby _b _se, clear by(country): cluster2 rating i.real*prompt i.real*tips i.real*justacc, fcluster(id) tcluster(item_num)
/*Figure S11ab*/	metan _b_prompt _se_prompt, label(namevar=country ) name(promptF) sortby(country) title("Prompt Effect on False headlines (%)") random
/*Figure S11ab*/	metan _b_tips _se_tips, label(namevar=country ) name(tipsF) sortby(country) title("Tips Effect on False headlines (%)") random
/*Figure S11ab*/restore
/*Figure S11ab*/preserve
/*Figure S11ab*/	use CRL, clear
/*Figure S11ab*/	xi:statsby _b _se, clear by(country): cluster2 rating i.false*prompt i.false*tips i.false*justacc, fcluster(id) tcluster(item_num)
/*Figure S11ab*/	metan _b_prompt _se_prompt, label(namevar=country ) name(promptT) sortby(country) title("Prompt Effect on True headlines (%)") random
/*Figure S11ab*/	metan _b_tips _se_tips, label(namevar=country ) name(tipsT) sortby(country) title("Tips Effect on True headlines (%)") random
/*Figure S11ab*/restore
/*Figure S11c*/preserve
/*Figure S11c*/	use CRL, clear
/*Figure S11c*/	xi:	statsby _b _se, clear by(country ): cluster2 rating i.real*prompt i.real*tips i.real*justacc, fcluster(id) tcluster(item_num)
/*Figure S11c*/	gen p_b_IreaXtips_1 = _b_IreaXtips_1/_b_Ireal_1
/*Figure S11c*/	tabstat p_b_IreaXtips_1 , by(country)	// y axis values
/*Figure S11c*/	tabstat _b_IreaXjusta_1 , by(country)	// x axis values
/*Figure S11c*/	pwcorr _b_IreaXjusta_1 p_b_IreaXtips_1, sig
/*Figure S11c*/	//scatter p_b_IreaXtips_1 _b_IreaXjusta_1 , ytitle("Tips effect on Discernment") xtitle("Discernment between accuracy and sharing") mlabel(country) name(tips_v_baseline)
/*Figure S11c*/restore
/*Figure S11d*/preserve		
/*Figure S11d*/	use CRL, clear
/*Figure S11d*/	collapse (mean) rating real , by(item_num condition country)		
/*Figure S11d*/	gen IC=item_num +country*1000
/*Figure S11d*/	reshape wide rating , i(IC) j(condition )		
/*Figure S11d*/	gen tipsEffect=(rating_4-rating_1)/rating_1
/*Figure S11d*/	gen perceivedAcc=rating_3
/*Figure S11d*/	tabstat perceivedAcc, by(item_num)
/*Figure S11d*/	tabstat tipsEffect, by(item_num)
/*Figure S11d*/	collapse (mean) tipsEffect perceivedAcc, by(item_num)
/*Figure S11d*/	pwcorr tipsEffect perceivedAcc, sig
/*Figure S11d*/restore

/*Figure S12ab*/foreach y in znfc zcrt znumpassed zimp_acc zcues ztrust zwvs250 zwvs108 zbelieve zwvs106 zwvs176 zurbanrural zrisk zdummyminority zvaccine1 zguessvaccine2 {
/*Figure S12ab*/	preserve
/*Figure S12ab*/		use CRL, clear
/*Figure S12ab*/			gen Xzcollege=zcollege 
/*Figure S12ab*/			gen Xzage=zage
/*Figure S12ab*/			gen X2zage=zage*zage
/*Figure S12ab*/			gen Xzfemale=zfemale
/*Figure S12ab*/			gen Xzses=zses
/*Figure S12ab*/			gen X2zses=zses*zses
/*Figure S12ab*/			xi:statsby _b _se, clear by(country): cluster2 rating i.real*`y' i.prompt*`y' i.tips*`y' i.justacc*`y' i.rXprompt*`y' i.rXtips*`y' i.rXjustacc*`y' i.real*Xzcollege i.prompt*Xzcollege i.tips*Xzcollege i.justacc*Xzcollege i.rXprompt*Xzcollege i.rXtips*Xzcollege i.rXjustacc*Xzcollege i.real*Xzage i.real*X2zage i.prompt*Xzage i.prompt*X2zage i.tips*Xzage i.tips*X2zage i.justacc*Xzage i.justacc*X2zage i.rXprompt*Xzage i.rXprompt*X2zage i.rXtips*Xzage i.rXtips*X2zage i.rXjustacc*Xzage i.rXjustacc*X2zage i.real*Xzfemale i.prompt*Xzfemale i.tips*Xzfemale i.justacc*Xzfemale i.rXprompt*Xzfemale i.rXtips*Xzfemale i.rXjustacc*Xzfemale i.real*Xzses i.real*X2zses i.prompt*Xzses i.prompt*X2zses i.tips*Xzses i.tips*X2zses i.justacc*Xzses i.justacc*X2zses i.rXprompt*Xzses i.rXprompt*X2zses i.rXtips*Xzses i.rXtips*X2zses i.rXjustacc*Xzses i.rXjustacc*X2zses, fcluster(id) tcluster(item_num)
/*Figure S12ab*/			metan _b_IrXpXz _se_IrXpXz, label(namevar=country) sortby(country) nograph random
/*Figure S12ab*/			metan _b_IrXtXz _se_IrXtXz, label(namevar=country) sortby(country) nograph random
/*Figure S12ab*/	restore
/*Figure S12ab*/}
//   for the variables that are also used as controls, we do them separately
// 		college
/*Figure S12ab*/	preserve
/*Figure S12ab*/		use CRL, clear
/*Figure S12ab*/			gen Xzage=zage
/*Figure S12ab*/			gen X2zage=zage*zage
/*Figure S12ab*/			gen Xzfemale=zfemale
/*Figure S12ab*/			gen Xzses=zses
/*Figure S12ab*/			gen X2zses=zses*zses
/*Figure S12ab*/			xi:statsby _b _se, clear by(country): cluster2 rating i.real*zcollege i.prompt*zcollege i.tips*zcollege i.justacc*zcollege i.rXprompt*zcollege i.rXtips*zcollege i.rXjustacc*zcollege i.real*Xzage i.real*X2zage i.prompt*Xzage i.prompt*X2zage i.tips*Xzage i.tips*X2zage i.justacc*Xzage i.justacc*X2zage i.rXprompt*Xzage i.rXprompt*X2zage i.rXtips*Xzage i.rXtips*X2zage i.rXjustacc*Xzage i.rXjustacc*X2zage i.real*Xzfemale i.prompt*Xzfemale i.tips*Xzfemale i.justacc*Xzfemale i.rXprompt*Xzfemale i.rXtips*Xzfemale i.rXjustacc*Xzfemale i.real*Xzses i.real*X2zses i.prompt*Xzses i.prompt*X2zses i.tips*Xzses i.tips*X2zses i.justacc*Xzses i.justacc*X2zses i.rXprompt*Xzses i.rXprompt*X2zses i.rXtips*Xzses i.rXtips*X2zses i.rXjustacc*Xzses i.rXjustacc*X2zses, fcluster(id) tcluster(item_num)
/*Figure S12ab*/			metan _b_IrXpXz _se_IrXpXz, label(namevar=country) sortby(country) nograph random
/*Figure S12ab*/			metan _b_IrXtXz _se_IrXtXz, label(namevar=country) sortby(country) nograph random
/*Figure S12ab*/	restore
// 		age
/*Figure S12ab*/	preserve
/*Figure S12ab*/		use CRL, clear
/*Figure S12ab*/			gen Xzcollege=zcollege
/*Figure S12ab*/			gen Xzfemale=zfemale
/*Figure S12ab*/			gen Xzses=zses
/*Figure S12ab*/			gen X2zses=zses*zses
/*Figure S12ab*/			xi:statsby _b _se, clear by(country): cluster2 rating i.real*zage i.prompt*zage i.tips*zage i.justacc*zage i.rXprompt*zage i.rXtips*zage i.rXjustacc*zage i.real*Xzcollege i.prompt*Xzcollege i.tips*Xzcollege i.justacc*Xzcollege i.rXprompt*Xzcollege i.rXtips*Xzcollege i.rXjustacc*Xzcollege i.real*Xzfemale i.prompt*Xzfemale i.tips*Xzfemale i.justacc*Xzfemale i.rXprompt*Xzfemale i.rXtips*Xzfemale i.rXjustacc*Xzfemale i.real*Xzses i.real*X2zses i.prompt*Xzses i.prompt*X2zses i.tips*Xzses i.tips*X2zses i.justacc*Xzses i.justacc*X2zses i.rXprompt*Xzses i.rXprompt*X2zses i.rXtips*Xzses i.rXtips*X2zses i.rXjustacc*Xzses i.rXjustacc*X2zses, fcluster(id) tcluster(item_num)
/*Figure S12ab*/			metan _b_IrXpXz _se_IrXpXz, label(namevar=country) sortby(country) nograph random
/*Figure S12ab*/			metan _b_IrXtXz _se_IrXtXz, label(namevar=country) sortby(country) nograph random
/*Figure S12ab*/	restore
//		female
/*Figure S12ab*/	preserve
/*Figure S12ab*/		use CRL, clear
/*Figure S12ab*/			gen Xzcollege=zcollege 
/*Figure S12ab*/			gen Xzage=zage
/*Figure S12ab*/			gen X2zage=zage*zage
/*Figure S12ab*/			gen Xzses=zses
/*Figure S12ab*/			gen X2zses=zses*zses
/*Figure S12ab*/			xi:statsby _b _se, clear by(country): cluster2 rating i.real*zfemale i.prompt*zfemale i.tips*zfemale i.justacc*zfemale i.rXprompt*zfemale i.rXtips*zfemale i.rXjustacc*zfemale i.real*Xzcollege i.prompt*Xzcollege i.tips*Xzcollege i.justacc*Xzcollege i.rXprompt*Xzcollege i.rXtips*Xzcollege i.rXjustacc*Xzcollege i.real*Xzage i.real*X2zage i.prompt*Xzage i.prompt*X2zage i.tips*Xzage i.tips*X2zage i.justacc*Xzage i.justacc*X2zage i.rXprompt*Xzage i.rXprompt*X2zage i.rXtips*Xzage i.rXtips*X2zage i.rXjustacc*Xzage i.rXjustacc*X2zage i.real*Xzses i.real*X2zses i.prompt*Xzses i.prompt*X2zses i.tips*Xzses i.tips*X2zses i.justacc*Xzses i.justacc*X2zses i.rXprompt*Xzses i.rXprompt*X2zses i.rXtips*Xzses i.rXtips*X2zses i.rXjustacc*Xzses i.rXjustacc*X2zses, fcluster(id) tcluster(item_num)
/*Figure S12ab*/			metan _b_IrXpXz _se_IrXpXz, label(namevar=country) sortby(country) nograph random
/*Figure S12ab*/			metan _b_IrXtXz _se_IrXtXz, label(namevar=country) sortby(country) nograph random
/*Figure S12ab*/	restore
// 		ses
/*Figure S12ab*/	preserve
/*Figure S12ab*/		use CRL, clear
/*Figure S12ab*/			gen Xzcollege=zcollege 
/*Figure S12ab*/			gen Xzage=zage
/*Figure S12ab*/			gen X2zage=zage*zage
/*Figure S12ab*/			gen Xzfemale=zfemale
/*Figure S12ab*/			xi:statsby _b _se, clear by(country): cluster2 rating i.real*zses i.prompt*zses i.tips*zses i.justacc*zses i.rXprompt*zses i.rXtips*zses i.rXjustacc*zses i.real*Xzcollege i.prompt*Xzcollege i.tips*Xzcollege i.justacc*Xzcollege i.rXprompt*Xzcollege i.rXtips*Xzcollege i.rXjustacc*Xzcollege i.real*Xzage i.real*X2zage i.prompt*Xzage i.prompt*X2zage i.tips*Xzage i.tips*X2zage i.justacc*Xzage i.justacc*X2zage i.rXprompt*Xzage i.rXprompt*X2zage i.rXtips*Xzage i.rXtips*X2zage i.rXjustacc*Xzage i.rXjustacc*X2zage i.real*Xzfemale i.prompt*Xzfemale i.tips*Xzfemale i.justacc*Xzfemale i.rXprompt*Xzfemale i.rXtips*Xzfemale i.rXjustacc*Xzfemale, fcluster(id) tcluster(item_num)
/*Figure S12ab*/			metan _b_IrXpXz _se_IrXpXz, label(namevar=country) sortby(country) nograph random
/*Figure S12ab*/			metan _b_IrXtXz _se_IrXtXz, label(namevar=country) sortby(country) nograph random
/*Figure S12ab*/	restore

/*Figure S12cd*/foreach y in zcollege znfc zcrt znumpassed zimp_acc zcues ztrust zwvs250 zwvs108 zbelieve zwvs106 zwvs176 zurbanrural zrisk zdummyminority zvaccine1 zguessvaccine2 zcollege zage zfemale zses {
/*Figure S12cd*/	preserve
/*Figure S12cd*/		use CRL, clear
/*Figure S12cd*/			xi:statsby _b _se, clear by(country): cluster2 rating i.real*`y' i.prompt*`y' i.tips*`y' i.justacc*`y' i.rXprompt*`y' i.rXtips*`y' i.rXjustacc*`y', fcluster(id) tcluster(item_num)
/*Figure S12cd*/			metan _b_IrXpXz _se_IrXpXz, label(namevar=country) sortby(country) nograph random
/*Figure S12cd*/			metan _b_IrXtXz _se_IrXtXz, label(namevar=country) sortby(country) nograph random
/*Figure S12cd*/	restore
/*Figure S12cd*/}

/*Figure S13a*/preserve
/*Figure S13a*/	tab condition if tookpart==1
/*Figure S13a*/	keep if condition==2 | condition==4
/*Figure S13a*/	xi:statsby _b _se, clear by(country): reg trhelp condition, beta
/*Figure S13a*/	d
/*Figure S13a*/	metan _b_condition _se_condition, label(namevar=country) name(`y') sortby(country) title("`y'") random
/*Figure S13a*/restore
/*Figure S13b*/tabstat trhelp if condition==2, by(country) stats(mean sem)
/*Figure S13b*/tabstat trhelp if condition==4, by(country) stats(mean sem)
/*Figure S13b*/tabstat trlike if condition==2, by(country) stats(mean sem)
/*Figure S13b*/tabstat trlike if condition==4, by(country) stats(mean sem)
/*Figure S13b*/tab trhelp country if condition==2
/*Figure S13b*/tab trhelp country if condition==4
/*Figure S13b*/tab trlike country if condition==2
/*Figure S13b*/tab trlike country if condition==4

/*Figure S14*/preserve	// item analysis by country and meta-analysis
/*Figure S14*/	use CRL, clear
/*Figure S14*/	collapse (mean) rating real , by(item_num condition country)		
/*Figure S14*/	gen IC=item_num +country*1000
/*Figure S14*/	reshape wide rating , i(IC) j(condition )		
/*Figure S14*/	gen tipsEffect=(rating4-rating1)/rating1
/*Figure S14*/	gen askEffect=(rating2-rating1)/rating1
/*Figure S14*/	gen perceivedAcc=rating3
/*Figure S14*/foreach j in tipsEffect askEffect perceivedAcc {
/*Figure S14*/	egen Mr_`j'=mean(`j'), by(country)
/*Figure S14*/	egen Sr_`j'=sd(`j'), by(country)
/*Figure S14*/	gen zr_`j'=(`j'-Mr_`j')/Sr_`j'
/*Figure S14*/		drop Mr_`j' Sr_`j'
/*Figure S14*/}	
/*Figure S14*/	xi:statsby _b _se, clear by(country): reg zr_perceivedAcc zr_askEffect
/*Figure S14*/	metan _b_zr_ask _se_zr_ask, label(namevar=country) name("Prompt") sortby(country) title("Prompt") random
/*Figure S14*/	//xi:statsby _b _se, clear by(country): reg zr_perceivedAcc zr_tipsEffect
/*Figure S14*/	//metan _b_zr_tips _se_zr_tips, label(namevar=country) name("Tips") sortby(country) title("Tips") random
/*Figure S14*/restore

/*Figure S15 in R*/
