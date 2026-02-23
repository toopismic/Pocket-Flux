-- Фон
display.setDefault("background", 0.1, 0.1, 0.1)

-- Кнопка создания нового проекта
local new = display.newRoundedRect(160, 460, 270, 90, 22)
new:setFillColor(0.2, 0.2, 0.2)
local textNew = display.newText("создать проект", 160, 460, native.systemFont, 25)

-- Поле ввода
local n = native.newTextField(160, 90, 270, 50)

-- Окно создания
local wind = display.newRoundedRect(160, 150, 290, 300, 22)
wind:setFillColor(0.2, 0.2, 0.2)

-- Кнопка "создать"
local next = display.newRoundedRect(80, 260, 90, 45, 15)
next:setFillColor(0.3, 0.3, 0.3)
local textNext = display.newText("создать", 80, 260, native.systemFont, 22)

-- Кнопка "отмена"
local back = display.newRoundedRect(240, 260, 90, 45, 15)
back:setFillColor(0.3, 0.3, 0.3)
local backt = display.newText("отмена", 240, 260, native.systemFont, 22)

-- Скрываем окно создания
n.isVisible = false
next.isVisible = false
wind.isVisible = false
back.isVisible = false
backt.isVisible = false
textNext.isVisible = false

-- Переменные
local projectName = {}
local projectGroups = {}  -- Группы для каждого проекта
local py = 0
local i = 0
local sc = false
local script1 = false
local start = false
local name = ""
local currentProjectId = 0
local scriptY = 80

-- Физика
local physics = require("physics")
physics.start()
physics.setGravity(0, 0)  -- Без гравитации по умолчанию

----------------------------------------------------------------
-- ФУНКЦИЯ ЗАПРОСА ИМЕНИ
----------------------------------------------------------------

local function askForName(callback)
    -- Создаём окно запроса имени
    local nameBg = display.newRoundedRect(160, 240, 300, 200, 22)
    nameBg:setFillColor(0.25, 0.25, 0.3)
    
    local nameField = native.newTextField(160, 220, 250, 40)
    nameField.placeholder = "Введите имя объекта"
    
    local okBtn = display.newRoundedRect(160, 280, 100, 50, 15)
    okBtn:setFillColor(0.3, 0.9, 0.2)
    local okText = display.newText("ОК", 160, 280, native.systemFont, 22)
    
    local function onOk()
        local objName = nameField.text
        if objName == "" then
            objName = "объект"
        end
        
        -- Удаляем окно
        nameBg:removeSelf()
        nameField:removeSelf()
        okBtn:removeSelf()
        okText:removeSelf()
        
        -- Вызываем callback с именем
        callback(objName)
    end
    
    okBtn:addEventListener("tap", onOk)
    nameField:addEventListener("userInput", function(event)
        if event.phase == "submitted" then
            onOk()
        end
    end)
end

----------------------------------------------------------------
-- ФУНКЦИИ ДЛЯ РАБОТЫ СО СКРИПТАМИ
----------------------------------------------------------------

-- Функция создания блока изменения X
local function createChangeXBlock(yPos, targetName, value)
    local block = display.newRoundedRect(160, yPos, 270, 50, 10)
    block:setFillColor(0.2, 0.5, 0.9)  -- Синий
    
    local text = display.newText("X: " .. targetName .. " " .. (value > 0 and "+" or "") .. value, 160, yPos, native.systemFont, 20)
    text:setFillColor(1, 1, 1)
    
    return block, text
end

-- Функция создания блока изменения Y
local function createChangeYBlock(yPos, targetName, value)
    local block = display.newRoundedRect(160, yPos, 270, 50, 10)
    block:setFillColor(0.9, 0.5, 0.2)  -- Оранжевый
    
    local text = display.newText("Y: " .. targetName .. " " .. (value > 0 and "+" or "") .. value, 160, yPos, native.systemFont, 20)
    text:setFillColor(1, 1, 1)
    
    return block, text
end

-- Функция создания объекта с физикой
local function createPhysicsObject(objType, objName)
    local obj
    local group = projectGroups[currentProjectId]
    
    if objType == "square" then
        obj = display.newRect(160, 200, 60, 60)
        obj:setFillColor(0.3, 0.9, 0.2)
    else -- circle
        obj = display.newCircle(160, 200, 30)
        obj:setFillColor(0.9, 0.3, 0.3)
    end
    
    -- Добавляем физику
    physics.addBody(obj, "dynamic", { 
        density = 1.0, 
        friction = 0.3, 
        bounce = 0.5,
        radius = objType == "circle" and 30 or nil
    })
    
    obj.name = objName
    obj.type = objType
    obj.id = objName
    
    -- Добавляем в группу проекта
    if group then
        group:insert(obj)
    end
    
    -- Текст с именем
    local nameText = display.newText(objName, obj.x, obj.y - 40, native.systemFont, 16)
    nameText:setFillColor(1, 1, 1)
    if group then group:insert(nameText) end
    
    return obj, nameText
end

-- Обновлённая функция создания квадрата
local function createSquare()
    askForName(function(objName)
        scriptY = scriptY + 70
        local scriptBlock = display.newRoundedRect(160, scriptY, 270, 60, 15)
        scriptBlock:setFillColor(0.3, 0.9, 0.2)
        
        local scriptText = display.newText("■ " .. objName, 160, scriptY, native.systemFont, 24)
        scriptText:setFillColor(1, 1, 1)
        
        -- Добавляем возможность перетаскивания
        scriptBlock:addEventListener("touch", function(event)
            if event.phase == "moved" then
                scriptBlock.y = event.y
                scriptText.y = event.y
            end
        end)
        
        -- При нажатии создаём объект
        scriptBlock:addEventListener("tap", function()
            createPhysicsObject("square", objName)
        end)
        
        script1 = true
    end)
end

-- Обновлённая функция создания круга
local function createCircle()
    askForName(function(objName)
        scriptY = scriptY + 70
        local scriptBlock = display.newRoundedRect(160, scriptY, 270, 60, 15)
        scriptBlock:setFillColor(0.9, 0.3, 0.3)
        
        local scriptText = display.newText("● " .. objName, 160, scriptY, native.systemFont, 24)
        scriptText:setFillColor(1, 1, 1)
        
        -- Добавляем возможность перетаскивания
        scriptBlock:addEventListener("touch", function(event)
            if event.phase == "moved" then
                scriptBlock.y = event.y
                scriptText.y = event.y
            end
        end)
        
        -- При нажатии создаём объект
        scriptBlock:addEventListener("tap", function()
            createPhysicsObject("circle", objName)
        end)
        
        script1 = true
    end)
end

-- Функция создания блока изменения X
local function createXBlock()
    askForName(function(targetName)
        -- Запрашиваем значение
        local valBg = display.newRoundedRect(160, 240, 300, 200, 22)
        valBg:setFillColor(0.25, 0.25, 0.3)
        
        local valField = native.newTextField(160, 220, 250, 40)
        valField.placeholder = "Введите смещение X"
        valField.inputType = "number"
        
        local okBtn = display.newRoundedRect(160, 280, 100, 50, 15)
        okBtn:setFillColor(0.2, 0.5, 0.9)
        local okText = display.newText("ОК", 160, 280, native.systemFont, 22)
        
        local function onOk()
            local value = tonumber(valField.text) or 0
            scriptY = scriptY + 60
            createChangeXBlock(scriptY, targetName, value)
            
            valBg:removeSelf()
            valField:removeSelf()
            okBtn:removeSelf()
            okText:removeSelf()
        end
        
        okBtn:addEventListener("tap", onOk)
        valField:addEventListener("userInput", function(event)
            if event.phase == "submitted" then
                onOk()
            end
        end)
    end)
end

-- Функция создания блока изменения Y
local function createYBlock()
    askForName(function(targetName)
        -- Запрашиваем значение
        local valBg = display.newRoundedRect(160, 240, 300, 200, 22)
        valBg:setFillColor(0.25, 0.25, 0.3)
        
        local valField = native.newTextField(160, 220, 250, 40)
        valField.placeholder = "Введите смещение Y"
        valField.inputType = "number"
        
        local okBtn = display.newRoundedRect(160, 280, 100, 50, 15)
        okBtn:setFillColor(0.9, 0.5, 0.2)
        local okText = display.newText("ОК", 160, 280, native.systemFont, 22)
        
        local function onOk()
            local value = tonumber(valField.text) or 0
            scriptY = scriptY + 60
            createChangeYBlock(scriptY, targetName, value)
            
            valBg:removeSelf()
            valField:removeSelf()
            okBtn:removeSelf()
            okText:removeSelf()
        end
        
        okBtn:addEventListener("tap", onOk)
        valField:addEventListener("userInput", function(event)
            if event.phase == "submitted" then
                onOk()
            end
        end)
    end)
end

-- Функция тестового запуска
local function startGame(event)
    -- Очищаем старые объекты
    local group = projectGroups[currentProjectId]
    if group then
        for i = group.numChildren, 1, -1 do
            local child = group[i]
            if child and child.name then  -- Если это объект с именем
                -- Оставляем, они уже созданы
            end
        end
    end
    
    -- Включаем гравитацию для теста
    physics.setGravity(0, 9.8)
    
    -- Кнопка остановки
    local stopBtn = display.newRoundedRect(290, 100, 60, 40, 10)
    stopBtn:setFillColor(0.9, 0.2, 0.2)
    local stopText = display.newText("STOP", 290, 100, native.systemFont, 16)
    
    local function stopTest()
        physics.setGravity(0, 0)
        stopBtn:removeSelf()
        stopText:removeSelf()
    end
    
    stopBtn:addEventListener("tap", stopTest)
end

----------------------------------------------------------------
-- ФУНКЦИЯ МЕНЮ ВЫБОРА ДЕЙСТВИЙ
----------------------------------------------------------------

local function showActionMenu()
    -- Создаём меню выбора
    local menuBg = display.newRoundedRect(160, 200, 300, 400, 22)
    menuBg:setFillColor(0.25, 0.25, 0.3)
    
    -- Кнопка "Квадрат"
    local squareBtn = display.newRoundedRect(160, 80, 260, 50, 15)
    squareBtn:setFillColor(0.3, 0.9, 0.2)
    local squareText = display.newText("■ создать квадрат", 160, 80, native.systemFont, 22)
    
    -- Кнопка "Круг"
    local circleBtn = display.newRoundedRect(160, 140, 260, 50, 15)
    circleBtn:setFillColor(0.9, 0.3, 0.3)
    local circleText = display.newText("● создать круг", 160, 140, native.systemFont, 22)
    
    -- Кнопка "Изменить X"
    local xBtn = display.newRoundedRect(160, 200, 260, 50, 15)
    xBtn:setFillColor(0.2, 0.5, 0.9)
    local xText = display.newText("↔ изменить X", 160, 200, native.systemFont, 22)
    
    -- Кнопка "Изменить Y"
    local yBtn = display.newRoundedRect(160, 260, 260, 50, 15)
    yBtn:setFillColor(0.9, 0.5, 0.2)
    local yText = display.newText("↕ изменить Y", 160, 260, native.systemFont, 22)
    
    -- Кнопка "Закрыть"
    local closeBtn = display.newRoundedRect(160, 330, 260, 50, 15)
    closeBtn:setFillColor(0.4, 0.4, 0.4)
    local closeText = display.newText("закрыть", 160, 330, native.systemFont, 22)
    
    -- Обработчики
    local function onSquareClick()
        createSquare()
        menuBg:removeSelf()
        squareBtn:removeSelf()
        squareText:removeSelf()
        circleBtn:removeSelf()
        circleText:removeSelf()
        xBtn:removeSelf()
        xText:removeSelf()
        yBtn:removeSelf()
        yText:removeSelf()
        closeBtn:removeSelf()
        closeText:removeSelf()
    end
    
    local function onCircleClick()
        createCircle()
        menuBg:removeSelf()
        squareBtn:removeSelf()
        squareText:removeSelf()
        circleBtn:removeSelf()
        circleText:removeSelf()
        xBtn:removeSelf()
        xText:removeSelf()
        yBtn:removeSelf()
        yText:removeSelf()
        closeBtn:removeSelf()
        closeText:removeSelf()
    end
    
    local function onXClick()
        createXBlock()
        menuBg:removeSelf()
        squareBtn:removeSelf()
        squareText:removeSelf()
        circleBtn:removeSelf()
        circleText:removeSelf()
        xBtn:removeSelf()
        xText:removeSelf()
        yBtn:removeSelf()
        yText:removeSelf()
        closeBtn:removeSelf()
        closeText:removeSelf()
    end
    
    local function onYClick()
        createYBlock()
        menuBg:removeSelf()
        squareBtn:removeSelf()
        squareText:removeSelf()
        circleBtn:removeSelf()
        circleText:removeSelf()
        xBtn:removeSelf()
        xText:removeSelf()
        yBtn:removeSelf()
        yText:removeSelf()
        closeBtn:removeSelf()
        closeText:removeSelf()
    end
    
    local function onCloseClick()
        menuBg:removeSelf()
        squareBtn:removeSelf()
        squareText:removeSelf()
        circleBtn:removeSelf()
        circleText:removeSelf()
        xBtn:removeSelf()
        xText:removeSelf()
        yBtn:removeSelf()
        yText:removeSelf()
        closeBtn:removeSelf()
        closeText:removeSelf()
    end
    
    squareBtn:addEventListener("tap", onSquareClick)
    circleBtn:addEventListener("tap", onCircleClick)
    xBtn:addEventListener("tap", onXClick)
    yBtn:addEventListener("tap", onYClick)
    closeBtn:addEventListener("tap", onCloseClick)
end

----------------------------------------------------------------
-- ФУНКЦИЯ ОТКРЫТИЯ ПРОЕКТА
----------------------------------------------------------------

function op(event)
    local projectId = event.target.id
    currentProjectId = projectId
    
    n.isVisible = false
    next.isVisible = false
    wind.isVisible = false
    back.isVisible = false
    backt.isVisible = false
    textNext.isVisible = false
    event.target.isVisible = false
    new.isVisible = false
    textNew.isVisible = false
    
    -- Создаём группу для проекта, если её нет
    if not projectGroups[projectId] then
        projectGroups[projectId] = display.newGroup()
    end
    
    -- Фон редактора
    local dd = display.newRect(160, 200, 1000, 1000)
    dd:setFillColor(0.1, 0.1, 0.1)
    
    -- Кнопка создания скрипта
    local newSc = display.newRoundedRect(160, 470, 270, 90, 22)
    newSc:setFillColor(0.2, 0.2, 0.2)
    local textSc = display.newText("➕ добавить действие", 160, 470, native.systemFont, 24)
    
    -- Кнопка тестового запуска
    local startb = display.newCircle(290, 50, 25)
    startb:setFillColor(0.4, 0.8, 0.4)
    local textb1 = display.newText("▶", 290, 50, native.systemFont, 20)
    textb1:setFillColor(1, 1, 1)
    
    -- Кнопка назад
    local backBtn = display.newRoundedRect(30, 30, 60, 40, 10)
    backBtn:setFillColor(0.4, 0.4, 0.4)
    local backText = display.newText("←", 30, 30, native.systemFont, 30)
    
    -- Обработчики
    newSc:addEventListener("tap", showActionMenu)
    startb:addEventListener("tap", startGame)
    
    -- Функция возврата
    local function goBack()
        dd:removeSelf()
        newSc:removeSelf()
        textSc:removeSelf()
        startb:removeSelf()
        textb1:removeSelf()
        backBtn:removeSelf()
        backText:removeSelf()
        
        new.isVisible = true
        textNew.isVisible = true
        event.target.isVisible = true
    end
    
    backBtn:addEventListener("tap", goBack)
    
    -- Сбрасываем позицию скриптов
    scriptY = 80
end

----------------------------------------------------------------
-- ФУНКЦИЯ СОЗДАНИЯ ПРОЕКТА
----------------------------------------------------------------

function nextp(event)
    n.isVisible = false
    next.isVisible = false
    wind.isVisible = false
    back.isVisible = false
    backt.isVisible = false
    textNext.isVisible = false

    py = py + 85
    i = i + 1
    name = n.text
    projectName[i] = name
    
    local project2 = display.newRoundedRect(160, py, 270, 70, 22)
    project2:setFillColor(0.3, 0.3, 0.3)
    project2.id = i
    project2:toBack()
    
    if name == "" then
        local ProText2 = display.newText("проект "..i, 160, py, native.systemFont, 30)
        projectName[i] = "проект "..i
    else
        local ProText = display.newText(projectName[i], 160, py, native.systemFont, 30)
    end
    
    n.text = ""
    
    -- Добавляем обработчик открытия проекта
    project2:addEventListener("tap", op)
end

----------------------------------------------------------------
-- ФУНКЦИИ УПРАВЛЕНИЯ ОКНОМ СОЗДАНИЯ
----------------------------------------------------------------

function newPro(event)
    n.isVisible = true
    wind.isVisible = true
    next.isVisible = true
    back.isVisible = true
    backt.isVisible = true
    textNext.isVisible = true

    local function backing(event)
        n.isVisible = false
        next.isVisible = false
        wind.isVisible = false
        back.isVisible = false
        backt.isVisible = false
        textNext.isVisible = false
        n.text = ""
    end

    next:removeEventListener("tap", nextp)
    back:removeEventListener("tap", backing)
    
    next:addEventListener("tap", nextp)
    back:addEventListener("tap", backing)
end

-- Добавляем обработчики
new:addEventListener("tap", newPro)

print("✅ Загружено! Есть группы, физика, имена и изменение X/Y")