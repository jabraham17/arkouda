// chpl MyStream.chpl -M src --library --dynamic --no-builtin-runtime -suseProcedurePointers=true -o libMyStream --using-attribute-toolname arkouda  -M src/compat/ge-24 src/registry/RegistrationConfig.chpl -I/Users/jade/Development/arkouda/dep/hdf5-install/include -L/Users/jade/Development/arkouda/dep/hdf5-install/lib
// ARKOUDA_SKIP_CHECK_DEPS=1 ARKOUDA_CONFIG_FILE=UsedModules.cfg ARKOUDA_RUNTIME_CHECKS=1 make CHPL_USER_FLAGS='--no-builtin-runtime'
module MyStream {
  use List;
  use CTypes;

  // these two are required for POI
  use ServerConfig;
  use ServerDaemon;

  use MultiTypeSymbolTable;
  use MultiTypeSymEntry;
  use Message;






  export proc myStream(const in cmd: c_ptrConst(c_char), const in msgArgs: c_ptr(void), const in st: c_ptr(void), const in res: c_ptr(void)) {
    try {
      stream(string.createBorrowingBuffer(cmd),
            ((msgArgs: unmanaged MessageArgs?))!,
            ((st: unmanaged SymTab?))!,
            (res:c_ptr(MsgTuple)).deref());
    } catch e {
      (res:c_ptr(MsgTuple)).deref() = MsgTuple.error("Exception in add1Wrapper: " + e.message());
    }
  }



  
  proc stream(cmd: string, msgArgs: borrowed MessageArgs, st: borrowed SymTab, ref res: MsgTuple) throws {
    const ty = msgArgs["ty"].toScalar(string);
    if ty == "int" {
      const a = st[msgArgs["a"]]: borrowed SymEntry(int, 1);
      const b = st[msgArgs["b"]]: borrowed SymEntry(int, 1);
      const alpha = msgArgs["alpha"].toScalar(int);
      const result = a.a + b.a * alpha;
      res = st.insert(new shared SymEntry(result));
    } else if ty == "real" {
      const a = st[msgArgs["a"]]: borrowed SymEntry(real, 1);
      const b = st[msgArgs["b"]]: borrowed SymEntry(real, 1);
      const alpha = msgArgs["alpha"].toScalar(real);
      const result = a.a * b.a * alpha;
      res = st.insert(new shared SymEntry(result));
    } else {
      res = MsgTuple.error("Unsupported type in stream: " + ty);
    }
  }








}
