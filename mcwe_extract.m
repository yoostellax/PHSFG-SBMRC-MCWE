function bitStream = mcwe_extract(Iw, G, params)
%MCWE_EXTRACT Matrix-guided extraction corresponding to Eq. (6).

Iw = ensure_grayscale_uint8(Iw);
[h, w] = size(Iw);
M = build_reference_matrix(G, 257, 257);
digits = zeros(1, h * w);

pairIdx = 0;
for r = 1:h
    for c = 1:2:w
        pairIdx = pairIdx + 1;
        p = double(Iw(r, c));
        q = double(Iw(r, c + 1));
        digits(2 * pairIdx - 1) = M(p + 1, q + 1);
        digits(2 * pairIdx) = M(p + 2, q + 1);
    end
end

bitStream = octal_digits_to_bits(digits);
bitStream = bitStream(1:(h * w * 3));
end
