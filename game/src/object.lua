local class = require('lib/30log')
local consts = require('src/consts')

local Object = class('Object', {
	x = 0,
	y = 0,
	name = 'Object',
	description = 'Unknown object',
	char = '?',
	blocksMovement = false,
	components = {}
})

function Object:init(x, y, name, description, char, blocksMovement)
	self.x = x
	self.y = y
	self.name = name
	self.description = description
	self.char = char
	self.blocksMovement = blocksMovement
	self.components = {}
end

function Object:draw()
	love.graphics.print(self.char, self.x * consts.GRID_SIZE, self.y * consts.GRID_SIZE) -- Assuming a tile size of 16
	for _, component in ipairs(self.components) do
		if component.draw then
			component:draw(self.x, self.y)
		end
	end	
end

function Object:ready()
	-- Initialize components or perform setup tasks
	for _, component in ipairs(self.components) do
		if component.ready then
			component:ready()
		end
	end
end

function Object:update()
	-- Update components or perform per-frame logic
	for _, component in ipairs(self.components) do
		if component.update then
			component:update()
		end
	end
end

function Object:addComponent(component)
	table.insert(self.components, component)
	component.parent = self
end

function Object:getComponentByName(name)
	for _, component in ipairs(self.components) do
		if component.name == name then
			return component
		end
	end
	return nil
end

return Object
