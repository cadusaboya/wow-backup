local _, A = ...
local P = { prefix="TWUFTS1", version="4", maxBytes=240, confirmedTimeout=900 }
-- A BUY with this token prefix requests changes for the customer's desk lease.
P.liveBookPrefix="b-l-"
P.bookLease=300
A.UnionProtocol = P
local I = A.ForeverIdentity
function P.Integer(n, lo, hi) return I.Readable(n) and type(n)=="number" and n==n and n>=lo and n<=hi and n==math.floor(n) end
function P.UInt(s, hi)
    if type(s)~="string" or #s>13 or not s:match("^%d+$") or (#s>1 and s:sub(1,1)=="0") then return nil end
    local n=tonumber(s); if P.Integer(n,0,hi) then return n end
end
function P.ID(s) return type(s)=="string" and #s>0 and #s<=32 and s:match("^[%w%-]+$")~=nil end
local function num(max, min) return function(s) local n=P.UInt(s,max); return n~=nil and n>=(min or 0) end end
local function one(s) return s=="0" or s=="1" end
function P.NoteText(s) return type(s)=="string" and #s<=120 and s:find("%S")~=nil and not s:find("[|~%c]") end
function P.BlacklistReason(s) return s=="non-payment" or s=="shorted payment" or s=="abusive or toxic behavior" or s=="an unspecified reason" end
local function phase(s) return s=="confirmed" or s=="expired" or s=="summoned" or s=="paid" or s=="cancelled" or s=="blacklisted" end
local function listingState(s) return s=="active" or s=="available" or s=="offline" end
local function serviceState(s) return listingState(s) or s=="delist" end
local function class(s) return #s<=16 and s:match("^[A-Z]+$")~=nil end
local function method(s) return s=="N" or s=="T" or s=="V" end
local id, name, rev, price = P.ID, I.Name, num(9000000000000), num(999999900)
local function clicker(s) return s=="0" or name(s) end
local function version(s) return #s<=24 and s:match("^%d+%.%d+%.%d+$")~=nil end
local function updateMode(s) return s=="clear" or s=="advisory" or s=="critical" end
local schemas = {
    RECEIPT_GET={id}, BUY={id,id}, NO_BOOK={id,rev}, CHECK={id,rev,rev}, PROBE={id}, RELEASE={id},
    READY={id,id,function(s) return s=="0" or name(s) end,function(s) return s=="0" or name(s) end},
    PAGE={id,id,id,num(512,1),num(512,1),function(s) return #s<=200 end,function(s) return s=="0" or name(s) end,function(s) return s=="0" or name(s) end},
    HELLO={id,num(20000),rev,rev}, HELLO_GET={}, FETCH={id}, ORIGIN={id,num(256,1),num(256,1),function(s) return #s<=200 end},
    ALERT={rev,num(8,1),num(8,1),function(s) return #s<=200 end},
    INVITE_FOR={id,name}, TRADE_COUNT={name,rev},
    CHANNEL_REPORT={rev,one,name,num(4102444800),id}, CHANNEL_ACK={rev},
    PRODUCT={function(s) return s=="M" or s=="S" end},
    RR={id,one,id,num(1000000),num(1000000),num(1000)},
    PASS_O={id,id,name,name,num(99999,1),num(10000),num(10000),price,num(4102444800),num(4102444800),function(s) return s:match("^R?[012]$")~=nil end},
    PASS_GET={id}, PASS_A={id}, PASS_C={id,num(4102444800)}, PASS_D={id}, PASS_N={id}, PASS_SEEN={id},
    PASS_ROUTE={id,id,name,num(99999,1),num(10000),num(10000),price,num(4102444800)},
    CAT={id,id,function(s) return P.CatalogRows(s)~=nil end},
    INVOICE={id,name,name,price,num(4102444800),one,rev,name},
    ACTIVITY={name,num(4102444800),function(s) return #s==60 and not s:find("[^0AV]") end,name},
    CUSTOMER3={name,id,name,num(4102444800),one,function(s) return s=="C" or s=="F" or s=="L" or s=="U" end,one},
    FIRST={id,one}, CUSTOMER={name,id,name,num(4102444800),one}, CUSTOMER_QUERY={id,name},
    NOTICE={function(s) return #s<=160 and s:find("%S")~=nil end,rev,num(4102444800),name},
    BAN={name,one,rev}, UPDATE={updateMode,version,rev},
    DESK_UPDATE={function(s) return s=="TWUS" or s=="TWUMS" end,updateMode,version,rev,name},
    SILENCE={name,one,rev,name}, MUTE_POLL={id}, CLEAR={id,name,rev,name}, BYE={id},
    WELCOME={name,id,rev,name},
    CAST={id,name,name,num(4102444800),rev,name},
    JOIN={id,name,name,num(4102444800),rev,name},
    RESET_CUSTOMER={name,num(4102444800),rev,name},
    RESET_PEER={name,num(4102444800),rev,name},
    PROMPT={id,name,name,num(4102444800)},
    AUTO_REQ={id,name,name,rev,price,function(s) return s=="C" or s=="W" end,num(4102444800)},
    AUTO_GRANT={id,name,name,num(4102444800)}, AUTO_DROP={id,name,name},
    SETTING={function(s) return s=="location" or s=="thanks" or s=="autoinvite" or s=="tips" or s=="firstcustomer" or s=="chatstart" or s=="chatinvite" or s=="chatdelays" or s=="advertiseat" or s=="fastpaid" or s=="nonpayer" or s=="clicker3" or s=="clicker4" end,name,rev,name,num(10,1),num(10,1),function(s) return #s<=112 and #s%2==0 and not s:find("[^0-9a-f]") end},
    ANNOUNCE={name,rev,name,num(10,1),num(10,1),function(s) return #s<=112 and #s%2==0 and not s:find("[^0-9a-f]") end},
    ARCHIVE={id,name,name,num(99999,1),num(10000),num(10000),price,rev,function(s) return s=="requested" or s=="offered" or s=="cancelled" or s=="declined" or s=="lost" or s=="expired" end,id,num(4102444800),rev,name},
    TIPS={name,one,rev,name},
    POLL={id}, BEGIN={id,id}, LIST={id,id,name,num(99999,1),num(10000),num(10000),price,rev,listingState,num(4102444800)}, END={id,id,num(64)},
    ABORT={id},
    REQ={id,name,rev,price,listingState}, OFFER={id,name,price,id}, YES={id,id}, ACK={id,id}, NO={id}, LOSE={id},
    CANCEL={id}, EXPIRE={id}, SEEN={id}, ARRIVE={id}, DONE={id}, PAID={id,price,num(4102444800)},
    RECEIPT={id,name,num(99999,1),num(10000),num(10000),price,num(4102444800),price,num(4102444800)},
    BLOCKINFO={name,id,one,num(4102444800),P.BlacklistReason}, DENY={id,name,id,P.BlacklistReason,num(4102444800)},
    BWHY={id,P.BlacklistReason},
    BLOCK={name,id,one,num(4102444800)}, UNLIST={id,name,rev},
    SYNC={id}, POS={name,num(99999,1),num(10000),num(10000),price,rev,name,price},
    JOB={id,name,name,num(99999,1),num(10000),num(10000),price,num(4102444800),phase,rev,name,price,num(4102444800),method},
    PEND={id,name,name,num(99999,1),num(10000),num(10000),price,rev,
        function(s) return s=="requested" or s=="offered" or s=="cancelled" or s=="declined" end,
        id,num(4102444800),rev,name},
    STATE={name,serviceState,rev,name,num(4102444800)},
    CLICKERS={name,clicker,clicker,rev,name},
    TELE={name,class,one,num(10000),num(4102444800),num(4102444800),num(99999),num(10000),num(10000),rev,name},
    BLACK={id,name,price,num(4102444800),one,rev},
    NOTE={id,name,num(4102444800),rev,P.NoteText},
    UNBAN={id,name,name,id,num(4102444800),rev},
}
local ticket={id,name,num(99999,1),num(10000),num(10000),price,num(4102444800),function(s) return s=="offered" or s=="confirmed" or s=="summoned" end,num(4102444800),id,rev,function(s) return #s==32 and s:match("^[0-9a-f]+$")~=nil end}
schemas.CUSTOMER_DONE=schemas.CUSTOMER3
-- An anonymous transfer proposal carries the same route and fare as the
-- subsequent named offer. Only the addressed warlock can accept it.
schemas.PASS_ASK={id,id,function(s) return s=="0" end}
for j=4,#schemas.PASS_O do schemas.PASS_ASK[j]=schemas.PASS_O[j] end
schemas.PASS_READY={id}
schemas.TICKET=ticket; schemas.RESTORE=ticket; schemas.M_JOB=schemas.JOB
-- Closed data-only messages. ANNOUNCE is bounded, validated chat template data;
-- PROMPT only opens a draft on a named own-provider warlock; it cannot book or invite.
-- No executable script, callback, API name, replyTo or redirect is accepted.
local customerMessages={ABORT=true,RESTORE=true,POLL=true,REQ=true,YES=true,NO=true,LOSE=true,ARRIVE=true,EXPIRE=true}
local providerMessages={RESET_CUSTOMER=true,TICKET=true,BAN=true,UPDATE=true,BYE=true,BEGIN=true,LIST=true,END=true,OFFER=true,ACK=true,CANCEL=true,EXPIRE=true,DONE=true,PAID=true,SEEN=true,RECEIPT=true,UNLIST=true}
local peerMessages={AUTO_REQ=true,AUTO_GRANT=true,AUTO_DROP=true,JOIN=true,CAST=true,RESET_PEER=true,WELCOME=true,PROMPT=true,SETTING=true,M_JOB=true,ANNOUNCE=true,BAN=true,UPDATE=true,SILENCE=true,CLEAR=true,ARCHIVE=true,BYE=true,PEND=true,SYNC=true,POS=true,JOB=true,STATE=true,TELE=true,CLICKERS=true}
customerMessages.FIRST=true; customerMessages.INVITE_FOR=true
peerMessages.INVOICE=true; peerMessages.ACTIVITY=true; peerMessages.CUSTOMER3=true; peerMessages.CUSTOMER=true; peerMessages.CUSTOMER_QUERY=true
function P.CustomerMessage(kind) return customerMessages[kind]==true end
providerMessages.TIPS=true; providerMessages.NOTICE=true; peerMessages.NOTICE=true
function P.ProviderMessage(kind) return providerMessages[kind]==true end
providerMessages.CAT=true; providerMessages.PASS_ROUTE=true; customerMessages.PASS_SEEN=true; customerMessages.PASS_GET=true
peerMessages.PASS_O=true; peerMessages.PASS_A=true; peerMessages.PASS_C=true; peerMessages.PASS_D=true; peerMessages.PASS_N=true
peerMessages.PRODUCT=true; providerMessages.PRODUCT=true; peerMessages.RR=true
peerMessages.CUSTOMER_DONE=true; peerMessages.PASS_ASK=true; peerMessages.PASS_READY=true
peerMessages.TRADE_COUNT=true
peerMessages.DESK_UPDATE=true
peerMessages.MUTE_POLL=true
local directoryKinds={RECEIPT_GET=true,BUY=true,NO_BOOK=true,CHECK=true,PROBE=true,RELEASE=true,READY=true,PAGE=true,HELLO=true,HELLO_GET=true,FETCH=true,ORIGIN=true,ALERT=true}
local relayKinds={BUY=true,NO_BOOK=true,CHECK=true,PROBE=true,RELEASE=true,READY=true,PAGE=true,HELLO=true,HELLO_GET=true,FETCH=true,ORIGIN=true}
for _,kind in ipairs({"CHANNEL_REPORT","CHANNEL_ACK"}) do
    directoryKinds[kind]=true; relayKinds[kind]=true; peerMessages[kind]=true
end
function P.RelayKind(kind) return relayKinds[kind]==true end
function P.DirectoryKind(kind) return directoryKinds[kind]==true end
-- Sibling booking records use the scoped version envelope, including records already queued during an upgrade.
local requestSync={PEND=true,JOB=true,M_JOB=true,ARCHIVE=true,JOIN=true,CAST=true,CLEAR=true,RESET_PEER=true,
    WELCOME=true,ANNOUNCE=true,PROMPT=true,AUTO_REQ=true,AUTO_GRANT=true,AUTO_DROP=true}
function P.RequestSync(kind) return requestSync[kind]==true end
for _,k in ipairs({"BUY","CHECK","PROBE","RELEASE","RECEIPT_GET"}) do customerMessages[k]=true end
for _,k in ipairs({"READY","PAGE","NO_BOOK","ALERT"}) do providerMessages[k]=true end
for _,k in ipairs({"HELLO","HELLO_GET","FETCH","ORIGIN","ALERT"}) do peerMessages[k]=true end
-- Scope codes are one byte on the wire and remain stable across releases.
local scopes={
    ["NA/PvP/Horde"]="1", ["NA/Normal/Horde"]="2", ["NA/PvP/Alliance"]="3", ["NA/Normal/Alliance"]="4",
    ["EU/PvP/Horde"]="5", ["EU/Normal/Horde"]="6", ["EU/PvP/Alliance"]="7", ["EU/Normal/Alliance"]="8",
    ["EU/RP/Horde"]="9", ["EU/RP/Alliance"]="A", ["EU/RP-PvP/Horde"]="B", ["EU/RP-PvP/Alliance"]="C",
    ["EU/Hardcore/Horde"]="D", ["EU/Hardcore/Alliance"]="E",
}
local knownScopeCode={}
for _,code in pairs(scopes) do knownScopeCode[code]=true end
function P.ServiceVersion(s)
    return type(s)=="string" and #s<=24 and s:match("^%d+%.%d+%.%d+$")~=nil
end
function P.Frame(c,body,mode,version)
    if not body or not c or not scopes[c.key] or not P.ServiceVersion(version) then return end
    local framed="5"..scopes[c.key]..mode..version..body:sub(2)
    if #framed<=P.maxBytes then return framed end
end
function P.Wire(c,role,kind,...)
    local body=P.Encode(kind,...)
    if not body or not c then return end
    if A.Customer or role=="customer" or directoryKinds[kind] or requestSync[kind] then
        return P.Frame(c,body,A.Customer and "C" or A.ServiceIdentity.Solo() and "S" or "M",A.version)
    end
    if #body<=P.maxBytes then return body end
end
function P.ScopeMatches(c,code) return c and code~=nil and scopes[c.key]==code end
function P.SilenceMessage(kind) return kind=="SILENCE" or kind=="MUTE_POLL" end
-- Classify only the envelope on a muted route. Accepted control packets still go through Decode.
function P.Header(prefix,data,channel)
    if not I.Readable(prefix) or not I.Readable(data) or not I.Readable(channel) or prefix~=P.prefix or
        channel~="WHISPER" or type(data)~="string" or #data>P.maxBytes then return end
    local version,kind=data:match("^(%d+)~([A-Z_]+)~")
    if version==P.version then return kind end
    local scope,browse=data:match("^5(%w)C%d+%.%d+%.%d+~([A-Z_]+)~")
    if knownScopeCode[scope] and (browse=="PROBE" or browse=="BUY" or browse=="CHECK" or browse=="RELEASE") then return browse,"C" end
end
function P.PeerMessage(kind) return peerMessages[kind]==true end
function P.Outgoing(ctx,role,kind)
    if not ctx then return false end
    if A.UnionProvider and P.RelayKind(kind) and A.ServiceIdentity.LocalRelay(ctx) then
        return role=="customer" and P.ProviderMessage(kind) or role=="provider" and P.PeerMessage(kind)
    end
    if A.UnionProvider and not A.ServiceIdentity.LocalAllowed(ctx) then return false end
    if A.ServiceIdentity and A.ServiceIdentity.Solo() and (not ctx.group or not (A.UnionRoster.summoners[ctx.key] or {})[ctx.me]) then return false end
    if kind=="NOTICE" and (not A.UnionProvider or not A.UnionControl or not A.UnionControl.Developer(ctx)) then return false end
    if role=="provider" then return P.CustomerMessage(kind) or (ctx.group~=nil and A.UnionProvider~=nil and P.PeerMessage(kind)) end
    return role=="customer" and ctx.group~=nil and P.ProviderMessage(kind)
end
function P.Validate(kind, f)
    local schema=schemas[kind]
    if not schema or #f~=#schema then return false end
    for j,check in ipairs(schema) do if not I.Readable(f[j]) or type(f[j])~="string" or f[j]:find("[|~%c]") or not check(f[j]) then return false end end
    return true
end
function P.Encode(kind, ...)
    local f={...}; for j,v in ipairs(f) do if type(v)=="number" then f[j]=string.format("%.0f",v) end end
    if not P.Validate(kind,f) then return nil end
    local s=P.version.."~"..kind
    if #f>0 then s=s.."~"..table.concat(f,"~") end
    if #s<=P.maxBytes then return s end
end
function P.Decode(prefix, data, channel)
    if not I.Readable(prefix) or not I.Readable(data) or not I.Readable(channel) or prefix~=P.prefix or channel~="WHISPER"
        or type(data)~="string" or #data>P.maxBytes or data:find("[|%c]") then return nil end
    local a={}; for v in (data.."~"):gmatch("(.-)~") do if #a>=18 then return nil end; a[#a+1]=v end
    local scope,product,version=a[1]:match("^5(%w)([CMS])(%d+%.%d+%.%d+)$")
    if a[1]~=P.version and (not knownScopeCode[scope] or not version or #version>24) then return nil end
    local kind=a[2]; table.remove(a,1); table.remove(a,1)
    if P.Validate(kind,a) then return kind,a,product,version,scope end
end
function P.Price(g,s)
    g,s=P.UInt(g,99999),P.UInt(s,99)
    if g==nil or s==nil then return nil end
    return g*10000+s*100
end
function P.Money(copper)
    if not P.Integer(copper,0,999999900) then return "Unknown" end
    local g,s,c=math.floor(copper/10000),math.floor(copper%10000/100),copper%100
    if g==0 and s==0 and c==0 then return "Free" end
    local parts={}; if g>0 then parts[#parts+1]=g.."g" end; if s>0 then parts[#parts+1]=s.."s" end; if c>0 then parts[#parts+1]=c.."c" end
    return table.concat(parts," ")
end
function P.Fare(copper,askForTip)
    local price=copper==0 and "free" or P.Money(copper)
    return price..(askForTip==true and " (tips welcome)" or "")
end
function P.NewID(counter)
    return string.format("%d-%d-%d",time(),math.random(100000,999999),counter)
end
function P.Copy(t) local o={}; for k,v in pairs(t) do o[k]=v end; return o end
function P.Newer(a,b) return not b or a.rev>b.rev or (a.rev==b.rev and a.writer>b.writer) end
-- Compact public rows are closed data, never executable text. A poll nonce with
-- c2- opts in; legacy clients retain BEGIN/LIST/END without a protocol bump.
function P.CatalogRows(payload)
    if type(payload)~="string" or #payload>220 then return nil end
    local rows,seen={},{}
    if payload=="" then return rows end
    for row in (payload..";"):gmatch("(.-);") do
        local f={}; for v in (row..","):gmatch("(.-),") do f[#f+1]=v end
        if #f~=10 or not I.Name(f[1]) or seen[f[1]] then return nil end
        local modes={A="active",V="available",O="offline",D="delist"}; local mode=modes[f[7]]
        local map,x,y,price,rev,at,tipRev=P.UInt(f[2],99999),P.UInt(f[3],10000),P.UInt(f[4],10000),P.UInt(f[5],999999900),P.UInt(f[6],9000000000000),P.UInt(f[8],4102444800),P.UInt(f[10],9000000000000)
        if not mode or not map or not x or not y or not price or not rev or not at or not tipRev or (f[9]~="0" and f[9]~="1")
            or (mode~="delist" and map==0) or (mode=="offline" and at==0) or (mode~="offline" and at~=0) then return nil end
        seen[f[1]]=true
        rows[#rows+1]={subject=f[1],map=map,x=x,y=y,price=price,rev=rev,mode=mode,offlineSince=at,tips=f[9]=="1",tipRev=tipRev}
        if #rows>64 then return nil end
    end
    return rows
end
function P.CatalogChunks(rows,nonce,stamp)
    local chunks,part={},""; local modes={active="A",available="V",offline="O",delist="D"}
    for _,r in ipairs(rows) do
        local values={r.subject,r.map or 0,r.x or 0,r.y or 0,r.price or 0,r.rev,modes[r.mode],r.offlineSince or 0,r.tips and "1" or "0",r.tipRev or 0}
        for j,v in ipairs(values) do if type(v)=="number" then values[j]=string.format("%.0f",v) end end
        local row=table.concat(values,","); local nextPart=part=="" and row or part..";"..row
        if not P.Encode("CAT",nonce,stamp,nextPart) then
            if part=="" or not P.Encode("CAT",nonce,stamp,row) then return nil end
            chunks[#chunks+1]=part; part=row
        else part=nextPart end
    end
    chunks[#chunks+1]=part
    return chunks
end
function P.NewerJob(a,b)
    local rank={confirmed=1,expired=2,summoned=3,cancelled=4,blacklisted=5,paid=6}
    if not b then return true end
    if rank[a.phase]~=rank[b.phase] then return rank[a.phase]>rank[b.phase] end
    return P.Newer(a,b)
end
