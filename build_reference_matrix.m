function M = build_reference_matrix(G, nRows, nCols)
%BUILD_REFERENCE_MATRIX Periodically tile grid G into an adaptive matrix.

if nargin < 2
    nRows = 257;
end
if nargin < 3
    nCols = 257;
end

N = size(G, 1);
rowIdx = mod(0:(nRows - 1), N) + 1;
colIdx = mod(0:(nCols - 1), N) + 1;
M = G(rowIdx, colIdx);
end
