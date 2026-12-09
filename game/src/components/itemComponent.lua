local class = require 'lib/30log'

local ItemComponent = class("ItemComponent", {
	name = 'Item',
	weight = nil,
	category = nil
})

function ItemComponent:init(params)
	self.name = 'Item' -- 30log overwrites the class-level 'name' with the class name
	self.weight = params.weight
	self.category = params.category
end

return ItemComponent
