function [DA, DRS, DRM, blockBits] = unpack_block_payload(bitStream, h, w)
%UNPACK_BLOCK_PAYLOAD Inverse of pack_block_payload.

numBlocks = (h * w) / 4;
pairBits = reshape(bitStream(:), 6, []).';
blockBits = zeros(numBlocks, 12);

for k = 1:numBlocks
    [r, c] = block_top_left(k, w);
    topPair = pair_index(r, c, w);
    bottomPair = pair_index(r + 1, c, w);
    blockBits(k, 1:6) = pairBits(topPair, :);
    blockBits(k, 7:12) = pairBits(bottomPair, :);
end

DA = blockBits(:, 1:4);
DRS = blockBits(:, 5:8);
DRM = blockBits(:, 9:12);
end
