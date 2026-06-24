function I = crop_to_even_image(I)
%CROP_TO_EVEN_IMAGE Crop image dimensions to even numbers for 2x2 blocks.

[h, w] = size(I);
I = I(1:(h - mod(h, 2)), 1:(w - mod(w, 2)));
end
