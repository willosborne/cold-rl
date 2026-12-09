local class = require 'lib/30log'
local consts = require 'src/consts'
local LightMap = require 'src/lightMap'
local Inventory = require 'src/inventory'

local Player = class("Player", {
	x = nil, 
	y = nil, 
	map = nil, 
	viewDistance = 8, 
	viewLightMap = nil,
	inventory = nil
})

function Player:init(x, y, map)
	self.x = x 
	self.y = y
	self.map = map
	self.viewDistance = 8
	self.viewLightMap = LightMap:new(map)
	self.inventory = Inventory:new(25)
end

function Player:ready()
	self.viewLightMap:fov(self.x, self.y, self.viewDistance)
end

function Player:draw()
	-- self.viewLightMap:draw()
	love.graphics.print("@", self.x * consts.GRID_SIZE, self.y * consts.GRID_SIZE)	
end

function Player:move(dx, dy) 
	local newX = self.x + dx
	local newY = self.y + dy
	if not self.map:movementBlocked(newX, newY) then
		self.x = newX 
		self.y = newY
		self:updateView()	
	end
end

function Player:keypressed(key)
	local dX, dY = 0, 0
	if key == "up" then
		dY = -1	
	elseif key == "down" then
		dY = 1	
	elseif key == "left" then
		dX = -1	
	elseif key == "right" then
		dX = 1	
	end
	self:move(dX, dY)
end

function Player:updateView()
	self.viewLightMap:fov(self.x, self.y, self.viewDistance)
end

function Player:pickUp(item)
	return self.inventory:addItem(item) -- false if not an item or too heavy
end

return Player
