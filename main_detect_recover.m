function results = main_detect_recover(toBeAuthenticatedImagePath, outputDir)
%MAIN_DETECT_RECOVER Detect tampering and recover a received image.
%
% Usage:
%   results = main_detect_recover('/path/to/tampered_watermarked.png');
%   results = main_detect_recover('/path/to/tampered_watermarked.png', '/tmp/out');
%
% The input image must be a to-be-authenticated image, i.e. a watermarked
% image after possible tampering. This second main function extracts the
% embedded payload, performs tamper localization, and reconstructs tampered
% regions using the recovery stream.

thisDir = fileparts(mfilename('fullpath'));
addpath(thisDir);

if nargin < 1 || isempty(toBeAuthenticatedImagePath)
    error('Please input a to-be-authenticated image path before running this function.');
end

params = default_params();
if nargin >= 2 && ~isempty(outputDir)
    params.outputDir = outputDir;
end

if ~exist(params.outputDir, 'dir')
    mkdir(params.outputDir);
end

Iprime = ensure_grayscale_uint8(imread(toBeAuthenticatedImagePath));
Iprime = crop_to_even_image(Iprime);
[h, w] = size(Iprime);

G = construct_nary_grid(params.N);
[~, HAT] = build_perfect_hash_tables([h, w], params);

receiverState.schurTau = params.schurTau;
receiverState.recoveryState = build_recovery_state([h, w], params);

[TD, tamperLocalization, detectState] = tamper_detect_localize( ...
    Iprime, G, HAT, params, receiverState);

[IR, recoveryState] = successive_recover(Iprime, TD, G, HAT, params, ...
    receiverState, detectState);

tamperMapPath = fullfile(params.outputDir, 'tamper_localization.png');
recoveredPath = fullfile(params.outputDir, 'self_recovered_image.png');

imwrite(uint8(tamperLocalization) * 255, tamperMapPath);
imwrite(IR, recoveredPath);

tamperedBlocks = sum(TD(:) ~= 0);
totalBlocks = numel(TD);

results.params = params;
results.imageSize = [h, w];
results.TD = TD;
results.tamperLocalization = tamperLocalization;
results.recoveredImage = IR;
results.detectState = detectState;
results.recoveryState = recoveryState;
results.tamperMapPath = tamperMapPath;
results.recoveredPath = recoveredPath;
results.tamperedBlocks = tamperedBlocks;
results.totalBlocks = totalBlocks;
results.tamperedBlockRatio = tamperedBlocks / totalBlocks;

fprintf('Tamper detection and recovery finished.\n');
fprintf('  Tampered blocks: %d / %d (%.4f%%)\n', ...
    tamperedBlocks, totalBlocks, 100 * results.tamperedBlockRatio);
fprintf('Tamper localization image saved to: %s\n', tamperMapPath);
fprintf('Self-recovered image saved to: %s\n', recoveredPath);
end
