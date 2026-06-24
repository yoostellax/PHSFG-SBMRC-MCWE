function DA = phsfg_generate_auth_bits(I, hashFeatureTable, params)
%PHSFG_GENERATE_AUTH_BITS Perfect hashing + Schur feature generation.
%
% For each 2x2 block k, DA(k,:) = hash feature || s_k, where the hash
% feature is encoded with three bits and s_k is the Schur descriptor bit
% from Eq. (9). The default uses mod(HAT(k)-1, 8), because HAT carries the
% collision-free block address while raw HIT values are often dominated by
% the first successful hash function.

[schurBits, ~] = schur_feature_bits(I, params);
switch lower(params.authHashMode)
    case 'hat_mod'
        hashFeature = mod(double(hashFeatureTable(:)) - 1, 2^params.hitBits);
    case 'hit'
        hashFeature = double(hashFeatureTable(:));
    otherwise
        error('Unknown authHashMode: %s', params.authHashMode);
end
hitBits = encode_uint_to_bits(hashFeature, params.hitBits);
DA = [hitBits, schurBits(:)];
end
