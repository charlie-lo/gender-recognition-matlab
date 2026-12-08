function runs = pipelineHistory(output)
% Newest first. An interrupted or malformed manifest cannot hide older runs.
entries = dir(fullfile(output, 'full-pipeline', 'run-*', 'pipeline-manifest.json'));
[~, order] = sort([entries.datenum], 'descend');
runs = {};
for i = order
    file = fullfile(entries(i).folder, entries(i).name);
    try
        runs{end+1} = readPipelineManifest(entries(i).folder); %#ok<AGROW>
    catch cause
        fprintf(2, 'Skipping invalid pipeline manifest %s (%s).\n', file, cause.message);
    end
end
end
