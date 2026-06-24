function v = ssim_custom(A, B)
%SSIM_CUSTOM Global SSIM without Image Processing Toolbox dependency.

A = double(ensure_grayscale_uint8(A));
B = double(ensure_grayscale_uint8(B));

muA = mean(A(:));
muB = mean(B(:));
varA = var(A(:), 1);
varB = var(B(:), 1);
covAB = mean((A(:) - muA) .* (B(:) - muB));

R = 255;
c1 = (0.01 * R)^2;
c2 = (0.03 * R)^2;
v = ((2 * muA * muB + c1) * (2 * covAB + c2)) / ...
    ((muA^2 + muB^2 + c1) * (varA + varB + c2));
end
