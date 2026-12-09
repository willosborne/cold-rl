local class = require 'lib/30log'
local Player = require 'src/player'
local InventoryUI = require 'src/inventoryUI'

local Game = class("Game")

function Game:init(map, objects)
	self.map = map
	self.objects = objects or {}
	self.player = Player:new(20, 15, map)
	self.inventoryUI = InventoryUI:new(self.player.inventory)
	self.message = nil
end

function Game:ready()
	self.player:ready()
	for _, obj in ipairs(self.objects) do
		obj:ready()
	end
end

function Game:addObject(object)
	table.insert(self.objects, object)
	object:ready()
end

function Game:removeObject(object)
	for i, obj in ipairs(self.objects) do
		if obj == object then
			table.remove(self.objects, i)
			return true
		end
	end
	return false
end

function Game:getObjectsAt(x, y)
	local found = {}
	for _, obj in ipairs(self.objects) do
		if obj.x == x and obj.y == y then
			table.insert(found, obj)
		end
	end
	return found
end

-- Picks up every item on the player's tile that fits in the inventory.
function Game:pickUpHere()
	local picked, tooHeavy = {}, false
	for _, obj in ipairs(self:getObjectsAt(self.player.x, self.player.y)) do
		if obj:getComponentByName('Item') then
			if self.player:pickUp(obj) then
				self:removeObject(obj)
				table.insert(picked, obj.name)
			else
				tooHeavy = true
			end
		end
	end

	if #picked > 0 then
		self.message = "Picked up " .. table.concat(picked, ", ") .. "."
	elseif tooHeavy then
		self.message = "That's too heavy to carry."
	else
		self.message = "There is nothing here to pick up."
	end
end

function Game:keypressed(key)
	if self.inventoryUI.visible then
		self.inventoryUI:keypressed(key)
		return
	end

	if key == "g" or key == "," then
		self:pickUpHere()
	elseif key == "i" then
		self.inventoryUI:open()
	else
		local oldX, oldY = self.player.x, self.player.y
		self.player:keypressed(key)
		if self.player.x ~= oldX or self.player.y ~= oldY then
			self.message = nil
			local here = self:getObjectsAt(self.player.x, self.player.y)
			if #here > 0 then
				self.message = "You see a " .. here[1].name .. " here. (g to pick up)"
			end
		end
	end
end

function Game:draw()
	self.map:draw(self.player.viewLightMap)
	for _, obj in ipairs(self.objects) do
		obj:draw()
	end
	self.player:draw()

	if self.message then
		love.graphics.setColor(1, 1, 1)
		love.graphics.print(self.message, 8, love.graphics.getHeight() - 20)
	end

	self.inventoryUI:draw()
end

return Game
