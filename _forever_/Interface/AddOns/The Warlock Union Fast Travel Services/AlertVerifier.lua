-- ECDSA P-256 / SHA-256 verification (FIPS 186-5, SEC 1).
-- Fixed release public point. Only the offline Windows tool can sign.
local _,A=...
local public="5b49d5dfa559f16b9f6d0563a42265779c08d6ce6a7c455415bc781c40876210ba9a49e77079b4221c4fd429405e073d2e64897dcd774027b3fb3967b3aacb9f"
local unpack=unpack or table.unpack
local B=65536.0
local function zero() local t={} for i=1,16 do t[i]=0.0 end return t end
local function number(hex)
    local out=zero()
    for i=1,16 do out[i]=tonumber(hex:sub(65-4*i,68-4*i),16) or 0 end
    return out
end
local one=zero(); one[1]=1
local function cmp(a,b)
    for i=16,1,-1 do if a[i]~=b[i] then return a[i]>b[i] and 1 or -1 end end
    return 0
end
local function subtract(a,b)
    local r,borrow={},0
    for i=1,16 do local n=a[i]-b[i]-borrow; r[i]=n%B; borrow=n<0 and 1 or 0 end
    return r
end
local function add(m,a,b)
    local r,carry={},0
    for i=1,16 do local n=a[i]+b[i]+carry; r[i]=n%B; carry=math.floor(n/B) end
    if carry>0 or cmp(r,m)>=0 then return subtract(r,m) end
    return r
end
local function sub(m,a,b)
    if cmp(a,b)>=0 then return subtract(a,b) end
    return subtract(m,subtract(b,a))
end
local function modulus(hex)
    local m=number(hex); local inv=1.0
    for _=1,4 do inv=(inv*(2-(m[1]*inv)%B))%B end
    m.neg=(-inv)%B; m.r2=one
    for _=1,512 do m.r2=add(m,m.r2,m.r2) end
    return m
end
local function multiply(m,a,b)
    local t={}; for i=1,34 do t[i]=0.0 end
    for i=1,16 do
        local carry=0.0
        for j=1,16 do local k=i+j-1; local v=t[k]+a[j]*1.0*b[i]+carry; t[k]=v%B; carry=math.floor(v/B) end
        t[i+16]=carry
    end
    for i=1,16 do
        local factor=t[i]*m.neg%B; local carry=0.0
        for j=1,16 do local k=i+j-1; local v=t[k]+factor*m[j]+carry; t[k]=v%B; carry=math.floor(v/B) end
        local k=i+16
        while carry>0 do local v=t[k]+carry; t[k]=v%B; carry=math.floor(v/B); k=k+1 end
    end
    local r={}; for i=1,16 do r[i]=t[i+16] end
    if t[33]>0 or cmp(r,m)>=0 then return subtract(r,m) end
    return r
end
local function mont(m,a) return multiply(m,a,m.r2) end
local function inverse(m,a)
    local two=zero(); two[1]=2; local exp=subtract(m,two); local r=mont(m,one)
    for i=16,1,-1 do for j=15,0,-1 do
        r=multiply(m,r,r)
        if math.floor(exp[i]/2^j)%2==1 then r=multiply(m,r,a) end
    end end
    return r
end
local field=modulus("ffffffff00000001000000000000000000000000ffffffffffffffffffffffff")
local order=modulus("ffffffff00000000ffffffffffffffffbce6faada7179e84f3b9cac2fc632551")
local function plus(a,b) return add(field,a,b) end
local function minus(a,b) return sub(field,a,b) end
local function mul(a,b) return multiply(field,a,b) end
local function twice(a) return plus(a,a) end
local function eight(a) return twice(twice(twice(a))) end
local function affine(x,y) return {mont(field,number(x)),mont(field,number(y)),mont(field,one)} end
local G=affine("6b17d1f2e12c4247f8bce6e563a440f277037d812deb33a0f4a13945d898c296",
               "4fe342e2fe1a7f9b8ee7eb4a7c0f9e162bce33576b315ececbb6406837bf51f5")
local Q=affine(public:sub(1,64),public:sub(65))
local Z=zero()
local function double(point)
    if not point or cmp(point[2],Z)==0 then return end
    local x,y,z=unpack(point)
    local delta,gamma=mul(z,z),mul(y,y); local beta=mul(x,gamma)
    local a=mul(minus(x,delta),plus(x,delta)); a=plus(twice(a),a)
    local nx=minus(mul(a,a),eight(beta))
    return {nx,minus(mul(a,minus(twice(twice(beta)),nx)),eight(mul(gamma,gamma))),twice(mul(y,z))}
end
local function mixed(point,q)
    if not point then return q end
    local x,y,z=unpack(point); local zz=mul(z,z)
    local h=minus(mul(q[1],zz),x); local dy=minus(mul(q[2],mul(z,zz)),y)
    if cmp(h,Z)==0 then if cmp(dy,Z)==0 then return double(point) end; return end
    local hh=mul(h,h); local hhh=mul(h,hh); local v=mul(x,hh)
    local nx=minus(minus(mul(dy,dy),hhh),twice(v))
    return {nx,minus(mul(dy,minus(v,nx)),mul(y,hhh)),mul(z,h)}
end
local alphabet="ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
local digits={}; for i=1,64 do digits[alphabet:sub(i,i)]=i-1 end
local function signatureHex(s)
    if type(s)~="string" or #s~=88 or s:sub(-2)~="==" then return end
    local out={}; local v,n=0,0
    for i=1,86 do local d=digits[s:sub(i,i)]; if not d then return end
        v=v*64+d; n=n+6
        if n>=8 then n=n-8; out[#out+1]=string.format("%02x",math.floor(v/2^n)); v=v%2^n end
    end
    if v==0 then return table.concat(out) end
end
function A.VerifyDeveloperAlert(message,signature)
    local hex=signatureHex(signature); if not hex then return false end
    local r,s=number(hex:sub(1,64)),number(hex:sub(65))
    if cmp(r,Z)<=0 or cmp(s,Z)<=0 or cmp(r,order)>=0 or cmp(s,order)>=0 then return false end
    local h=number(A.Hash(message)); if cmp(h,order)>=0 then h=subtract(h,order) end
    local w=inverse(order,mont(order,s))
    local u,v=multiply(order,h,w),multiply(order,r,w)
    local point
    for i=16,1,-1 do for j=15,0,-1 do
        point=double(point)
        if math.floor(u[i]/2^j)%2==1 then point=mixed(point,G) end
        if math.floor(v[i]/2^j)%2==1 then point=mixed(point,Q) end
    end end
    if not point then return false end
    local iz=inverse(field,point[3]); local x=multiply(field,mul(point[1],mul(iz,iz)),one)
    if cmp(x,order)>=0 then x=subtract(x,order) end
    return cmp(x,r)==0
end
