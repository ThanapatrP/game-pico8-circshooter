local plrColor=6

game = {}

game.sentry = {
	rot = -0.25,
	targetRot = -0.25,
	rad = 48,
	spinSpeed = 0.01,
	hp=5
}

game.bullets = {}
game.circdis = {}
game.enemy = {}



function game:new(obj)
	local o = obj or {}
	setmetatable(o, {__index = self})

	return o
end

local camShake=0

--Bullets
bullets = {
	x = 0,
	y = 0,
	dir = 0
}

function bullets:new(obj)
	local o = obj or {}
	setmetatable(o, {__index = self})

	return o
end

function bullets:update60()
	local spd = 3
	self.x += cos(self.dir) * spd
	self.y -= sin(self.dir) * spd

	if dist(self.x, self.y, 64, 64) > game.sentry.rad do
		add(game.circdis, {x = self.x - (cos(self.dir) * 4), y = self.y + (sin(self.dir) * 4), r = 12 + flr(rnd(4)), dir = self.dir, spd = 1})
		del(game.bullets, self)
		camShake=8
	end
end
		 
--UTIL
function dist(x1, y1, x2, y2)
	return sqrt((x2-x1)^2 + (y2-y1)^2)
end

-- game loop


function _init()
	g = game:new()
end

function _update60()
	if (btn(0)) g.sentry.targetRot -= g.sentry.spinSpeed
	if (btn(1)) g.sentry.targetRot += g.sentry.spinSpeed

	local senX = cos(g.sentry.rot)
	local senY = -sin(g.sentry.rot)

	if (btnp(5)) do
		local newBull = bullets:new({x = 64 + senX * g.sentry.rad, y = 64 + senY * g.sentry.rad})
		newBull.dir = g.sentry.rot - 0.5
		add(g.bullets, newBull)
	end

	for _, v in ipairs(g.bullets) do
		v:update60()
	end

	g.sentry.rot += ( g.sentry.targetRot - g.sentry.rot ) * 0.3

	if (camShake > 0) camShake-=1

	if btnp(2) then
		g = game:new()
	end
end

function _draw()
	palt(0, false)
	palt(1, true)
	cls(0)

	if camShake>0 then
		camera(-2 + rnd(4), -2 + rnd(4))
	else
		camera(0,0)
	end

	local senX = cos(g.sentry.rot)
	local senY = -sin(g.sentry.rot)

	circ(64, 64, g.sentry.rad, plrColor)

	for _,v in ipairs(g.circdis) do
		circ(v.x, v.y, v.r+1, plrColor)
	end

	for _,v in ipairs(g.circdis) do
		circfill(v.x, v.y, v.r, 0)

		v.r *= 0.9
		v.x += cos(v.dir) * v.spd
		v.y -= sin(v.dir) * v.spd

		v.spd *= 0.95

		if (v.r < 2) del(g.circdis, v)
	end

	circfill(64, 64, g.sentry.rad-1, 0)

	circfill(64 + senX * g.sentry.rad, 64 + senY * g.sentry.rad, 7, 0)
	circfill(64 + senX * g.sentry.rad, 64 + senY * g.sentry.rad, 5, plrColor)

	for i=1,10 do
		pset(64 + (cos(g.sentry.rot) * 4 * i), 64 - (sin(g.sentry.rot) * 4 * i), plrColor)
	end

	for i=#g.bullets,1,-1 do
		local v = g.bullets[i]
		circfill(v.x, v.y, 3, 0)
		circ(v.x, v.y, 2, 10)
	end

	spr(1, 64, 64)
end
