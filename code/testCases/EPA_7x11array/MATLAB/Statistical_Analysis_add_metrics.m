function [ Cplength,CoCplengthno1,FAC2,FAC5,FAC10,FB,NMSE,R,MG,VG,NAD,FOEX,MRE,PCC,RMSE] = Statistical_Analysis_add_metrics( Cp,Co,threshhold)
% STATISTICAL_ANALYSIS_ADD_METRICS Evaluate paired concentration data.
% Cp, Co : Equal-length column vectors of predicted and observed
%          concentrations in the same units and in matching point order.
% threshhold : Prediction threshold in the same concentration units.
% Filtering follows the original implementation: Co > 0, then
% Cp > threshhold. The threshold is not applied to Co.
% Cplength    : Number of positive observations before prediction filtering.
% CoCplengthno1 : Number of pairs retained after both filters.
% FAC2, FAC5, FAC10 : Fractions within factors of 2, 5 and 10.
% MG, VG : Geometric mean bias and geometric variance.
% Other outputs are retained for compatibility with the original function.
% R is the legacy diagonal entry of corrcoef, not the paired correlation.
% Use PCC for the Pearson correlation of the retained pairs.
% Inputs should contain retained positive, finite concentration pairs
% for the logarithmic metrics. No new filtering is introduced.

if length(Cp)~=length(Co)
    builtin('error', 'Cp and Co must have the same length.');
end
fprintf('Filtering: Co > 0 and Cp > threshold.\n')

% First filter: retain positive observations.
no0index = find(Co>0);
fixCo1 = Co(no0index);
fixCp1 = Cp(no0index);
Cplength = length(fixCo1);
fprintf('Positive observed concentrations: %d\n', Cplength);

% Second filter: retain predictions above the specified threshold.
no0index_Cp = find(fixCp1>threshhold);
fixCo = fixCo1(no0index_Cp);
fixCp = fixCp1(no0index_Cp);
CoCplengthno1 =length(fixCp);
if CoCplengthno1 == 0
    builtin('error', 'No concentration pairs remain after filtering.');
end
fprintf('Retained concentration pairs: %d\n', CoCplengthno1);

% Fractions within multiplicative bounds (inclusive).
FAC = fixCp./fixCo;
FAC2 = (sum(FAC>=0.5 & FAC<=2))/CoCplengthno1;
FAC5 = (sum(FAC>=0.2 & FAC<=5))/CoCplengthno1;
FAC10 = (sum(FAC>=0.1 & FAC<=10))/CoCplengthno1;

% Additional legacy statistics.
FB = (mean(fixCo)-mean(fixCp))/(0.5*(mean(fixCo)+mean(fixCp)));
NMSE = mean((fixCo-fixCp).^2)/mean(fixCo.*fixCp);
Rmid = corrcoef(fixCo,fixCp);

% Retain the legacy R output for backward compatibility; use PCC instead.
R = Rmid(1,1);

% Geometric statistics using the original observation/prediction convention.
MG = exp(mean(log(fixCo))-mean(log(fixCp)));
VG = exp(mean((log(fixCo)-log(fixCp)).^2));
NAD = mean(abs(fixCo-fixCp))/(mean(fixCo)+mean(fixCp));

% Fractional overprediction statistic (FOEX).
[hang_N_cp_co,lie_N_cp_co] = size((find(fixCp>fixCo)));
[hang_N,lie_N] = size(fixCo);
if hang_N_cp_co >= lie_N_cp_co
    N_cp_co = hang_N_cp_co;
else
    N_cp_co = lie_N_cp_co;
end
if hang_N >= lie_N
    N = hang_N;
else
    N = lie_N;
end
FOEX = ((N_cp_co/N)-0.5)*100;

% Mean relative error (MRE).
N = length(fixCo);
Error_positive = abs(fixCo-fixCp);
for i = 1:N
    relative_Error_positive(i,1) = Error_positive(i,1)/ fixCo(i,1);
end
sum_relative_Error_positive = sum(relative_Error_positive);
MRE = sum_relative_Error_positive / N;

% Pearson correlation coefficient (PCC).
for i = 1:N
    PCC_fenzi(i,1) = (fixCo(i,1)-mean(fixCo))*(fixCp(i,1)-mean(fixCp));
    PCC_fenmu_left(i,1) = (fixCo(i,1)-mean(fixCo))^2;
    PCC_fenmu_right(i,1) = (fixCp(i,1)-mean(fixCp))^2;
end
PCC_fenzi_sum = sum(PCC_fenzi);
PCC_fenmu_left_sum = sum(PCC_fenmu_left);
PCC_fenmu_right_sum = sum(PCC_fenmu_right);
PCC = PCC_fenzi_sum / ((PCC_fenmu_left_sum * PCC_fenmu_right_sum)^(0.5));

% Root mean square error (RMSE).
for i=1:N
    error(i,1) = (fixCp(i,1)-fixCo(i,1))^(2);
end
RMSE = (sum(error)/N)^(0.5);
end
