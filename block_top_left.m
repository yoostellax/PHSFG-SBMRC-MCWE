function [r, c] = block_top_left(k, w)
%BLOCK_TOP_LEFT Top-left pixel of the k-th 2x2 block in row-major order.

blocksPerRow = w / 2;
r = 2 * floor((k - 1) / blocksPerRow) + 1;
c = 2 * mod(k - 1, blocksPerRow) + 1;
end
