function v = quality_index_custom(A, B)
%QUALITY_INDEX_CUSTOM Universal image quality index from Eq. (13).

A = double(ensure_grayscale_uint8(A));
B = double(ensure_grayscale_uint8(B));

muA = mean(A(:));
muB = mean(B(:));
varA = var(A(:), 1);
varB = var(B(:), 1);
covAB = mean((A(:) - muA) .* (B(:) - muB));

den = (varA + varB) * (muA^2 + muB^2);
if den == 0
    v = 1;
else
    v = (4 * covAB * muA * muB) / den;
end
end
