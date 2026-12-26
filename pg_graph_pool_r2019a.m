function [graphs,names] = pg_graph_pool_r2019a(X,dataset)
%PG_GRAPH_POOL_R2019A Frozen independent-reconstruction candidate graphs.
% X must already be nonnegative and row L2-normalized. Image vectors use
% C-order (row-major) layout. Equal distances are resolved by bank index.

[h,w] = pg_dims(dataset);
if size(X,2) ~= h*w, error('PG:ImageSize','Unexpected feature dimension for %s.',dataset); end
[images,detail,transposedDetail] = pg_image_features(X,h,w);

if strcmp(dataset,'COIL100')
    pooled = zeros(size(X,1),64);
    for i = 1:size(X,1)
        Q = zeros(8,8);
        for r = 1:8
            for c = 1:8
                block = images{i}(4*r-3:4*r,4*c-3:4*c);
                Q(r,c) = mean(block(:));
            end
        end
        pooled(i,:) = reshape(Q.',1,[]);
    end
    graphs = {pg_knn_graph(pooled,3,false,[],true)};
    names = {'pool4_sym_k3'};
    return;
end

graphs = cell(0,1); names = cell(0,1);
for k = [2 4 8]
    graphs{end+1,1} = pg_knn_graph(X,k,true,[],false); %#ok<AGROW>
    names{end+1,1} = sprintf('orig_center_k%d',k); %#ok<AGROW>
end
for k = [2 5]
    graphs{end+1,1} = pg_knn_graph(detail,k,false,[],false); %#ok<AGROW>
    names{end+1,1} = sprintf('detail_k%d',k); %#ok<AGROW>
end
graphs{end+1,1} = pg_knn_graph(transposedDetail,3,false,[],false);
names{end+1,1} = 'detail_trans_k3';
graphs{end+1,1} = pg_knn_graph(sqrt(max(X,0)),3,true,[],false);
names{end+1,1} = 'sqrt_center_k3';
graphs{end+1,1} = pg_knn_graph(X,3,false,[],false);
names{end+1,1} = 'orig_k3';

if any(strcmp(dataset,{'UMIST','Yale','YaleB','ORL'}))
    sources = {X,detail}; labels = {'orig','detail'};
    for s = 1:2
        [horizontal,vertical] = pg_reflections(sources{s},h,w);
        graphs{end+1,1} = pg_knn_graph(sources{s},3,false,horizontal,false); %#ok<AGROW>
        names{end+1,1} = [labels{s} '_hreflect_k3']; %#ok<AGROW>
        graphs{end+1,1} = pg_knn_graph(sources{s},3,false,vertical,false); %#ok<AGROW>
        names{end+1,1} = [labels{s} '_vreflect_k3']; %#ok<AGROW>
    end
end

graphs{end+1,1} = pg_hyper_clique(X,true); names{end+1,1} = 'hyper_center';
graphs{end+1,1} = pg_hyper_clique(X,false); names{end+1,1} = 'hyper_raw';
end

function [h,w] = pg_dims(dataset)
switch dataset
    case 'AR', h=40; w=50;
    case {'CMU_PIE_fac','COIL100','COIL20','UMIST','Yale','YaleB'}, h=32; w=32;
    case 'MNIST_Han', h=28; w=28;
    case {'MSRA25','Palm'}, h=16; w=16;
    case 'ORL', h=64; w=64;
    case 'Optdigits', h=8; w=8;
    otherwise, error('PG:Dataset','Unknown dataset %s.',dataset);
end
end

function [images,detail,transposedDetail] = pg_image_features(X,h,w)
n = size(X,1); images = cell(n,1); detail = zeros(size(X)); transposedDetail = zeros(size(X));
for i = 1:n
    I = reshape(X(i,:),[w h]).'; images{i} = I;
    rowIndex = [1 1:h h]; colIndex = [1 1:w w]; padded = I(rowIndex,colIndex);
    B = zeros(h,w);
    for dr = 0:2
        for dc = 0:2, B = B+padded(1+dr:h+dr,1+dc:w+dc); end
    end
    D = I-B/9;
    detail(i,:) = reshape(D.',1,[]);
    transposedDetail(i,:) = reshape(D,1,[]);
end
end

function [horizontal,vertical] = pg_reflections(Z,h,w)
n = size(Z,1); horizontal = zeros(size(Z)); vertical = zeros(size(Z));
for i = 1:n
    I = reshape(Z(i,:),[w h]).';
    horizontal(i,:) = reshape(I(:,end:-1:1).',1,[]);
    vertical(i,:) = reshape(I(end:-1:1,:).',1,[]);
end
end

function Z = pg_prep(Z,centerRows)
Z = double(Z);
if centerRows, Z = bsxfun(@minus,Z,mean(Z,2)); end
Z = bsxfun(@rdivide,Z,max(sqrt(sum(Z.^2,2)),1e-8));
end

function G = pg_knn_graph(Z,k,centerRows,transform,symmetric)
base = pg_prep(Z,centerRows); n = size(base,1);
if isempty(transform)
    bank = base; mapping = (1:n)';
else
    bank = [base;pg_prep(transform,centerRows)]; mapping = [(1:n)';(1:n)'];
end
rows = zeros(n*k,1); cols = zeros(n*k,1); distances = zeros(n*k,1); sig = zeros(n,1);
blockSize = 256; cursor = 0;
for first = 1:blockSize:n
    last = min(n,first+blockSize-1);
    cosineDistance = max(1-base(first:last,:)*bank.',0);
    [sortedDistance,order] = sort(cosineDistance,2,'ascend');
    for local = 1:(last-first+1)
        i = first+local-1; used = false(n,1); taken = 0;
        for p = 1:size(order,2)
            j = mapping(order(local,p));
            if j == i || used(j), continue; end
            used(j) = true; taken = taken+1; cursor = cursor+1;
            rows(cursor) = i; cols(cursor) = j;
            distances(cursor) = max(sortedDistance(local,p),1e-8);
            if taken == k, break; end
        end
        if taken < k, error('PG:Neighbors','Insufficient distinct neighbors.'); end
        sig(i) = distances(cursor);
    end
end
weight = exp(-(distances.^2)./max(sig(rows).*sig(cols),1e-8));
G = sparse(rows,cols,weight,n,n);
if symmetric, G = max(G,G.'); end
G = spdiags(1./max(full(sum(G,2)),1e-8),0,n,n)*G;
end

function G = pg_hyper_clique(Z,centerRows)
base = pg_knn_graph(Z,2,centerRows,[],false); n = size(Z,1);
rows = zeros(n*6,1); cols = zeros(n*6,1); cursor = 0;
for i = 1:n
    js = find(base(i,:)); nodes = unique([i js(1:2)]);
    for a = 1:numel(nodes)
        for b = 1:numel(nodes)
            if a ~= b, cursor=cursor+1; rows(cursor)=nodes(a); cols(cursor)=nodes(b); end
        end
    end
end
rows=rows(1:cursor); cols=cols(1:cursor);
G=sparse(rows,cols,1,n,n); G=spdiags(1./max(full(sum(G,2)),1e-8),0,n,n)*G;
end
