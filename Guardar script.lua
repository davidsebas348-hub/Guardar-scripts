local Players = game:GetService("Players")
local player = Players.LocalPlayer

local sections = 3

-- Crear ScreenGui
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "ScriptSaverGui"
screenGui.Parent = player:WaitForChild("PlayerGui")

-- Fondo principal
local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 650, 0, 400)
frame.Position = UDim2.new(0.5, -325, 0.3, 0)
frame.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
frame.BorderSizePixel = 0
frame.Parent = screenGui

-- Título
local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 50)
title.Position = UDim2.new(0, 0, 0, 0)
title.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
title.Text = "Guardar script"
title.TextColor3 = Color3.fromRGB(255,255,255)
title.TextScaled = true
title.Parent = frame

-- Función de drag (PC y móvil)
local UserInputService = game:GetService("UserInputService")
local dragging = false
local dragInput
local dragStart
local startPos

local function update(input)
    local delta = input.Position - dragStart
    frame.Position = UDim2.new(
        startPos.X.Scale,
        startPos.X.Offset + delta.X,
        startPos.Y.Scale,
        startPos.Y.Offset + delta.Y
    )
end

title.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = frame.Position

        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end
end)

title.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
        dragInput = input
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if input == dragInput and dragging then
        update(input)
    end
end)

-- Función para crear sección
local function createSection(index)
    local sectionFrame = Instance.new("Frame")
    sectionFrame.Size = UDim2.new(0, 200, 1, -60)
    sectionFrame.Position = UDim2.new(0, 10 + (index-1)*210, 0, 50)
    sectionFrame.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
    sectionFrame.Parent = frame

    local textBox = Instance.new("TextBox")
    textBox.Size = UDim2.new(1, -10, 1, -90)
    textBox.Position = UDim2.new(0, 5, 0, 5)
    textBox.ClearTextOnFocus = false
    textBox.TextWrapped = true
    textBox.TextXAlignment = Enum.TextXAlignment.Left
    textBox.TextYAlignment = Enum.TextYAlignment.Top
    textBox.TextColor3 = Color3.fromRGB(0,0,0)
    textBox.BackgroundColor3 = Color3.fromRGB(255,255,255)
    textBox.MultiLine = true
    textBox.TextScaled = false
    textBox.Parent = sectionFrame

    -- Botón copiar
    local copyButton = Instance.new("TextButton")
    copyButton.Size = UDim2.new(0.48, 0, 0, 35)
    copyButton.Position = UDim2.new(0, 5, 1, -40)
    copyButton.Text = "Copiar"
    copyButton.BackgroundColor3 = Color3.fromRGB(0, 170, 255)
    copyButton.TextColor3 = Color3.fromRGB(255,255,255)
    copyButton.Parent = sectionFrame

    copyButton.MouseButton1Click:Connect(function()
        if setclipboard then
            setclipboard(textBox.Text)
        end
        print("Texto copiado del botón "..index)
    end)

    -- Botón borrar
    local clearButton = Instance.new("TextButton")
    clearButton.Size = UDim2.new(0.48, 0, 0, 35)
    clearButton.Position = UDim2.new(0.52, 0, 1, -40)
    clearButton.Text = "Borrar"
    clearButton.BackgroundColor3 = Color3.fromRGB(255, 50, 50)
    clearButton.TextColor3 = Color3.fromRGB(255,255,255)
    clearButton.Parent = sectionFrame

    clearButton.MouseButton1Click:Connect(function()
        textBox.Text = ""
        local filename = "ScriptSection"..index..".txt"
        writefile(filename, "")
        print("Sección "..index.." borrada")
    end)

    -- Cargar texto guardado
    local filename = "ScriptSection"..index..".txt"
    if isfile(filename) then
        textBox.Text = readfile(filename)
    end

    -- Guardar automáticamente cuando cambie el texto
    textBox:GetPropertyChangedSignal("Text"):Connect(function()
        writefile(filename, textBox.Text)
    end)
end

-- Crear 3 secciones
for i = 1, sections do
    createSection(i)
end
