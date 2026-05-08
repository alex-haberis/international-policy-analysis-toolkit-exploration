function [y, T, residual, g1] = static_29(y, x, params, sparse_rowval, sparse_colval, sparse_colptr, T)
residual=NaN(4, 1);
  residual(1)=(y(105))-(params(417)*x(76)+params(416)*y(339)+params(415)*y(338)+params(414)*y(337)+y(105)*params(412)+x(28)+params(413)*y(429));
  residual(2)=(y(337))-(y(105));
  residual(3)=(y(338))-(y(337));
  residual(4)=(y(339))-(y(338));
if nargout > 3
    g1_v = NaN(10, 1);
g1_v(1)=(-params(414));
g1_v(2)=1;
g1_v(3)=(-1);
g1_v(4)=1-params(412);
g1_v(5)=(-1);
g1_v(6)=(-params(415));
g1_v(7)=1;
g1_v(8)=(-1);
g1_v(9)=(-params(416));
g1_v(10)=1;
    if ~isoctave && matlab_ver_less_than('9.8')
        sparse_rowval = double(sparse_rowval);
        sparse_colval = double(sparse_colval);
    end
    g1 = sparse(sparse_rowval, sparse_colval, g1_v, 4, 4);
end
end
