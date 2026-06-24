function params = default_params()
%DEFAULT_PARAMS Reproducible parameters for the PHSFG-SBMRC-MCWE scheme.
%
% The paper fixes the main design choices: 2x2 image blocks, seven
% rehashing functions, N = 8 matrix coding, 3 bpp embedding, and 1 bpp
% recovery coding. Values that are not numerically specified in the paper
% are made explicit here so experiments are repeatable.

params.seed = 20260624;
params.N = 8;
params.numHashFunctions = 7;

params.blockSize = 2;
params.hitBits = 3;          % HIT values 0..7.
params.schurBits = 1;
params.authBitsPerBlock = 4; % 3 HIT bits + 1 Schur feature bit.
params.recoveryBitsPerBlock = 4;
params.payloadBitsPerBlock = 12;

params.schurTau = 0.5;
params.schurEps = 1e-12;
params.schurQuantizationStep = 8;
params.authHashMode = 'hat_mod';
params.authIters = 8;        % Fixed-point passes to stabilize auth bits.

params.spihtRateBpp = 1;
params.spihtLevels = 4;
params.recoveryCodec = 'block_dct_1bpp';
params.dctBlockSize = 8;
params.dctAcBits = 4;
params.dctAcCount = 14;
params.dctAcStep = 32;

params.mcweWindow = 8;
params.morphologyRefine = false;

params.attackType = 'copy-move';
params.attackRatio = 0.10;

params.verbose = true;
params.outputDir = fullfile(pwd, 'results_phsfg_sbmrc_mcwe');
end
