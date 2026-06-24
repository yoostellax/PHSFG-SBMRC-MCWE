function [Iout, mask] = apply_tamper_attack(I, attackType, ratio, seed)
%APPLY_TAMPER_ATTACK Deterministic attacks used for reproduction demos.

I = ensure_grayscale_uint8(I);
[h, w] = size(I);
rng(seed, 'twister');

area = max(4, round(numel(I) * ratio));
side = max(2, 2 * floor(sqrt(area) / 2));
patchH = min(h - mod(h, 2), side);
patchW = min(w - mod(w, 2), max(2, 2 * floor((area / patchH) / 2)));

dstR = 1 + 2 * floor((h - patchH) * 0.58 / 2);
dstC = 1 + 2 * floor((w - patchW) * 0.58 / 2);
srcR = 1 + 2 * floor((h - patchH) * 0.18 / 2);
srcC = 1 + 2 * floor((w - patchW) * 0.18 / 2);

Iout = I;
mask = false(h, w);

switch lower(attackType)
    case 'copy-move'
        patch = I(srcR:srcR+patchH-1, srcC:srcC+patchW-1);
        Iout(dstR:dstR+patchH-1, dstC:dstC+patchW-1) = patch;
        mask(dstR:dstR+patchH-1, dstC:dstC+patchW-1) = true;

    case 'collage'
        patch = default_test_image(patchH, patchW);
        patch = uint8(255 - patch);
        Iout(dstR:dstR+patchH-1, dstC:dstC+patchW-1) = patch;
        mask(dstR:dstR+patchH-1, dstC:dstC+patchW-1) = true;

    case 'protocol'
        donor = rot90(I, 2);
        patch = donor(dstR:dstR+patchH-1, dstC:dstC+patchW-1);
        Iout(dstR:dstR+patchH-1, dstC:dstC+patchW-1) = patch;
        mask(dstR:dstR+patchH-1, dstC:dstC+patchW-1) = true;

    otherwise
        error('Unknown attack type: %s', attackType);
end
end
