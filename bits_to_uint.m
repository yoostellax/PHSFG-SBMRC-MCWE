function value = bits_to_uint(bits)
%BITS_TO_UINT Convert a row of bits to an unsigned integer.

bits = double(bits(:).');
value = 0;
for i = 1:numel(bits)
    value = value * 2 + bits(i);
end
end
