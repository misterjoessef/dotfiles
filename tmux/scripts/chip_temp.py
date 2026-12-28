#!/usr/bin/env python3
"""Print the hottest chip temperature of an Apple silicon Mac, e.g. "41°C".

Reads the Mac's own sensors through IOKit: no sudo, nothing to install.
Used by the status bar in tmux.conf, which passes the theme's yellow and red:
chip_temp.py YELLOW RED. Below WARM the text keeps the color set in tmux.conf.
"""
import ctypes as C
import sys

V = C.c_void_p
UTF8 = 0x08000100
TEMPERATURE = 15  # kIOHIDEventTypeTemperature

ICON = "󰔏"
WARM = 85  # °C, yellow from here
HOT = 95  # °C, solid red block from here

io = C.CDLL("/System/Library/Frameworks/IOKit.framework/IOKit")
cf = C.CDLL("/System/Library/Frameworks/CoreFoundation.framework/CoreFoundation")


def fn(lib, name, result, *args):
    f = getattr(lib, name)
    f.restype, f.argtypes = result, args
    return f


make_string = fn(cf, "CFStringCreateWithCString", V, V, C.c_char_p, C.c_uint32)
read_string = fn(cf, "CFStringGetCString", C.c_bool, V, C.c_char_p, C.c_long, C.c_uint32)
make_number = fn(cf, "CFNumberCreate", V, V, C.c_int, V)
make_dict = fn(cf, "CFDictionaryCreate", V, V, V, V, C.c_long, V, V)
count = fn(cf, "CFArrayGetCount", C.c_long, V)
item = fn(cf, "CFArrayGetValueAtIndex", V, V, C.c_long)
make_client = fn(io, "IOHIDEventSystemClientCreate", V, V)
set_matching = fn(io, "IOHIDEventSystemClientSetMatching", C.c_int, V, V)
copy_services = fn(io, "IOHIDEventSystemClientCopyServices", V, V)
copy_property = fn(io, "IOHIDServiceClientCopyProperty", V, V, V)
copy_event = fn(io, "IOHIDServiceClientCopyEvent", V, V, C.c_int64, C.c_int32, C.c_int64)
event_value = fn(io, "IOHIDEventGetFloatValue", C.c_double, V, C.c_int32)


def cfstr(text):
    return make_string(None, text.encode(), UTF8)


def cfint(value):
    return make_number(None, 3, C.byref(C.c_int(value)))


def chip_temperatures():
    # Apple's vendor page (0xff00), usage 5 = temperature sensors
    keys = (V * 2)(cfstr("PrimaryUsagePage"), cfstr("PrimaryUsage"))
    values = (V * 2)(cfint(0xFF00), cfint(5))
    key_calls = C.addressof(C.c_byte.in_dll(cf, "kCFTypeDictionaryKeyCallBacks"))
    value_calls = C.addressof(C.c_byte.in_dll(cf, "kCFTypeDictionaryValueCallBacks"))
    client = make_client(None)
    set_matching(client, make_dict(None, keys, values, 2, key_calls, value_calls))
    services = copy_services(client)
    product = cfstr("Product")
    for i in range(count(services) if services else 0):
        service = item(services, i)
        name = C.create_string_buffer(128)
        ref = copy_property(service, product)
        # "tdie" sensors sit on the chip; the others are the board and the disk
        if not ref or not read_string(ref, name, 128, UTF8) or b"tdie" not in name.value:
            continue
        event = copy_event(service, TEMPERATURE, 0, 0)
        if event:
            value = event_value(event, TEMPERATURE << 16)
            if 0 < value < 130:
                yield value


def styled(hottest, yellow, red):
    if hottest is None:
        return f"{ICON} n/a"
    text = f"{ICON} {hottest:.0f}°C"
    if hottest >= HOT:
        return f"#[fg={red}]#[reverse]#[bold] {text} #[noreverse]#[nobold]"
    if hottest >= WARM:
        return f"#[fg={yellow}]{text}"
    return text


yellow, red = sys.argv[1:3] if len(sys.argv) > 2 else ("yellow", "red")
hottest = max(chip_temperatures(), default=None)
sys.stdout.buffer.write(styled(hottest, yellow, red).encode() + b"\n")
