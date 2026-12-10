function [statTableQES, Cp, Co] = run_plume_statistics( ...
    observationFile, concentrationMatFile, concentrationVariable, ...
    gridResolution, threshold)
% RUN_PLUME_STATISTICS Evaluate paired predicted and observed concentrations.
% Inputs:
%   observationFile       Numeric text/CSV file: [x, y, observed concentration].
%   concentrationMatFile  MAT file containing a preprocessed 2-D concentration field.
%   concentrationVariable Name of the concentration matrix in the MAT file.
%                         Default: 'conc_data'.
%   gridResolution        Grid spacing [dx, dy] or [dx, dy, dz] in coordinate units.
%                         Default: [5 5 5]. Only dx and dy are used.
%   threshold             Prediction threshold. Default: 8e-8.
% Outputs:
%   statTableQES          Statistics for all retained measurement locations.
%   Cp, Co                Paired vectors before prediction-threshold filtering.
%
% The concentration matrix must have rows along y and columns along x.
% Provide the desired time and height slice, already normalized if required.
% Observations and predictions must have the same concentration units.
% Coordinates must be in the local grid frame used by tq_conc (offset = 0).
% This function does not change zero values or NaNs in the supplied field.
% Keep tq_conc.m, getBoundariesAndIndex.m and
% Statistical_Analysis_add_metrics.m on the MATLAB search path.
%
% Example (user-supplied data, not included):
%   stats = run_plume_statistics('observations.txt', 'concentration.mat', ...
%       'conc_data', [5 5 5], 8e-8);

if nargin < 3 || isempty(concentrationVariable)
    concentrationVariable = 'conc_data';
end
if nargin < 4 || isempty(gridResolution)
    gridResolution = [5 5 5];
end
if nargin < 5 || isempty(threshold)
    threshold = 8e-8;
end
validateattributes(gridResolution, {'numeric'}, ...
    {'real', 'finite', 'positive', 'vector'});
if numel(gridResolution) < 2 || numel(gridResolution) > 3
    error('gridResolution must contain two or three grid spacings.');
end
validateattributes(threshold, {'numeric'}, ...
    {'real', 'finite', 'scalar', 'nonnegative'});

% Load observations and the selected preprocessed concentration field.
observationData = readmatrix(observationFile);
if ~isnumeric(observationData) || isempty(observationData) || ...
        size(observationData, 2) ~= 3
    error('Observation data must contain three columns: x, y, concentration.');
end
concentrationVariable = char(concentrationVariable);
loadedData = load(concentrationMatFile, concentrationVariable);
if ~isfield(loadedData, concentrationVariable)
    error('The specified concentration variable was not found in the MAT file.');
end
conc_data = loadedData.(concentrationVariable);
validateattributes(conc_data, {'numeric'}, {'real', '2d', 'nonempty'});

% Preserve the original observation matching and filtering procedure.
[Cp, Co] = tq_conc(observationData, conc_data, gridResolution);

% Preserve all 15 outputs of the original statistics function.
[Cplength, CoCplengthno1, FAC2, FAC5, FAC10, FB, NMSE, R, MG, VG, ...
    NAD, FOEX, MRE, PCC, RMSE] = ...
    Statistical_Analysis_add_metrics(Cp, Co, threshold);

% Only the full-domain row was calculated in the original driver.
% R is a legacy output; use PCC for the paired Pearson correlation.
variableNames = {'PositiveObservations', 'RetainedPairs', 'FAC2', ...
    'FAC5', 'FAC10', 'FB', 'NMSE', 'R_legacy', 'MG', 'VG', ...
    'NAD', 'FOEX', 'MRE', 'PCC', 'RMSE'};
allData = [Cplength, CoCplengthno1, FAC2, FAC5, FAC10, FB, NMSE, ...
    R, MG, VG, NAD, FOEX, MRE, PCC, RMSE];
statTableQES = array2table(allData, 'RowNames', {'FullDomain'}, ...
    'VariableNames', variableNames);
end
