function [y, T, residual, g1] = static_35(y, x, params, sparse_rowval, sparse_colval, sparse_colptr, T)
residual=NaN(1, 1);
  residual(1)=(y(26))-(y(26)+params(123)*y(29)+params(124)*y(27)+y(29)*params(125)+y(27)*params(126)+params(127)*y(28)+y(28)*params(128)+params(129)*y(31)+y(31)*params(130)+params(131)*y(30)+y(30)*params(132));
if nargout > 3
    g1_v = NaN(0, 1);
    if ~isoctave && matlab_ver_less_than('9.8')
        sparse_rowval = double(sparse_rowval);
        sparse_colval = double(sparse_colval);
    end
    g1 = sparse(sparse_rowval, sparse_colval, g1_v, 1, 1);
end
end
