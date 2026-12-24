#############################################################################
##
#W oscar.gi          Alnuth - ALgebraic NUmber THeory                Max Horn
#W                                                               Claus Fieker
##
##
##  This file is a drop-in replacement for pari.gi, thus alls functions are
##  also made available with "Pari" in their name.

BindGlobal("OSCAR_AL_FUNCS", rec());

# Elements of a GAP number field F are mapped to and from an isomorphic Oscar
# number field by Oscar_jl.iso_gap_oscar(F). That returns IsoGapOscar(F), an
# attribute declared by OscarInterface, so F stores the map, and Hecke's
# caches on its codomain (maximal order, unit group) last between calls.

# the preimages under <iso> of a Julia vector of elements of its codomain
OSCAR_AL_FUNCS.Preimages := function(iso, v)
  return List(JuliaToGAP(IsList, v), y -> Oscar_jl.preimage(iso, y));
end;

OSCAR_AL_FUNCS.MaximalOrderDescription := function(F)
  local iso, K, O;

  iso := Oscar_jl.iso_gap_oscar(F);
  K := Oscar_jl.codomain(iso);
  O := Oscar_jl.maximal_order(K);

  return OSCAR_AL_FUNCS.Preimages(iso, Oscar_jl.basis(O, K));
end;

OSCAR_AL_FUNCS.UnitGroupDescription := function(F)
  local iso, K, O, U_m, U, m;

  iso := Oscar_jl.iso_gap_oscar(F);
  K := Oscar_jl.codomain(iso);
  O := Oscar_jl.maximal_order(K);
  U_m := Oscar_jl.unit_group(O);
  U := U_m[1];
  m := U_m[2];

  return OSCAR_AL_FUNCS.Preimages(iso, Julia.map(K, Julia.map(m, Oscar_jl.gens(U))));
end;

OSCAR_AL_FUNCS.ExponentsOfUnitsDescriptionWithRank := function(F, elms)
  local iso, K, O, U_m, U, m, units, rank, expns, x;

  iso := Oscar_jl.iso_gap_oscar(F);
  K := Oscar_jl.codomain(iso);
  O := Oscar_jl.maximal_order(K);
  U_m := Oscar_jl.unit_group(O);
  U := U_m[1];
  m := U_m[2];

  units := OSCAR_AL_FUNCS.Preimages(iso, Julia.map(K, Julia.map(m, Oscar_jl.gens(U))));

  # the order of the torsion part of the full unit group
  rank := Oscar_jl.GAP.GapObj(Oscar_jl.order(U_m[1][1]));

  expns := [];
  for x in elms do
     Add(expns, Oscar_jl.GAP.GapObj(Oscar_jl.preimage(m, iso(x)).coeff)[1]);
  od;

  # return result
  return rec(units := units, expns := expns, rank := rank);

end;

OSCAR_AL_FUNCS.ExponentsOfFractionalIdealDescription := function(F, elms)
  local iso, K, O, tmp, ideals, result, blah, vec, I;

  iso := Oscar_jl.iso_gap_oscar(F);
  K := Oscar_jl.codomain(iso);
  O := Oscar_jl.maximal_order(K);

  tmp := Julia.map(x -> Oscar_jl.factor(iso(x) * O), elms);
  # take the union of the keys
  ideals := Julia.collect(Julia.reduce(Oscar_jl.union, Julia.map(Oscar_jl.Set, Julia.map(Oscar_jl.keys, tmp))));
  if Julia.isempty(ideals) then
    return [];
  fi;

  result := [];
  for blah in JuliaToGAP(IsList, tmp) do
    vec := [];
    for I in JuliaToGAP(IsList, ideals) do
      Add(vec, Julia.get(blah, I, 0));
    od;
    Add(result, vec);
  od;

  return result;
end;

OSCAR_AL_FUNCS.NormCosetsDescription := function(F, norm)
  local iso, K, O, U_m, U, m, units, eqn, creps;

  iso := Oscar_jl.iso_gap_oscar(F);
  K := Oscar_jl.codomain(iso);
  O := Oscar_jl.maximal_order(K);
  U_m := Oscar_jl.unit_group(O);
  U := U_m[1];
  m := U_m[2];

  units := OSCAR_AL_FUNCS.Preimages(iso, Julia.map(K, Julia.map(m, Oscar_jl.gens(U))));

  eqn := Oscar_jl.norm_equation(O, norm);

  creps := OSCAR_AL_FUNCS.Preimages(iso, Julia.map(K, eqn));

  # return result
  return rec(units := units, creps := creps);
end;

OSCAR_AL_FUNCS.Vector_AbsSimpleNumFieldElem := JuliaType( Julia.Vector, [ Oscar_jl.AbsSimpleNumFieldElem ] );

# <coeffs> and the returned factors are coefficient lists, constant term first
OSCAR_AL_FUNCS.PolynomialFactorsDescription := function(F, coeffs)
  local iso, K, cf, poly, X, r, lin, facs, result, f, g, i;

  iso := Oscar_jl.iso_gap_oscar(F);
  K := Oscar_jl.codomain(iso);

  cf := OSCAR_AL_FUNCS.Vector_AbsSimpleNumFieldElem(List(coeffs, x -> iso(x)));
  poly := Oscar_jl.polynomial(K, cf);

  # If the degree of poly is at least that of K, then Hecke finds roots much
  # faster than it factors: for a polynomial of degree 42 that splits over a
  # field of degree 42, 0.7 s instead of 47 s; so split off the linear factors
  # first. Below that degree Hecke factors with Trager's algorithm, which is
  # faster than the first computation of roots over K. Workaround until Hecke
  # does this itself, see https://github.com/thofma/Hecke.jl/pull/2745
  result := [];
  if Oscar_jl.degree(poly) >= Oscar_jl.degree(K) then
    X := Oscar_jl.gen(Oscar_jl.parent(poly));
    for r in JuliaToGAP(IsList, Oscar_jl.roots(poly)) do
      lin := X - r;
      g := OSCAR_AL_FUNCS.Preimages(iso, Julia.collect(Oscar_jl.coefficients(lin)));
      repeat
        poly := Oscar_jl.divexact(poly, lin);
        Add(result, g);
      until not Oscar_jl.is_zero(Oscar_jl.evaluate(poly, r));
    od;
    if Oscar_jl.degree(poly) = 0 then
      return result;
    fi;
  fi;

  facs := Oscar_jl.factor(poly);
  Assert(0, Oscar_jl.is_one(facs.unit));

  for f in JuliaToGAP(IsList, Oscar_jl.collect(facs.fac)) do
    g := OSCAR_AL_FUNCS.Preimages(iso, Julia.collect(Oscar_jl.coefficients(f[1])));

    # add as many copies as necessary
    for i in [1..f[2]] do
      Add(result, g);
    od;
  od;

  # Sort result by ascending degrees
  SortBy(result, Length);

  return result;
end;

# <f> and the result are rational polynomials in the same indeterminate
OSCAR_AL_FUNCS.SplittingFieldDescription := function(f)
  local iso, K;

  iso := Oscar_jl.iso_gap_oscar(PolynomialRing(Rationals,
           [IndeterminateNumberOfUnivariateRationalFunction(f)]));
  K := Oscar_jl.splitting_field(iso(f));

  # Hecke returns QQ if all roots are rational
  if Julia.isa(K, Oscar_jl.QQField) then
    return IndeterminateOfUnivariateRationalFunction(f);
  fi;

  return Oscar_jl.preimage(iso, Oscar_jl.defining_polynomial(K));
end;

AL_FUNCS := OSCAR_AL_FUNCS;
