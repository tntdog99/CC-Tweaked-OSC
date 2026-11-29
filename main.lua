local movement = require('move')
local weapons = require('weapons')
movement.yaw_offset = movement.load_offset()
movement.thrust_maps = movement.load_thrust_maps()
movement.stop()


-- TODO
-- alt hold DONE
-- auto pilot DONE
-- weapons DONE
-- CNC server, python
-- web interface

local function move_to(wanted_target)
    while true do
        local pose = sublevel.getLogicalPose()
        local too_low, too_high = movement.high_low(wanted_target[2], 10, pose.position.y)
        print(too_low, too_high)

        if too_low then
            movement.move_up(15, 0.5)
            goto continue
        end
        if too_high then
            movement.move_down(15, 0.5)
            goto continue
        end

        if not movement.in_range(wanted_target[1], 10, pose.position.x) or not movement.in_range(wanted_target[3], 10, pose.position.z) then
            local angle = math.deg(math.atan2(-(wanted_target[1] - pose.position.x), wanted_target[3] - pose.position.z))
            local current_yaw = movement.get_yaw_num(pose)
            local diff = movement.get_yaw_diff(angle, current_yaw)
            if not movement.in_range(0, 1, diff) then
                local pwoer = 1
                if math.abs(diff) > 40 then
                    power = 7
                end
                movement.change_yaw(diff, pwoer, 0.1)
                goto continue
            end
            movement.move_forward(10, 0.5)
        end 
        movement.stop()

        break
        ::continue::
    end
    return true
end
local args = {...}
local wanted_target = {
    tonumber(args[1]),
    tonumber(args[2]),
    tonumber(args[3])
}

move_to(wanted_target)