function I = haar2d_inverse(C, state)
%HAAR2D_INVERSE Inverse of haar2d_forward.

hp = state.paddedSize(1);
wp = state.paddedSize(2);
levels = state.levels;

for level = levels:-1:1
    curH = hp / 2^(level - 1);
    curW = wp / 2^(level - 1);
    halfH = curH / 2;
    halfW = curW / 2;

    LL = C(1:halfH, 1:halfW);
    LH = C(1:halfH, halfW+1:curW);
    HL = C(halfH+1:curH, 1:halfW);
    HH = C(halfH+1:curH, halfW+1:curW);

    lowCols = zeros(curH, halfW);
    highCols = zeros(curH, halfW);
    lowCols(1:2:end, :) = LL + HL / 2;
    lowCols(2:2:end, :) = LL - HL / 2;
    highCols(1:2:end, :) = LH + HH / 2;
    highCols(2:2:end, :) = LH - HH / 2;

    A = zeros(curH, curW);
    A(:, 1:2:end) = lowCols + highCols / 2;
    A(:, 2:2:end) = lowCols - highCols / 2;
    C(1:curH, 1:curW) = A;
end

h = state.originalSize(1);
w = state.originalSize(2);
I = C(1:h, 1:w);
end
