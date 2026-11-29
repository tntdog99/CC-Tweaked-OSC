local weapons = {}


function weapons.toggle_stick()
    rs.setOutput('right', true)
    sleep(0.5)
    rs.setOutput('right', false)
    sleep(1)
end

function weapons.det()
    rs.setOutput('back', true)
    sleep(0.5)
    rs.setOutput('back', false)
    sleep(1)
end

return weapons