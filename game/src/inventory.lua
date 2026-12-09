local class = require 'lib/30log'

local function getWeight(item)
	local itemComponent = item:getComponentByName('Item')
	if not itemComponent then
		return nil
	end
	return itemComponent.weight
end

local Inventory = class("Inventory", {
	maxWeight = 25
})

function Inventory:init(maxWeight)
	self.maxWeight = maxWeight or self.maxWeight
	self.currentWeight = 0
	self.items = {}
end

function Inventory:addItem(item)
	if self:canAddItem(item) then
		table.insert(self.items, item)
		self.currentWeight = self.currentWeight + getWeight(item)
		return true
	else
		return false
	end
end

function Inventory:removeItem(item)
	for i, it in ipairs(self.items) do
		if it == item then
			table.remove(self.items, i)
			self.currentWeight = self.currentWeight - (getWeight(item) or 0)
			return true
		end
	end
	return false
end

function Inventory:canAddItem(item)
	local weight = getWeight(item)
	if not weight then
		return false -- not an item
	end
	return (self.currentWeight + weight) <= self.maxWeight
end

-- Groups items by name for display: { {name=, count=, weight=, category=}, ... }
function Inventory:getStacks()
	local stacks, byName = {}, {}
	for _, item in ipairs(self.items) do
		local comp = item:getComponentByName('Item')
		local stack = byName[item.name]
		if not stack then
			stack = { name = item.name, count = 0, weight = 0, category = comp and comp.category }
			byName[item.name] = stack
			table.insert(stacks, stack)
		end
		stack.count = stack.count + 1
		stack.weight = stack.weight + (comp and comp.weight or 0)
	end
	return stacks
end

return Inventory
