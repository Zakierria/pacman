
local TILE_SIZE = 30

local PLAYER_SPEED = 180

local WINDOW_WIDTH = 630
local WINDOW_HEIGHT = 600
 
local gameState = "menu"

local score = 0
local coinsRemaining = 0
local timeRemaining = 300

--maze, 1 = wall, 0 = free space, 2 = coins 
local maze = {
    {1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1},
    {1,0,2,0,0,2,0,1,1,1,0,0,0,0,0,0,0,0,0,0,1},
    {1,0,1,1,1,1,0,0,0,0,0,1,1,1,1,1,1,1,2,1,1},
    {1,0,0,0,0,0,0,0,1,1,1,1,0,0,0,0,0,0,0,0,1},
    {1,0,1,0,1,1,1,0,1,0,0,0,2,1,1,1,1,1,1,0,1},
    {1,0,1,0,0,0,0,0,0,0,1,1,0,0,0,0,0,0,0,0,1},
    {1,0,1,1,1,0,1,0,1,0,0,1,1,1,1,1,0,0,1,0,1},
    {1,0,0,0,0,0,1,0,1,1,0,0,1,0,0,0,0,0,1,0,1},
    {1,0,1,1,1,1,1,0,0,1,1,0,0,0,1,1,1,1,1,0,1},
    {1,0,1,0,0,0,0,0,2,0,1,1,1,2,1,2,0,0,0,0,1},
    {1,0,1,0,1,1,1,0,1,0,0,0,0,0,1,0,1,0,1,0,1},
    {1,0,1,0,0,0,1,0,0,1,0,1,0,0,1,0,1,0,1,0,1},
    {1,0,1,1,1,0,1,1,0,1,0,1,0,0,1,0,1,0,1,0,1},
    {1,0,0,0,0,0,2,0,0,1,0,1,0,0,0,0,0,0,1,0,1},
    {1,0,1,1,1,1,0,0,0,0,0,1,1,1,0,1,1,1,1,0,1},
    {1,0,0,0,2,0,0,1,1,1,0,0,0,0,2,0,0,0,0,0,1},
    {1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1}
}
--save og maze 
local originalMaze = {}

for row = 1, #maze do
    originalMaze[row] = {}

    for col = 1, #maze[row] do
        originalMaze[row][col] = maze[row][col]
    end
end


-- player
local player = {
    row = 2,
    col = 2,

    x = 2, 
    y = 2, 

    targetX = 2, 
    targetY = 2,

    moving = false,
    direction = "right"
}


-- enemy
local enemy = {
    row = 16,
    col = 19,
    moveTimer = 0
}


-- drawing fonts
local bigFont
local mediumFont
local normalFont


-- count coins
function countCoins()

    local count = 0

    for row = 1, #maze do

        for col = 1, #maze[row] do

            if maze[row][col] == 2 then
                count = count + 1
            end

        end
    end

    return count
end


-- resets game
function resetGame()

    -- restores original maze
    for row = 1, #originalMaze do

        for col = 1, #originalMaze[row] do
            maze[row][col] = originalMaze[row][col]
        end

    end

    -- resets player
    player.row = 2
    player.col = 2

    player.x = (player.col - 1) * TILE_SIZE / 2
    player.y = (player.row - 1) * TILE_SIZE / 2

    player.targetX = player.col
    player.targetY = player.row

    player.moving = false 
    --helps player from spawning in new position when pressing r ^

    -- resets enemy
    enemy.row = 16
    enemy.col = 19
    enemy.moveTimer = 0

    -- resets score and timer
    score = 0
    coinsRemaining = countCoins()
    timeRemaining = 300

    -- starts game
    gameState = "playing"
end

-- chceks if player and enemy can move 
function canMove(row, col)
    if row < 1 or row > #maze then
        return false
    end
    if col < 1 or col > #maze[row] then
        return false
    end

    -- 1 =  wall
    if maze[row][col] == 1 then
        return false
    end

    return true

end

-- collects coins 
    function collectCoin()

     if maze[player.row][player.col] == 2 then

        -- removes the coin
        maze[player.row][player.col] = 0

        -- add points
        score = score + 10

        -- decreases remaining coins
        coinsRemaining = coinsRemaining - 1


    end
    -- checks if all coins are collected
    if coinsRemaining == 0 then
        gameState = "won"
    end

end

    --moves enemy
    function moveEnemy()

    local possibleMoves = {}

    -- up
    if canMove(enemy.row - 1, enemy.col) then
        table.insert(possibleMoves, {
            row = enemy.row - 1,
            col = enemy.col
        })
    end

    -- down
    if canMove(enemy.row + 1, enemy.col) then
        table.insert(possibleMoves, {
            row = enemy.row + 1,
            col = enemy.col
        })
    end

    -- left
    if canMove(enemy.row, enemy.col - 1) then
        table.insert(possibleMoves, {
            row = enemy.row,
            col = enemy.col - 1
        })
    end

    -- right
    if canMove(enemy.row, enemy.col + 1) then
        table.insert(possibleMoves, {
            row = enemy.row,
            col = enemy.col + 1
        })
    end


    -- chooses any random/ possible direction
    local bestMove = nil
    local bestDistance = math.huge

    for i = 1, #possibleMoves do

        local move = possibleMoves[i]

        local distance =
            math.abs(move.row - player.row) +
            math.abs(move.col - player.col)

        if distance < bestDistance then
            bestDistance = distance
            bestMove = move
        end
    end

    -- move enmy 
    if bestMove ~= nil then 
        enemy.row = bestMove.row
        enemy.col = bestMove.col
    end 

end

--checks enemy colliosion 

function checkEnemyCollision()

    if enemy.row == player.row
    and enemy.col == player.col then 
        gameState = "gameover"
    end 
end 

--loads the game
    function love.load()

        love.window.setMode(
            WINDOW_WIDTH, 
            WINDOW_HEIGHT
        )

        love.window.setTitle(
            "Zee's Pac-Man Game"
        )

        bigFont = love.graphics.newFont(42)
        mediumFont = love.graphics.newFont(20)
        normalFont = love.graphics.newFont(16)


        coinsRemaining = countCoins()
        math.randomseed(os.time())
    end 

    --updates game 
    function love.update(dt)

        --only update game while playing
        if gameState ~= "playing" then 
            return 
        end 

        -- for smoother player moevemnt 
        local targetPixelX =
            (player.targetX - 1) * TILE_SIZE + TILE_SIZE / 2

        local targetPixelY =
            (player.targetY - 1) * TILE_SIZE + TILE_SIZE / 2

        local dx = targetPixelX - player.x
        local dy = targetPixelY - player.y

        local distance = math.sqrt(dx * dx + dy * dy)

        if distance > 1 then

        local moveAmount = PLAYER_SPEED * dt

        if moveAmount > distance then
            moveAmount = distance
        end

        player.x = player.x + (dx / distance) * moveAmount
        player.y = player.y + (dy / distance) * moveAmount

    else
        player.x = targetPixelX
        player.y = targetPixelY
    end

        -- teh timer 
        timeRemaining = timeRemaining - dt

        if timeRemaining <= 0 then 
            timeRemaining = 0
            gameState = "timeout"
            return 
        end 

        -- enemy moves 
        enemy.moveTimer =
            enemy.moveTimer + dt

        local enemySpeed = 0.4

-- Enemy becomes faster as time passes
        if timeRemaining < 200 then
            enemySpeed = 0.35
        end

        if timeRemaining < 100 then
             enemySpeed = 0.3
        end

        if timeRemaining < 50 then
         enemySpeed = 0.25
        end

        if enemy.moveTimer >= enemySpeed then
             moveEnemy()
            enemy.moveTimer = 0
        end

        --checks enemy coliision 
        checkEnemyCollision()
    end 

    -- keyboard controls 
    function love.keypressed(key)

        --start game 

        if gameState == "menu"
        and key == "return" then 

            resetGame()
            return 
        end 

        --restarts after game ends 
        if (
            gameState == "won"
            or gameState == "timeout"
            or gameState == "gameover"
        )
        and key == "r" then

        resetGame()
        return
    end

    -- p and r 
    if key == "p" then

        if gameState == "playing" then

            gameState = "paused"

        elseif gameState == "paused" then

            gameState = "playing"

        end
        return
    end
    -- doesn't allow movement unless playing game 
    if gameState ~= "playing" then
        return
    end

    -- up movement 
    if key == "w" then

        if canMove(player.row - 1, player.col) then
            player.row = player.row - 1
            player.targetX = player.col
            player.targetY = player.row
            player.direction = "up"
            collectCoin()
        end
    end

    -- down moevement 
    if key == "s" then

        if canMove(player.row + 1, player.col) then
        player.row = player.row + 1
        player.targetX = player.col
        player.targetY = player.row
        player.direction = "down"
        collectCoin()
        end
    end

    -- left movement 
     if key == "a" then

        if canMove(player.row, player.col - 1) then
        player.col = player.col - 1
        player.targetX = player.col
        player.targetY = player.row
        player.direction = "left"
        collectCoin()
        end
    end

    -- right movement 
    if key == "d" then

        if canMove(player.row, player.col + 1) then
        player.col = player.col + 1
        player.targetX = player.col
        player.targetY = player.row
        player.direction = "right"
        collectCoin()

        end
    end

end

--draws game 
function love.draw()

    --menu screen 
    if gameState == "menu" then 
        love.graphics.setColor(0.02, 0.02, 0.08)

        love.graphics.rectangle(
            "fill", 
            0, 0, 
            WINDOW_WIDTH, 
            WINDOW_HEIGHT
        )
        -- maze lines on menu 
        love.graphics.setColor(0.5, 0.10, 0.25)
        love.graphics.setLineWidth(2)

        love.graphics.rectangle(
            "line", 
            20, 20, 
            WINDOW_WIDTH - 40, 
            WINDOW_HEIGHT - 40
        )

        love.graphics.rectangle(
            "line", 
            28, 28, 
            WINDOW_WIDTH - 56, 
            WINDOW_HEIGHT - 56
        )
        -- SMALLER LABEL FOR UP TOP 
        love.graphics.setColor(0.3, 0.6, 1)
        love.graphics.setFont(normalFont)

        love.graphics.printf(
            "ZEE's ARCADE", 
            0, 45, 
            WINDOW_WIDTH, 
            "center"
        )
-- for main title
        love.graphics.setColor(1, 1, 0)
        love.graphics.setFont(bigFont)

        love.graphics.printf(
            "Zee's Pac-Man Game", 
            0, 85, 
            WINDOW_WIDTH, 
            "center"
        )
        --under title
        love.graphics.setFont(normalFont)

        love.graphics.setColor(1, 1, 1)

        love.graphics.printf(
            "COLLECT & SURVIVE", 
            0, 135, 
            WINDOW_WIDTH, 
            "center"
        )

         -- Pac-Man preview
        love.graphics.setColor(
            1, 1, 0
        )

        love.graphics.circle(
            "fill",
             220, 190, 25
        )

      -- Pac-Man mouth
        love.graphics.setColor(0.02, 0.02, 0.08)

        love.graphics.polygon(
            "fill",
            220, 190, 247,  180, 247,  200
        )
-- enemy preview   
        love.graphics.setColor(
            1, 0, 0
        )

        love.graphics.circle(
            "fill",
            410, 190, 25
        )

    -- enemy eyes
    love.graphics.setColor(1, 1, 1)

    love.graphics.circle(
        "fill",
        402, 185, 5
    )

    love.graphics.circle(
        "fill",
        418, 185, 5
    )

    -- enemy pupils? -- check to see if done correctly
    love.graphics.setColor(0, 0, 0)

    love.graphics.circle(
        "fill",
        403, 186, 2
    )

    love.graphics.circle(
        "fill",
        417, 186, 2
    )

    --control box 
    love.graphics.setColor(0.04, 0.08, 0.18)

    love.graphics.rectangle(
        "fill",
        40, 235, 265, 175
    )

    love.graphics.setColor(0.15, 0.35, 1)

    love.graphics.setLineWidth(2)

    love.graphics.rectangle(
        "line",
        40, 235, 265, 175
    )

    love.graphics.setColor(1, 1, 0)
    love.graphics.setFont(mediumFont)

    love.graphics.printf(
        "CONTROLS",
        40, 250, 265,
         "center"
    )

    love.graphics.setColor(1, 1, 1)
    love.graphics.setFont(normalFont)

    love.graphics.printf(
        "W A S D  -  Move",
        40, 300, 265,
        "center"
    )

    love.graphics.printf(
        "P  -  Pause / Resume",
        40, 340, 265,
        "center"
    )

    love.graphics.printf(
        "R  -  Restart",
        40, 380, 265,
        "center"
    )

-- goals box
    love.graphics.setColor(0.04, 0.08, 0.18)

    love.graphics.rectangle(
        "fill",
        325, 235, 265,  175
    )
    love.graphics.setColor(0.15, 0.35, 1)

    love.graphics.rectangle(
        "line",
        325, 235, 265, 175
    )

    love.graphics.setColor(1, 1, 0)
    love.graphics.setFont(mediumFont)

    love.graphics.printf(
        "YOUR GOAL",
        325, 260, 265,
        "center"
    )

    love.graphics.setColor(1, 1, 1)
    love.graphics.setFont(normalFont)

    love.graphics.printf(
        "Collect every coin",
        325, 300, 265,
        "center"
    )

    love.graphics.printf(
        "before time runs out.",
        325, 335, 265,
        "center"
    )

    love.graphics.printf(
        "Don't let the enemy catch you!",
        325, 375, 265,
        "center"
    )

-- start button
    love.graphics.setColor(1, 0.85, 0)

    love.graphics.rectangle(
        "fill",
        145, 425, 340, 55
    )

    love.graphics.setColor(0.02, 0.02, 0.08)

    love.graphics.setFont(mediumFont)

    love.graphics.printf(
        "PRESS ENTER TO START",
        145, 440, 340,
        "center"
    )

    -- more info 
    love.graphics.setColor(0.5, 0.6, 0.8)

    love.graphics.setFont(normalFont)

    love.graphics.printf(
        "YOU HAVE 300 SECONDS",
        0, 500,
        WINDOW_WIDTH,
        "center"
    )
    return 
    end 

    --draws maze 
    for row = 1, #maze do

        for col = 1, #maze[row] do

            local x =
                (col - 1) * TILE_SIZE
            local y =
                (row - 1) * TILE_SIZE


            -- draws the blue walls
            if maze[row][col] == 1 then

                love.graphics.setColor(
                    0.05, 0.08, 0.30
                )

                love.graphics.rectangle(
                    "fill",
                    x,
                    y,
                    TILE_SIZE,
                    TILE_SIZE
                )

            -- blue border 
            love.graphics.setColor(
                0.15, 0.35, 1
            )
            love.graphics.setLineWidth(2)

            love.graphics.rectangle(
                "line", 
                x + 1, 
                y + 1, 
                TILE_SIZE - 2, 
                TILE_SIZE - 2
            )


            -- draws yellow coins
            elseif maze[row][col] == 2 then

                love.graphics.setColor(
                    1, 0.85, 0
                )

                love.graphics.circle(
                    "fill",
                    x + TILE_SIZE / 2,
                    y + TILE_SIZE / 2,
                    7
                )

                love.graphics.setColor(
                    1, 1, 0.5
                )

                love.graphics.circle(
                    "fill", 
                    x + TILE_SIZE / 2 - 2,
                    y + TILE_SIZE / 2 - 2,
                    2
                )
-- coins will have a little highlight 
            end
        end
    end
-- draws player
    love.graphics.setColor(
        1, 1, 0
    )

    love.graphics.circle(
        "fill", 
        player.x, 
        player.y,
        TILE_SIZE / 2 - 5
    )

    --mouth 
    love.graphics.setColor(
        0.04, 0.04, 0.04
    )

    local mouthSize = 8

    if player.direction == "right" then

    love.graphics.polygon(
        "fill",
        player.x,
        player.y,
        player.x + TILE_SIZE/2,
        player.y - mouthSize,
        player.x + TILE_SIZE/2,
        player.y + mouthSize
    )

    elseif player.direction == "left" then

    love.graphics.polygon(
        "fill",
        player.x,
        player.y,
        player.x - TILE_SIZE/2,
        player.y - mouthSize,
        player.x - TILE_SIZE/2,
        player.y + mouthSize
    )

    elseif player.direction == "up" then

    love.graphics.polygon(
        "fill",
        player.x,
        player.y,
        player.x - mouthSize,
        player.y - TILE_SIZE/2,
        player.x + mouthSize,
        player.y - TILE_SIZE/2
    )

    elseif player.direction == "down" then

     love.graphics.polygon(
        "fill",
        player.x,
        player.y,
        player.x - mouthSize,
        player.y + TILE_SIZE/2,
        player.x + mouthSize,
        player.y + TILE_SIZE/2
    )
end

-- draws enemy 

    love.graphics.setColor( -- red body 
        1, 0, 0
    )

    love.graphics.circle(
        "fill", 
        (enemy.col - 1) * TILE_SIZE + TILE_SIZE / 2,
        (enemy.row - 1) * TILE_SIZE + TILE_SIZE / 2,
        TILE_SIZE / 2 - 4
    )
    -- gives enemy eyes 
    love.graphics.setColor(
        1, 1, 1
    )

    --left eye 
    love.graphics.circle(
        "fill", 
        (enemy.col - 1) * TILE_SIZE + TILE_SIZE / 2 - 5,
        (enemy.row - 1) * TILE_SIZE + TILE_SIZE / 2 - 3, 
        4
    )

    -- rigth eye 
    love.graphics.circle(
        "fill",
        (enemy.col - 1) * TILE_SIZE + TILE_SIZE / 2 + 5,
        (enemy.row - 1) * TILE_SIZE + TILE_SIZE / 2 - 3,
    4
    )

    -- black pupils
    love.graphics.setColor(
        0, 0, 0
    )

    love.graphics.circle(
        "fill", 
        (enemy.col - 1) * TILE_SIZE + TILE_SIZE / 2 - 4,
        (enemy.row - 1) * TILE_SIZE + TILE_SIZE / 2 - 2,
        2
    )

    love.graphics.circle(
         "fill",
         (enemy.col - 1) * TILE_SIZE + TILE_SIZE / 2 + 4,
         (enemy.row - 1) * TILE_SIZE + TILE_SIZE / 2 - 2,
         2
    )
        -- angry eyebrows
        love.graphics.setLineWidth(3)

    love.graphics.line(
        (enemy.col - 1) * TILE_SIZE + TILE_SIZE / 2 - 9,
        (enemy.row - 1) * TILE_SIZE + TILE_SIZE / 2 - 9,

        (enemy.col - 1) * TILE_SIZE + TILE_SIZE / 2 - 2,
        (enemy.row - 1) * TILE_SIZE + TILE_SIZE / 2 - 6
    )

    love.graphics.line(
        (enemy.col - 1) * TILE_SIZE + TILE_SIZE / 2 + 9,
        (enemy.row - 1) * TILE_SIZE + TILE_SIZE / 2 - 9,

        (enemy.col - 1) * TILE_SIZE + TILE_SIZE / 2 + 2,
        (enemy.row - 1) * TILE_SIZE + TILE_SIZE / 2 - 6
    )
    --  mouth 
    love.graphics.setColor(
        0, 0, 0
    )

    love.graphics.rectangle(
        "fill",
        (enemy.col - 1) * TILE_SIZE + TILE_SIZE / 2 - 7,
        (enemy.row - 1) * TILE_SIZE + TILE_SIZE / 2 + 5,
        14, 5
)



    love.graphics.circle(
        "fill", 
        (enemy.col - 1) * TILE_SIZE + TILE_SIZE / 2 - 5,
        (enemy.row - 1) * TILE_SIZE + TILE_SIZE / 2 - 3, 
        3
    )
    love.graphics.circle(
        "fill", 
        (enemy.col - 1) * TILE_SIZE + TILE_SIZE / 2 + 5, 
        (enemy.row - 1) * TILE_SIZE + TILE_SIZE / 2 - 3,
        3
    )

    -- hud 
    --hud background?
    love.graphics.setColor(0.02, 0.02, 0.08)

    love.graphics.rectangle(
        "fill", 
        0, 510, 
        WINDOW_WIDTH,
        90
    )

    love.graphics.setFont(normalFont)

    love.graphics.setColor(
        1, 1, 1
    )
    love.graphics.print(
        "Score: " .. score, 
        20, 535
    )
    love.graphics.print(
        "Coins: " .. coinsRemaining,
        180, 535
    )
    love.graphics.print(
        "Time: " .. math.ceil(timeRemaining), 
        340, 535
    )

    love.graphics.print(
        "P = Pause", 
        500, 535
    )

    --pause screen 
    if gameState == "paused" then

        love.graphics.setColor(
            0, 0, 0, 0.85
        )
        love.graphics.rectangle(
            "fill",
            0, 0,
            WINDOW_WIDTH,
            510
        )
        love.graphics.setFont(bigFont)

        love.graphics.setColor(
            1, 1, 1
        )
        love.graphics.printf(
            "GAME PAUSED",
            0, 170,
            WINDOW_WIDTH,
            "center"
        )
        love.graphics.setFont(mediumFont)

        love.graphics.printf(
            "Press P to Resume",
            0, 240,
            WINDOW_WIDTH,
            "center"
        )
    end

    --win screen 
    if gameState == "won" then

        love.graphics.setColor(
            0, 0, 0, 0.9
        )
        love.graphics.rectangle(
            "fill",
            0, 0,
            WINDOW_WIDTH,
            510
        )
        love.graphics.setFont(bigFont)

        love.graphics.setColor(
            1, 1, 0
        )
        love.graphics.printf(
            "YOU WIN!",
            0, 150,
            WINDOW_WIDTH,
            "center"
        )
        love.graphics.setFont(mediumFont)

        love.graphics.setColor(
            1, 1, 1
        )
        love.graphics.printf(
            "You collected all the coins!",
            0, 220,
            WINDOW_WIDTH,
            "center"
        )
        love.graphics.printf(
            "Final Score: " .. score,
            0, 260,
            WINDOW_WIDTH,
            "center"
        )
        love.graphics.printf(
            "Press R to Play Again",
            0, 310,
            WINDOW_WIDTH,
            "center"
        )
    end

    --timeout screen

    if gameState == "timeout" then

        love.graphics.setColor(
            0, 0, 0, 0.9
        )
        love.graphics.rectangle(
            "fill",
            0, 0,
            WINDOW_WIDTH,
            510
        )
        love.graphics.setFont(bigFont)

        love.graphics.setColor(
            1, 0, 0
        )
        love.graphics.printf(
            "TIME'S UP!",
            0, 150,
            WINDOW_WIDTH,
            "center"
        )
        love.graphics.setFont(mediumFont)

        love.graphics.setColor(
            1, 1, 1
        )
        love.graphics.printf(
            "You ran out of time.",
            0, 220,
            WINDOW_WIDTH,
            "center"
        )
        love.graphics.printf(
            "Final Score: " .. score,
            0, 260,
            WINDOW_WIDTH,
            "center"
        )
        love.graphics.printf(
            "Press R to Try Again",
            0, 310,
            WINDOW_WIDTH,
            "center"
        )

    end

    --gameover screen 
    if gameState == "gameover" then

        love.graphics.setColor(
            0, 0, 0, 0.85
        )

        love.graphics.rectangle(
            "fill",
            0, 0,
            WINDOW_WIDTH,
            WINDOW_HEIGHT
        )
        love.graphics.setFont(bigFont)

        love.graphics.setColor(
            1, 0, 0
        )
        love.graphics.printf(
            "YOU WERE CAUGHT!",
            0, 150,
            WINDOW_WIDTH,
            "center"
        )
        love.graphics.setFont(mediumFont)

        love.graphics.setColor(
            1, 1, 1
        )
        love.graphics.printf(
            "The enemy caught you.",
            0, 220,
            WINDOW_WIDTH,
            "center"
        )
        love.graphics.printf(
            "Press R to Try Again",
            0, 270,
            WINDOW_WIDTH,
            "center"
        )
    end
end















        




    


    




