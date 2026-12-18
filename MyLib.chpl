// chpl MyLib.chpl -M src --library --dynamic --no-builtin-runtime -suseProcedurePointers=true -o libMyLib --using-attribute-toolname arkouda  -M src/compat/ge-24 src/registry/RegistrationConfig.chpl -I/Users/jade/Development/arkouda/dep/hdf5-install/include -L/Users/jade/Development/arkouda/dep/hdf5-install/lib
// ARKOUDA_SKIP_CHECK_DEPS=1 ARKOUDA_CONFIG_FILE=UsedModules.cfg ARKOUDA_RUNTIME_CHECKS=1 make CHPL_USER_FLAGS='--no-builtin-runtime'
module MyLib {
  use List;
  use CTypes;

  // these two are required for POI
  use ServerConfig;
  use ServerDaemon;

  use MultiTypeSymbolTable;
  use MultiTypeSymEntry;
  use Message;






  export proc add1Wrapper(const in cmd: c_ptrConst(c_char), const in msgArgs: c_ptr(void), const in st: c_ptr(void), const in res: c_ptr(void)) {
    try {
      add1(string.createBorrowingBuffer(cmd),
            ((msgArgs: unmanaged MessageArgs?))!,
            ((st: unmanaged SymTab?))!,
            (res:c_ptr(MsgTuple)).deref());
    } catch e {
      (res:c_ptr(MsgTuple)).deref() = MsgTuple.error("Exception in add1Wrapper: " + e.message());
    }
  }



  
  proc add1(cmd: string, msgArgs: borrowed MessageArgs, st: borrowed SymTab, ref res: MsgTuple) throws {
    const a = st[msgArgs["a"]]: borrowed SymEntry(int, 1);
    const result = a.a + 1;
    res = st.insert(new shared SymEntry(result));
  }






  record ArrayWrapper {
    var d: domain(1);
    var a: [d] int;
  }

  export proc add1BareWrapper(const in aWrapped: c_ptr(void), const in b: c_ptr(void)) {
    try {
      var a = (aWrapped: c_ptr(ArrayWrapper)).deref();
      var res = new ArrayWrapper(a.d, add1Bare(a.a));
      (b: c_ptr(ArrayWrapper)).deref() = res;
    } catch e {
      halt("error in add1BareWrapper");
    }
  }
  proc add1Bare(a: [] int) throws {
    return a + 2;
  }






  // use ExternalArray;
  // export proc add1BareWrapper2(const in aWrapped: chpl_opaque_array, const in size: uint(64)): chpl_opaque_array {
  //   try {
  //     // writeln("in add1BareWrapper2");
  //     var dom = makeDistDom({0..#size});
  //     type arrType = [dom] int;
  //     // writeln("arrType: ", arrType:string);
  //     var a = makeArrayFromOpaque(aWrapped, __primitive("static field type", arrType, "_instance"));
  //     // writeln("attempt to make array: ", a.type:string);
  //     // writeln("i got the array!:", a);
  //     var resArr = add1Bare(a);
  //     // writeln("result array: ", resArr);

  //     return convertToExternalArray(resArr);
  //   } catch e {
  //     halt("error in add1BareWrapper2");
  //   }
  // }
}
