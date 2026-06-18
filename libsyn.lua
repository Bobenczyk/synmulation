local modul = {}
local synkalsa = {
}

function modul.synmulacja_nowa(
    newMibomboSynFn,
    prokreacjaFn,
    jugementFn,
    syntationFn,
    akcjaSynaFn
)
    return setmetatable({
        syny = {},

        srakaSynow = {},
        wyniki = {},
        rankOrder = nil,

        synCount = 0,

        _akcjaSynaFn = akcjaSynaFn,         -- syn->srakaSyna

        _newSynFn = newMibomboSynFn,        -- ()->syn

        ileSynowProkreuje = 0,
        ileSynowProkreujeProcent = 0.1,
        procentKastracji = .5,
        _prokreacjaFn = prokreacjaFn,       -- [syn]->syn

        rankingMalejonco = false,
        _jugementFn = jugementFn,           -- srakaSyn->wynik
        _syntationFn = syntationFn,         -- syn->syn
    }, {__index=synkalsa})
end


function synkalsa:spawnKalek(_synCount)
    local syny = self.syny
    local newSynFn = self._newSynFn

    self.synCount = _synCount

    for i = 1, self.synCount do
        syny[i] = newSynFn()
    end
end

function synkalsa:Jugement()
    local wyniki = self.wyniki
    local jugementFn = self._jugementFn
    local srakaSynow = self.srakaSynow

    for i = 1, self.synCount do
        wyniki[i] = jugementFn(srakaSynow[i])
    end
end

local function upppp(a, b)   return a[1] < b[1]   end
local function dowwn(a, b)   return a[1] > b[1]   end
local function _order(score, len, malejonco)
    local gdfsg = {}
    for i = 1, len do
        gdfsg[i] = {score[i], i}
    end
    table.sort(gdfsg, (malejonco and dowwn) or upppp)
    return gdfsg
end
function synkalsa:Order()
    local synCount = self.synCount
    local syny = self.syny
    local wyniki = self.wyniki

    local ord = _order(wyniki, synCount, self.rankingMalejonco)
    local ranking = {}
    for i = 1, synCount do
        ranking[i] = syny[ord[i][2]]
    end

    self.rankOrder = ord
    return ord
end

function synkalsa:Generacja()
    local syny = self.syny
    local akcjaSynaFn = self._akcjaSynaFn
    local srakaSynow = self.srakaSynow

    for i = 1, self.synCount do
        srakaSynow[i] = akcjaSynaFn(syny[i])
    end
end

function synkalsa:nastempnePokolenie(nieMutuj)
    local synCount = self.synCount
    local syny = self.syny
    local ord = self.rankOrder
    local prokreacjaFn = self._prokreacjaFn

    local najlepsi = {}
    for i = 1, math.max(1, self.ileSynowProkreuje + math.ceil(self.ileSynowProkreujeProcent*synCount)) do
        najlepsi[i] = syny[ord[i][2]]
    end

    local ileWymienic = math.floor(synCount*self.procentKastracji)
    local syntationFn = self._syntationFn
    if nieMutuj then
        syntationFn = function(a)return a end
    end
    for i = 0, ileWymienic-1 do
        syny[ord[synCount-i][2]] = syntationFn(prokreacjaFn(najlepsi))
    end
end


return modul