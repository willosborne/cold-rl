local class = require 'lib/30log'

local InventoryUI = class("InventoryUI")

local PADDING = 12
local LINE_HEIGHT = 18

function InventoryUI:init(inventory)
	self.inventory = inventory
	self.visible = false
	self.selected = 1
end

function InventoryUI:open()
	self.visible = true
	self.selected = 1
end

function InventoryUI:close()
	self.visible = false
end

function InventoryUI:keypressed(key)
	local count = #self.inventory:getStacks()
	if key == "i" or key == "escape" then
		self:close()
	elseif key == "up" and count > 0 then
		self.selected = (self.selected - 2) % count + 1
	elseif key == "down" and count > 0 then
		self.selected = self.selected % count + 1
	end
end

function InventoryUI:draw()
	if not self.visible then return end

	local stacks = self.inventory:getStacks()
	local screenW, screenH = love.graphics.getDimensions()
	local w = math.min(360, screenW - 32)
	local rows = math.max(#stacks, 1)
	local h = PADDING * 2 + LINE_HEIGHT * (rows + 4)
	local x = math.floor((screenW - w) / 2)
	local y = math.floor((screenH - h) / 2)

	-- Panel
	love.graphics.setColor(0, 0, 0, 0.85)
	love.graphics.rectangle("fill", x, y, w, h)
	love.graphics.setColor(1, 1, 1)
	love.graphics.rectangle("line", x, y, w, h)

	local cy = y + PADDING
	love.graphics.print("Inventory", x + PADDING, cy)
	local weightText = string.format("%.1f / %.1f", self.inventory.currentWeight, self.inventory.maxWeight)
	love.graphics.printf(weightText, x, cy, w - PADDING, "right")
	cy = cy + LINE_HEIGHT * 1.5

	if #stacks == 0 then
		love.graphics.setColor(0.6, 0.6, 0.6)
		love.graphics.print("(empty)", x + PADDING, cy)
	else
		for i, stack in ipairs(stacks) do
			if i == self.selected then
				love.graphics.setColor(1, 1, 1, 0.15)
				love.graphics.rectangle("fill", x + 4, cy - 2, w - 8, LINE_HEIGHT)
			end
			love.graphics.setColor(1, 1, 1)
			local label = stack.name
			if stack.count > 1 then
				label = label .. " x" .. stack.count
			end
			love.graphics.print(label, x + PADDING, cy)
			love.graphics.setColor(0.6, 0.6, 0.6)
			love.graphics.print(stack.category or "", x + w * 0.55, cy)
			love.graphics.printf(string.format("%.1f", stack.weight), x, cy, w - PADDING, "right")
			cy = cy + LINE_HEIGHT
		end
	end

	love.graphics.setColor(0.6, 0.6, 0.6)
	love.graphics.print("[i/esc] close", x + PADDING, y + h - PADDING - LINE_HEIGHT + 4)
	love.graphics.setColor(1, 1, 1)
end

return InventoryUI
