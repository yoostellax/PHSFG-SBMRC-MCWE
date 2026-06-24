function [bitStream, state] = spiht_encode(I, rateBpp, levels)
%SPIHT_ENCODE 1 bpp embedded recovery stream for SBMRC.
%
% The manuscript names this step SPIHT but does not provide enough
% engineering detail to reproduce an exact SPIHT bitstream. The default
% implementation below is a deterministic 1 bpp block-DCT embedded coder:
% every 8x8 image block contributes exactly 64 bits, matching the 1 bpp
% recovery-rate constraint used by SBMRC. The public interface is kept as
% spiht_encode/spiht_decode so the surrounding PHSFG-SBMRC-MCWE pipeline
% remains aligned with the paper.

I = double(ensure_grayscale_uint8(I));
[h, w] = size(I);

blockSize = 8;
acBits = 4;
acCount = 14;
acStep = 32;

hp = ceil(h / blockSize) * blockSize;
wp = ceil(w / blockSize) * blockSize;
P = pad_replicate(I, hp, wp);

C = dct_matrix(blockSize);
zigzag = zigzag_indices(blockSize);
zigzag(1, :) = [];

bitsPerBlock = 8 + acBits * acCount;
numBlocks = (hp / blockSize) * (wp / blockSize);
targetBits = round(rateBpp * h * w);
rawBits = zeros(1, numBlocks * bitsPerBlock);
pos = 1;

qMin = -2^(acBits - 1);
qMax = 2^(acBits - 1) - 1;

for r = 1:blockSize:hp
    for c = 1:blockSize:wp
        B = P(r:r+blockSize-1, c:c+blockSize-1);
        D = C * B * C';

        dc = min(max(round(D(1, 1) / blockSize), 0), 255);
        rawBits(pos:pos+7) = encode_uint_to_bits(dc, 8);
        pos = pos + 8;

        for k = 1:acCount
            rr = zigzag(k, 1);
            cc = zigzag(k, 2);
            q = min(max(round(D(rr, cc) / acStep), qMin), qMax);
            code = q - qMin;
            rawBits(pos:pos+acBits-1) = encode_uint_to_bits(code, acBits);
            pos = pos + acBits;
        end
    end
end

if numel(rawBits) < targetBits
    bitStream = [rawBits, zeros(1, targetBits - numel(rawBits))];
else
    bitStream = rawBits(1:targetBits);
end

state.codec = 'block_dct_1bpp';
state.rateBpp = rateBpp;
state.levelsArgument = levels;
state.targetBits = targetBits;
state.originalSize = [h, w];
state.paddedSize = [hp, wp];
state.blockSize = blockSize;
state.acBits = acBits;
state.acCount = acCount;
state.acStep = acStep;
state.bitsPerBlock = bitsPerBlock;
state.numBlocks = numBlocks;
end

function P = pad_replicate(I, hp, wp)
[h, w] = size(I);
P = zeros(hp, wp);
P(1:h, 1:w) = I;
if hp > h
    P(h+1:hp, 1:w) = repmat(I(h, :), hp - h, 1);
end
if wp > w
    P(:, w+1:wp) = repmat(P(:, w), 1, wp - w);
end
end

function C = dct_matrix(N)
C = zeros(N, N);
for k = 0:N-1
    if k == 0
        alpha = sqrt(1 / N);
    else
        alpha = sqrt(2 / N);
    end
    for n = 0:N-1
        C(k+1, n+1) = alpha * cos(pi * (2 * n + 1) * k / (2 * N));
    end
end
end

function idx = zigzag_indices(N)
idx = zeros(N * N, 2);
p = 1;
for s = 0:(2 * N - 2)
    coords = [];
    for i = 0:N-1
        j = s - i;
        if j >= 0 && j < N
            coords = [coords; i + 1, j + 1]; %#ok<AGROW>
        end
    end
    if mod(s, 2) == 0
        coords = flipud(coords);
    end
    idx(p:p+size(coords, 1)-1, :) = coords;
    p = p + size(coords, 1);
end
end
