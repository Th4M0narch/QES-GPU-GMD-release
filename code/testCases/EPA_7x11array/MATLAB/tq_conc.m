function [conc_sim_inter, observation] = tq_conc(data, conc_data,gridResolution)
% TQ_CONC Extract paired predicted and observed concentrations.
% data           : N-by-3 array [local x, local y, observed concentration].
% conc_data      : 2-D concentration array indexed as (y,x), prepared at
%                  the desired time and height and normalized if required.
% gridResolution : Grid spacing vector; the first two entries are dx, dy.
% conc_sim_inter : Predicted concentrations at retained observation points.
% observation    : Corresponding observed concentrations.
% Coordinates must use the original local grid convention (offset zero).
% This is a neighboring-cell average, not bilinear interpolation.
% No separate NaN handling is applied; the original averaging rules remain.

X = data(:,1);
Y = data(:,2);
observation = data(:,3);

% Retain observations with positive y coordinates and concentrations.
filtered_indices = (Y > 0) & (observation > 0);
X = X(filtered_indices);
Y = Y(filtered_indices);
observation = observation(filtered_indices);

gridOffset = 0;
conc_sim_inter = zeros(size(X, 1), 1);

for i = 1:length(X)
    % Convert coordinates to indices and constrain them to the grid.
    [~, ~, xIndex] = getBoundariesAndIndex(X(i), gridResolution(1), gridOffset);
    [~, ~, yIndex] = getBoundariesAndIndex(Y(i), gridResolution(2), gridOffset);
    xIndex = min(max(1, xIndex), size(conc_data, 2));
    yIndex = min(max(1, yIndex), size(conc_data, 1));
    xMax = size(conc_data, 2);
    yMax = size(conc_data, 1);
    xIndices = max(1, xIndex-1):min(xMax, xIndex);
    yIndices = max(1, yIndex-1):min(yMax, yIndex);

    % Extract up to 2-by-2 neighboring cells and count zero values.
    localConcs = conc_data(yIndices, xIndices);
    zeroCount = sum(localConcs(:) == 0);

    if zeroCount == 0
        % No zero cells: average all values (including any NaN).
        conc_sim_inter(i) = mean(localConcs(:));
    elseif zeroCount < numel(localConcs)
        % Some zero cells: average only strictly positive values.
        conc_sim_inter(i) = mean(localConcs(localConcs > 0));
    else
        % All cells are zero: return zero.
        conc_sim_inter(i) = 0;
    end
end
end
