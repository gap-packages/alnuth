gap> START_TEST("Splitting fields using Alnuth");

# the defining polynomial depends on the CAS, so check invariants only:
# the degree, and that <pol> splits into linear factors over the field
gap> splits := function( pol )
>        local g, L;
>        g := SplittingFieldPolynomial( pol );
>        if not IsIrreducible( g ) or LeadingCoefficient( g ) <> 1 then
>            return fail;
>        elif Degree( g ) = 1 then
>            return [ 1, ForAll( Factors( pol ), f -> Degree( f ) <= 1 ) ];
>        fi;
>        L := FieldByPolynomial( g );
>        return [ Degree( g ),
>                 ForAll( FactorsPolynomialAlgExt( L, pol ),
>                         f -> Degree( f ) <= 1 ) ];
>    end;;
gap> x := Indeterminate( Rationals, "x" );;

# irreducible polynomials with Galois groups C3, S3, D4, S4 and C4
gap> splits( x^3-3*x+1 );
[ 3, true ]
gap> splits( x^3+4*x^2+3*x+1 );
[ 6, true ]
gap> splits( x^4-2 );
[ 8, true ]
gap> splits( x^4+x+1 );
[ 24, true ]
gap> splits( x^4+x^3+x^2+x+1 );
[ 4, true ]

# reducible, not separable, not monic or not integral polynomials
gap> splits( (x^2+1)*(x^2-2) );
[ 4, true ]
gap> splits( (x^2-2)*(x^2-8) );
[ 2, true ]
gap> splits( (x^2+1)^2*(x^3-2) );
[ 12, true ]
gap> splits( x^2/2+1/3 );
[ 2, true ]
gap> splits( 3/7*x^4-2 );
[ 8, true ]

# all roots rational; the result is in the indeterminate of the input
gap> SplittingFieldPolynomial( (x-2)*(x^2-4) );
x
gap> SplittingFieldPolynomial( x-1/2 );
x
gap> SplittingFieldPolynomial( 5*x^0 );
x
gap> y := Indeterminate( Rationals, "y" );;
gap> Degree( SplittingFieldPolynomial( y^3-2 ) );
6
gap> IndeterminateOfUnivariateRationalFunction(
>        SplittingFieldPolynomial( y^3-2 ) ) = y;
true

# invalid input
gap> SplittingFieldPolynomial( 0*x );
Error, <pol> must not be zero
gap> SplittingFieldPolynomial( x^2+E(4) );
Error, <pol> must be a univariate polynomial over the Rationals

#
gap> STOP_TEST( "splitting.tst", 1 );
