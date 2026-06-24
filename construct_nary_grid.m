function G = construct_nary_grid(N)
%CONSTRUCT_NARY_GRID Construct the non-redundant N-ary grid used by MCWE.
%
% For N = 8, every ordered pair (d1,d2), d1,d2 in {0,...,7}, appears
% exactly once as G(x,y), G(x+1 mod N,y). This is the property required by
% Eq. (5) of the paper.

if N ~= 8
    error('This reproduction uses N = 8, as in the 3 bpp experiments.');
end

rows = [ ...
    0 0 1 1 2 2 3 3; ...
    0 2 0 3 1 3 4 4; ...
    1 0 4 1 5 2 5 6; ...
    2 1 4 2 6 0 5 3; ...
    2 4 3 5 0 6 2 7; ...
    0 7 1 6 3 6 4 7; ...
    6 6 5 1 7 3 7 4; ...
    4 5 7 7 6 7 5 5];

% In the paper the first coordinate x is incremented. MATLAB row indices
% represent that first coordinate, so the cyclic words are stored as columns.
G = rows.';
validate_grid(G, N);
end

function validate_grid(G, N)
seen = false(N, N);
for y = 1:N
    for x = 1:N
        d1 = G(x, y) + 1;
        d2 = G(mod(x, N) + 1, y) + 1;
        if seen(d1, d2)
            error('The N-ary grid does not provide unique ordered pairs.');
        end
        seen(d1, d2) = true;
    end
end
if ~all(seen(:))
    error('The N-ary grid misses at least one ordered pair.');
end
end
