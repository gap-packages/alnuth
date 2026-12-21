#############################################################################
##
#W  linalg.gi       Alnuth - ALgebraic NUmber THeory           Bettina Eick
##
##  Rational linear algebra for matrix fields, copied from Polycyclic
##  (gap/matrix/) with the prefix AL_, so that Alnuth does not need
##  Polycyclic.
##

#############################################################################
##
#F  AL_SemiEchelonFactorBase( V, U )
##
BindGlobal( "AL_SemiEchelonFactorBase", function( V, U )
    local L1, L2;
    L1 := List( V, PositionNonZero );
    L2 := List( U, PositionNonZero );
    return V{Filtered( [1..Length(V)], i -> not L1[i] in L2 )};
end );

#############################################################################
##
#F  AL_NaturalHomomorphismBySemiEchelonBases( V, U )
##
BindGlobal( "AL_NaturalHomomorphismBySemiEchelonBases", function( V, U )
    local F, A;
    F := AL_SemiEchelonFactorBase( V, U );
    A := Concatenation( F, U );
    return rec( source := A, kernel := U, factor := F );
end );

#############################################################################
##
#F  AL_CoefficientsByNHSEB( v, hom )
##
BindGlobal( "AL_CoefficientsByNHSEB", function( v, hom )
    local df, dk, cf, ck, z, l, j;
    v  := ShallowCopy(v);
    df := List( hom.factor, PositionNonZero );
    dk := List( hom.kernel, PositionNonZero );
    cf := List( df, x -> 0 );
    ck := List( dk, x -> 0 );
    z := 0 * v;
    while v <> z do
        l := PositionNonZero(v);
        j := Position( df, l );
        if not IsBool( j ) then
            cf[j] := v[l];
            if hom.factor[j][l] <> 1 then cf[j] := cf[j]/hom.factor[j][l]; fi;
            AddRowVector( v, hom.factor[j], -cf[j] );
        else
            j := Position( dk, l );
            ck[j] := v[l];
            if hom.kernel[j][l] <> 1 then ck[j] := ck[j]/hom.kernel[j][l]; fi;
            AddRowVector( v, hom.kernel[j], -ck[j] );
        fi;
    od;
    return rec( coeff1 := cf, coeff2 := ck );
end );

#############################################################################
##
#F  AL_PreimageByNHSEB( base, hom )
##
BindGlobal( "AL_PreimageByNHSEB", function( base, hom )
    local new;
    new := List( base, x -> x * hom.factor );
    Append( new, hom.kernel );
    return new;
end );

#############################################################################
##
#F  AL_InducedActionFactorByNHSEB( mat, hom )
##
BindGlobal( "AL_InducedActionFactorByNHSEB", function( mat, hom )
    return List( hom.factor, x -> AL_CoefficientsByNHSEB( x*mat, hom ).coeff1 );
end );

#############################################################################
##
#F  AL_InducedActionSubspaceByNHSEB( mat, hom )
##
BindGlobal( "AL_InducedActionSubspaceByNHSEB", function( mat, hom )
    return List( hom.kernel, x -> AL_CoefficientsByNHSEB( x*mat, hom ).coeff2 );
end );

#############################################################################
##
#F  AL_AddVectorEchelonBase( base, vec )
##
BindGlobal( "AL_AddVectorEchelonBase", function( base, vec )
    local d, l, j, i;

    # reduce vec
    d := List( base, PositionNonZero );
    repeat
        l := PositionNonZero( vec );
        j := Position( d, l );
        if not IsBool( j ) then
            AddRowVector( vec, base[j], -vec[l] );
        fi;
    until IsBool( j );

    # if vec is completely reduced
    if l = Length(vec)+1 then return; fi;

    # norm vector
    MultVector( vec, vec[l]^-1 );

    # finally add vector to base
    base[Length(base)+1] := vec;
end );

#############################################################################
##
#F  AL_SpinnUpEchelonBase( base, vecs, gens, oper )
##
BindGlobal( "AL_SpinnUpEchelonBase", function( base, vecs, gens, oper )
    local todo, i, v, l;
    todo := ShallowCopy( vecs );
    i := 1;
    l := Length( base );
    while i <= Length( todo ) do
        v := todo[i];
        AL_AddVectorEchelonBase( base, v );
        if Length( base ) > l then
            Append( todo, List( gens, x -> oper( v, x ) ) );
            l := l + 1;
        fi;
        i := i + 1;
    od;
    TriangulizeMat( base );
    return base;
end );

#############################################################################
##
#F  AL_OnMatVector( vec, mat ) . . . . .operation by matrix on flat matrix
##
BindGlobal( "AL_OnMatVector", function( vec, mat )
    local new, d, i;
    d := Length( mat );
    new := List( mat, x -> 0 );
    for i in [1..d] do new[i] := vec{[(i-1)*d+1..i*d]} * mat; od;
    return Flat( new );
end );

#############################################################################
##
#F  AL_MatByVector( vec, d ) . . . . . . . . . . . reconstruct flat matrix
##
BindGlobal( "AL_MatByVector", function( vec, d )
    return List( [1..d], x -> vec{[(x-1)*d+1..x*d]} );
end );

#############################################################################
##
#F AL_AlgebraBase( mats )
##
BindGlobal( "AL_AlgebraBase", function( mats )
    local base, flat;
    if Length( mats ) = 0 then return []; fi;
    flat := List( mats, Flat );
    base := AL_SpinnUpEchelonBase( [], flat, mats, AL_OnMatVector);
    return List( base, x -> AL_MatByVector( x, Length(mats[1]) ) );
end );

#############################################################################
##
#F AL_PrimitiveAlgebraElement( mats, base )
##
BindGlobal( "AL_PrimitiveAlgebraElement", function( mats, base )
    local d, mat, f, c, b, l;

    # set up
    d := Length( base );

    # first try one of mats
    for mat in mats do
        f := MinimalPolynomial( Rationals, mat );
        if Degree( f ) = d then return rec( elem := mat, poly := f ); fi;
    od;

    # otherwise try random elements
    l := Sqrt( Length( base[1] ) );
    repeat
        c := List( [1..d], x -> Random( Integers ) );
        b := AL_MatByVector( c * base, l );
        f := MinimalPolynomial( Rationals, b );
        if Degree( f ) = d then return rec( elem := b, poly := f ); fi;
    until false;
end );

#############################################################################
##
#F AL_LatticeIntersection( base1, base2 )
##
BindGlobal( "AL_LatticeIntersection", function( base1, base2 )
    local n, l, m, id, zr, A, i, H, I, h;

    # set up and catch the trivial cases
    if Length( base1 ) = 0 or Length( base2 ) = 0 then return []; fi;
    n  := Length( base1[1] );
    l  := Length( base1 );
    m  := Length( base2 );
    id := IdentityMat( n );
    if base1 = id then return base2; fi;
    if base2 = id then return base1; fi;
    zr := List( [1..n], x -> 0 );

    # determine matrix
    A := List( [1..l+m], x -> [] );
    for i in [1..l] do
        A[i] := Concatenation( base1[i], base1[i] );
    od;
    for i in [1..m] do
        A[l+i] := Concatenation( base2[i], zr );
    od;

    # compute normal form
    H := NormalFormIntMat( A, 0 ).normal;

    # read off intersection
    I := [];
    for h in H do
        if h{[1..n]} = zr then
            Add( I, h{[n+1..2*n]} );
        fi;
    od;
    return I;
end );
