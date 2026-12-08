function path = safeArtifactPath(value)
% Check each path component before descending, including Windows reparse points.
file = java.io.File(char(value));
if ~file.isAbsolute()
    file = java.io.File(char(fullfile(finalInternal.root(), value)));
end
parts = file.toPath();
assert(~any(split(replace(string(parts.toString()), "\", "/"), "/") == ".."), ...
    'genderRecognition:UnsafeResultsPath', 'Parent traversal is not allowed: %s', value);
parts = parts.normalize();
current = parts.getRoot();
follow = javaArray('java.nio.file.LinkOption', 0);
noFollow = javaArray('java.nio.file.LinkOption', 1);
noFollow(1) = java.nio.file.LinkOption.NOFOLLOW_LINKS;
for k = 0:parts.getNameCount()-1
    current = current.resolve(parts.getName(k));
    try
        attributes = java.nio.file.Files.readAttributes(current, ...
            'basic:isRegularFile,isDirectory,isSymbolicLink,isOther', noFollow);
    catch cause
        if contains(string(cause.message), "java.nio.file.NoSuchFileException")
            break
        end
        rethrow(cause)
    end
    actual = string(current.toRealPath(follow).toString());
    expected = string(current.toString());
    assert(~attributes.get('isSymbolicLink') && ~attributes.get('isOther') && ...
        (actual == expected || (ispc && strcmpi(actual, expected))), ...
        'genderRecognition:UnsafeResultsPath', 'Link, junction or alias is not allowed: %s', expected);
    if k < parts.getNameCount()-1
        assert(attributes.get('isDirectory'), 'genderRecognition:UnsafeResultsPath', ...
            'Expected a directory: %s', expected);
    end
end
path = string(parts.toString());
end
