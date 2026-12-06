local _,A=...
if A.CustomerHandoff then return end
local H={}; A.CustomerHandoff=H
local C,P,T,I=A.Customer,A.UnionProtocol,A.UnionTransport,A.ForeverIdentity
local unpack=unpack or table.unpack
local rank={offered=1,confirmed=2,summoned=3}
local receive=C.Receive
function C.Receive(prefix,data,channel,raw)
    local kind,f=P.Decode(prefix,data,channel)
    if kind~="TICKET" then return receive(prefix,data,channel,raw) end
    local c=T.Context(); local r=C.Active(); local actor=c and I.Sender(c,raw)
    if not r or not actor or not C.Expected(c,r,actor) or A.UnionControl.Blocked(actor,c) or f[1]~=r.id or f[2]~=r.subject or tonumber(f[6])~=r.price then return end
    local place=r.location or r.candidates[r.winner]
    if not place or tonumber(f[3])~=place.map or tonumber(f[4])~=place.x or tonumber(f[5])~=place.y or tonumber(f[9])<=time() then return end
    if f[8]=="offered" and (r.state~="quote" and r.state~="confirming" or f[10]~=r.token) then return end
    if r.ticket and rank[r.ticket[8]]>rank[f[8]] then return end
    r.ticket=P.Copy(f); r.nextHandoff=nil
end
function H.Send(r)
    local c=T.Context()
    if not c or not r or not r.ticket or not C.Expected(c,r,r.winner) or tonumber(r.ticket[9])<=time() then return end
    if r.state~="confirmed" and r.state~="summoned" and not A.UnionControl.CanRequest() then return end
    local ticket=r.ticket
    local function guard(ctx,peer)
        return C.Active()==r and r.ticket==ticket and tonumber(ticket[9])>time() and C.Expected(ctx,r,peer)
            and (r.state=="confirmed" or r.state=="summoned" or A.UnionControl.CanRequest())
    end
    for peer in pairs(c.list) do if C.Expected(c,r,peer) and (peer==r.subject or (C.providers[peer] or 0)>GetTime()) then
        if ticket[8]=="offered" and A.ListingFeed.BookingStatus(c,peer)==nil then
            A.ListingFeed.ProbeBooking(c,peer)
        else
            T.Send(peer,"provider",guard,"RESTORE",unpack(ticket))
        end
    end end
end
local tick=C.Tick
function C.Tick()
    tick()
    local r=C.Active(); if r and (not r.nextHandoff or GetTime()>=r.nextHandoff) then H.Send(r); r.nextHandoff=GetTime()+10 end
end
local confirm=C.SendConfirmation
function C.SendConfirmation(r,recover)
    H.Send(r); return confirm(r,recover)
end
