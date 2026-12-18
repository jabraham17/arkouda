module CommandMap {
  use Message;
  use MultiTypeSymbolTable;
  // use MultiTypeSymEntry;
  import ServerDaemon;

  use JSON;
  use IO;
  use IOUtils;
  use Map;

  /**
   * This is a dummy function to get the signature of the Arkouda
   * server FCF. Ideally, the `func()` function would be able to
   * construct the FCF type, but there is no way to generate a
   * FCF that throws using `func()` today.
   */
  proc akMsgSign(cmd: string, msgArgs: borrowed MessageArgs, st: borrowed SymTab): MsgTuple throws {
    return MsgTuple.success("");
  }
  private var f = akMsgSign;

  // use CTypes;
  // extern proc akMsgSignExtern(cmd: c_ptrConst(c_char), msgArgs: c_ptr(void), st: c_ptr(void), res: c_ptr(void));
  // private var fExtern = akMsgSignExtern;

  var commandMap: map(string, f.type);        // cmd-name => function
  var moduleMap: map(string, (string, int));  // cmd-name => (module-name, line number)
  // var externCommandMap: map(string,fExtern.type);
  use Set;
  var usedModules: set(string);
  const requiredModules = new set(string, ["GenSymIO", "MsgProcessing"]);

  /**
   * Register command->function in the CommandMap
   * This binds a server command to its corresponding function matching the standard
   * function signature & MsgTuple return type
   */
  proc registerFunction(cmd: string, fcf: f.type, modName: string = "", line: int = -1) {
    if commandMap.contains(cmd) {
      writef("Warning: Command '%s' already registered. Ignoring registration from [%s:%d]", cmd, modName, line);
    } else {
      commandMap.add(cmd, fcf);

      if modName != "" then
        moduleMap.add(cmd, (modName, line));
    }
  }
  // proc registerFunction(cmd: string, fcf, modName: string = "", line: int = -1) {
  //   if externCommandMap.contains(cmd) {
  //     writef("Warning: Command '%s' already registered. Ignoring registration from [%s:%d]", cmd, modName, line);
  //   } else {
  //     externCommandMap.add(cmd, fcf);

  //     if modName != "" then
  //       moduleMap.add(cmd, (modName, line));
  //   }
  // }

  /* Support for asynchronous checkpointing. */
  proc emptyStartAsyncCheckpointDaemon(sd: borrowed ServerDaemon.DefaultServerDaemon) {
    // return false;
    // TODO: prevent pruning of DefaultServerDaemon
    // BUG: we should not prune types referenced in functions!!!
    return sd.serverToken == "" && sd.serverToken != "";
  }
  var funStartAsyncCheckpointDaemon = emptyStartAsyncCheckpointDaemon;

  proc writeUsedModulesJson(ref mods: set(string)) {
    const cfgFile = try! open("UsedModules.json", ioMode.cw),
          w = try! cfgFile.writer(locking=false, serializer = new jsonSerializer());

    try! w.write(mods);
  }

  proc writeUsedModules(fmt: string = "cfg") {
    select fmt {
      when "json" do writeUsedModulesJson(usedModules);
      when "cfg" do writeUsedModulesCfg();
      otherwise {
        writeln("Unrecognized format for used-modules file: '%s'");
        writeln("Use '--usedModulesFmt=\"json\"' or '--usedModulesFmt=\"cfg\"'");
        writeln("Defaulting to json...");
        writeUsedModulesJson(usedModules);
      }
    }
  }

  private proc writeUsedModulesCfg() {
    use IO;
    var newCfgFile = try! open("UsedModules.cfg", ioMode.cw);
    var chnl = try! newCfgFile.writer(locking=false);
    for mod in usedModules do
      try! chnl.write(mod + '\n');
  }

  /**
   * Dump the combined contents of the command maps as a single json encoded string
   */
  proc dumpCommandMap(): string throws {
    return formatJson(commandMap);
  }

  proc executeCommand(cmd: string, msgArgs, st): MsgTuple throws {
    if commandMap.contains(cmd) {
      if moduleMap.contains(cmd) {
        var m = moduleMap[cmd][0];
        if !requiredModules.contains(m) then usedModules.add(m);
      }
      return commandMap[cmd](cmd, msgArgs, st);
    }
    //  else if externCommandMap.contains(cmd) {
    //   if moduleMap.contains(cmd) {
    //     var m = moduleMap[cmd][0];
    //     if !requiredModules.contains(m) then usedModules.add(m);
    //   }
    //   var res: MsgTuple;
    //   externCommandMap[cmd](cmd.c_str(), c_ptrTo(msgArgs), c_ptrTo(st), c_ptrTo(res));
    //   return res;
    // } 
    else {
      return MsgTuple.error("Unrecognized command: %s".format(cmd));
    }
  }
}
