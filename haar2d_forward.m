function [C, state] = haar2d_forward(I, levels)
%HAAR2D_FORWARD Self-contained 2-D Haar transform.

I = double(I);
[h, w] = size(I);
scale = 2^levels;
hp = ceil(h / scale) * scale;
wp = ceil(w / scale) * scale;

P = zeros(hp, wp);
P(1:h, 1:w) = I;
if hp > h
    P(h+1:hp, 1:w) = repmat(I(h, :), hp - h, 1);
end
if wp > w
    P(:, w+1:wp) = repmat(P(:, w), 1, wp - w);
end

C = P;
for level = 1:levels
    curH = hp / 2^(level - 1);
    curW = wp / 2^(level - 1);
    halfH = curH / 2;
    halfW = curW / 2;

    A = C(1:curH, 1:curW);
    lowCols = (A(:, 1:2:end) + A(:, 2:2:end)) / 2;
    highCols = A(:, 1:2:end) - A(:, 2:2:end);

    LL = (lowCols(1:2:end, :) + lowCols(2:2:end, :)) / 2;
    HL = lowCols(1:2:end, :) - lowCols(2:2:end, :);
    LH = (highCols(1:2:end, :) + highCols(2:2:end, :)) / 2;
    HH = highCols(1:2:end, :) - highCols(2:2:end, :);

    C(1:halfH, 1:halfW) = LL;
    C(1:halfH, halfW+1:curW) = LH;
    C(halfH+1:curH, 1:halfW) = HL;
    C(halfH+1:curH, halfW+1:curW) = HH;
end

state.originalSize = [h, w];
state.paddedSize = [hp, wp];
state.levels = levels;
end
