function summary = summarize_pg()
% Aggregate the paired comparison and plot edge-similarity changes.
root=fileparts(mfilename('fullpath'));
a=readtable(fullfile(root,'scores.csv'));
names=unique(a.dataset,'stable');
values=zeros(numel(names),8);
for k=1:numel(names)
    rows=strcmp(a.dataset,names{k});
    assert(isequal(sort(a.split(rows)),(1:20)'));
    x=a{rows,3:6}; y=a{rows,7:10};
    x(:,1:2)=100*x(:,1:2); y(:,1:2)=100*y(:,1:2);
    values(k,:)=[mean(x(:,1:2)) std(x(:,1:2)) mean(x-y)];
end
summary=array2table(values,'VariableNames',{'ACC','NMI','sdACC','sdNMI',...
    'deltaACC','deltaNMI','deltaWithin','deltaBetween'},'RowNames',names);
disp(summary);
fprintf('Mean gain: ACC %.4f pp, NMI %.4f pp\n',mean(values(:,5:6)));
figure('Color','w');
for j=1:2
    subplot(2,1,j);
    bar(values(:,6+j));
    set(gca,'XTick',1:numel(names),'XTickLabel',names,'XTickLabelRotation',30);
    ylabel('Similarity change');
    if j==1,title('Within classes');else,title('Between classes');end
end
end
