function demo = pipelinePresent(m, options, training, assignment)
if nargin < 4
    assignment = verifyPipelineArtifacts(m);
end
paths = string({m.Stages.Path});
options.BaselineRun = paths(4);
options.NestedRun = paths(5);
options.FinalRun = paths(6);
options.IndependentAttempt = paths(7);
options.DiagnosticDirectory = paths(3); % Exact projection diagnostics for this run.
options.CVMode = "both";
assert(strcmp(m.Dataset.Digest, training.Digest) && m.Dataset.SampleCount == training.SampleCount && ...
    m.Dataset.Synthetic == training.Synthetic, ...
    'genderRecognition:DemoArtifactMismatch', 'Pipeline validation report belongs to different training data.');
baseline = pipelineCheckCV("baseline", paths(4), options, training, assignment);
nested = pipelineCheckCV("nested", paths(5), options, training, assignment);
[model.Info, model.Pipelines] = pipelineCheckFinal(paths(6), options, baseline, nested, training);
if options.IndependentAttempt ~= ""
    meta = demoTestAttempt(options.IndependentAttempt, model.Info);
    assert(string(meta.Status) == "complete" && string(meta.EvaluationMode) == "official" && ...
        string(meta.TestingPath) == options.TestingPath, 'genderRecognition:DemoIndependentMismatch', ...
        'The pipeline references another evaluation mode or testing dataset.');
end
environment = struct('Training', "Verified", 'Testing', string(m.Stages(7).Status));
demo = demoComplete(baseline, nested, model, options, @() options.ImagePath, ...
    @() demoIndependent(model.Info, options, false, false), false, environment);
demo.FigureDirectory = paths(8);
demo.PipelineDirectory = string(m.RunDirectory);
end
