function bits = octal_digits_to_bits(digits)
%OCTAL_DIGITS_TO_BITS Convert digits in {0,...,7} to 3-bit groups.

digits = double(digits(:));
bitsMat = zeros(numel(digits), 3);
bitsMat(:, 1) = floor(digits / 4);
bitsMat(:, 2) = floor(mod(digits, 4) / 2);
bitsMat(:, 3) = mod(digits, 2);
bits = reshape(bitsMat.', 1, []);
end
