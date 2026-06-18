local ls = require("libsyn")

-- gen: string

local function nowySynFn()
    return string.char(math.random(97,122))
end


local function seksFn(syny)
    local synyLen = #syny
    local r = ""
    for i=1, #syny[1] do
        r = r .. syny[math.random(synyLen)]:sub(i,i)
    end
    return r
end


local targetText
local targetTextLen
local targetLetters = {}
local function ocenaFn(synOutput)
    local guessLen = #synOutput
    local score = guessLen/8

    if guessLen > targetTextLen then
        score = score -((targetTextLen-guessLen)^2)/2
    end

    -- mis ordered letters counted individualy
    local aLetters = {}
    local letters = {}
    for i=1, guessLen do
        local c = synOutput:sub(i,i)

        aLetters[c] = (aLetters[c] or 0) + 1
        if c == targetText:sub(i,i) then
            score = score + 1
        else
            letters[c] = (letters[c] or 0) + 1
        end
    end

    for c, times in pairs(letters) do
        local s = 0
        if targetLetters[c] then
            if aLetters[c] >= times then
                --s = targetLetters[c]-(aLetters[c]-times)
            else
                s = (aLetters[c]-times)/2
            end
        end
        score = score + s
    end

    return score
end


local function replaceOrAdd(str, char, pos)
    return str:sub(0,pos-1) .. char .. str:sub(pos+1)
end
local function syntationFn(syn)
    if math.random() < 2/3 then
        local pos = math.random(0,#syn+1)
        -- jezeli zero to usun istatni znak
        if pos == 0 then   return syn:sub(1,-1)   end

        local los = math.random(96,122)
        return replaceOrAdd(syn, string.char(((los==96) and 32) or los), pos)
    else -- swap two random chars
        local pos0 = math.random(#syn)
        local pos1 = math.random(#syn-1)
        if pos1 >= pos0 then   pos1 = pos1 +1   end
        local firstChar = syn:sub(pos0,pos0)
        return replaceOrAdd(
            replaceOrAdd(syn, syn:sub(pos1,pos1), pos0),
            firstChar, pos1
        )
    end
end


local function akcjaSynaFn(syn)
    return syn
end


local potomki = ls.synmulacja_nowa(
    nowySynFn, seksFn, ocenaFn, syntationFn, akcjaSynaFn
)
potomki.ileSynowProkreuje = 2
potomki.ileSynowProkreujeProcent = 0
potomki.rankingMalejonco = true


-- init
potomki:spawnKalek(50)
io.write("naucz syna muwic: ")
targetText = io.read()
targetTextLen = #targetText
for i=1, targetTextLen do
    local c = targetText:sub(i,i)
    targetLetters[c] = (targetLetters[c] or 0) + 1
end


-- loop
while true do
    local syny = potomki.syny
    potomki:Generacja()
    potomki:Jugement()

    local ord = potomki:Order()
    print("\nsynowie mowiom:")
    for i=1, potomki.synCount do
        local order = ord[i]
        print(order[1], "\""..syny[order[2]]:upper().."\"")
    end

    potomki:nastempnePokolenie(false)

    io.read()
end