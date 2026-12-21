gap> START_TEST("matfield.tst");

# a non-semisimple matrix: the natural module has a non-trivial radical
gap> FieldByMatrices( [ [ [ 1, 1 ], [ 0, 1 ] ] ] );
Matrices do not generate a field.
The natural module Q^2 is not homogeneous.
fail

# a semisimple matrix whose minimal polynomial is reducible
gap> FieldByMatrices( [ [ [ 1, 0 ], [ 0, 2 ] ] ] );
Matrices do not generate a field.
The natural module Q^2 is not homogeneous.
fail

# Q(sqrt(2)) by a basis, and by a set of matrices too small to be one
gap> m := [ [ 0, 1 ], [ 2, 0 ] ];;
gap> FieldByMatrixBasis( [ IdentityMat( 2 ), m ] );
<rational matrix field of degree 2>
gap> FieldByMatrixBasis( [ m ] );
dimension of generated field is greater than vector space dimension
fail

#
gap> STOP_TEST("matfield.tst");
