function state = build_recovery_state(imageSize, params)
%BUILD_RECOVERY_STATE Reconstruct receiver-side recovery decoder state.
%
% The default block_dct_1bpp decoder state depends only on image size and
% fixed public parameters, so the receiver can rebuild it from the received
% image dimensions without access to the original image.

h = imageSize(1);
w = imageSize(2);

switch lower(params.recoveryCodec)
    case 'block_dct_1bpp'
        blockSize = 8;
        acBits = 4;
        acCount = 14;
        acStep = 32;
        hp = ceil(h / blockSize) * blockSize;
        wp = ceil(w / blockSize) * blockSize;

        state.codec = 'block_dct_1bpp';
        state.rateBpp = params.spihtRateBpp;
        state.levelsArgument = params.spihtLevels;
        state.targetBits = round(params.spihtRateBpp * h * w);
        state.originalSize = [h, w];
        state.paddedSize = [hp, wp];
        state.blockSize = blockSize;
        state.acBits = acBits;
        state.acCount = acCount;
        state.acStep = acStep;
        state.bitsPerBlock = 8 + acBits * acCount;
        state.numBlocks = (hp / blockSize) * (wp / blockSize);
    otherwise
        error('Unsupported recovery codec: %s', params.recoveryCodec);
end
end
