# PHSFG-SBMRC-MCWE MATLAB Implementation Notes

The code is modularized into independent function files according to the paper's architecture, and the experimental workflow is split into two main scripts: the first generates the watermarked image carrying both authentication and recovery information, and the second performs tamper detection and self‑recovery on a candidate image.

- `main_generate_watermarked.m` – Primary script I. It generates the watermarked image containing authentication and recovery data, outputs `Watermarked image quality: PSNR, SSIM, QI`, and saves the watermarked image.
- `main_detect_recover.m` – Primary script II. It is used for subsequent tamper detection and recovery. Before execution, the user must supply a candidate image, which is assumed to be a tampered version of the watermarked image; the script outputs the tamper localization map and the self‑recovered image.
- `default_params.m` – Centralized configuration of experimental parameters, including random seed, image block size, number of hash functions, the `N` value for MCWE, Schur threshold, recovery bitrate, tampering ratio, etc.
- `build_perfect_hash_tables.m`, `hash_address.m` – Correspond to Algorithm I, implementing the rehashing‑based perfect hashing mechanism, and producing `HIT`, `HAT`, `FT`, and `IHAT`.
- `phsfg_generate_auth_bits.m`, `schur_feature_bits.m` – Correspond to PHSFG (Perfect Hashing and Schur‑based Feature Generation). The former fuses hash‑address features with Schur binary features to generate authentication bits; the latter performs Schur decomposition on each `2×2` image block and generates block‑level binary features.
- `sbmrc_construct_recovery_bits.m`, `spiht_encode.m`, `spiht_decode.m` – Correspond to SBMRC (SPIHT‑based Block Mapping Recovery Construction). This part generates a `1 bpp` recovery stream, self‑recovery bits `DRS`, and mapping recovery bits `DRM`, which are used for subsequent tampered‑region recovery.
- `construct_nary_grid.m`, `build_reference_matrix.m`, `mcwe_embed.m`, `mcwe_extract.m` – Correspond to MCWE (Matrix Coding‑based Watermark Embedding). These functions construct an 8‑ary non‑redundant grid and an adaptive reference matrix, enabling `3 bpp` watermark embedding and extraction.
- `construct_watermarked_image.m` – Integrates PHSFG, SBMRC, and MCWE to assemble the final watermark payload and produce the watermarked image.
- `tamper_detect_localize.m` – Corresponds to Algorithm II, performing tamper detection and generating the localization map.
- `successive_recover.m` – Corresponds to Algorithm III, performing successive self‑recovery based on the detection table, recovery bits, and mapping relationships.
- `build_recovery_state.m` – Reconstructs the recovery decoder state at the receiver side according to the dimensions of the candidate image, so that the second main script only needs the candidate image as input to carry out recovery.
- `pack_block_payload.m`, `unpack_block_payload.m` – Perform packing and parsing of authentication bits, self‑recovery bits, and mapping recovery bits for each `2×2` image block.
- `bits_to_octal_digits.m`, `octal_digits_to_bits.m`, `encode_uint_to_bits.m`, `bits_to_uint.m` – Provide conversion between binary bits, octal symbols, and integer encoding.
- `block_top_left.m`, `pair_index.m`, `crop_to_even_image.m` – Provide auxiliary operations such as image‑block indexing, pixel‑pair indexing, and even‑dimension cropping.
- `apply_tamper_attack.m` – Provides simulation of tampering types including copy‑move, collage, and protocol attacks, for experimental validation.
- `detection_metrics.m` – Computes tamper detection metrics including `Precision`, `TDR`, `FDR`, `FAR`, and `ADR`.
- `psnr_custom.m`, `ssim_custom.m`, `quality_index_custom.m` – Compute `PSNR`, `SSIM`, and `QI` for the watermarked image and the recovered image.
- `ensure_grayscale_uint8.m`, `default_test_image.m` – Perform image format conversion and generate a default test image.

