-- Blackjack Solo for CC:Tweaked
-- Runs on one computer with a modem, the bank server, and one floppy drive.

local bankAtm = "casino_1"
local bankSide = "left"
local bankServer = 6829
local monitorSide = "top"
local responseTimeout = 5

local suits = {"S", "H", "D", "C"}
local ranks = {
    {"A", 1}, {"2", 2}, {"3", 3}, {"4", 4}, {"5", 5}, {"6", 6},
    {"7", 7}, {"8", 8}, {"9", 9}, {"10", 10}, {"J", 10},
    {"Q", 10}, {"K", 10}
}

local sounds = {
    bust = {"basedrum", {12, 8}},
    win = {"pling", {16, 20}},
    lose = {"bass", {8, 5}},
    push = {"bell", {12, 12}}
}
local speaker = peripheral.find("speaker")
local monitor = peripheral.wrap(monitorSide)

if not monitor or type(monitor.setTextScale) ~= "function" then
    monitor = nil
    for _, name in ipairs(peripheral.getNames()) do
        if peripheral.getType(name) == "monitor" then
            monitor = peripheral.wrap(name)
            monitorSide = name
            break
        end
    end
end

if monitor then
    monitor.setTextScale(0.5)
    monitor.setBackgroundColor(colors.black)
    monitor.setTextColor(colors.white)
    monitor.clear()
    monitor.setCursorPos(1, 1)
    monitor.write("BLACKJACK SOLO - TOUCH")
    term.redirect(monitor)
    term.setBackgroundColor(colors.black)
    term.setTextColor(colors.white)
    term.clear()
    term.setCursorPos(1, 1)
    term.write("BLACKJACK SOLO - TOUCH")
else
    print("Kein Monitor erkannt. Erwartet: Monitor oben oder ein erreichbares Monitor-Peripheral.")
    print("Erkannte Peripherals: " .. table.concat(peripheral.getNames(), ", "))
end

local function playSound(name)
    local sound = sounds[name]
    if not speaker or not sound then return end
    for _, pitch in ipairs(sound[2]) do
        speaker.playNote(sound[1], 1, pitch)
        sleep(0.12)
    end
end

local function bankRequest(message, expected)
    rednet.send(bankServer, message, "banking")
    local sender, response = rednet.receive("banking", responseTimeout)
    if sender ~= bankServer or type(response) ~= "table" or response[1] ~= expected then
        return false, "Keine Antwort vom Bankserver."
    end
    return response[2], response[3]
end

local function getBalance(account, pin)
    return bankRequest({"bal", account, bankAtm, pin}, "balR")
end

local function withdraw(account, amount, pin)
    return bankRequest({"wit", account, amount, bankAtm, pin}, "witR")
end

local function deposit(account, amount, pin)
    return bankRequest({"dep", account, amount, bankAtm, pin}, "depR")
end

local function total(hand)
    local value, aces = 0, 0
    for _, card in ipairs(hand) do
        value = value + card.value
        if card.rank == "A" then aces = aces + 1 end
    end
    while value <= 11 and aces > 0 do
        value = value + 10
        aces = aces - 1
    end
    return value
end

local function newDeck()
    local deck = {}
    for _, suit in ipairs(suits) do
        for _, rank in ipairs(ranks) do
            deck[#deck + 1] = {rank = rank[1], value = rank[2], suit = suit}
        end
    end
    for i = #deck, 2, -1 do
        local j = math.random(i)
        deck[i], deck[j] = deck[j], deck[i]
    end
    return deck
end

local function draw(deck, hand)
    hand[#hand + 1] = table.remove(deck)
end

local function handText(hand, hideHoleCard)
    local cards = {}
    for i, card in ipairs(hand) do
        if hideHoleCard and i == 2 then
            cards[#cards + 1] = "[??]"
        else
            cards[#cards + 1] = "[" .. card.rank .. card.suit .. "]"
        end
    end
    return table.concat(cards, " ")
end

local function drawTouchCell(label, column, row, background)
    local width = term.getSize()
    local left = math.floor((column - 1) * width / 3) + 1
    local right = math.floor(column * width / 3)
    local cellWidth = right - left + 1
    local text = tostring(label)
    local textX = left + math.max(0, math.floor((cellWidth - #text) / 2))

    term.setBackgroundColor(background or colors.gray)
    term.setTextColor(colors.white)
    term.setCursorPos(left, row)
    term.write(string.rep(" ", cellWidth))
    term.setCursorPos(textX, row)
    term.write(text)
    term.setBackgroundColor(colors.black)
end

local function touchNumber(prompt, masked)
    local value = ""
    local width, height = term.getSize()
    local firstKeyRow = height - 3

    while true do
        term.setBackgroundColor(colors.black)
        term.setTextColor(colors.white)
        term.clear()
        term.setCursorPos(1, 1)
        print("=== BLACKJACK SOLO ===")
        print(prompt)
        term.setCursorPos(1, 4)
        write("Eingabe: ")
        write(masked and string.rep("*", #value) or value)

        local labels = {
            {"1", "2", "3"},
            {"4", "5", "6"},
            {"7", "8", "9"},
            {"DEL", "0", "OK"}
        }
        for row = 1, 4 do
            for column = 1, 3 do
                drawTouchCell(labels[row][column], column, firstKeyRow + row - 1)
            end
        end

        local event, side, x, y = os.pullEvent("monitor_touch")
        if side == monitorSide and y >= firstKeyRow and y < firstKeyRow + 4 then
            local column = math.min(3, math.floor((x - 1) * 3 / width) + 1)
            local row = y - firstKeyRow + 1
            if row <= 3 then
                value = value .. labels[row][column]
            elseif column == 1 then
                value = string.sub(value, 1, #value - 1)
            elseif column == 2 then
                value = value .. "0"
            else
                return value
            end
        end
    end
end

local function readInput(prompt, masked)
    if monitor then
        return touchNumber(prompt, masked)
    end
    write(prompt .. " ")
    return read(masked and "*" or nil)
end

local function chooseAction(canDouble)
    if not monitor then
        write("h = Karte, s = Halten")
        if canDouble then write(", d = Verdoppeln") end
        write("\nDeine Wahl: ")
        return string.lower(read())
    end

    local _, height = term.getSize()
    drawTouchCell("KARTE", 1, height, colors.gray)
    drawTouchCell("HALTEN", 2, height, colors.green)
    drawTouchCell(canDouble and "DOPPELN" or "--", 3, height, canDouble and colors.orange or colors.gray)
    while true do
        local event, side, x, y = os.pullEvent("monitor_touch")
        if side == monitorSide and y == height then
            local column = math.min(3, math.floor((x - 1) * 3 / term.getSize()) + 1)
            if column == 1 then return "h" end
            if column == 2 then return "s" end
            if column == 3 and canDouble then return "d" end
        end
    end
end

local function waitForTouchOrEnter()
    if not monitor then
        print("\nTaste Enter für weiter.")
        read()
        return
    end

    local width, height = term.getSize()
    term.setCursorPos(1, height)
    term.setBackgroundColor(colors.green)
    term.setTextColor(colors.white)
    term.write(string.rep(" ", width))
    term.setCursorPos(math.max(1, math.floor((width - 13) / 2)), height)
    term.write("WEITER (TOUCH)")
    term.setBackgroundColor(colors.black)
    while true do
        local event, side, x, y = os.pullEvent("monitor_touch")
        if side == monitorSide and y == height then return end
    end
end

local function showTable(playerHand, dealerHand, hideHoleCard, wager, balance)
    term.setBackgroundColor(colors.black)
    term.setTextColor(colors.white)
    term.clear()
    term.setCursorPos(1, 1)
    print("=== BLACKJACK SOLO ===")
    print("Konto: " .. tostring(balance) .. "   Einsatz: " .. tostring(wager))
    print("")
    print("Dealer: " .. handText(dealerHand, hideHoleCard))
    if not hideHoleCard then print("Punkte: " .. total(dealerHand)) end
    print("")
    print("Du:     " .. handText(playerHand, false))
    print("Punkte: " .. total(playerHand))
    print("")
end

local function readBet(balance)
    while true do
        local amount = tonumber(readInput("Einsatz (0 zum Beenden):", false))
        if amount and amount == math.floor(amount) and amount >= 0 and amount <= balance then
            return amount
        end
        print("Bitte einen ganzen Betrag zwischen 0 und " .. tostring(balance) .. " eingeben.")
    end
end

local function waitForAccount()
    term.clear()
    print("=== BLACKJACK SOLO ===")
    print("Lege deine Bank-Floppy ein, um zu starten.")
    while true do
        local event, side = os.pullEvent("disk")
        local account = disk.getID(side)
        disk.eject(side)
        if account then return account end
        print("Diese Floppy hat keine Bankkonto-ID. Bitte eine andere einlegen.")
    end
end

local function playRound(account, pin, balance)
    local wager = readBet(balance)
    if wager == 0 then return false, balance end

    local success, result = withdraw(account, wager, pin)
    if not success then
        print("Einsatz konnte nicht abgebucht werden: " .. tostring(result))
        sleep(2)
        return true, balance
    end

    balance = balance - wager
    local deck = newDeck()
    local playerHand, dealerHand = {}, {}
    draw(deck, playerHand)
    draw(deck, dealerHand)
    draw(deck, playerHand)
    draw(deck, dealerHand)

    local doubled = false
    while total(playerHand) < 21 do
        showTable(playerHand, dealerHand, true, wager, balance)
        local canDouble = #playerHand == 2 and balance >= wager
        local choice = chooseAction(canDouble)
        if choice == "h" then
            draw(deck, playerHand)
        elseif choice == "s" then
            break
        elseif choice == "d" and #playerHand == 2 and balance >= wager then
            local doubleOK, doubleResult = withdraw(account, wager, pin)
            if doubleOK then
                balance = balance - wager
                wager = wager * 2
                doubled = true
                draw(deck, playerHand)
                break
            else
                print("Verdoppeln nicht möglich: " .. tostring(doubleResult))
                sleep(2)
            end
        else
            print("Bitte h, s oder d eingeben.")
            sleep(1)
        end
    end

    local outcome, payout
    if total(playerHand) > 21 then
        outcome, payout = "bust", 0
    else
        while total(dealerHand) < 17 do draw(deck, dealerHand) end
        if total(dealerHand) > 21 or total(playerHand) > total(dealerHand) then
            outcome = "win"
            payout = wager + math.floor(wager * 0.95)
        elseif total(playerHand) == total(dealerHand) then
            outcome, payout = "push", wager
        else
            outcome, payout = "lose", 0
        end
    end

    showTable(playerHand, dealerHand, false, wager, balance)
    if outcome == "bust" then
        print("Bust! Du hast den Einsatz verloren.")
    elseif outcome == "win" then
        print("Gewonnen! Auszahlung: " .. tostring(payout))
    elseif outcome == "push" then
        print("Push! Dein Einsatz wird zurückgegeben.")
    else
        print("Verloren. Der Dealer gewinnt.")
    end
    playSound(outcome)

    if payout > 0 then
        local paid, depositResult = deposit(account, payout, pin)
        if paid then
            balance = balance + payout
            print("Auszahlung gebucht. Kontostand: " .. tostring(balance))
        else
            print("Auszahlung fehlgeschlagen: " .. tostring(depositResult))
        end
    end
    if doubled then print("(Verdoppelt gespielt)") end
    waitForTouchOrEnter()
    return true, balance
end

if not peripheral.find("modem") then
    error("Für die Verbindung zum Bankserver wird ein Modem benötigt.")
end
rednet.open(bankSide)
math.randomseed(os.epoch("utc"))

while true do
    local account = waitForAccount()
    term.clear()
    print("Bankkonto: " .. tostring(account))
    local pin = readInput("PIN (5 Ziffern):", true)
    if not string.match(pin, "^%d%d%d%d%d$") then
        print("Die PIN muss genau 5 Ziffern haben.")
        sleep(2)
    else
        local success, balance = getBalance(account, pin)
        if success then
            local keepPlaying = true
            while keepPlaying do
                local continueGame
                continueGame, balance = playRound(account, pin, tonumber(balance) or 0)
                keepPlaying = continueGame and balance > 0
            end
        else
            print("Bankkonto nicht erreichbar: " .. tostring(balance))
            sleep(2)
        end
    end
end
