-- sistema.lua
-- Esta es tu "caja de herramientas" (toolbox).
-- Contiene funciones y clases que usaremos en todo el juego.
-- VERSIÓN 100% CORREGIDA

local System = {} -- Esta es la tabla que 'main.lua' recibirá

System.Fonts = {} -- Un lugar para guardar nuestras fuentes

function System.loadFonts()
    print("Cargando fuentes...")
    -- Esta línea hace que la fuente se vea NÍTIDA (pixel-perfect)
    love.graphics.setDefaultFilter("nearest", "nearest")
    
    -- Cargamos la misma fuente en diferentes tamaños
    System.Fonts.main = love.graphics.newFont("assets/fonts/main_font.ttf", 24)
    System.Fonts.card = love.graphics.newFont("assets/fonts/main_font.ttf", 16)
    System.Fonts.title = love.graphics.newFont("assets/fonts/main_font.ttf", 48)
    System.Fonts.subtitle = love.graphics.newFont("assets/fonts/main_font.ttf", 36)
    print("Fuentes cargadas.")
end

--[[
============================================================
  Herramienta #1: Dibujo Estilizado
  La función que dibuja tu estilo de "cuadrado con sombra".
============================================================
]]
function System.drawStyledRect(x, y, w, h, shadowOffset, mainColor, shadowColor)
    -- Valores por defecto
    shadowOffset = shadowOffset or 5
    mainColor = mainColor or {1, 1, 1} -- Blanco
    shadowColor = shadowColor or {0, 0, 0} -- Negro

    -- 1. Dibujar la sombra
    love.graphics.setColor(shadowColor)
    love.graphics.rectangle("fill", x + shadowOffset, y + shadowOffset, w, h)

    -- 2. Dibujar el cuadrado principal
    love.graphics.setColor(mainColor)
    love.graphics.rectangle("fill", x, y, w, h)
    
    -- Resetear color
    love.graphics.setColor(1, 1, 1)
end

--[[
============================================================
  Herramienta #2: Clase de Botón Cúbico (con Animaciones)
  Un botón 100% hecho con código.
============================================================
]]
System.Button = {}
System.Button.__index = System.Button

-- Constructor: Se llama para crear un nuevo botón
function System.Button:new(x, y, w, h, text)
    local btn = {}
    setmetatable(btn, System.Button) -- Lo convierte en un objeto de tipo "Button"
    
    btn.x = x
    btn.y = y
    btn.w = w
    btn.h = h
    btn.text = text or ""
    
    btn.shadowOffset = 5
    btn.mainColor = {1, 1, 1}
    btn.shadowColor = {0, 0, 0}
    btn.textColor = {0, 0, 0}
    
    -- Propiedades para la animación
    btn.animX = 0 -- Desplazamiento animado
    btn.animY = 0
    btn.animScale = 1 -- Escala animada
    
    btn.isHovered = false
    
    return btn
end

-- Dibuja el botón
function System.Button:draw()
    -- Aplicamos las transformaciones de la animación
    love.graphics.push()
    love.graphics.translate(self.x + self.animX, self.y + self.animY)
    love.graphics.scale(self.animScale)
    
    -- El punto de origen es el centro para escalar correctamente
    local drawX = -self.w / 2
    local drawY = -self.h / 2
    
    -- Usamos nuestra herramienta de dibujo!
    System.drawStyledRect(drawX, drawY, self.w, self.h, self.shadowOffset, self.mainColor, self.shadowColor)
    
    -- Dibujar el texto del botón
    love.graphics.setColor(self.textColor)
    love.graphics.setFont(System.Fonts.main) -- Usar la fuente cargada
    love.graphics.printf(self.text, drawX, drawY + (self.h / 2) - 12, self.w, "center") -- Ajuste de texto
    
    love.graphics.pop()
end

-- Comprueba si el mouse está sobre el botón
function System.Button:checkHover(mx, my)
    -- Comprobación simple de colisión AABB (caja)
    local isOver = mx > (self.x - self.w / 2) and mx < (self.x + self.w / 2) and
                   my > (self.y - self.h / 2) and my < (self.y + self.h / 2)
                   
    if isOver and not self.isHovered then
        -- Mouse acaba de entrar
        self.isHovered = true
        Timer:tween(0.1, self, { animScale = 1.1 }, "quadOut") -- Animación de "hover"
    elseif not isOver and self.isHovered then
        -- Mouse acaba de salir
        self.isHovered = false
        Timer:tween(0.1, self, { animScale = 1.0 }, "quadOut") -- Volver a la normalidad
    end
    
    return isOver
end

-- Se llama cuando se hace clic
function System.Button:click(onClick)
    if self.isHovered then
        -- ¡Animación de clic! (VERSIÓN CORREGIDA)
        Timer:clear()
        self.animX = 0
        self.animY = 0
        
        -- 1. Definimos la función de retorno
        local function returnToPlace()
            Timer:tween(0.05, self, { animX = 0, animY = 0 }, "quadIn")
        end
        
        -- 2. Ejecutamos la primera animación (presionar)
        --    y le decimos que llame a 'returnToPlace' cuando termine.
        Timer:tween(0.05, self, { animX = self.shadowOffset, animY = self.shadowOffset }, "quadOut", returnToPlace)
             
        -- 3. Ejecutar la función que nos pasaron
        if onClick then
            onClick()
        end
        
        return true
    end
    return false
end


-- ============================================================
-- Devolver la tabla 'System' para que 'main.lua' pueda usarla
return System