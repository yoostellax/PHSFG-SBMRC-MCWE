function I = ensure_grayscale_uint8(I)
%ENSURE_GRAYSCALE_UINT8 Convert input image to 8-bit grayscale.

if ndims(I) == 3
    I = double(I);
    I = 0.2989 * I(:, :, 1) + 0.5870 * I(:, :, 2) + 0.1140 * I(:, :, 3);
end

if isa(I, 'uint8')
    return;
end

I = double(I);
if max(I(:)) <= 1
    I = 255 * I;
end
I = uint8(min(max(round(I), 0), 255));
end
