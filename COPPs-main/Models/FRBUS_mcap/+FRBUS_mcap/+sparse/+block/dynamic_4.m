function [y, T, residual, g1] = dynamic_4(y, x, params, steady_state, sparse_rowval, sparse_colval, sparse_colptr, T)
residual=NaN(4, 1);
  residual(1)=(y(544))-(params(417)*x(76)+params(416)*y(339)+params(415)*y(338)+params(414)*y(337)+params(412)*y(105)+x(28)+params(413)*y(429));
  residual(2)=(y(776))-(y(105));
  residual(3)=(y(777))-(y(337));
  residual(4)=(y(778))-(y(338));
if nargout > 3
    g1_v = NaN(4, 1);
g1_v(1)=1;
g1_v(2)=1;
g1_v(3)=1;
g1_v(4)=1;
    if ~isoctave && matlab_ver_less_than('9.8')
        sparse_rowval = double(sparse_rowval);
        sparse_colval = double(sparse_colval);
    end
    g1 = sparse(sparse_rowval, sparse_colval, g1_v, 4, 4);
end
end
