local ls = require("libsyn")

local function nowySynFn()
    return {
        math.random()*9+1,      -- = target
        (math.random()-.5)*9    -- = 0
    }
end

local m0, m1 = .6, .4
local function seksFn(syny)
    local s0, s1 = syny[1], syny[2]
    return {
        s0[1]*m0 + s1[1]*m1,
        s0[2]*m0 + s1[2]*m1
    }
end

local targetNum
local function ocenaFn(synOutput)
    return math.abs(targetNum - synOutput)
end

local mutationMin = .2
local mutationMax = 4
local mutationRate = 50/100
local function mutation()   -- zmutowany syn
    local a = 0
    if math.random() < mutationRate then
        local mutationMax = mutationMax + (mutationRate*25)^2
        local diff = mutationMax-mutationMin
        a = math.random()^2 * diff*2
        if a >= diff then
            a = a - 2*mutationMax
        end
        a = a + mutationMin
    end
    return a
end
local function syntationFn(syn)
    syn[1] = syn[1] + mutation()
    syn[2] = syn[2] + mutation()
    return syn
end


local losyNaGen = 4
local function akcjaSynaFn(syn)
    -- hazard karzdego syna
    local addup = 0
    for _ = 1, losyNaGen do
        addup = addup + syn[2] * 2 * math.random()^2
    end
    return syn[1] + addup/losyNaGen -- srednia
end


local potomki = ls.synmulacja_nowa(
    nowySynFn, seksFn, ocenaFn, syntationFn, akcjaSynaFn
)
potomki.ileSynowProkreuje = 2
potomki.ileSynowProkreujeProcent = 0


io.write("numer: ")
targetNum = tonumber(io.read())
potomki:spawnKalek(10)


local gen = 0
-- for gen = 1, 100 do
while true do   gen = gen +1; print("generation: "..gen)
    local synCount = potomki.synCount
    local wyniki = potomki.wyniki
    local syny = potomki.syny

    potomki:Generacja()

    -- ocenianie syna
    potomki:Jugement()

    -- srednia ocen synow wplywa na szanse na mutacje
    local srednia = 0
    local wyniki = potomki.wyniki
    for i = 1, synCount do
        srednia = srednia + wyniki[i]
    end
    srednia = srednia/synCount

    local _t, _t2, _t3 =
        math.log(srednia/(3 + 1.2-math.sqrt(mutationRate)), 2),
        (.5- (1.4*mutationRate)^2)/50,
        .001/(mutationRate +.2)^2

    print("srednia: ", srednia)
    print("mutation: ", mutationRate*100 .."% += ", _t.."% + ".. 100*_t2.."% + ".. 100*_t3.."% ", "(".._t+ 100*_t2+ _t3..")")
    mutationRate = math.min(math.max(mutationRate + _t/100 + _t2 + _t3, 0), 1) -- for i in range(0,10):

    -- najlepszy syn x2
    -- local best0 = 1
    -- for i=2, synCount do
    --     if i ~= 1 and fitness[best0] > fitness[i] then
    --         best0 = i
    --     end
    -- end
    -- local best1 = (best0 == 1 and 2) or 1
    -- for i=2, synCount do
    --     if i ~= best0 and fitness[best1] > fitness[i] then
    --         best1 = i
    --     end
    -- end

    for i = 1, synCount do
        print(i, tostring(wyniki[i]):sub(1,4), " ("..syny[i][1]..", ", syny[i][2]..")")
    end

    local order = potomki:Order()

    print("\nnajlepsi synowie: id")
    for i = 1, 10, 1 do
        local id = order[i][2]
        print("\t"..id.." ", "("..order[i][1].."| ", syny[id][1]..", ", syny[id][2]..")")
    end


    --print("nowy syn: ("..nowySyn[1]..", ", nowySyn[2]..") za "..worst)
    potomki:nastempnePokolenie()


    if io.read():sub(1,1):lower() == 'q' then
        os.exit()
    end
end