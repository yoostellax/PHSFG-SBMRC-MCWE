function metrics = detection_metrics(trueMask, predictedMask)
%DETECTION_METRICS Compute TDR, FDR, FAR, ADR, and precision.

trueMask = logical(trueMask);
predictedMask = logical(predictedMask);

TP = sum(trueMask(:) & predictedMask(:));
FN = sum(trueMask(:) & ~predictedMask(:));
TN = sum(~trueMask(:) & ~predictedMask(:));
FP = sum(~trueMask(:) & predictedMask(:));

metrics.TP = TP;
metrics.FN = FN;
metrics.TN = TN;
metrics.FP = FP;
metrics.tdr = safe_percent(TP, TP + FN);
metrics.fdr = safe_percent(FN, TP + FN);
metrics.far = safe_percent(FP, FP + TN);
metrics.adr = 100 * (1 - (metrics.fdr / 100 + metrics.far / 100) / 2);
metrics.precision = safe_percent(TP, TP + FP);
end

function p = safe_percent(num, den)
if den == 0
    p = 0;
else
    p = 100 * double(num) / double(den);
end
end
