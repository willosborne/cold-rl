local Object = require 'src/object'
local ItemComponent = require 'src/components/itemComponent'

local Stick = Object:extend({})

function Stick:init(x, y)
	local props = {
		name = 'Stick',
		description = "A stick. Will burn for a while, but it's not much.",
		char = 'Y',
		blocksMovement = false,
	}
	Stick.super.init(self, x, y, props.name, props.description, props.char, props.blocksMovement)
	self:addComponent(ItemComponent:new({
		weight = 0.1,
		category = 'Fuel'
	}))
end

return Stick
