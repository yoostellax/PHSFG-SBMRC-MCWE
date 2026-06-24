function Iw = mcwe_embed(I, G, bitStream, params)
%MCWE_EMBED Matrix Coding-based Watermark Embedding.

I = ensure_grayscale_uint8(I);
[h, w] = size(I);
expectedBits = h * w * 3;
if numel(bitStream) ~= expectedBits
    error('MCWE requires exactly 3*h*w payload bits.');
end

digits = bits_to_octal_digits(bitStream);
M = build_reference_matrix(G, 257, 257);
Iw = double(I);

pairIdx = 0;
for r = 1:h
    for c = 1:2:w
        pairIdx = pairIdx + 1;
        d1 = digits(2 * pairIdx - 1);
        d2 = digits(2 * pairIdx);
        p = Iw(r, c);
        q = Iw(r, c + 1);
        [pNew, qNew] = find_mcwe_coordinate(p, q, d1, d2, M, params);
        Iw(r, c) = pNew;
        Iw(r, c + 1) = qNew;
    end
end

Iw = uint8(Iw);
end

function [pNew, qNew] = find_mcwe_coordinate(p, q, d1, d2, M, params)
window = params.mcweWindow;
lowSide = floor((window - 1) / 2);

pStart = min(max(round(p) - lowSide, 0), 255 - window + 1);
qStart = min(max(round(q) - lowSide, 0), 255 - window + 1);
pVals = pStart:(pStart + window - 1);
qVals = qStart:(qStart + window - 1);

bestCost = inf;
pNew = p;
qNew = q;

for qq = qVals
    for pp = pVals
        if M(pp + 1, qq + 1) == d1 && M(pp + 2, qq + 1) == d2
            cost = (double(pp) - double(p))^2 + (double(qq) - double(q))^2;
            if cost < bestCost
                bestCost = cost;
                pNew = pp;
                qNew = qq;
            end
        end
    end
end

if isinf(bestCost)
    for qq = 0:255
        for pp = 0:255
            if M(pp + 1, qq + 1) == d1 && M(pp + 2, qq + 1) == d2
                cost = (double(pp) - double(p))^2 + (double(qq) - double(q))^2;
                if cost < bestCost
                    bestCost = cost;
                    pNew = pp;
                    qNew = qq;
                end
            end
        end
    end
end
end
