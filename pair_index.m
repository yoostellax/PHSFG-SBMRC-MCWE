function idx = pair_index(r, c, w)
%PAIR_INDEX Row-major index of pair (r,c)-(r,c+1), c must be odd.

idx = (r - 1) * (w / 2) + (c + 1) / 2;
end
