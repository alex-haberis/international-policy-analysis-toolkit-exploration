function [y, T, residual, g1] = static_27(y, x, params, sparse_rowval, sparse_colval, sparse_colptr, T)
residual=NaN(2, 1);
  residual(1)=(y(132))-(params(495)*x(79)+params(494)*y(354)+y(132)*params(492)+x(36)+params(493)*y(430));
  residual(2)=(y(354))-(y(132));
if nargout > 3
    g1_v = NaN(4, 1);
g1_v(1)=(-params(494));
g1_v(2)=1;
g1_v(3)=1-params(492);
g1_v(4)=(-1);
    if ~isoctave && matlab_ver_less_than('9.8')
        sparse_rowval = double(sparse_rowval);
        sparse_colval = double(sparse_colval);
    end
    g1 = sparse(sparse_rowval, sparse_colval, g1_v, 2, 2);
end
end
