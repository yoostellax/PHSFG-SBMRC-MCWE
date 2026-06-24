function v = psnr_custom(A, B)
%PSNR_CUSTOM Peak signal-to-noise ratio for uint8 images.

A = double(ensure_grayscale_uint8(A));
B = double(ensure_grayscale_uint8(B));
mse = mean((A(:) - B(:)).^2);
if mse == 0
    v = inf;
else
    v = 10 * log10(255^2 / mse);
end
end
