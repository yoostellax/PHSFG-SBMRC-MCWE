function [HIT, HAT, FT, IHAT, hashState] = build_perfect_hash_tables(imageSize, params)
%BUILD_PERFECT_HASH_TABLES Algorithm I: rehashing-based perfect hashing.

h = imageSize(1);
w = imageSize(2);
numBlocks = (h * w) / 4;
d = params.numHashFunctions;

rng(params.seed, 'twister');
primeMod = next_prime(numBlocks + 1009);
hashState.primeMod = primeMod;
hashState.a = randi([1, primeMod - 1], 1, d);
hashState.b = randi([0, primeMod - 1], 1, d);
hashState.seed = params.seed;
hashState.numBlocks = numBlocks;
hashState.numHashFunctions = d;

HIT = zeros(numBlocks, 1, 'uint8');
HAT = zeros(numBlocks, 1);
FT = false(numBlocks, 1);
IHAT = zeros(numBlocks, 1);

for k = 1:numBlocks
    for t = 1:d
        addr = hash_address(k, t, numBlocks, hashState);
        if ~FT(addr)
            FT(addr) = true;
            HIT(k) = uint8(t);
            HAT(k) = addr;
            break;
        end
    end
end

for k = 1:numBlocks
    if HIT(k) == 0
        v = find(~FT, 1, 'first');
        if isempty(v)
            error('No free hash address remains.');
        end
        FT(v) = true;
        HAT(k) = v;
    end
end

for k = 1:numBlocks
    IHAT(HAT(k)) = k;
end
end

function p = next_prime(x)
p = x;
while ~isprime(p)
    p = p + 1;
end
end
