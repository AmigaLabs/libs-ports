-- Self-checking LuaJIT smoke test for AmigaOS 4 (PPC32 BE). Exit code 1 on failure.
local fails, n = 0, 0
local function check(name, cond, info)
  n = n + 1
  if cond then print("PASS "..name) else fails = fails + 1; print("FAIL "..name..(info and (" : "..tostring(info)) or "")) end
end
local function try(name, f)
  local ok, err = pcall(f)
  if not ok then fails = fails + 1; n = n + 1; print("FAIL "..name.." : "..tostring(err)) end
end

print(jit.version, jit.os, jit.arch)
check("arch ppc", jit.arch == "ppc", jit.arch)
check("jit on", jit.status() == true)

-- JIT vs interpreter must agree (hot loops force trace compilation + mprotect flips)
local function work(n) local s, x = 0, 1
  for i = 1, n do x = (x * 1103515245 + 12345) % 2147483648; s = s + (x % 7) + math.floor(i / 3) end
  return s end
try("jit==interp", function()
  jit.off(); local a = work(2000000); jit.on(); jit.flush()
  local b = work(2000000)
  check("jit==interp", a == b, a.." vs "..b) end)
try("many traces", function()
  local t = 0
  for k = 1, 200 do local f = load("local s=0 for i=1,300 do s=s+i*"..k.." end return s"); t = t + f() end
  check("many traces", t == 200*201/2*45150) end)

-- math / strings / tables
check("math", math.abs(math.sin(1) - 0.8414709848079) < 1e-12 and math.sqrt(2)^2 - 2 < 1e-12)
check("log2", math.log(8, 2) == 3 or math.abs(math.log(8,2)-3) < 1e-12)
check("string", ("Hello"):upper() == "HELLO" and #("x"):rep(100000) == 100000)
check("format", string.format("%5.2f|%d|%s|%x", 3.14159, 42, "a", 255) == " 3.14|42|a|ff")
local t = {} for i = 1, 100000 do t[i] = i end
check("table", #t == 100000 and select("#", unpack(t, 1, 200)) == 200)
check("sort", (function() local r = {} for i=1,1000 do r[i]=(i*7919)%1009 end table.sort(r) for i=2,#r do if r[i-1]>r[i] then return false end end return true end)())
check("gc", (function() for i=1,200 do local s = ("y"):rep(50000) end collectgarbage(); return collectgarbage("count") < 20000 end)())
check("pcall/error", select(2, pcall(error, "boom")) == "boom")
check("coroutine", coroutine.wrap(function() coroutine.yield(5) end)() == 5)

-- bit ops / endianness
local bit = require("bit")
check("bit", bit.band(0xff00, 0x0ff0) == 0x0f00 and bit.bswap(0x01020304) == 0x04030201 and bit.tobit(0xffffffff) == -1)
try("ffi", function()
  local ffi = require("ffi")
  local u = ffi.new("uint32_t[1]", 0x01020304)
  local b = ffi.cast("uint8_t*", u)
  check("ffi big-endian", b[0] == 1 and b[3] == 4, b[0])
  check("ffi sizeof", ffi.sizeof("void*") == 4 and ffi.sizeof("long") == 4)
  local d = ffi.new("double[1]", 1.5)
  check("ffi double", d[0] == 1.5)
end)

-- IO / os / random
try("io", function()
  local name = os.tmpname()
  check("tmpname", type(name) == "string" and #name > 0, name)
  local f = assert(io.open(name, "wb")); f:write("ok\n", string.char(0,1,2)); f:close()
  local g = assert(io.open(name, "rb")); local d = g:read("*a"); g:close()
  check("io roundtrip", d == "ok\n\0\1\2", #d)
  os.remove(name)
end)
check("random", (function() math.randomseed(os.time()); local a = math.random(1e9); local b = math.random(1e9); return a ~= b end)())
check("os.time", os.time() > 1.6e9)

print(("%d checks, %d failed"):format(n, fails))
os.exit(fails == 0 and 0 or 1)
