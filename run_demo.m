function maps = run_demo()
%RUN_DEMO Run the first complete window of sequence 1.
root = fileparts(mfilename('fullpath'));
frames = read_window(fullfile(root,'example','sequence1'),1);
maps = RHPS_4DTR(frames);
folder = fullfile(root,'results','sequence1');
if ~isfolder(folder), mkdir(folder); end
for t = 1:15
    imwrite(maps(:,:,t),fullfile(folder,sprintf('%04d.png',t)));
end
fprintf('Saved 15 detection maps in %s\n',folder);
end
