function [identity, detail] = demoCatalogTraining(options)
[~, ~, report] = finalInternal.loadImages(options.TrainingPath);
finalInternal.checkDatasetProfile(report, "training", options.Synthetic);
identity = struct('Name', "configured training dataset", 'Path', options.TrainingPath, ...
    'Digest', report.DecodedSHA256, 'SampleCount', report.NumImages, 'Synthetic', options.Synthetic);
detail = "Available (" + report.NumImages + " images)";
end
