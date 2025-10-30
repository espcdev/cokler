-- main.lua
-- VERSIÓN CON SHADER CRT Y CANVAS

-- 1. Cargar la biblioteca de animación
love.filesystem.setRequirePath("libs/?.lua;" .. love.filesystem.getRequirePath())
Timer = require "tween"

-- 2. Definir nuestro manejador de estados
GameState = {}
GameState.current = nil
GameState.states = {}

function GameState.switch(stateName)
    if GameState.current and GameState.states[GameState.current] then
        if GameState.states[GameState.current].leave then
            GameState.states[GameState.current]:leave()
        end
    end
    
    GameState.current = stateName
    
    if GameState.states[GameState.current] then
        if GameState.states[GameState.current].enter then
            GameState.states[GameState.current]:enter()
        end
    end
end

-- 3. Cargar TUS 4 archivos
System = require "sistema"
GameState.states.intro = require "intro"
GameState.states.menu = require "menu"
GameState.states.game = require "esencial"

-- 4. Funciones principales de LÖVE (los "callbacks")

local shader
local canvas
local windowWidth, windowHeight

function love.load()
    windowWidth, windowHeight = love.graphics.getDimensions()
    
    -- Cargar nuestro shader
    shader = love.graphics.newShader("assets/shaders/crt.fs")
    
    -- Crear el lienzo (canvas) del tamaño de la ventana
    canvas = love.graphics.newCanvas(windowWidth, windowHeight)
    
    -- Cargar las fuentes (esto ya lo teníamos)
    System.loadFonts()
    
    -- Empezar el juego en el estado 'intro'
    GameState.switch('intro')
end

function love.update(dt)
    Timer:update(dt)
    if GameState.current and GameState.states[GameState.current] then
        GameState.states[GameState.current]:update(dt)
    end
    
    -- Pasar datos al shader
    if shader then
        shader:send("resolution", {windowWidth, windowHeight})
        shader:send("time", love.timer.getTime())
    end
end

function love.draw()
    -- PASO 1: Dibujar todo el juego en el "canvas"
    love.graphics.setCanvas(canvas)
    love.graphics.clear() -- Limpiar el canvas
    
    if GameState.current and GameState.states[GameState.current] then
        GameState.states[GameState.current]:draw()
    end
    
    love.graphics.setCanvas() -- Dejar de dibujar en el canvas
    
    -- PASO 2: Aplicar el shader y dibujar el "canvas" en la pantalla
    love.graphics.setShader(shader)
    love.graphics.draw(canvas, 0, 0)
    love.graphics.setShader() -- Dejar de usar el shader
end

-- Eventos de mouse y teclado
function love.mousepressed(x, y, button)
    if GameState.current and GameState.states[GameState.current].mousepressed then
        GameState.states[GameState.current]:mousepressed(x, y, button)
    end
end

function love.keypressed(key)
    if GameState.current and GameState.states[GameState.current].keypressed then
        GameState.states[GameState.current]:keypressed(key)
    end
end