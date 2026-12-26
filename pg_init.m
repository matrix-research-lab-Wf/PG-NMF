function [P,S,qF]=pg_init(y,L,graphs)
labeled=L;n=numel(y);c=max(y);idx=find(labeled);Y=zeros(n,c);Y(sub2ind([n c],idx,y(idx)))=1;L=labeled;
tau = 14; evidenceIter = 28; finalIter = 100;
counts = zeros(c,1);
for k = 1:c, counts(k) = sum(labeled & y == k); end

% Fixed ascending-index cyclic folds.
fold = -ones(n,1);
for k = 1:c
    idx = find(labeled & y == k);
    if numel(idx) > 1, fold(idx) = mod((0:numel(idx)-1)',3); end
end

% Forward held-out evidence on the original (multiplicity-preserving) pool.
mF = numel(graphs); qF = zeros(mF,1);
if min(counts) >= 2
    for j = 1:mF
        vals = zeros(0,1);
        for f = 0:2
            hold = labeled & fold == f; train = labeled & ~hold;
            if any(hold)
                P = pg_prop(graphs{j},Y,train,evidenceIter);
                vals = [vals; pg_margin(P,y,find(hold))]; %#ok<AGROW>
            end
        end
        if ~isempty(vals), qF(j) = mean(vals); end
    end
end
betaF = pg_softmax(tau*qF);
G=pg_mix(graphs,betaF);
P=pg_prop(G,Y,L,finalIter);
S=(G+G')/2;
S=S-spdiags(diag(S),0,n,n);
end
function P = pg_prop(G,Y,mask,T)
c = size(Y,2); P = ones(size(Y))/c; P(mask,:) = Y(mask,:);
for t = 1:T
    P = G*P;
    P = bsxfun(@rdivide,P,max(sum(P,2),realmin('double')));
    P(mask,:) = Y(mask,:);
end
end

function z = pg_margin(P,y,idx)
idx = idx(:); yy = y(idx); P = P(idx,:); rows = (1:numel(idx))';
trueValue = P(sub2ind(size(P),rows,yy)); Q = P;
Q(sub2ind(size(Q),rows,yy)) = -Inf;
z = trueValue-max(Q,[],2);
end

function b = pg_softmax(z)
z = z-max(z); b = exp(z); b = b/sum(b);
end

function G = pg_mix(graphs,beta)
G = sparse(size(graphs{1},1),size(graphs{1},2));
for j = 1:numel(graphs), G = G+beta(j)*graphs{j}; end
end

