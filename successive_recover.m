function [IR, state] = successive_recover(Iprime, TD, G, HAT, params, embedState, detectState)
%SUCCESSIVE_RECOVER Algorithm III: successive recovery of tampered regions.

Iprime = ensure_grayscale_uint8(Iprime);
[h, w] = size(Iprime);
numBlocks = (h * w) / 4;

if nargin < 7 || isempty(detectState) || ~isfield(detectState, 'DRS')
    bitStream = mcwe_extract(Iprime, G, params);
    [~, DRS, DRM] = unpack_block_payload(bitStream, h, w);
else
    DRS = detectState.DRS;
    DRM = detectState.DRM;
end

RL = zeros(numBlocks, params.recoveryBitsPerBlock);
for k = 1:numBlocks
    if TD(k) == 0
        RL(k, :) = DRS(k, :);
    else
        mappedSlot = HAT(k);
        RL(k, :) = DRM(mappedSlot, :);
    end
end

recoveryStream = reshape(RL.', 1, []);
decodedImage = spiht_decode(recoveryStream, embedState.recoveryState);

IR = Iprime;
for k = 1:numBlocks
    if TD(k) ~= 0
        [r, c] = block_top_left(k, w);
        IR(r:r+1, c:c+1) = decodedImage(r:r+1, c:c+1);
    end
end

state.recoveryStream = recoveryStream;
state.decodedImage = decodedImage;
end
