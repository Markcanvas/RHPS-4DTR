function R = rh_correction(R0,I,g,lambda1,p)
% Stage II. Correct the mean on each hyperedge and shrink deviations.
m = replicas(R0,g,'merge');
A = directional_anchor(I);
ell = lambda1/(p.rho0*p.growth^(p.Q-1));
positive = max(m,0);
bound = p.c*positive.*min(1,positive/(p.c*ell));
u = min(bound,max(I-A,0));
u(m<=0) = m(m<=0);
b = 2*(p.a/(1-p.a));
% Eq. 56 with the mean terms collected before replication.
R = R0/(1+b)+replicas((1-p.a-1/(1+b))*m+p.a*u,g,'extract');
end

function A = directional_anchor(I)
% Average nine clamped samples per ray; retain the brightest direction.
[h,w,~] = size(I);
A = -inf(size(I));
for dy = -1:1
    for dx = -1:1
        if dx==0 && dy==0, continue; end
        ray = zeros(size(I));
        for r = 3:5
            for v = -1:1
                y = min(h,max(1,(1:h)+r*dy+v*dx));
                x = min(w,max(1,(1:w)+r*dx-v*dy));
                ray = ray+I(y,x,:);
            end
        end
        A = max(A,ray/9);
    end
end
end
