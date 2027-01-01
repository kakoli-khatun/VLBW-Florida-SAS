# VLBW-Florida-SAS.
Logistic regression analysis of perinatal and sociodemographic risk factors for very low birth weight in 186,563 Florida singleton infants, using SAS.
# Risk Factors for Very Low Birth Weight in Florida Singleton Infants

This project identifies perinatal and sociodemographic risk factors associated with very low birth weight (VLBW, birth weight less than 1500 grams) among singleton infants born in Florida in 1993. The analysis was done in SAS.

This was completed as a course project for STA 517 at the University at Buffalo.

## Data

The data come from an observational cohort built by linking infant death records, birth vital statistics, Medicaid eligibility and enrollment files, WIC certification files, and Florida Healthy Start prenatal risk screen data. The data are aggregated by combinations of ten explanatory variables:

- Maternal smoking and drinking
- Pregnancy interval
- Maternal education, marital status, race, and age
- Infant sex
- Adequacy of prenatal care
- Medicaid status

The data set is not included in this repository.

## Methods

- Computed sample size, VLBW prevalence, and raw VLBW rates by each variable using PROC SQL and a SAS macro.
- Fit a binomial logistic regression model (number of VLBW infants out of total infants in each group) using PROC LOGISTIC.
- Used stepwise selection (entry and stay levels of 0.05) starting from all ten main effects and all two-way interactions.
- Reported adjusted odds ratios with 95% Wald confidence intervals for main effects and interactions.

## Main Results

- The cohort included 186,563 singleton infants, of whom 2,187 (1.17%) were VLBW.
- The final model included seven main effects and seven two-way interactions (likelihood ratio chi-square = 951.35, df = 30, p < 0.0001; c-statistic = 0.684).
- Black maternal race (adjusted OR 3.43), unmarried status (OR 2.53), first birth (OR 1.88), maternal age over 34 (OR 1.71), short pregnancy interval (OR 1.42), and smoking (OR 1.41) were associated with higher odds of VLBW.

## Files

- `code/vlbw_analysis.sas`: full SAS code
- `report/VLBW_Florida_Report.pdf`: final report

## How to Run

Open `code/vlbw_analysis.sas` in SAS, set `data_path` and `out_file` at the top of the file, and run the program.
