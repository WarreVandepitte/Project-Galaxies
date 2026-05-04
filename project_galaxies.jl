include("Module_punten.jl")
using .Punten
using GLMakie

# functies die teken

""" tekent een grid van n op n """
function speelveld(n)
    # horizontale lijnen
    for x in 2:2:2n-2
        lines!([0, 2n], [x, x], color = :black) # lines!(x: [start, eind], y : [start, eind] )
    end
    # verticale lijnen
    for y in 2:2:2n-2
        lines!([y, y], [0, 2n], color = :black)
    end
    # dikkere randen bord
    lines!([0, 2n], [0, 0], color = :black, linewidth = 3) # onderrand
    lines!([0, 2n], [2n, 2n], color = :black, linewidth = 3) # bovenrand
    lines!([0, 0], [0, 2n], color = :black, linewidth = 3) # linkerrand
    lines!([2n, 2n], [0, 2n], color = :black, linewidth = 3) # rechterrand  
end
 """ tekent een cirkel op een gegeven locatie met een gegeven straal """
function ster(vak::Punt, straal,ax)
    scatter!(ax, vak.x, vak.y; markersize = straal, color = :grey)
end
""" tekent figuur adhv coordinaten die zich een een array bevinden """
function teken_fig(punten)
    for punt in punten # lines!(x: [start, eind], y : [start, eind] )
        if punt - Punt(0,2) ∉ punten
            lines!([punt.x - 1 ,punt.x + 1],[punt.y - 1 ,punt.y - 1],color = :red, linewidth = 3) # onderrand
        end
        if punt + Punt(0,2) ∉ punten
            lines!([punt.x - 1 ,punt.x + 1],[punt.y + 1 ,punt.y + 1],color = :red, linewidth = 3) # bovenrand
        end
        if punt - Punt(2,0) ∉ punten
            lines!([punt.x - 1 ,punt.x - 1],[punt.y - 1 ,punt.y + 1],color = :red, linewidth = 3) # linkerrand
        end
        if punt + Punt(2,0) ∉ punten
            lines!([punt.x + 1 ,punt.x + 1],[punt.y - 1 ,punt.y + 1],color = :red, linewidth = 3) # rechterrand
        end
    end
end
""" lost een spelbord op door alle galaxies te tekenen """
function oplossen(galaxies)
    for gal in galaxies
        teken_fig(gal.fig)
    end
end

# functies die het spel voorbereiden en oplosbaar maken

struct Galaxie
    index::Int64
    cen::Punt
    fig::Vector
end

""" controleert of galaxie kan uitbereiden door punt te controleren of het punt aan alle voorwaarden voldoet """
function uitbreidbaar(punt::Punt,galaxie::Galaxie,grootte,bord)
    in_bord(co::Punt) = 0 < co.x < 2grootte && 0 < co.y < 2grootte # maakt fun die controleert of punt in spelbord ligt
    punt_sym = sym_punt(punt,galaxie.cen) # spiegelt het punt rond het centrum van de galaxie
    return (in_bord(punt) && in_bord(punt_sym) # controleert of de punten binnen het veld ligt
     && bord[punt.x ÷ 2 + 1,punt.y ÷ 2 + 1] == 0 && bord[punt_sym.x ÷ 2 + 1,punt_sym.y ÷ 2 + 1] == 0) # controleert of er nog geen ander stuk galaxie op die plaats ligt
end
""" bereidt een geven galaxie uit indien mogelijk """
function uitbreiden!(galaxie::Galaxie,bord,grootte)
    kanidaten = []
    for punt in galaxie.fig
        for verplaatsing in [Punt(2,0), Punt(0,2), Punt(-2,0), Punt(0,-2)]
            kanidaat = punt + verplaatsing
            if uitbreidbaar(kanidaat,galaxie,grootte,bord)
                push!(kanidaten,kanidaat)
            end
        end
    end

    if isempty(kanidaten)
        return false
    end
    uitbreiding = rand(kanidaten)
    sym_uitbreiding = sym_punt(uitbreiding,galaxie.cen)

    bord[uitbreiding.x ÷ 2 + 1,uitbreiding.y ÷ 2 + 1] = galaxie.index
    bord[sym_uitbreiding.x ÷ 2 + 1,sym_uitbreiding.y ÷ 2 + 1] = galaxie.index

    push!(galaxie.fig,uitbreiding)
    push!(galaxie.fig,sym_uitbreiding)

    return true
end
""" bereidt alle galaxies te gelijk uit """
function uitbreiden_alle(galaxies,bord,grootte)
    progress = true
    while progress
        progress = false
        for gal in galaxies
            progress = progress || uitbreiden!(gal,bord,grootte)
        end
    end
end
""" maakt een centrum locatie aan """
function maak_centrum(grootte,galaxies)    
    for _ in 1:15
        centrum = Punt(rand(1:2grootte-1), rand(1:2grootte-1))
        if all(dist2(centrum, g.cen) > (grootte ÷ 2)^2 for g in galaxies)
            return centrum
        end
    end
     # stel geen goed punt, dan maar random
    return Punt(rand(1:2grootte-1), rand(1:2grootte-1))
end
""" maakt een verzameling van galaxies die het bord vult """
function maak_gal(grootte,bord)
    galaxies = []
    for i in 1:grootte
        centrum = maak_centrum(grootte,galaxies)
        if centrum.x % 2 == 1 && centrum.y % 2 == 1
            start_fig = [centrum]
        elseif centrum.x % 2 == 1
            start_fig= [centrum + Punt(0,1), centrum - Punt(0,1)]
        elseif centrum.y % 2 == 1
            start_fig = [centrum + Punt(1,0), centrum - Punt(1,0)]
        else
            start_fig = [centrum + Punt(1,1), centrum + Punt(1,-1),centrum + Punt(-1,1), centrum - Punt(1,1)]
        end
        galaxie = Galaxie(i,centrum,start_fig)
        for punt in start_fig
            bord[punt.x ÷ 2 + 1,punt.y ÷ 2 + 1] = i
        end
        push!(galaxies,galaxie)
    end
    uitbreiden_alle(galaxies,bord,grootte)
    return galaxies
end
""" kijkt of de rechthoek bestaat van het geval waar ik mij bevindt """
function bestaat(start,zone,hoogte,lengte)
    for dy in 0:hoogte-1
        for dx in 0:lengte-1
            if start + CartesianIndex(dx,dy) ∉ zone
                return false
            end
        end
    end
    return true  
end
""" vult de gaten die nog geen galaxaies bevatten in het bord na (maak gal) """
function vul_gaten(galxies, bord)
    while findall(==(0),bord) != Int64[]
        max_index = maximum(bord)
        leeg = findall(==(0),bord)
        vak_leeg = leeg[1]
        lengte = 1
        hoogte = 1
        while bestaat(vak_leeg,leeg,hoogte,lengte)
            if bestaat(vak_leeg,leeg,hoogte,lengte+1)
                lengte += 1
            elseif bestaat(vak_leeg,leeg,hoogte+1,lengte)
                hoogte += 1
            else
                break
            end
        end
        start_punt = Punt(2vak_leeg[1] - 1,2vak_leeg[2] - 1)
        centrum = start_punt + Punt(lengte-1,hoogte-1)
        figuur = []
        for i in 0:lengte-1
            for j in 0:hoogte-1
                extra = start_punt + Punt(2i,2j)
                push!(figuur,extra)
            end
        end
        # voeg de haalbare rechthoek toe als extra galaxie
        galaxie = Galaxie(max_index + 1,centrum,figuur)
        push!(galxies,galaxie)
        for p in figuur
            bord[p.x ÷ 2 + 1, p.y ÷ 2 + 1] = galaxie.index
        end
    end
end
""" controleert of een gemaakt bord geldig is, vanaf dat het geldig is -> false """
function controle_ongeldig(galaxies)
    gebruikt = []
    for galaxie in galaxies
        for punt in galaxie.fig
            if punt ∈ gebruikt
                return true
            else
                push!(gebruikt,punt)
            end
        end
    end
    return false
end
""" maakt een speelbord aan, raster en cirkels, geeft het bord en de galaxies terug """
function spelbord(n)
    veld = Figure() # maakt opslagplek aan van tekening (zoals Turtle, maar dan van Makie)
    ax = Axis(veld[1, 1], # doel?
    aspect = DataAspect(), # zelfde schaal op x en y as
    limits = (0, 2n, 0, 2n)) 
    hidedecorations!(ax) # verwijderd assen labels
    speelveld(n)
    bord = fill(0,n,n)
    galaxies = maak_gal(n,bord)
    vul_gaten(galaxies,bord)
    while controle_ongeldig(galaxies)
        bord = fill(0,n,n)
        galaxies = maak_gal(n,bord)
        vul_gaten(galaxies,bord)
    end
    for gal in galaxies
        ster(gal.cen,400/n,ax)
    end
    display(veld)
    return galaxies, bord
end


# interactie visuals

# controle winst -> meerdere soms meerdere opties
# vanaf vak sym -> andere kleur

# to do

# - interactie
#     - aanklikken (vak / lijn?)
#     - doorgeven naar iets zodat het weet hoever van opgelost
# - controle opgelost -> hoe interactie opslaan buiten juist van kleur veranderen
# - menu
# - spelbord updaten zodat intercatie enco mee geintegreerd
# - bonus: serialize -> om spel op te slaan en later voort te doen

# spel opslaan om later voort te spelen

# momenteel altijd in zelfde bestand
using Serialization
""" slaat een spel op in een binair bestand, geeft de grootte, het bord en de galaxies mee """
function opslaan(grootte,galaxies,bord)
    io = open("spel_data.bin", "w") 
    try
        serialize(io, grootte)
        serialize(io, bord)
        serialize(io, galaxies)
    finally
        close(io)
    end
end
""" opent een opgeslagen spel en geeft de grootte, het bord en de galaxies terug """
function openen()
    io = open("spel_data.bin", "r")
    try
        grootte = deserialize(io)
        bord = deserialize(io)
        galaxies = deserialize(io)
        return grootte, bord, galaxies
    finally
        close(io)
    end
end
# probleem met openen bestand is dat tekenen momenteel volledig in spelbord functie zit
# dus dat moet nog aangepast worden zodat het ook getekend kan worden na openen van een spel