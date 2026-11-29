
local move = {}


move.yaw_offset = nil
move.ion_thrusters = { peripheral.find('ion_thruster')}
move.thruster_by_name = {}
for _, thruster in ipairs(move.ion_thrusters) do
    move.thruster_by_name[peripheral.getName(thruster)] = thruster
end
move.thrust_maps = {}

function move.get_yaw_num(pos)
    local _, yaw = move.get_raw_facing(pos)
    return ((yaw + move.yaw_offset + 180) % 360) - 180
end

function move.get_raw_facing(pos)
    local pitch, yaw, roll = pos.orientation:toEuler()
    return math.deg(pitch), -math.deg(yaw), math.deg(roll)
end

function move.get_facing(pos)
    local pitch, yaw, roll = move.get_raw_facing(pos)
    yaw = ((yaw + move.yaw_offset + 180) % 360) - 180
    return string.format("%.2f", pitch),
           string.format("%.2f", yaw),
           string.format("%.2f", roll)
end


function move.load_offset()
    local config_file = io.open('config.json', 'r')
    if not config_file then return 0 end
    local data = textutils.unserialiseJSON(config_file:read('*a'))
    config_file:close()
    return (data and data.yaw) or 0
end


-- also include yaw offset in the thrust_maps because im lazy
function move.load_thrust_maps()
    local config_file = io.open('config.json', 'r')
    if not config_file then return 0 end
    local data = textutils.unserialiseJSON(config_file:read('*a'))
    config_file:close()
    return data
end

function move._fire_side(power, time, side)
    local thruster_name = move.thrust_maps[side]
    local thruster = move.thruster_by_name[thruster_name]
    thruster.setPower(power)
    sleep(time)
    thruster.setPower(0)
end



function move.in_range(set_point, range, current)
    set_point = math.abs(set_point)
    range = math.abs(range) / 2
    local lower_set = set_point - range
    local high_set = set_point + range
    if current >= lower_set and current <= high_set then
        return true
    end
    return false
end


function move.high_low(set_point, range, current)
    set_point = math.abs(set_point)
    range = math.abs(range) / 2
    local lower_set = set_point - range
    local high_set = set_point + range
    -- if out of lower bound
    if current < lower_set then
        return true, false
    end
    -- if out of higher bound
    if current > high_set then
        return false, true
    end

    -- if just right
    return false, false

end

function move.get_yaw_diff(target_yaw, current_yaw)
    local diff = ((target_yaw - current_yaw + 180) % 360) - 180
    return diff
end


function move.change_yaw(diff, power, time)
    if diff > 0 then
        move._fire_side(power, time, 'right')
    else
        move._fire_side(power, time, 'left')
    end
end

function move.move_forward(power, time) move._fire_side(power, time, 'forward') end
function move.move_up(power, time) move._fire_side(power, time, 'up') end
function move.move_down(power, time) move._fire_side(power, time, 'down') end



function move.stop()
    for _, thruster in ipairs(move.ion_thrusters) do
        thruster.setPower(0)
    end
end

return move