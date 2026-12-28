function frames = read_window(folder,first)
%READ_WINDOW Read 15 consecutively numbered BMP files, e.g. 0001.bmp.
validateattributes(first,{'numeric'},{'scalar','integer','positive'});
for t = 1:15
    image = imread(fullfile(folder,sprintf('%04d.bmp',first+t-1)));
    if ndims(image)>2, image = rgb2gray(image); end
    if t==1, frames = zeros([size(image),15]); end
    frames(:,:,t) = im2double(image);
end
end
