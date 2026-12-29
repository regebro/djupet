# Djupet

Djupet är ett spel av Rogue-typ, dvs du går igenom nivåer av rum som har saker
du kan plocka upp och monster du måste ta död på. Du har bara ett liv, och kan
inte spara spelet. Det är på liv och död.

För att spara minne på ABC80 kan en version utan kommentarer skapas med
`python3 strip_comments.py djupet.bas > /tmp/djupet.bas`. Använd den genererade
filen vid överföring till disken; originalfilen ändras inte. Tomma `REM`-rader
behålls där de behövs som mål för programmets hopp och subrutiner.

Du kontrollerar en person, som visas som ett Å (för det har ett huvud).

Personen kan ta skada, vara hungrig.

# Styrning

Hjälpen visas medan första nivån skapas. Tryck valfri tangent för att stänga den.

* E/X/S/D: gå upp/ned/vänster/höger. Gå mot ett monster för att attackera.
* P: plocka upp saken du står på.
* 1–8: använd föremålet på motsvarande inventarieplats.
* Enter: gå ned när du står på trappan E. Efter nivå 10 vinner du.

Föremål, guld och trappor du står på visas i statuspanelen.
Vid strid visas `HA!` när du dödar ett monster och `AJ!` när du förlorar
hälsa. Om båda händer samtidigt visas `AJ!`.

Vapen och sköldar utrustas vid upphämtning och ersätter tidigare utrustning.
Mat och första hjälpen återställer hälsa. Drycker och skriftrullar har
slumpmässiga effekter. Guld ger poäng.

# Saker du kan plocka upp

* o Bröd                         Återställer 5 HP
* q Stek                         Återställer 10 HP
* * Första hjälpen               Återställer 20 HP
* I Skriftrulle med magi         Olika effekter
* d Flaska med en magisk dryck   Olika effekter
* . Guld                         Guld är Poäng
* t Ett litet svärd              Bättre än inget
* T Ett stort svärd              Ett bra svärd
* k Spikklubba                   Mycket bättre än svärd
* O Lädersköld                   Ger lite skydd mot attacker
* 0 Träsköld                     Ger mer skydd mot attacker


# Andra saker

* F Trappan där du kom           Du kan inte gå upp
* E Trappan till nästa nivå      


# Monster

Att döda s, å, m eller ¤ ger 1 XP; S, Ä eller M ger 5 XP. XP är begränsad
till 99. Chansen att döda ökar med en procentenhet per 5 XP och minskar med
två procentenheter per nivå efter den första. Vapen ger ytterligare 5 (t),
10 (T) eller 15 (k) procentenheter. Chansen är minst 5 % och högst 95 %;
A kan bara dödas med skriftrullens tryckvåg.

Monster orsakar 10 plus två gånger nivån i skada. Alla utom Ä och M orsakar hälften,
avrundat nedåt.

* s Liten orm
* S Stor orm                     Du blir förgiftad om du blir biten 
* Ä En vakt med två huvuden
* å En mycket liten vakt
* A Huvudlös zombie              Kan bara dödas av tryckvågen
* M Obeskrivbart fult monster
* m Ett litet gulligt monster
* ¤ En fyrbent spindel           Du blir förgiftad om du blir biten
* & En vampyrfladdermus          Svår att träffa

# Drycker

1. Heligt vatten                Tar bort alla skador
2. Odens kraft                  5 XP


# Skriftrullar

En skriftrulle har två lika sannolika effekter:

1. Antiochs besvärjelse dödar alla monster i rummet och ger vanlig XP, men
   skadar dig med 5–10 HP. Utanför ett rum skadar den bara dig.
2. Hermods vind flyttar dig till en tom ruta i ett annat rum.
