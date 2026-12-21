############################################################################
##
#W  factors.gi     Alnuth - ALgebraic NUmber THeory        Andreas Distler
##


#############################################################################
##
#M  IrrFacsAlgExtPol(<f>) . . . . . lists of irreducible factors of rational 
##                  polynomial over algebraic extensions, initialize default
##
InstallOtherMethod(IrrFacsAlgExtPol,true,[IsPolynomial],0,f -> []);
                                                                               

#############################################################################
##
#F  StoreFactorsAlgExtPol( <pring>, <upol>, <factlist> ) . store factors list
##
InstallGlobalFunction(StoreFactorsAlgExtPol,function(R,f,fact)
local irf;
  irf:=IrrFacsAlgExtPol(f);
  if not ForAny(irf,i->i[1]=R) then
    Add(irf,[R,fact]);
  fi;
end);
                                                                               
#############################################################################
##
#F  FactorsPolynomialAlgExt, function( <H>, <poly> )
##
##  Factorizes the rational polynomial <poly> over the field <H>, a proper
##  algebraic extension of the rationals, using PARI/GP
##
InstallGlobalFunction( FactorsPolynomialAlgExt, function( H, poly )
    local faktoren, irf, i;

    if not ForAll( CoefficientsOfUnivariatePolynomial( poly ), IsRat ) then
        Error( "polynomial has to be defined over the Rationals" );
    fi;

    if H = Rationals then 
        return Factors( poly );
    fi;

    irf := IrrFacsAlgExtPol( poly );
    i := PositionProperty( irf, k -> k[1] = H );
    if i <> fail  then
        return irf[i][2];
    fi;

    faktoren := FactorsPolynomialAlnuth( AlgExtEmbeddedPol( H, poly ));
    StoreFactorsAlgExtPol( H, poly, faktoren );

    return faktoren;
end );


#############################################################################
##
#F  FactorsPolynomialAlnuth, function( <poly> )
##
##  Factorizes the polynomial <poly> defined over an algebraic extension of
##  the rationals using PARI/GP
##
##  As a method of 'Factors' ? AD
##
InstallGlobalFunction(FactorsPolynomialAlnuth, function( poly )
    local faktoren, fak, lcoeff, irf, i, coeffs, H;

    H := CoefficientsRing( DefaultRing( poly ));
    irf := IrrFacsAlgExtPol( poly );

    i := PositionProperty( irf, k -> k[1] = H );
    if i <> fail  then
        return irf[i][2];
    fi;

    if DegreeOfLaurentPolynomial( poly ) < 2 then
        faktoren := [ poly ];
        StoreFactorsPol( H, poly, faktoren );
        return faktoren;
    fi;
      
    faktoren := [ ];
    lcoeff := LeadingCoefficient( poly );
    coeffs := CoefficientsOfUnivariatePolynomial( poly / lcoeff );
    for fak in AL_FUNCS.PolynomialFactorsDescription( H, coeffs ) do
        Add( faktoren, UnivariatePolynomial( H, fak ) );
    od;
    faktoren[1] := lcoeff * faktoren[1];
    StoreFactorsPol( H, poly, faktoren );

    return faktoren;
end );


#############################################################################
##
#F  SplittingFieldPolynomial( <pol> )
##
##  Returns a defining polynomial of the splitting field of the rational
##  polynomial <pol>, computed by the external CAS
##
InstallGlobalFunction( SplittingFieldPolynomial, function( pol )
    local x, n, coeffs, m, def;

    if not IsUnivariatePolynomial( pol ) or
       not ForAll( CoefficientsOfUnivariatePolynomial( pol ), IsRat ) then
        Error( "<pol> must be a univariate polynomial over the Rationals" );
    fi;
    if IsZero( pol ) then
        Error( "<pol> must not be zero" );
    fi;

    x := IndeterminateNumberOfUnivariateRationalFunction( pol );
    n := DegreeOfLaurentPolynomial( pol );
    if n <= 1 then
        return Indeterminate( Rationals, x );
    fi;

    # m^n * pol(x/m) for monic <pol> is monic with integer coefficients if m
    # clears the denominators; its roots are m times those of <pol>
    coeffs := CoefficientsOfUnivariatePolynomial( pol / LeadingCoefficient( pol ));
    m := Lcm( List( coeffs, DenominatorRat ) );
    coeffs := List( [ 0..n ], i -> m^(n-i) * coeffs[i+1] );

    def := AL_FUNCS.SplittingFieldDescription(
               UnivariatePolynomial( Rationals, coeffs, x ) );

    return def / LeadingCoefficient( def );
end );
                                                                       
#############################################################################
##
#E
