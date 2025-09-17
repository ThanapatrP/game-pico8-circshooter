game = {}
game.sentry = {
	rot = -0.25,
	targetRot = -0.25,
	rad = 48,
	spinSpeed = 0.01
}
game.bullets = {}
game.tmp = {}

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
		add(game.tmp, {x = self.x - (cos(self.dir) * 4), y = self.y + (sin(self.dir) * 4), r = 12 + flr(rnd(4)), dir = self.dir, spd = 1})
		del(game.bullets, self)
	end
end
		 
--UTIL
function dist(x1, y1, x2, y2)
	return sqrt((x2-x1)^2 + (y2-y1)^2)
end

-- game loop
function _init()
end

function _update60()
	if (btn(0)) game.sentry.targetRot -= game.sentry.spinSpeed
	if (btn(1)) game.sentry.targetRot += game.sentry.spinSpeed

	local senX = cos(game.sentry.rot)
	local senY = -sin(game.sentry.rot)

	if (btnp(5)) do
		local newBull = bullets:new({x = 64 + senX * game.sentry.rad, y = 64 + senY * game.sentry.rad})
		newBull.dir = game.sentry.rot - 0.5
		add(game.bullets, newBull)
	end

	for _, v in ipairs(game.bullets) do
		v:update60()
	end

	game.sentry.rot += ( game.sentry.targetRot - game.sentry.rot ) * 0.3
end

function _draw()
	palt(0, false)
	palt(1, true)
	cls(0)

	local senX = cos(game.sentry.rot)
	local senY = -sin(game.sentry.rot)

	circ(64, 64, game.sentry.rad, 8)

	for _,v in ipairs(game.tmp) do
		circ(v.x, v.y, v.r+1, 8)
	end

	for _,v in ipairs(game.tmp) do
		circfill(v.x, v.y, v.r, 0)

		v.r *= 0.9
		v.x += cos(v.dir) * v.spd
		v.y -= sin(v.dir) * v.spd

		v.spd *= 0.95

		if (v.r < 2) del(game.tmp, v)
	end

	circfill(64, 64, game.sentry.rad-1, 0)

	circfill(64 + senX * game.sentry.rad, 64 + senY * game.sentry.rad, 7, 0)
	circfill(64 + senX * game.sentry.rad, 64 + senY * game.sentry.rad, 5, 8)

	for i=1,10 do
		pset(64 + (cos(game.sentry.rot) * 4 * i), 64 - (sin(game.sentry.rot) * 4 * i), 8)
	end

	for i=#game.bullets,1,-1 do
		local v = game.bullets[i]
		circfill(v.x, v.y, 3, 0)
		circ(v.x, v.y, 2, 10)
	end
end
