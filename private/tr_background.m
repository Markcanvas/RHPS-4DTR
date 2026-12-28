function [B,lambda1,history] = tr_background(D,p)
% Stage I. Two cyclic unfoldings, with equal nuclear-norm weights.
sz = size(D,1:4);
axes = [1 2 3 4; 2 3 4 1];
lambda1 = 0;
for k = 1:2
    dims = sz(axes(k,:));
    lambda1 = lambda1+p.H/sqrt(max(prod(dims(1:2)),prod(dims(3:4))));
end
rho = p.rho0;
B = D;
T = zeros(sz); N = T; E = T; C = {T,T};
history = zeros(p.Q,1);
scale = max(norm(D(:)),realmin);
for q = 1:p.Q
    for k = 1:2
        order = axes(k,:);
        dims = sz(order);
        X = permute(B-C{k}/rho,order);
        X = reshape(X,prod(dims(1:2)),[]);
        [left,S,right] = svd(X,'econ');
        s = diag(S);
        keep = s>0.5/rho;
        X = left(:,keep)*diag(s(keep)-0.5/rho)*right(:,keep)';
        U{k} = ipermute(reshape(X,dims),order); %#ok<AGROW>
    end
    % Preserve the arithmetic order of the original TR solver.
    center = U{1}+U{2}+(C{1}+C{2})/rho+(D-T-N-E/rho);
    B = (center/3)*3/3;
    v = D-B-N-E/rho;
    T = sign(v).*max(abs(v)-lambda1/rho,0);
    for k = 1:2
        C{k} = C{k}+rho*(U{k}-B);
    end
    % Eqs. 50-52 use the updated multiplier with a positive sign.
    E = E+rho*(B+T+N-D);
    N = rho*(D-B-T+E/rho)/(rho+2*p.lambda2);
    rho = min(p.growth*rho,1e10);
    delta = D-B-T-N;
    history(q) = norm(delta(:))/scale;
end
end
