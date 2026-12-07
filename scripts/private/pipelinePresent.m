function demo = pipelinePresent(m, options, training)
paths = string({m.Stages.Path});
options.BaselineRun = paths(4);
options.NestedRun = paths(5);
options.FinalRun = paths(6);
options.IndependentAttempt = paths(7);
options.DiagnosticDirectory = paths(3); % Exact projection diagnostics for this run.
options.CVMode = "both";
saved = load(paths(2), 'assignment');
report = jsondecode(fileread(paths(1)));
assert(strcmp(report.DecodedSHA256, training.Digest) && report.NumImages == training.SampleCount, ...
    'genderRecognition:DemoArtifactMismatch', 'Pipeline validation report belongs to different training data.');
baseline = pipelineCheckCV("baseline", paths(4), options, training, saved.assignment);
nested = pipelineCheckCV("nested", paths(5), options, training, saved.assignment);
[model.Info, model.Pipelines] = pipelineCheckFinal(paths(6), options, baseline, nested, training);
testDigest = "absent";
if options.IndependentAttempt ~= ""
    meta = demoTestAttempt(options.IndependentAttempt, model.Info);
    assert(string(meta.Status) == "complete" && string(meta.EvaluationMode) == "official" && ...
        string(meta.TestingPath) == options.TestingPath, 'genderRecognition:DemoIndependentMismatch', ...
        'The pipeline references another evaluation mode or testing dataset.');
    audit = jsondecode(fileread(fullfile(options.IndependentAttempt, "dataset-integrity.json")));
    testDigest = string(audit.DecodedSHA256);
end
assignmentKey = finalInternal.checksum(saved.assignment(:), false);
extra = {"", "", "", assignmentKey, assignmentKey, options.TrainingPath, ...
    [options.TestingPath, testDigest], string(m.FoldROC)};
for k = 2:8
    % A skipped holdout still binds the export to the absence of a test result.
    assert(strcmp(m.Stages(k).Inputs, pipelineStageInputs(k, m, extra{k})), ...
        'genderRecognition:DemoArtifactMismatch', 'Pipeline stage %d has a different dependency chain.', k);
end
environment = struct('Training', "Verified", 'Testing', string(m.Stages(7).Status));
demo = demoComplete(baseline, nested, model, options, @() options.ImagePath, ...
    @() demoIndependent(model.Info, options, false, false), false, environment);
demo.FigureDirectory = paths(8);
demo.PipelineDirectory = string(m.RunDirectory);
end
