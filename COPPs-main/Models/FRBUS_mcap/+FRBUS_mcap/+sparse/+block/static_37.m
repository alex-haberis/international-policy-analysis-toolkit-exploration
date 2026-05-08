function [y, T, residual, g1] = static_37(y, x, params, sparse_rowval, sparse_colval, sparse_colptr, T)
residual=NaN(1, 1);
  residual(1)=(y(6))-(y(6)+params(21)*y(11)+y(11)*params(22)+params(23)*y(8)+y(8)*params(24)+params(25)*y(224)+params(26)*y(81)+y(224)*params(27)+y(81)*params(28));
if nargout > 3
    g1_v = NaN(0, 1);
    if ~isoctave && matlab_ver_less_than('9.8')
        sparse_rowval = double(sparse_rowval);
        sparse_colval = double(sparse_colval);
    end
    g1 = sparse(sparse_rowval, sparse_colval, g1_v, 1, 1);
end
end
