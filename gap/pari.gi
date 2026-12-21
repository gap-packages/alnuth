#############################################################################
##
#W pari.gi          Alnuth - ALgebraic NUmber THeory           Bettina Eick
#W                                                           Bjoern Assmann
#W                                                          Andreas Distler
##

#############################################################################
##
#F PolynomialWithNameToStringList( f[, name] )
##
BindGlobal("PolynomialWithNameToStringList", function( arg )
    local c, f, stringlist, i;

    # get input
    f := arg[1];

    # print identifier of polynomial, default 'f', or given as second argument
    if Length( arg ) = 1 then
        stringlist := ["f = "];
    else
        stringlist := Concatenation(arg[2], " = ");
    fi;

    # print polynomial using 'x' as variable
    c := CoefficientsOfUnivariatePolynomial( f );
    for i in [1..Length(c)] do
        if c[i] >= 0 and i > 1 then 
            Add(stringlist, "+"); 
        fi;
        Add(stringlist, Concatenation(String(c[i]), "*x^", String(i-1)));
    od;
    Add(stringlist,";\n");

    return stringlist; 
end);

#############################################################################
##
#F CoefficientsToStringList(name, coeffs)
##
BindGlobal("CoefficientsToStringList", function(name, coeffs)
    local stringlist, c;

    stringlist := ["{"];
    Add(stringlist, name);
    Add(stringlist, "= [ \n");
    for c in coeffs do
        Add(stringlist, String(c));
        Add(stringlist, ", \n");
    od;
    Add(stringlist, "0]; }\n");

    return stringlist;
end);

#############################################################################
##
#F ProcessPariGP(input, codefile)
##
BindGlobal("ProcessPariGP", function(input, codefile)
    local exe, output, paricode, memopt;

    exe := AL_CurrentPariGpPath();
    if exe = fail then
        Error("Alnuth couldn't locate a usable PARI/GP executable.\n",
              "You may the `PariGpPath` user preference to point to one.");
    fi;

    # add the prepared code fragments for the calculations in PARI/GP
    paricode := InputTextFile(
        Filename(DirectoriesPackageLibrary("alnuth", "gp"), codefile)
    );

    # execute PARI/GP
    Info(InfoAlnuth, 1, "executing PARI/GP with ", codefile);
    output := "";
    memopt := Concatenation("-s", String(AL_CurrentPariStackSize()), "M");
    Process(DirectoryCurrent(), exe,
            InputTextString(Concatenation(input, ReadAll(paricode))),
            OutputTextString(output,false), 
            Concatenation(AL_CurrentPariGpOptions(), [memopt])
           );

    # close open input stream from file with GP code
    CloseStream(paricode);

    return EvalString(output);
end);

#############################################################################
##
#F AL_PariCoefficients( F, elms )
#F AL_PariElements( F, coeffs )
##
##  PARI/GP represents elements of <F> by their coefficients with respect to
##  EquationOrderBasis( <F> ).
##
BindGlobal("AL_PariCoefficients", function( F, elms )
    local base;
    base := EquationOrderBasis( F );
    return List( elms, x -> Coefficients( base, x ) );
end);

BindGlobal("AL_PariElements", function( F, coeffs )
    local base;
    base := EquationOrderBasis( F );
    return List( coeffs, x -> LinearCombination( base, x ) );
end);

#############################################################################
##
#F MaximalOrderDescriptionPari( F )
##
BindGlobal("MaximalOrderDescriptionPari", function( F )
    local input, result;
 
    if IsPrimeField(F) then return [One(F)]; fi;

    # initialize list of input strings with the defining polynomial
    input := PolynomialWithNameToStringList(IntegerDefiningPolynomial(F));

    # execute PARI/GP
    result := ProcessPariGP(Concatenation(input), "maxord.gp");

    # return result
    return AL_PariElements(F, result);
end);

#############################################################################
##
#F UnitGroupDescriptionPari( F )
##
BindGlobal("UnitGroupDescriptionPari", function( F )
    local input, result;

    if IsPrimeField( F ) then return [-One(F)]; fi;
    
    # initialize list of input strings with the defining polynomial
    input := PolynomialWithNameToStringList(IntegerDefiningPolynomial(F));

    # execute PARI/GP
    result := ProcessPariGP(Concatenation(input), "units.gp");

    # return result
    return AL_PariElements(F, result);
end);

#############################################################################
##
#F ExponentsOfUnitsDescriptionWithRankPari( F, elms )
##
BindGlobal("ExponentsOfUnitsDescriptionWithRankPari",
function( F, elms )
    local input, e, result;

    if IsPrimeField( F ) then return fail; fi;

    # initialize list of input strings with the defining polynomial
    input := PolynomialWithNameToStringList(IntegerDefiningPolynomial(F));

    # add coefficients of <elms>
    input := Concatenation(input,
        CoefficientsToStringList("elms", AL_PariCoefficients(F, elms)));

    # execute PARI/GP
    result := ProcessPariGP(Concatenation(input), "decompra.gp");

    # return result
    return rec(units := AL_PariElements(F, result[1]),
               expns := result[2],
               rank := result[3]);
end);

#############################################################################
##
#F ExponentsOfFractionalIdealDescriptionPari( F, elms )
##
## <elms> are arbitrary elements of F.
## Returns the exponents vectors of the fractional ideals
## generated by elms corresponding to the underlying prime ideals.
##
BindGlobal( "ExponentsOfFractionalIdealDescriptionPari", 
function( F, elms )
    local input, e, result;

    if IsPrimeField( F ) then return fail; fi;

    # initialize list of input strings with the defining polynomial
    input := PolynomialWithNameToStringList(IntegerDefiningPolynomial(F));

    # add coefficients of <elms>
    input := Concatenation(input,
        CoefficientsToStringList("elms", AL_PariCoefficients(F, elms)));
 
    # execute PARI/GP
    result := ProcessPariGP(Concatenation(input), "fracidea.gp");

    # return result
    return result;
end);

#############################################################################
##
#F NormCosetsDescriptionPari( F, norm )
##
BindGlobal( "NormCosetsDescriptionPari", function( F, norm )
    local input, result;

    if IsPrimeField(F) then return fail; fi;

    # initialize list of input strings with the defining polynomial
    input := PolynomialWithNameToStringList(IntegerDefiningPolynomial(F));

    # add norm information
    Add(input, "nrm = ");
    Add(input, String(norm));
    Add(input, "; \n");

    # execute PARI/GP
    result := ProcessPariGP(Concatenation(input), "norm.gp");

    # return result
    return rec(units := AL_PariElements(F, result[1]),
               creps := AL_PariElements(F, result[2]));
end);

#############################################################################
##
#F  PolynomialFactorsDescriptionPari, function( <F>, <coeffs> )
##
##  Factorizes the monic polynomial with coefficients <coeffs> (elements of
##  <F>, constant term first) over <F> using PARI/GP. Returns the coefficient
##  lists of the monic factors, in the same format.
##
BindGlobal( "PolynomialFactorsDescriptionPari", function( F, coeffs )
    local input, c, result, runtime;
                                                                               
    # initialize list of input strings with the defining polynomial
    input := PolynomialWithNameToStringList(IntegerDefiningPolynomial(F));

    # add the coefficients of the polynomial to be factorised, highest first
    input := Concatenation(input, CoefficientsToStringList("coeffs",
        AL_PariCoefficients(F, Reversed(coeffs))));
 
    # execute PARI/GP
    result := ProcessPariGP(Concatenation(input), "polyfactors.gp");

    # print runtime
    runtime := Remove(result);
    Info(InfoAlnuth, 1, "Runtime: ", runtime);

    # return result
    return List(result, fak -> AL_PariElements(F, Reversed(fak)));
end );

#############################################################################
##
#F  SplittingFieldDescriptionPari( <f> )
##
##  Returns a defining polynomial of the splitting field of the monic
##  integral polynomial <f>, in the same indeterminate, computed by
##  'nfsplitting'
##
BindGlobal( "SplittingFieldDescriptionPari", function( f )
    local exe, version, result;

    exe := AL_CurrentPariGpPath();
    if exe <> fail then
        version := "";
        Process( DirectoryCurrent(), exe, InputTextNone(),
                 OutputTextString( version, false ), [ "--version-short" ] );
        version := Chomp( version );
        if not CompareVersionNumbers( version, "2.9" ) then
            Error( "computing splitting fields needs PARI/GP 2.9 or higher, ",
                   "but ", exe, " is version ", version );
        fi;
    fi;

    result := ProcessPariGP( Concatenation( PolynomialWithNameToStringList( f ) ),
                             "splitting.gp" );

    # the name of the PARI error, such as "e_STACK"
    if IsString( result ) then
        Error( "PARI/GP failed to compute the splitting field (", result,
               "); if its stack overflowed (e_STACK), increase the user ",
               "preference PariStackSize" );
    fi;

    return UnivariatePolynomial( Rationals, result,
               IndeterminateNumberOfUnivariateRationalFunction( f ) );
end );

#############################################################################
##
##  The functions in AL_FUNCS take and return elements of the number field
##  <F>; each backend converts them to its own representation.
##
BindGlobal("PARI_AL_FUNCS", rec(
    MaximalOrderDescription := MaximalOrderDescriptionPari,
    UnitGroupDescription := UnitGroupDescriptionPari,
    ExponentsOfUnitsDescriptionWithRank := ExponentsOfUnitsDescriptionWithRankPari,
    ExponentsOfFractionalIdealDescription := ExponentsOfFractionalIdealDescriptionPari,
    NormCosetsDescription := NormCosetsDescriptionPari,
    PolynomialFactorsDescription := PolynomialFactorsDescriptionPari,
    SplittingFieldDescription := SplittingFieldDescriptionPari,
));

AL_FUNCS := PARI_AL_FUNCS;
