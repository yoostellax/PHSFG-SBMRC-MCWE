function Irec = spiht_decode(bitStream, state)
%SPIHT_DECODE Decode the deterministic 1 bpp recovery stream.

if isfield(state, 'codec') && strcmpi(state.codec, 'block_dct_1bpp')
    Irec = block_dct_decode(bitStream, state);
    return;
end

error('Unsupported recovery codec state.');
end

function Irec = block_dct_decode(bitStream, state)
bitStream = double(bitStream(:).');
if numel(bitStream) < state.targetBits
    bitStream = [bitStream, zeros(1, state.targetBits - numel(bitStream))];
else
    bitStream = bitStream(1:state.targetBits);
end

h = state.originalSize(1);
w = state.originalSize(2);
hp = state.paddedSize(1);
wp = state.paddedSize(2);
blockSize = state.blockSize;
acBits = state.acBits;
acCount = state.acCount;
acStep = state.acStep;
qMin = -2^(acBits - 1);

C = dct_matrix(blockSize);
zigzag = zigzag_indices(blockSize);
zigzag(1, :) = [];

P = zeros(hp, wp);
pos = 1;

for r = 1:blockSize:hp
    for c = 1:blockSize:wp
        D = zeros(blockSize, blockSize);
        dc = bits_to_uint_safe(bitStream(pos:pos+7));
        pos = pos + 8;
        D(1, 1) = dc * blockSize;

        for k = 1:acCount
            code = bits_to_uint_safe(bitStream(pos:pos+acBits-1));
            pos = pos + acBits;
            q = code + qMin;
            rr = zigzag(k, 1);
            cc = zigzag(k, 2);
            D(rr, cc) = q * acStep;
        end

        B = C' * D * C;
        P(r:r+blockSize-1, c:c+blockSize-1) = B;
    end
end

Irec = uint8(min(max(round(P(1:h, 1:w)), 0), 255));
end

function value = bits_to_uint_safe(bits)
value = 0;
for i = 1:numel(bits)
    value = value * 2 + double(bits(i) ~= 0);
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
