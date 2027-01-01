/* Risk Factors for Very Low Birth Weight in Florida Singleton Infants
   Author: Kakoli Khatun
   Software: SAS

   Before running: set the two paths below.
   - data_path: folder that contains dataset2.sas7bdat
   - out_file:  where the PDF output should be saved
*/

%let data_path = /path/to/your/data/folder;
%let out_file  = /path/to/output/final_output.pdf;

ods pdf file="&out_file";
libname mydata "&data_path";

/* 1. Formats */
proc format;
  value ynfmt   1="Yes" 2="No";
  value bifmt   1="<=15 months" 2="First Birth" 3=">15 months";
  value edufmt  1="<HS" 2="HS" 3=">HS";
  value msfmt   1="No" 2="Yes";
  value racefmt 1="Black" 2="Other" 3="White";
  value agefmt  1="<20" 2=">34" 3="20-34";
  value sexfmt  1="Male" 2="Female";
run;

/* 2. Labeling */
data project;
  set mydata.dataset2;
  format smoking ynfmt.
         drk     ynfmt.
         BI      bifmt.
         edu     edufmt.
         ms      msfmt.
         mrace   racefmt.
         momage  agefmt.
         bsex    sexfmt.
         kotel   ynfmt.
         med     ynfmt.;
  label smoking = "Smoking"
        drk     = "Drinking"
        BI      = "Pregnancy Interval"
        edu     = "Mothers Education"
        ms      = "Married"
        mrace   = "Mothers Race"
        momage  = "Mothers Age"
        bsex    = "Baby Sex"
        kotel   = "Adequate Prenatal Care"
        med     = "Medicaid"
        Total   = "Total Singletons"
        vlbw    = "Very Low Birth Weight";
run;

/* 3. Checking the data */
title "Contents of Dataset";
proc contents data=project;
run;

title "First 10 Observations";
proc print data=project(obs=10) label;
run;

/* 4. Sample size and VLBW prevalence */
title "Sample Size and VLBW Prevalence";
proc sql;
  create table Sample_Size as
  select sum(Total) as Total_Singletons,
         sum(vlbw)  as Total_VLBW,
         calculated Total_VLBW / calculated Total_Singletons
           as Percent_VLBW format=percent8.2
  from project;
quit;

proc print data=Sample_Size label noobs;
run;

/* 5. Character variables with category names */
data project_raw;
  set project;
  smoking_c = put(smoking, ynfmt.);
  drk_c     = put(drk, ynfmt.);
  BI_c      = put(BI, bifmt.);
  edu_c     = put(edu, edufmt.);
  ms_c      = put(ms, msfmt.);
  mrace_c   = put(mrace, racefmt.);
  bsex_c    = put(bsex, sexfmt.);
  kotel_c   = put(kotel, ynfmt.);
  med_c     = put(med, ynfmt.);
  momage_c  = put(momage, agefmt.);
run;

/* 6. Raw VLBW rates by explanatory variables */
%macro rawrate2(var, varlabel);
  proc sql;
    create table raw_&var as
    select "&varlabel" as Variable length=35,
           &var._c     as Level    length=25,
           sum(Total)  as Total_N,
           sum(vlbw)   as VLBW_N,
           calculated VLBW_N / calculated Total_N
             as VLBW_Rate format=percent8.2
    from project_raw
    group by &var._c;
  quit;
%mend;

%rawrate2(smoking, Smoking);
%rawrate2(drk, Drinking);
%rawrate2(BI, Pregnancy Interval);
%rawrate2(edu, Mothers Education);
%rawrate2(ms, Married);
%rawrate2(mrace, Mothers Race);
%rawrate2(bsex, Baby Sex);
%rawrate2(kotel, Adequate Prenatal Care);
%rawrate2(med, Medicaid);
%rawrate2(momage, Mothers Age);

data Raw_Rates_All;
  set raw_smoking
      raw_drk
      raw_BI
      raw_edu
      raw_ms
      raw_mrace
      raw_bsex
      raw_kotel
      raw_med
      raw_momage;
run;

title "Raw VLBW Rates by Explanatory Variables";
proc print data=Raw_Rates_All label noobs;
run;

/* 7. Stepwise logistic regression */
title "Stepwise Logistic Regression Model Selection";
ods output ParameterEstimates = Stepwise_Params;
proc logistic data=project;
  class smoking(ref="No")
        drk(ref="No")
        BI(ref=">15 months")
        edu(ref=">HS")
        ms(ref="Yes")
        mrace(ref="White")
        bsex(ref="Female")
        kotel(ref="Yes")
        med(ref="No")
        momage(ref="20-34")
        / param=ref;
  model vlbw/Total =
        smoking|drk|BI|edu|ms|mrace|bsex|kotel|med|momage @2
        / selection=stepwise
          slentry=0.05
          slstay=0.05
          hierarchy=single
          clodds=wald;
run;

title "Stepwise Selected Parameter Estimates";
proc print data=Stepwise_Params label;
run;

/* 8. Final logistic model */
title "Final Selected Logistic Regression Model";
ods output ParameterEstimates = Final_Params;
proc logistic data=project;
  class smoking(ref="No")
        drk(ref="No")
        BI(ref=">15 months")
        edu(ref=">HS")
        ms(ref="Yes")
        mrace(ref="White")
        momage(ref="20-34")
        / param=ref;
  model vlbw/Total =
        smoking
        drk
        BI
        edu
        ms
        mrace
        momage
        ms*mrace
        BI*momage
        drk*ms
        edu*mrace
        edu*ms
        BI*edu
        BI*ms
        / clodds=wald;
run;

title "Final Model Parameter Estimates";
proc print data=Final_Params label;
run;

/* 9. Adjusted odds ratios */
data Final_ORs;
  set Final_Params;
  OR       = exp(Estimate);
  Lower_CI = exp(LowerWaldCL);
  Upper_CI = exp(UpperWaldCL);
  format OR Lower_CI Upper_CI 8.3 ProbChiSq pvalue6.4;
  keep Variable ClassVal0 Estimate StdErr OR Lower_CI Upper_CI ProbChiSq;
run;

title "Adjusted Odds Ratios and 95% Confidence Intervals";
proc print data=Final_ORs label noobs;
  label ClassVal0 = "Level"
        Estimate  = "Log Odds Estimate"
        StdErr    = "Standard Error"
        OR        = "Adjusted Odds Ratio"
        Lower_CI  = "95% CI Lower"
        Upper_CI  = "95% CI Upper"
        ProbChiSq = "P-value";
run;

/* 10. Main-effect odds ratios */
data Main_ORs;
  set Final_ORs;
  if index(Variable, "*") = 0 and Variable ne "Intercept";
run;

title "Adjusted Main Odds Ratios and 95% Confidence Intervals";
proc print data=Main_ORs label noobs;
  label ClassVal0 = "Level"
        OR        = "Adjusted Odds Ratio"
        Lower_CI  = "95% CI Lower"
        Upper_CI  = "95% CI Upper"
        ProbChiSq = "P-value";
run;

/* 11. Interaction odds ratios */
data Interaction_ORs_All;
  set Final_ORs;
  if index(Variable, "*") > 0;
run;

title "Adjusted Odds Ratios for All Selected Interaction Terms";
proc print data=Interaction_ORs_All label noobs;
  label ClassVal0 = "Level"
        OR        = "Adjusted Odds Ratio"
        Lower_CI  = "95% CI Lower"
        Upper_CI  = "95% CI Upper"
        ProbChiSq = "P-value";
run;

/* 12. First two interactions */
data Interaction_ORs_First_Two;
  set Final_ORs;
  if Variable in ("ms*mrace", "BI*momage");
run;

title "Adjusted Odds Ratios for First Two Interaction Terms";
proc print data=Interaction_ORs_First_Two label noobs;
  label ClassVal0 = "Level"
        OR        = "Adjusted Odds Ratio"
        Lower_CI  = "95% CI Lower"
        Upper_CI  = "95% CI Upper"
        ProbChiSq = "P-value";
run;

title;
ods pdf close;
