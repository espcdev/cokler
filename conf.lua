-- conf.lua
-- Aquí configuramos la ventana del juego.
function love.conf(t)
    t.window.width = 800
    t.window.height = 600
    t.window.title = "Quzum Clicker"
    
    -- Opcional: Desactiva el anti-aliasing para un look pixel-perfect
    t.modules.graphics = true
    t.window.msaa = 0 
end