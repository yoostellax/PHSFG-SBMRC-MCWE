function [Iw, state] = construct_watermarked_image(I, G, hashFeatureTable, HAT, IHAT, hashState, params)
%CONSTRUCT_WATERMARKED_IMAGE Build payload with PHSFG/SBMRC and embed by MCWE.

[h, w] = size(I);
numBlocks = (h * w) / 4;

localParams = params;
if isempty(localParams.schurTau)
    [~, phi] = schur_feature_bits(I, localParams);
    localParams.schurTau = median(phi);
end

[DRS, DRM, recoveryState] = sbmrc_construct_recovery_bits(I, HAT, IHAT, localParams);

authBits = phsfg_generate_auth_bits(I, hashFeatureTable, localParams);
mismatchHistory = zeros(localParams.authIters, 1);

for iter = 1:localParams.authIters
    bitStream = pack_block_payload(authBits, DRS, DRM, h, w);
    IwCandidate = mcwe_embed(I, G, bitStream, localParams);
    nextAuthBits = phsfg_generate_auth_bits(IwCandidate, hashFeatureTable, localParams);
    mismatchHistory(iter) = sum(any(nextAuthBits ~= authBits, 2));
    authBits = nextAuthBits;
    if mismatchHistory(iter) == 0
        break;
    end
end

bitStream = pack_block_payload(authBits, DRS, DRM, h, w);
Iw = mcwe_embed(I, G, bitStream, localParams);
finalAuthBits = phsfg_generate_auth_bits(Iw, hashFeatureTable, localParams);

state.params = localParams;
state.hashState = hashState;
state.schurTau = localParams.schurTau;
state.recoveryState = recoveryState;
state.authBits = authBits;
state.finalAuthMismatchBlocks = sum(any(finalAuthBits ~= authBits, 2));
state.authMismatchHistory = mismatchHistory;
state.numBlocks = numBlocks;
end
