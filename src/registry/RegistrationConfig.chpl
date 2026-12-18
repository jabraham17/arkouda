// ./doc-support.chpl is used instead when generating docs for this module
module RegistrationConfig {

use BigInteger;

param registrationConfigSpec = """
{
  "parameter_classes": {
    "array": {
      "nd": [
        1
      ],
      "dtype": [
        "int",
        "uint",
        "uint(8)",
        "real",
        "bool",
        "bigint"
      ]
    },
    "SparseSymEntry": {
      "etype": [
        "int",
        "real"
      ],
      "dimensions": [
        2
      ],
      "matLayout": {
        "__enum__": "SparseMatrix.Layout",
        "__variants__": [
          "CSR",
          "CSC"
        ]
      }
    },
    "binop": {
      "dtype": [
        "int",
        "uint",
        "real",
        "bool",
        "bigint"
      ]
    },
    "scalar": {
      "dtype": [
        "int",
        "uint",
        "uint(8)",
        "real",
        "bool",
        "bigint"
      ]
    }
  }
}
""";

param arrayDimensionsStr = '1';
type arrayDimensionsTy = (1*nothing,);
type arrayElementsTy   = (int, uint, uint(8), real, bool, bigint,);

}  // module RegistrationConfig

