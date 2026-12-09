local Map = require('src/map')
local Game = require 'src/game'
local tiles = require 'src/tiles'
local LightMap = require 'src/lightMap'
local Stick = require 'src/objects/stick'
local class = require 'lib/30log'

local inspect = require('lib/inspect')

local myMap = Map:new(40, 30, 16, 14, tiles.WALL)
local objects = {
	Stick:new(10, 10),
	Stick:new(15, 15),
	Stick:new(20, 20)
}
local game = Game:new(myMap, objects)

local function setupMap()
	myMap:fillArea(11, 11, 18, 13, tiles.FLOOR)	
	myMap:fillArea(20, 15, 18, 13, tiles.FLOOR)	
	myMap:fillArea(20, 2, 1, 10, tiles.FLOOR)	
end

function love.load()
	setupMap()
	game:ready()
	-- game:addObject(player)
end

function love.draw()
	game:draw()
end

function love.keypressed(key, scancode, isrepeat)
	game:keypressed(key)
end
