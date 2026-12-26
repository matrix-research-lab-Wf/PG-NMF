function [X,y] = prepare_data(dataDir,name)
% Load a verified main-study file. Preserve the sample and feature order.
if nargin<1 || isempty(dataDir),dataDir=fullfile(fileparts(mfilename('fullpath')),'data');end
if nargin<2,name='Optdigits';end
report=verify_data(dataDir,{name});
a=load(report.file{1},'fea','gnd');
[~,~,y]=unique(a.gnd(:));
X=max(0,double(a.fea));
X=X./max(sqrt(sum(X.^2,2)),1e-8);
end
