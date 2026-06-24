function [DRS, DRM, recoveryState] = sbmrc_construct_recovery_bits(I, HAT, IHAT, params)
%SBMRC_CONSTRUCT_RECOVERY_BITS Build self and mapped recovery bits.
%
% DRS(k,:) stores the 1 bpp SPIHT stream segment of block k.
% DRM(slot,:) stores the recovery bits of IHAT(slot), so a tampered block k
% can use DRM(HAT(k),:) as described in Algorithm III.

[h, w] = size(I);
numBlocks = (h * w) / 4;

[bitStream, recoveryState] = spiht_encode(I, params.spihtRateBpp, params.spihtLevels);
neededBits = numBlocks * params.recoveryBitsPerBlock;
if numel(bitStream) < neededBits
    bitStream = [bitStream(:).', zeros(1, neededBits - numel(bitStream))];
else
    bitStream = bitStream(1:neededBits);
end

DRS = reshape(bitStream, params.recoveryBitsPerBlock, numBlocks).';
DRM = zeros(size(DRS));

for slot = 1:numBlocks
    sourceBlock = IHAT(slot);
    DRM(slot, :) = DRS(sourceBlock, :);
end

recoveryState.HAT = HAT;
recoveryState.IHAT = IHAT;
end
