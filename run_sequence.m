function run_sequence(inputFolder,outputFolder,count)
%RUN_SEQUENCE Process consecutive complete windows starting at frame 1.
% count is the requested number of frames, not the number of windows.
validateattributes(count,{'numeric'},{'integer','scalar','positive','finite'});
assert(mod(count,15)==0,'Frame count must be a multiple of 15.');
if ~isfolder(outputFolder), mkdir(outputFolder); end
for first = 1:15:count
    maps = RHPS_4DTR(read_window(inputFolder,first));
    for t = 1:15
        path = fullfile(outputFolder,sprintf('%04d.png',first+t-1));
        imwrite(maps(:,:,t),path);
    end
end
end
