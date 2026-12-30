# Utveckling

Djupet är skrivet i basic, med massor av kommentarer, för annars är koden obegriplig.
Filstorleken är över 32K, vilken innebär att den inte går att ladda. Så innan man laddar BAS filen måste man ta bort kommentarerna, vilket göra med `strip_comments.py`:

    `python3 strip_comments.py djupet.bas > /tmp/djupet.bas`.
    
Om du använder abc80sim kan du göra det genom att skriva `make`, så kommer utfilen
hamna i ../abc80sim/abcdir och kan laddas med `load pra:djupet.bas`.

När en ändring committas skall du också committa en .bac fil, som skrivs med
`save prb:djupet.bac`. Du kan kopiera den från anb80sim make `make copy_bac`.

