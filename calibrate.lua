local ion_thrusters = { peripheral.find('ion_thruster')}

for _, thruster in ipairs(ion_thrusters) do
    thruster.setPower(0)
end
local config = {}

sleep(1)

for _, thruster in ipairs(ion_thrusters) do
    print(peripheral.getName(thruster))
    print('enter side thruster is firing on')
    thruster.setPower(1)
    local side = read()
    config[side] = peripheral.getName(thruster)
    thruster.setPower(0)
end
local move = require('move')
local pitch, current_yaw, roll = move.get_raw_facing(sublevel.getLogicalPose())
print('currently thinking facing: ' .. current_yaw)
print('yaw offset')
local offset = tonumber(read())
config['yaw'] = offset




local config_file = io.open('config.json', 'w')
config_file:write(textutils.serialiseJSON(config))
config_file:close()
move.yaw_offset = move.load_offset()
local pitch, yaw, roll = move.get_facing(sublevel.getLogicalPose())
print('new yaw: ' .. yaw)