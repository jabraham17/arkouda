

module DynamicMsg {

  use DynamicLoading;
  use CommandMap;
  use CTypes;

  use MultiTypeSymbolTable;
  use MultiTypeSymEntry;
  use ServerErrorStrings;
  use ServerErrors;
  use Message;

  use ExternalArray;
  use CTypes;
  // require "array_wrappers.h";
  // use array_wrappers_enum;
  // extern record ArkoudaArrayWrapper {
  //   var arr: chpl_opaque_array;
  //   var elem_type: ArkoudaArrayElementType;
  //   var rank: int(64);
  //   var shape: c_ptr(int(64));
  // }



  proc callFromBinary(cmd: string, msgArgs: borrowed MessageArgs, st: borrowed SymTab): MsgTuple throws {
    var binaryPath = msgArgs["binaryPath"].toScalar(string);
    var funcName = msgArgs["funcName"].toScalar(string);

    var res: MsgTuple;

    var b = binary.load(binaryPath);
    var sym = b.retrieve(funcName, proc(cmd: c_ptrConst(c_char), msgArgs: c_ptr(void), st: c_ptr(void), res: c_ptr(void)));
    sym(cmd.c_str(), c_ptrTo(msgArgs), c_ptrTo(st), c_ptrTo(res));
    return res;
  }
  import Reflection;
  registerFunction('callFromBinary', callFromBinary, Reflection.getModuleName());








  // record ArrayWrapper {
  //   var d: domain(1);
  //   var a: [d] int;
  //   proc init(d: domain(1), a: [d] int) {
  //     this.d = d;
  //     this.a = a;
  //   }
  //   proc init(d: domain(1)) {
  //     this.d = d;
  //   }
  // }
  // proc callFromBinaryBare(cmd: string, msgArgs: borrowed MessageArgs, st: borrowed SymTab): MsgTuple throws {
  //   var binaryPath = msgArgs["binaryPath"].toScalar(string);
  //   var funcName = msgArgs["funcName"].toScalar(string);

  //   var b = binary.load(binaryPath);
  //   var sym = b.retrieve(funcName, proc(a: c_ptr(void), res: c_ptr(void)));
  //   var a = st[msgArgs["a"]] : borrowed SymEntry(int, 1);
  //   var res = new ArrayWrapper({1..0});
  //   var aWrapped = new ArrayWrapper(a.a.domain, a.a);
  //   sym(c_ptrTo(aWrapped), c_ptrTo(res));
  //   return st.insert(new shared SymEntry(res.a));
  // }
  // import Reflection;
  // registerFunction('callFromBinaryBare', callFromBinaryBare, Reflection.getModuleName());






  // proc callFromBinaryBare2(cmd: string, msgArgs: borrowed MessageArgs, st: borrowed SymTab): MsgTuple throws {
  //   use ExternalArray;
  //   var binaryPath = msgArgs["binaryPath"].toScalar(string);
  //   var funcName = msgArgs["funcName"].toScalar(string);

  //   var b = binary.load(binaryPath);
  //   var sym = b.retrieve(funcName, proc(a: chpl_opaque_array, size: uint(64)): chpl_opaque_array);
  //   var a = st[msgArgs["a"]] : borrowed SymEntry(int, 1);
  //   var resWrapped = sym(convertToExternalArray(a.a), a.a.size);
  //   // writeln("result opaque array: ", resWrapped.type:string);
  //   var res = makeArrayFromOpaque(resWrapped, a.a._value.type);
  //   // writeln("result array: ", res.type:string);
  //   // writeln("result array contents: ", res);
  //   return st.insert(new shared SymEntry(res));
  // }
  // import Reflection;
  // registerFunction('callFromBinaryBare2', callFromBinaryBare2, Reflection.getModuleName());
}
