/* sample cohort standing in for the study table work.weight (mock rows, not real patients) */
data work.weight;
	array bmi{13} bmi1-bmi13;
	do id = 1 to 100;
		Gender = (ranuni(2022) > 0.5);
		Ethnicity = floor(ranuni(2022)*4);
		HTN = (ranuni(2022) < 0.4);
		Prediabetes = (ranuni(2022) < 0.3);
		T2DM = (ranuni(2022) < 0.25);
		HLD = (ranuni(2022) < 0.35);
		CVD = (ranuni(2022) < 0.35);
		NAFLDNASH = (ranuni(2022) < 0.4);
		Hypothyroidism = (ranuni(2022) < 0.35);
		OSA = (ranuni(2022) < 0.3);
		Psych = (ranuni(2022) < 0.4);
		PCOS = (ranuni(2022) < 0.35);
		metformin = (ranuni(2022) < 0.3);
		Initial_Height = round(150 + ranuni(2022)*35);
		Initial_Weight = round(70 + ranuni(2022)*60);
		bmi_Initial = round(Initial_Weight / ((Initial_Height/100)**2), 0.1);
		do k = 1 to 13; bmi{k} = .; end;
		nfu = 3 + floor(ranuni(2022)*8);
		rate = 0.003 + ranuni(2022)*0.012 + metformin*0.0015;
		do k = 1 to nfu;
			bmi{k} = round(bmi_Initial * (1 - k*rate + (ranuni(2022) - 0.5)*0.01), 0.1);
		end;
		output;
	end;
	drop k nfu rate;
run;



* calculate change in bmi;
data work.weight;
	 set  work.weight;
bmi_final = coalesce(of bmi13-bmi1);
bmi_change = bmi_final - bmi_Initial;
run;


data work.weight;
	 set  work.weight;
* percent is timed 100, so 1 means 1%;
bmi_change_percent = bmi_change / bmi_Initial * 100;
* here <-5 means losing more than 5% bmi;
IF bmi_change_percent  < -5 THEN change = 1; 
    ELSE change = 0;
run; 
proc print data=work.weight(obs=5);
    * VAR Weight Height Age;  /* optional: the VAR statement specifies variables */
run;


* linear regression for RQ1;
* those with p value < 5% are significant predictors, see anova output;
* see estimation table for sign and magnitidue for interpretation;

PROC GLM DATA=work.weight;
	CLASS Gender	Ethnicity	HTN	Prediabetes	T2DM	HLD	CVD	NAFLDNASH	Hypothyroidism OSA	Psych PCOS metformin;
	MODEL bmi_change = Initial_Height Initial_Weight Gender	Ethnicity	HTN	Prediabetes	T2DM	HLD	CVD	NAFLDNASH	Hypothyroidism OSA	Psych PCOS metformin / solution;
RUN;


* logistic regression for RQ2;
* descending is set to model pr(change =1) instead of Pr(change =0);
* still, check those variable with p value < 0.05 or those categorical with several levels whose F stat has p value smaller than 0.05, to identify significant factors;
PROC logistic DATA=work.weight descending;
	CLASS Gender	Ethnicity	HTN	Prediabetes	T2DM	HLD	CVD	NAFLDNASH	Hypothyroidism OSA	Psych PCOS metformin;
	MODEL change = Initial_Height Initial_Weight Gender	Ethnicity	HTN	Prediabetes	T2DM	HLD	CVD	NAFLDNASH	Hypothyroidism OSA	Psych PCOS metformin;
RUN;
