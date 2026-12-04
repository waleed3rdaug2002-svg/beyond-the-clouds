-- Studio's four-stud terrain, using native SmoothGrid v1 and PhysicsGrid v2.
-- Only the materials authored by this landscape are needed by the build.
local T={}
local ids={Water=1,Grass=2,Slate=3,Sand=6,Rock=8,Snow=10,Ground=14}
function T.key(x,y,z)
	return (x+2048)*16777216+(y+2048)*4096+z+2048
end
local function coords(k)
	return math.floor(k/16777216)-2048,math.floor(k/4096)%4096-2048,k%4096-2048
end
local function keys(map)
	local out={}
	for k in map do table.insert(out,k) end
	table.sort(out)
	return out
end
local function delta(x,y,z,px,py,pz)
	local bytes={}
	for shift=24,0,-8 do
		for _,d in {x-px,y-py,z-pz} do table.insert(bytes,bit32.extract(d,shift,8)) end
	end
	return string.char(table.unpack(bytes))
end
local function value(cell)
	return assert(ids[cell[1].Name],"Unknown terrain material")*256+math.clamp(math.floor(cell[2]*256-0.5),0,255)
end
local function emit(out,packed,n)
	local mat,occ=math.floor(packed/256),packed%256
	local partial=mat~=0 and occ~=255
	table.insert(out,string.char(mat+(partial and 64 or 0)+(n>1 and 128 or 0)))
	if partial then table.insert(out,string.char(occ)) end
	if n>1 then table.insert(out,string.char(n-1)) end
end
function T.encode(cells)
	local chunks,physics={},{}
	for k,cell in cells do
		local x,y,z=coords(k)
		local ck=T.key(x//32,y//32,z//32)
		local c=chunks[ck]
		if not c then c={}; chunks[ck]=c end
		c[(y%32)*1024+(z%32)*32+x%32+1]=value(cell)
		for gx=(x-1)//8,(x+1)//8 do for gy=(y-1)//8,(y+1)//8 do for gz=(z-1)//8,(z+1)//8 do
			physics[T.key(gx,gy,gz)]=true
		end end end
	end
	local smooth={string.char(1,5)}
	local px,py,pz=0,0,0
	for _,k in keys(chunks) do
		local x,y,z=coords(k)
		table.insert(smooth,delta(x,y,z,px,py,pz)); px,py,pz=x,y,z
		local c=chunks[k]
		local previous,n=c[1] or 0,0
		for j=1,32768 do
			local v=c[j] or 0
			if n>0 and (previous~=v or n==256) then emit(smooth,previous,n); n=0 end
			previous=v; n+=1
		end
		emit(smooth,previous,n)
	end
	local regions=keys(physics)
	local index={string.char(2,3),string.pack(">I4",#regions)}
	px,py,pz=0,0,0
	for _,k in regions do
		local x,y,z=coords(k)
		table.insert(index,delta(x,y,z,px,py,pz)); px,py,pz=x,y,z
	end
	table.insert(index,string.rep(string.char(0),8))
	return table.concat(smooth),table.concat(index)
end
-- Read the stream independently and match every occupied cell to its source.
function T.verify(bytes,cells)
	assert(bytes:byte(1)==1 and bytes:byte(2)==5)
	local offset,px,py,pz,matched=3,0,0,0,0
	while offset<=#bytes do
		local d={0,0,0}
		for _=1,4 do for j=1,3 do d[j]=d[j]*256+bytes:byte(offset); offset+=1 end end
		for j=1,3 do if d[j]>=2^31 then d[j]-=2^32 end end
		px,py,pz=px+d[1],py+d[2],pz+d[3]
		local i=0
		while i<32768 do
			local h=bytes:byte(offset); offset+=1
			local mat,occ,n=bit32.band(h,63),255,1
			if bit32.btest(h,64) then occ=bytes:byte(offset); offset+=1 end
			if bit32.btest(h,128) then n=bytes:byte(offset)+1; offset+=1 end
			assert(i+n<=32768)
			if mat>0 then
				for j=i,i+n-1 do
					local k=T.key(px*32+j%32,py*32+j//1024,pz*32+(j//32)%32)
					assert(cells[k] and value(cells[k])==mat*256+occ,"Saved terrain differs from the source")
					matched+=1
				end
			end
			i+=n
		end
	end
	local count=0; for _ in cells do count+=1 end
	assert(count==matched)
	return matched
end
return T
