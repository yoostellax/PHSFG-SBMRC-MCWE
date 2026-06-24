function I = default_test_image(h, w)
%DEFAULT_TEST_IMAGE Synthetic grayscale image when no external image is given.

if nargin < 1
    h = 512;
end
if nargin < 2
    w = h;
end

[X, Y] = meshgrid(linspace(0, 1, w), linspace(0, 1, h));
I = 80 + 90 * X + 40 * Y + 25 * sin(10 * pi * X) .* cos(8 * pi * Y);

circle = (X - 0.32).^2 + (Y - 0.36).^2 < 0.09^2;
I(circle) = I(circle) + 70;

rect = X > 0.58 & X < 0.86 & Y > 0.18 & Y < 0.38;
I(rect) = I(rect) - 65;

stripe = mod(floor(32 * X) + floor(32 * Y), 2) == 0;
I(stripe & X > 0.15 & X < 0.45 & Y > 0.66 & Y < 0.88) = ...
    I(stripe & X > 0.15 & X < 0.45 & Y > 0.66 & Y < 0.88) + 35;

I = uint8(min(max(round(I), 0), 255));
end
