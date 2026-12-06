local _,A=...
if A.CustomerTransfer then return end
A.CustomerTransfer=true
local C,P,I,T=A.Customer,A.UnionProtocol,A.ForeverIdentity,A.UnionTransport
local init=C.Init
function C.Init(db)
    local r=type(db)=="table" and db.active
    if type(r)=="table" then
        if r.transferred~=nil and type(r.transferred)~="boolean" then C.error="Invalid saved transfer state; retained."; return end
        r.nextTransferTicket=nil -- GetTime deadlines belong to this login only.
    end
    return init(db)
end
local receive=C.Receive
function C.Receive(prefix,data,channel,raw)
    if A.ServiceIdentity and A.ServiceIdentity.Receive(prefix,data,channel,raw) then return end
    local kind,f=P.Decode(prefix,data,channel)
    if kind~="PASS_ROUTE" then return receive(prefix,data,channel,raw) end
    local db,c=C.Ledger(false); if not db or not C.db then return end
    local actor=I.Sender(c,raw); local old=db.history[f[1]]; local active=C.Active()
    if not actor or not old or not C.Expected(c,old,actor) or not T.Rate("pass-route:"..actor,20) then return end
    local target=f[3]; local at=tonumber(f[8]); local map,x,y,price=tonumber(f[4]),tonumber(f[5]),tonumber(f[6]),tonumber(f[7])
    if not c.list[target] or not (A.UnionRoster.summoners[c.key] or {})[target] or A.UnionControl.Blocked(target,c)
        or f[1]==f[2] or old.price~=price or old.location.map~=map or old.location.x~=x or old.location.y~=y
        or at<old.confirmed or at>time()+5 or at+P.confirmedTimeout<=time() then return end
    if old.transferID then
        if old.transferID==f[2] and old.passedTo==target and old.passedAt==at then T.Send(actor,"provider",nil,"PASS_SEEN",f[2]) end
        return -- Replayed handoffs never reopen a completed or cancelled request.
    end
    if old.paidAt or (old.state~="confirmed" and old.state~="summoned") or db.history[f[2]] then return end
    if active and (active.id~=old.id or (active.state~="confirmed" and active.state~="summoned")) then return end
    if not active then
        -- A delayed old-provider CANCEL may have arrived first. Only recover this
        -- recent confirmed booking; never displace another or revive older history.
        if time()-at>120 then return end
        for id,h in pairs(db.history) do if id~=old.id and h.started>=old.started then return end end
    end
    local winner=c.list[target]==c.list[actor] and actor or target
    if not A.ListingFeed.Contact(c,winner) then
        A.ListingFeed.pendingHandoff={prefix=prefix,data=data,channel=channel,raw=raw,target=winner,expires=GetTime()+12}
        A.ListingFeed.ProbeBooking(c,winner); return
    end
    local r={id=f[2],scope=c.key,state="confirmed",winner=winner,subject=target,price=price,token="0",
        started=at,confirmedAt=at,location={map=map,x=x,y=y},candidates={},groupJoined=active and active.groupJoined or false,transferred=true}
    r.candidates[winner]={actor=winner,subject=target,map=map,x=x,y=y,price=price,rev=0,mode="active"}
    old.transferID=r.id; old.passedTo=target; old.passedAt=at; old.state="passed"
    C.db.active=r; C.Remember(r); C.ClearRequestLimits(r)
    T.Send(actor,"provider",nil,"PASS_SEEN",r.id)
    T.Send(winner,"provider",nil,"PASS_GET",r.id)
    C.Notice("Your summon has been passed to "..target..". The agreed price remains "..P.Money(price)..".")
    C.Changed()
end
local tick=C.Tick
function C.Tick()
    tick()
    local r=C.Active()
    if not r or not r.transferred or r.ticket or (r.state~="confirmed" and r.state~="summoned") or GetTime()<(r.nextTransferTicket or 0) then return end
    r.nextTransferTicket=GetTime()+5
    T.Send(r.winner,"provider",nil,"PASS_GET",r.id)
end
