local class = require 'lib/30log'

local LightMap = class("LightMap")

local mult = {
	{ 1, 0,  0,  -1,  -1,   0,  0,   1 },
	{ 0, 1, -1,   0,   0,  -1,  1,   0 },
	{ 0, 1,  1,   0,   0,  -1, -1,   0 },
	{ 1, 0,  0,   1,  -1,   0,  0,  -1 }
}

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

function LightMap:init(map)
	self.map = map	
	self.width = map.gridWidth 
	self.height = map.gridHeight
	self.light = initGrid(self.width, self.height, 0)
	self.flag = 0
end

function LightMap:lit(x, y)
	return self.light[y][x] == self.flag
end

function LightMap:setLit(x, y)
	if 1 <= x and x <= self.width and 1 <= y and y <= self.height then
		self.light[y][x] = self.flag
    end
end

function LightMap:blocked(x, y)
	return x < 1 or x > self.width or y < 1 or y > self.height or 
		self.map:getTile(x, y).blocksVision
end

--- Recursive shadowcasting
---@param cx number starting x
---@param cy number starting y
---@param row number what row we're on
---@param startV number starting slope
---@param endV number ending slope
---@param radius number radius
---@param xx number quadrant multiplier from matrix 
---@param xy number quadrant multiplier from matrix
---@param yx number quadrant multiplier from matrix
---@param yy number quadrant multiplier from matrix
---@param id number How many levels of recursion we're in.
function LightMap:castLight(cx, cy, row, startV, endV, radius, xx, xy, yx, yy, id)
	if startV < endV then
		return
	end
	local radiusSquared = radius * radius
	local new_start = -1
	for currentCol = row, radius + 1 do
		-- relative numbers for this segment
		local dx = -currentCol - 1
		local dy = -currentCol
		local blocked = false
		-- local start = nil

		-- while we're still scanning the row	
		while dx <= 0 do
			dx = dx + 1
			-- translate dx/dy coords into map coords 
			local X = cx + dx * xx + dy * xy
			local Y = cy + dx * yx + dy * yy
			-- compute the slope of the left and right extremities of the square we are considering
			local l_slope = (dx - 0.5)/(dy + 0.5)
			local r_slope = (dx + 0.5)/(dy - 0.5)
			if startV < r_slope then 
				goto continue 
			elseif endV > l_slope then
				break
			else 
				-- light beam touches this square. 
				-- light it if we're in the radius
				if dx * dx + dy * dy < radiusSquared then
					self:setLit(X, Y)
				end
				if blocked then
					-- scanning a new row of blocked squares 
					if self:blocked(X, Y) then
						new_start = r_slope
						goto continue
					else 
						blocked = false 
						startV = new_start
					end
				else 
					if self:blocked(X, Y) and currentCol < radius then
						blocked = true
						-- we are on a blocking square in range. start a child scan 
						self:castLight(cx, cy, currentCol+1, startV, l_slope, radius, xx, xy, yx, yy, id+1)
						new_start = r_slope
					end
				end
			end
			::continue::
		end
		-- we scanned the whole row; if the last square is blocked then we don't carry on
		if blocked then
			break
		end
	end
end

function LightMap:fov(x, y, radius)
	self.flag = self.flag + 1
	for oct = 1, 8 do
		self:castLight(x, y, 1, 1.0, 0.0, radius, mult[1][oct], mult[2][oct], mult[3][oct], mult[4][oct], 0)
	end
end

function LightMap:draw()
	love.graphics.setColor(255, 255, 0)
	love.graphics.push()
	for y = 1, self.height do
		for x = 1, self.width do
			if self:lit(x, y) then
				love.graphics.print("O", x * 16, y * 16)
			end
			-- love.graphics.rectangle('fill', x * self.gridSize, y * self.gridSize, self.gridSize, self.gridSize)
		end
	end
	love.graphics.pop()
end

return LightMap
