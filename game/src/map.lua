local class = require 'lib/30log'
local inspect = require 'lib/inspect'

local tiles = require 'src/tiles'

local Map = class("Map", {
	grid = nil, 
	gridWidth = 10, 
	gridHeight = 10, 
	tileSize = 16,
	fontSize = 10
})

local function initGrid(w, h, fill) 
	local grid = {}
	for y = 1, h do
		grid[y] = {}
		for x = 1, w do
			grid[y][x] = fill
		end
	end	
	return grid
end

function Map:init(gridWidth, gridHeight, tileSize, fontSize, initialFill)
	self.gridWidth = gridWidth
	self.gridHeight = gridHeight
	self.tileSize = tileSize
	self.fontSize = fontSize
	self.grid = initGrid(gridWidth, gridHeight, initialFill)
end

function Map:getTile(x, y)
	return self.grid[y][x]
end

function Map:setTile(x, y, value)
	self.grid[y][x] = value
end

function Map:fillArea(x, y, w, h, tile)
	for x = x, x+w - 1 do
		for y = y, y+h - 1 do
			self:setTile(x, y, tile)
		end
	end
end

function Map:movementBlocked(x, y)
	return self:getTile(x, y).blocksMovement
end

-- function Map:inspect()
-- 	print(inspect(self.grid))
-- end

--- Draw the tiles from the map. If lightMap is provided, it will draw the lit tiles only
---@param lightMap any
function Map:draw(lightMap)
	love.graphics.setColor(255, 255, 255)
	love.graphics.push()
	for y = 1, self.gridHeight do
		for x = 1, self.gridWidth do
			-- love.graphics.rectangle('fill', x * self.gridSize, y * self.gridSize, self.gridSize, self.gridSize)
			if not lightMap or lightMap:lit(x, y) then
				local tile = self:getTile(x, y)
				if tile then
					love.graphics.print(tile.char, x * self.tileSize, y * self.tileSize)
				end
			end
		end
	end
	love.graphics.pop()
end

return Map
