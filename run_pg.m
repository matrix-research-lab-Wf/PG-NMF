function [scores,H,J] = run_pg(dataDir,name,split)
% Run PG-NMF and its unit-sphere control on one fixed split.
% Example: run_pg('data','COIL20',1)
root=fileparts(mfilename('fullpath'));
[X,y]=prepare_data(dataDir,name);
n=size(X,1);assert(n==numel(y));
fid=fopen(fullfile(root,'splits.txt'),'r');
assert(fid>=0);cleanup=onCleanup(@()fclose(fid));
L=false(n,1);
while true
    line=fgetl(fid);assert(ischar(line),'Unknown dataset or split');
    [key,rest]=strtok(line);
    if ~strcmp(name,key),continue;end
    v=sscanf(rest,'%d');
    if v(1)==split,assert(v(2)==n);L(v(3:end))=true;break;end
end
% The main protocol uses 10 percent, rounded up separately in each class.
required=ceil(10*accumarray(y,1)/100);
observed=accumarray(y(L),1,[max(y) 1]);
assert(isequal(observed,required), ...
    'Class counts violate the ceiling rule for %s, split %d.',name,split);
alias=name;
if strcmp(name,'PIE'),alias='CMU_PIE_fac';end
if strcmp(name,'MNIST'),alias='MNIST_Han';end
graphs=pg_graph_pool_r2019a(X,alias);
obs=y;obs(~L)=1;
assert(numel(unique(obs(L)))==max(y));
[P,S]=pg_init(obs,L,graphs);
[i,j,w]=find(triu(S));same=y(i)==y(j);
scores=zeros(2,4);
J=zeros(30,2);
for k=1:2
    [metric,Z,J(:,k)]=pg_fit(X,y,L,P,S,100,30,3-k);
    if k==1,H=Z;end
    sim=sum(Z(i,:).*Z(j,:),2);
    scores(k,:)=[metric sum(w(same).*sim(same))/sum(w(same)) ...
        sum(w(~same).*sim(~same))/max(eps,sum(w(~same)))];
end
ref=readtable(fullfile(root,'scores.csv'));
r=strcmp(ref.dataset,name) & ref.split==split;
assert(sum(r)==1);
gap=max(abs(reshape(scores.',1,[])-ref{r,3:end}));
fprintf('%s split %d: ACC %.6f NMI %.6f, max difference %.3g\n',name,split,scores(1,1:2),gap);
if gap>1e-7,warning('Check dataset version, row order and numerical ties.');end
end
