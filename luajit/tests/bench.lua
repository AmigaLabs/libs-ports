-- Each bench runs interpreted (jit.off) and JIT; prints times and speedup.
local function fib(n) if n < 2 then return n end return fib(n-1) + fib(n-2) end
local B = {
  fib   = function() return fib(30) end,
  loop  = function() local s=0 for i=1,3e7 do s=s+i%7 end return s end,
  float = function() local s=0.0 for i=1,1e7 do s=s+math.sin(i)*0.5 end return s end,
  sieve = function() local n,c=2e6,0 local p={} for i=2,n do p[i]=true end
          for i=2,n do if p[i] then c=c+1 for j=i*2,n,i do p[j]=false end end end return c end,
  str   = function() local t={} for i=1,2e5 do t[#t+1]=tostring(i)..":" end return #table.concat(t) end,
}
local names = {"fib","loop","float","sieve","str"}
for _, k in ipairs(names) do
  local f = B[k]
  jit.off(); jit.flush(); local t0=os.clock(); local r1=f(); local ti=os.clock()-t0
  jit.on();  jit.flush(); t0=os.clock(); local r2=f(); local tj=os.clock()-t0
  print(("%-6s interp %6.2fs  jit %6.2fs  x%.1f  %s"):format(k, ti, tj, ti/tj, r1==r2 and "ok" or "MISMATCH"))
end
