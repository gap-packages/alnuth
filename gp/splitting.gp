\\ compute a defining polynomial of the splitting field of f over Q;
\\ f is monic with integer coefficients, but may be reducible

\\ the splitting field of f is the Galois closure of the compositum of the
\\ stem fields of its irreducible factors; nfsplitting needs PARI/GP 2.9
splitting(f) =
{
  my(fa = factor(f)[,1], P = x);
  for(i = 1, #fa,
    if(poldegree(fa[i]) > 1,
      P = if(poldegree(P) == 1, fa[i], polcompositum(P, fa[i])[1])));
  if(poldegree(P) == 1, x, nfsplitting(P));
}

\\ print result: the coefficients in ascending order, or the error name
print(iferr(Vecrev(splitting(f)), E, Str("\"", errname(E), "\"")), ";");
