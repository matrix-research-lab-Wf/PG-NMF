function out=run_all(dataDir,names,splits)
% Defaults: all nine datasets, splits 1:20. No files are overwritten.
root=fileparts(mfilename('fullpath'));
if nargin<1 || isempty(dataDir),dataDir=fullfile(root,'data');end
a=readtable(fullfile(root,'scores.csv'));
if nargin<2 || isempty(names),names=unique(a.dataset,'stable');end
if ischar(names)||isstring(names),names=cellstr(names);end
if nargin<3,splits=1:20;end
assert(~isempty(splits)&&all(ismember(splits,1:20))&&numel(unique(splits))==numel(splits));
assert(numel(unique(names))==numel(names));
verify_data(dataDir,names);
out=a(ismember(a.dataset,names) & ismember(a.split,splits),:);
assert(height(out)==numel(names)*numel(splits));
out{:,3:end}=nan(height(out),8);
for k=1:height(out)
    scores=run_pg(dataDir,out.dataset{k},out.split(k));
    out{k,3:end}=reshape(scores.',1,[]);
end
end
