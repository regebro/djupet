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

Vapen och sköldar utrustas vid upphämtning och ersätter tidigare utrustning.
Mat och första hjälpen återställer hälsa. Övriga föremål nedan beskriver planerad
funktionalitet: de som finns i spelet kan plockas upp, men kan ännu inte
användas. Guld ger poäng.

# Saker du kan plocka upp

* o Bröd                         Återställer 10 HP
* q Stek                         Återställer 25 HP
* * Första hjälpen               Återställer 50 HP
* I Skriftrulle med magi         Olika effekter
* d Flaska med en magisk dryck   Olika effekter
* . Guld                         Guld är Poäng
* t Ett litet svärd              Inte kraftigt, men exakt
* j Ett stort svärd              Tungt, du missar oftare
* k Spikklubba                   Effektivt och exakt
* O Lädersköld                   Ger lite skydd mot attacker
* 0 Träsköld                     Ger mer skydd mot attacker


# Andra saker

* F Trappan där du kom           Du kan inte gå upp
* E Trappan till nästa nivå      


# Monster

Att döda s, å, m eller ¤ ger 1 XP; S, Ä eller M ger 5 XP. XP är begränsad
till 99. Varje XP ökar chansen att döda ett monster med en procentenhet
före vapenbonus, upp till högst 100 %. A kan fortfarande inte dödas.

Monster orsakar 10 plus nivån i skada. Alla utom Ä och M orsakar hälften,
avrundat nedåt.

* s Liten orm
* S Stor orm                     Du blir förgiftad om du blir biten 
* Ä En vakt med två huvuden
* å En mycket liten vakt
* A Huvudlös zombie              Kan inte dödas, du måste fly
* M Obeskrivbart fult monster
* m Ett litet gulligt monster
* ¤ En fyrbent spindel           Du blir förgiftad om du blir biten
* & En vampyrfladdermus          Svår att träffa

# Drycker

1. Heligt vatten                Tar bort alla skador
2. Odens kraft                  Gör dig starkare
3. Lokattens essens             Gör dig osynlig


# Skriftrullar

1. Antiochs besvärjelse         Tryckvåg som skadar alla monster inom 10 steg
2. Thanatos dikt                Gör att alla monster flyr i 20 omgångar
3. Hermods vind                 Du rör dig dubbelt så snabbt i 20 omgångar