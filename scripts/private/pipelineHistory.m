function runs = pipelineHistory(output)
% Newest first. An interrupted or malformed manifest cannot hide older runs.
entries = dir(fullfile(output, 'full-pipeline', 'run-*', 'pipeline-manifest.json'));
[~, order] = sort([entries.datenum], 'descend');
runs = {};
for i = order
    file = fullfile(entries(i).folder, entries(i).name);
    try
        m = jsondecode(fileread(file));
        assert(m.SchemaVersion == 1 && numel(m.Stages) == 9 && ...
            all(isfield(m, {'Key','Status','TestingPath','TrainingPath','RunDirectory','FoldROC'})) && ...
            all(isfield(m.Stages, {'Name','Status','Path','Digest','Inputs','Reason'})) && ...
            strcmp(m.RunDirectory, entries(i).folder), 'Invalid manifest schema or run directory.');
        runs{end+1} = m; %#ok<AGROW>
    catch cause
        fprintf(2, 'Skipping invalid pipeline manifest %s (%s).\n', file, cause.message);
    end
end
end
