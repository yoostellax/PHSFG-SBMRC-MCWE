function digits = bits_to_octal_digits(bits)
%BITS_TO_OCTAL_DIGITS Convert 3-bit groups to digits in {0,...,7}.

bits = double(bits(:).');
if mod(numel(bits), 3) ~= 0
    error('The binary stream length must be a multiple of 3.');
end
triples = reshape(bits, 3, []).';
digits = triples(:, 1) * 4 + triples(:, 2) * 2 + triples(:, 3);
digits = digits(:).';
end
