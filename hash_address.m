function addr = hash_address(k, t, numBlocks, hashState)
%HASH_ADDRESS Reconstruct the t-th candidate hash function output.

v = mod(hashState.a(t) * double(k) + hashState.b(t), hashState.primeMod);
addr = mod(v, numBlocks) + 1;
end
