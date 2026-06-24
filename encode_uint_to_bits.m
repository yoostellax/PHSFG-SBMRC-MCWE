function bits = encode_uint_to_bits(values, numBits)
%ENCODE_UINT_TO_BITS Fixed-width unsigned integer to binary matrix.

values = uint32(values(:));
bits = zeros(numel(values), numBits);
for b = 1:numBits
    bits(:, b) = bitget(values, numBits - b + 1);
end
bits = double(bits);
end
