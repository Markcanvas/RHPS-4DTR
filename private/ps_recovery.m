function [maps,Y] = ps_recovery(R,g,lambda1,p)
% Stage III. Soft thresholding and support from distinct replica pairs.
z = sign(R).*max(abs(R)-lambda1/(2*p.lambda2),0);
x = max(z,0);
mu = replicas(x,g,'merge');
nu = replicas(min(z,0),g,'merge');
% Keep the reference scaling and cancellation before computing Eq. 34.
G = p.lambda2*replicas(x.^2,g,'merge').*g.h;
E = G./(p.lambda2*g.h);
U = max(0,(g.h.*mu.^2-E)./max(g.h-1,1));
singletons = repmat(g.h==1,1,1,p.Nt);
U(singletons) = E(singletons);
agreement = min(1,U./max(realmin,E));
peak = max(max(max(mu+nu,0),[],1),[],2);
cut = max(eps,min(2*p.gamma/p.lambda2,p.eta*peak.^2));
gate = min(1,max(0,4*(U./cut)-3));
Y = nu+mu.*gate.*agreement;
assert(all(isfinite(Y(:))));
maps = zeros(size(Y),'uint8');
for t = 1:p.Nt
    frame = max(Y(:,:,t),0);
    maps(:,:,t) = uint8(floor(255*min(frame/(max(frame(:))+eps),1)+0.5));
end
end
