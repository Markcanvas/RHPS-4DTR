function g = replica_grid(sz,p)
% Append a boundary-aligned block on each axis if needed (Eq. 10).
g.width = p.Nw;
last = sz(1:2)-p.Nw+1;
rows = unique([1:p.stride:last(1),last(1)]);
cols = unique([1:p.stride:last(2),last(2)]);
[y,x] = ndgrid(rows,cols);
g.rows = y(:)+(0:p.Nw-1);
g.cols = x(:)+(0:p.Nw-1);
g.h = zeros(sz(1:2));
for k = 1:numel(y)
    r = g.rows(k,:); c = g.cols(k,:);
    g.h(r,c) = g.h(r,c)+1;
end
end
