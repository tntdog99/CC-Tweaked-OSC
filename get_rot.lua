local move = require('move')

move.yaw_offset = move.load_offset()

local pitch, yaw, roll = move.get_facing(sublevel.getLogicalPose())
print('Yaw: ' .. yaw)