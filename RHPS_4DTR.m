function [maps, response, history] = RHPS_4DTR(frames)
%RHPS_4DTR Detect small infrared targets in one 15-frame grayscale window.
% frames: height x width x time, double in [0,1]. Each dimension >= 35 pixels.
% maps: uint8, response: signed double before clipping and normalization.
% history: relative reconstruction residuals of the background iteration.
p = rhps_parameters();
validateattributes(frames,{'double'},{'real','finite','nonnegative','<=',1,'ndims',3});
assert(size(frames,3)==p.Nt && min(size(frames,1:2))>=p.Nw, ...
    'Expected 15 grayscale frames of size at least 35 by 35.');
g = replica_grid(size(frames),p);
D = replicas(frames,g,'extract');
[B,lambda1,history] = tr_background(D,p);
R = rh_correction(D-B,frames,g,lambda1,p);
[maps,response] = ps_recovery(R,g,lambda1,p);
end
