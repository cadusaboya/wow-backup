local _,A=...
-- SHA-256 primitive used by provider-issued HMAC handoff tickets.
local MOD=4294967296
local native=bit or bit32
local function binary(a,b,xor)
    local n,p=0.0,1.0
    for _=1,32 do local x,y=a%2,b%2; if (xor and x~=y) or (not xor and x==1 and y==1) then n=n+p end; a=math.floor(a/2); b=math.floor(b/2); p=p*2 end
    return n
end
local function band(a,b) if native then return native.band(a,b)%MOD end; return binary(a,b,false) end
local function bxor(a,b) if native then return native.bxor(a,b)%MOD end; return binary(a,b,true) end
local function xor3(a,b,c) return bxor(bxor(a,b),c) end
local function shr(a,n) return math.floor(a/2^n) end
local function rot(a,n) return (shr(a,n)+(a%2^n)*2^(32-n))%MOD end
local K={1116352408,1899447441,3049323471,3921009573,961987163,1508970993,2453635748,2870763221,3624381080,310598401,607225278,1426881987,1925078388,2162078206,2614888103,3248222580,3835390401,4022224774,264347078,604807628,770255983,1249150122,1555081692,1996064986,2554220882,2821834349,2952996808,3210313671,3336571891,3584528711,113926993,338241895,666307205,773529912,1294757372,1396182291,1695183700,1986661051,2177026350,2456956037,2730485921,2820302411,3259730800,3345764771,3516065817,3600352804,4094571909,275423344,430227734,506948616,659060556,883997877,958139571,1322822218,1537002063,1747873779,1955562222,2024104815,2227730452,2361852424,2428436474,2756734187,3204031479,3329325298}
local function word(n) return string.char(shr(n,24)%256,shr(n,16)%256,shr(n,8)%256,n%256) end
function A.Hash(s)
    local len=#s*8; s=s..string.char(128)..string.rep(string.char(0),(55-#s)%64)..word(math.floor(len/MOD))..word(len%MOD)
    local h={1779033703,3144134277,1013904242,2773480762,1359893119,2600822924,528734635,1541459225}
    for start=1,#s,64 do
        local w={}
        for j=0,15 do local a,b,c,d=s:byte(start+j*4,start+j*4+3); w[j+1]=a*16777216.0+b*65536.0+c*256.0+d end
        for j=17,64 do local x,y=w[j-15],w[j-2]; w[j]=(w[j-16]+xor3(rot(x,7),rot(x,18),shr(x,3))+w[j-7]+xor3(rot(y,17),rot(y,19),shr(y,10)))%MOD end
        local a,b,c,d,e,f,g,k=h[1],h[2],h[3],h[4],h[5],h[6],h[7],h[8]
        for j=1,64 do
            local t1=(k+xor3(rot(e,6),rot(e,11),rot(e,25))+bxor(band(e,f),band(MOD-1-e,g))+K[j]+w[j])%MOD
            local t2=(xor3(rot(a,2),rot(a,13),rot(a,22))+xor3(band(a,b),band(a,c),band(b,c)))%MOD
            k,g,f,e,d,c,b,a=g,f,e,(d+t1)%MOD,c,b,a,(t1+t2)%MOD
        end
        local v={a,b,c,d,e,f,g,k}; for j=1,8 do h[j]=(h[j]+v[j])%MOD end
    end
    local out={}; for j=1,8 do out[j]=(word(h[j]):gsub('.',function(c) return string.format('%02x',c:byte()) end)) end
    return table.concat(out)
end
