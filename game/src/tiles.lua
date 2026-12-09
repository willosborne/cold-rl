local function makeTile(char, blocksMovement, blocksVision)
	return {
		blocksMovement = blocksMovement,
		blocksVision = blocksVision,
		char = char
	}
end

return {
	FLOOR = makeTile(".", false, false),
	WALL = makeTile("#", true, true)
}
