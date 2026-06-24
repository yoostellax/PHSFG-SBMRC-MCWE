function [bits, phi, tau] = schur_feature_bits(I, params)
%SCHUR_FEATURE_BITS Schur diagonal descriptor from Eqs. (7)-(9).

I = double(I);
if isfield(params, 'schurQuantizationStep') && params.schurQuantizationStep > 1
    I = round(I / params.schurQuantizationStep);
end
[h, w] = size(I);
numBlocks = (h * w) / 4;
phi = zeros(numBlocks, 1);
idx = 0;

for r = 1:2:h
    for c = 1:2:w
        idx = idx + 1;
        B = I(r:r+1, c:c+1);
        [~, T] = schur(B, 'real');
        t11 = T(1, 1);
        t22 = T(2, 2);
        phi(idx) = abs(t11 - t22) / (abs(t11) + abs(t22) + params.schurEps);
    end
end

if isempty(params.schurTau)
    tau = median(phi);
else
    tau = params.schurTau;
end

bits = double(phi >= tau);
end
