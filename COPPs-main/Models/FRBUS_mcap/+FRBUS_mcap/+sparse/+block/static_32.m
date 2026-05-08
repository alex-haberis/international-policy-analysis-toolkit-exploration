function [y, T, residual, g1] = static_32(y, x, params, sparse_rowval, sparse_colval, sparse_colptr, T)
residual=NaN(2, 1);
  residual(1)=(y(46))-(params(223)*x(64)+params(222)*y(321)+y(46)*params(220)+x(13)+params(221)*y(424));
  residual(2)=(y(321))-(y(46));
if nargout > 3
    g1_v = NaN(4, 1);
g1_v(1)=1-params(220);
g1_v(2)=(-1);
g1_v(3)=(-params(222));
g1_v(4)=1;
    if ~isoctave && matlab_ver_less_than('9.8')
        sparse_rowval = double(sparse_rowval);
        sparse_colval = double(sparse_colval);
    end
    g1 = sparse(sparse_rowval, sparse_colval, g1_v, 2, 2);
end
end
