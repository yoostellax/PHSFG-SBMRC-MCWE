function bitStream = pack_block_payload(DA, DRS, DRM, h, w)
%PACK_BLOCK_PAYLOAD Convert per-block 12-bit payload to MCWE pair stream.

numBlocks = (h * w) / 4;
blockBits = [DA, DRS, DRM];
if size(blockBits, 1) ~= numBlocks || size(blockBits, 2) ~= 12
    error('Block payload must be numBlocks x 12.');
end

pairBits = zeros((h * w) / 2, 6);

for k = 1:numBlocks
    [r, c] = block_top_left(k, w);
    topPair = pair_index(r, c, w);
    bottomPair = pair_index(r + 1, c, w);
    pairBits(topPair, :) = blockBits(k, 1:6);
    pairBits(bottomPair, :) = blockBits(k, 7:12);
end

bitStream = reshape(pairBits.', 1, []);
end
