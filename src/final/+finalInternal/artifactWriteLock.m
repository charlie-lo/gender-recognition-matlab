function guard = artifactWriteLock()
% Serialize artifact publication and result maintenance across MATLAB sessions.
path = fullfile(finalInternal.root(), ".results-write.lock");
finalInternal.safeArtifactPath(path);
file = java.io.RandomAccessFile(char(path), 'rw');
try
    lock = file.getChannel().tryLock();
    assert(~isempty(lock), 'The lock is held by another MATLAB session.');
catch cause
    file.close();
    error('genderRecognition:ResultsBusy', 'Another artifact operation is active: %s', cause.message);
end
guard = onCleanup(@() file.close());
end
