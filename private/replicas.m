function out = replicas(data,g,mode)
% Apply the extraction matrix P or its coverage-normalized transpose S.
np = size(g.rows,1);
extract = strcmp(mode,'extract');
assert(extract || strcmp(mode,'merge'));
if extract
    out = zeros(g.width,g.width,size(data,3),np);
else
    out = zeros([size(g.h),size(data,3)]);
end
for k = 1:np
    r = g.rows(k,:); c = g.cols(k,:);
    if extract
        out(:,:,:,k) = data(r,c,:);
    else
        out(r,c,:) = out(r,c,:)+data(:,:,:,k);
    end
end
if ~extract
    out = out./g.h;
end
end
