function results = main_generate_watermarked(inputImagePath, outputDir)
%MAIN_GENERATE_WATERMARKED Generate the authenticated watermarked image.
%
% Usage:
%   results = main_generate_watermarked('/path/to/original.png');
%   results = main_generate_watermarked('/path/to/original.png', '/tmp/out');
%
% This first main function constructs authentication information and
% recovery information, embeds them by MCWE, prints only watermarked image
% quality metrics, and saves the watermarked image.

thisDir = fileparts(mfilename('fullpath'));
addpath(thisDir);

if nargin < 1 || isempty(inputImagePath)
    inputImagePath = '';
end

params = default_params();
if nargin >= 2 && ~isempty(outputDir)
    params.outputDir = outputDir;
end

if ~exist(params.outputDir, 'dir')
    mkdir(params.outputDir);
end

if isempty(inputImagePath)
    I = default_test_image(512, 512);
else
    I = ensure_grayscale_uint8(imread(inputImagePath));
end

I = crop_to_even_image(I);
[h, w] = size(I);

G = construct_nary_grid(params.N);
[~, HAT, ~, IHAT, hashState] = build_perfect_hash_tables([h, w], params);

[Iw, embedState] = construct_watermarked_image(I, G, HAT, HAT, IHAT, hashState, params);

watermarkQuality.psnr = psnr_custom(I, Iw);
watermarkQuality.ssim = ssim_custom(I, Iw);
watermarkQuality.qi = quality_index_custom(I, Iw);

watermarkedPath = fullfile(params.outputDir, 'watermarked_image.png');
imwrite(Iw, watermarkedPath);

results.params = params;
results.imageSize = [h, w];
results.watermarkedImage = Iw;
results.watermarkedPath = watermarkedPath;
results.watermarkQuality = watermarkQuality;
results.embedState = embedState;

fprintf('Watermarked image quality:\n');
fprintf('  PSNR = %.4f dB\n', watermarkQuality.psnr);
fprintf('  SSIM = %.6f\n', watermarkQuality.ssim);
fprintf('  QI   = %.6f\n', watermarkQuality.qi);
fprintf('Watermarked image saved to: %s\n', watermarkedPath);
end
