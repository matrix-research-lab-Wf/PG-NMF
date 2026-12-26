function report=verify_data(dataDir,names)
% Verify arrays in original order, independent of MAT compression and metadata.
root=fileparts(mfilename('fullpath'));
if nargin<1 || isempty(dataDir),dataDir=fullfile(root,'data');end
m=readtable(fullfile(root,'data','manifest.csv'));
if nargin<2,names=m.dataset;end
if ischar(names)||isstring(names),names=cellstr(names);end
names=names(:);files=cell(size(names));hashes=files;
for i=1:numel(names)
    key=names{i};r=find(strcmp(m.dataset,key));
    assert(isscalar(r),'Unknown dataset: %s',key);
    file=fullfile(dataDir,[key '.mat']);
    if ~isfile(file),file=fullfile(dataDir,m.sourceFile{r});end
    assert(isfile(file),'Missing %s. See data/README.md.',file);
    a=load(file,'fea','gnd');
    assert(isfield(a,'fea') && isfield(a,'gnd'),'Expected fea and gnd in %s',file);
    assert(isequal(size(a.fea),[m.samples(r) m.features(r)]) && ...
        numel(a.gnd)==m.samples(r) && numel(unique(a.gnd))==m.classes(r),...
        'Unexpected dimensions or class count: %s',key);
    md=java.security.MessageDigest.getInstance('SHA-256');
    [~,~,endian]=computer;
    for field={'fea','gnd'}
        v=double(a.(field{1})(:));
        if endian=='B',v=swapbytes(v);end
        md.update(typecast(v,'int8'));
    end
    digest=lower(reshape(dec2hex(typecast(md.digest(),'uint8'),2).',1,[]));
    assert(strcmp(digest,m.arraySHA256{r}),'Data or order mismatch: %s',key);
    files{i}=file;hashes{i}=digest;
end
report=table(names,files,hashes,'VariableNames',{'dataset','file','arraySHA256'});
end
