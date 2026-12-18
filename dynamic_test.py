import arkouda as ak

def add1(arr):
    rep_msg = ak.core.client.generic_msg(
        cmd="callFromBinary",
        args={"binaryPath": "./lib/libMyLib.dylib", "funcName": "add1Wrapper", "a": arr},
    )

    # rep_msg = ak.core.client.generic_msg(
    #     cmd="callFromBinaryBare",
    #     args={"binaryPath": "./lib/libMyLib.dylib", "funcName": "add1BareWrapper", "a": arr},
    # )

    # rep_msg = ak.core.client.generic_msg(
    #     cmd="callFromBinaryBare2",
    #     args={"binaryPath": "./lib/libMyLib.dylib", "funcName": "add1BareWrapper2", "a": arr},
    # )

    res = ak.numpy.pdarrayclass.create_pdarray(rep_msg)
    return res

def stream(a, b, alpha):
    if a.dtype == ak.float64:
        ty = "real"
    elif a.dtype == ak.int64:
        ty = "int"
    else:
        ty = "unsupported"
    rep_msg = ak.core.client.generic_msg(
        cmd="callFromBinary",
        args={"binaryPath": "./lib/libMyStream.dylib", "funcName": "myStream", "a": a, "b": b, "alpha": alpha, "ty": ty},
    )
    res = ak.numpy.pdarrayclass.create_pdarray(rep_msg)
    return res

ak.connect()
print()
try:
    arr = ak.randint(0, 10, 20)
    print(arr)
    res = add1(arr)
    print(res)
    res2 = add1(res)
    print(res2)
    res3 = res2 + 2
    print(res3)

    a = ak.randint(0, 10, 20)
    b = ak.randint(0, 10, 20)
    alpha = 2
    res = a + b * alpha
    print(res)
    res2 = stream(a, b, alpha)
    print(res2)


    a = ak.randint(0, 10, 20) * 0.1
    b = ak.randint(0, 10, 20) * 0.1
    alpha = 2.0
    res = a + b * alpha
    print(res)
    res2 = stream(a, b, alpha)
    print(res2)

finally:
    ak.disconnect()
