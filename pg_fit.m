function [scores,H,history]=pg_fit(X,y,L,P,S,alpha,checks,mode)
steps=max(checks);scores=zeros(numel(checks),2);
n=numel(y);c=max(y);idx=find(L);Y=zeros(n,c);Y(sub2ind([n c],idx,y(idx)))=1;
[i,j,sij]=find(triu(S));
 H=P;
 H=H./max(vecnorm(H,2,2),1e-12);W=Y'*X./sum(Y,1)';
 xx=sum(X(:).^2); prev=Inf;for t=1:steps
 K=H'*H;V=H'*X;W=max(0,W-(K*W-V)/norm(K,inf));
 C=W*W';T=S;
 if mode==2
 r=sum(H(i,:).*H(j,:),2);T=sparse(i,j,sij.*r,n,n);T=T+T';
 end
 A=X*W';B=A-H*C+alpha*T*H+(norm(C,inf)+alpha*norm(S,inf))*H;
 B=max(B,0);assert(all(vecnorm(B,2,2)>0));H=B./vecnorm(B,2,2);H(L,:)=Y(L,:);r=sum(H(i,:).*H(j,:),2);J=0.5*(xx+sum(sum(H.*(H*C-2*A))))+alpha/mode*sum(sij.*(1-r.^mode));assert(J<=prev+1e-7);prev=J;history(t,1)=J;if any(t==checks)
 [~,pred]=max(H(~L,:),[],2);v=eval3(y(~L),pred,c);scores(t==checks,:)=v(1:2);
end
 end
end
function out=eval3(y,p,c)
assert(numel(p)==numel(y)&&all(isfinite(p)));
[~,~,p]=unique(p(:));A=accumarray([y(:) p],1,[c max(c,max(p))]);idx=matchpairs(-A,numel(y)+1);
Q=A/sum(A(:));a=sum(Q,2);b=sum(Q,1);D=a*b;h=Q>0;
out=[sum(Q(sub2ind(size(Q),idx(:,1),idx(:,2)))) sum(Q(h).*log(Q(h)./D(h)))/max(1e-12,sqrt(sum(a(a>0).*log(a(a>0)))*sum(b(b>0).*log(b(b>0))))) sum(max(Q,[],1))];
end


