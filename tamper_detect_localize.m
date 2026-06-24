function [TD, localizationImage, detectState] = tamper_detect_localize(Iprime, G, hashFeatureTable, params, embedState)
%TAMPER_DETECT_LOCALIZE Algorithm II: tamper detection and localization.

Iprime = ensure_grayscale_uint8(Iprime);
[h, w] = size(Iprime);
localParams = params;
localParams.schurTau = embedState.schurTau;

bitStream = mcwe_extract(Iprime, G, localParams);
[DAext, DRS, DRM] = unpack_block_payload(bitStream, h, w);
DAcur = phsfg_generate_auth_bits(Iprime, hashFeatureTable, localParams);

rawTD = any(DAcur ~= DAext, 2);
TD = rawTD;

if localParams.morphologyRefine
    TD = refine_block_tamper_map(TD, h, w);
end

localizationImage = false(h, w);
for k = 1:numel(TD)
    [r, c] = block_top_left(k, w);
    localizationImage(r:r+1, c:c+1) = TD(k);
end

detectState.rawTD = rawTD;
detectState.TD = TD;
detectState.DAExtracted = DAext;
detectState.DACurrent = DAcur;
detectState.DRS = DRS;
detectState.DRM = DRM;
detectState.bitStream = bitStream;
end

function TD = refine_block_tamper_map(TD, h, w)
blockH = h / 2;
blockW = w / 2;
M = reshape(TD, blockW, blockH).';
count = conv2(double(M), ones(3), 'same');
M = (M & count > 1) | (~M & count >= 5);
TD = reshape(M.', [], 1);
end
