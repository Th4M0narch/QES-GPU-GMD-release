function [lowerBoundary, upperBoundary, idx] = getBoundariesAndIndex(value, resolution, gridOffset)

lowerBoundary = floor((value - gridOffset) / resolution) * resolution + gridOffset;
upperBoundary = lowerBoundary + resolution;

idx = round((value - gridOffset) / resolution);

if idx < 1
    idx = 1;
end

end