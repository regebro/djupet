10 REM DJUPET ROUGELIKE F|R ABC80
20 PRINT "Startar..."
30 RANDOMIZE
35 REM H% = Health (0-99), U% = Experience
40 H%=99%:U%=1%:Z%=0%:Q%=1%
45 REM Z% = Gold, Q% = Quest level (1-10)
46 S$="": REM Pending combat status
49 PRINT CHR$(12):GOSUB 8000: REM Show instructions while the first level is generated
50 GOSUB 1000: REM Create random dungeon level
55 GOSUB 8400: REM Wait for the player before drawing the level
60 GOSUB 2000: REM Draw the dungeon rooms and corridors
70 GOSUB 3300: REM Clear hidden inventory storage
80 GOSUB 3000: REM Draw status panel on right side
90 GOSUB 4000: REM Place random items throughout rooms
100 GOSUB 5500: REM Create 3 random monsters
110 GOSUB 5000: REM Main game loop (player movement & combat)
120 END

1000 REM === DUNGEON GENERATION SUBROUTINE ===
1010 N%=6%: REM Create 6 rooms per level
1015 REM Initialize arrays on first call:
1016 IF D=0% THEN DIM H%(5),L%(3),O%(3),N%(3)
1020 IF D=0% THEN DIM P%(N%),Q%(N%),U%(N%),V%(N%),Z%(N%,N%):D=1%
1022 H%(1)=0%: REM Invalidate cached room on each new dungeon
1025 REM P%(K) = room K's X position, Q%(K) = room K's Y position
1030 REM U%(K) = room K's width, V%(K) = room K's height
1035 REM Z%(A%,B%) = 1 if rooms A% and B% are connected, 0 otherwise
1036 REM H%(1-5) = cached room and bounds; L%, O%, N% arrays cache monsters
1040 FOR A%=1% TO N%
1045 FOR B%=1% TO N%
1050 Z%(A%,B%)=0%: REM Clear all connections
1060 NEXT B%
1070 NEXT A%
1075 REM Generate first room (always valid)
1080 U%(1)=6%+INT(RND(1)*6%): REM Width 6-11
1090 V%(1)=5%+INT(RND(1)*5%): REM Height 5-9
1100 P%(1)=2%+INT(RND(1)*(30%-U%(1))): REM Random X position within screen
1110 Q%(1)=2%+INT(RND(1)*(23%-V%(1))): REM Random Y position within screen
1120 FOR K%=2% TO N%: REM Place remaining rooms
1130 L%=0%: REM L% flags successful placement
1140 FOR D%=1% TO 200%: REM Try different positions
1150 B%=1%+INT(RND(1)*(K%-1%)): REM Pick random existing room to connect to
1160 U%(K%)=6%+INT(RND(1)*6%): REM Generate width for new room (6-11)
1170 V%(K%)=5%+INT(RND(1)*5%): REM Generate height for new room (5-9)
1180 C%=1%+INT(RND(1)*4%): REM Pick random direction (1=right,2=left,3=down,4=up)
1190 IF C%=1% THEN X%=P%(B%)+U%(B%)-1%:Y%=Q%(B%)-V%(K%)+2%+INT(RND(1)*(V%(B%)+V%(K%)-3%)): REM Position right
1200 IF C%=2% THEN X%=P%(B%)-U%(K%)+1%:Y%=Q%(B%)-V%(K%)+2%+INT(RND(1)*(V%(B%)+V%(K%)-3%)): REM Position left
1210 IF C%=3% THEN X%=P%(B%)-U%(K%)+2%+INT(RND(1)*(U%(B%)+U%(K%)-3%)):Y%=Q%(B%)+V%(B%)-1%: REM Position below
1220 IF C%=4% THEN X%=P%(B%)-U%(K%)+2%+INT(RND(1)*(U%(B%)+U%(K%)-3%)):Y%=Q%(B%)-V%(K%)+1%: REM Position above
1230 IF (X%<2%) OR (Y%<2%) OR (X%+U%(K%)-1%>30%) OR (Y%+V%(K%)-1%>23%) THEN 1400: REM Check screen bounds
1240 IF (C%=1%) OR (C%=2%) THEN F%=Q%(B%)+1%:G%=Q%(B%)+V%(B%)-2%:S%=Y%+1%:I%=Y%+V%(K%)-2%: REM Corridor Y range
1250 IF (C%=3%) OR (C%=4%) THEN F%=P%(B%)+1%:G%=P%(B%)+U%(B%)-2%:S%=X%+1%:I%=X%+U%(K%)-2%: REM Corridor X range
1260 IF F%<S% THEN F%=S%: REM Clamp overlap start
1270 IF G%>I% THEN G%=I%: REM Clamp overlap end
1280 IF G%-F%+1%<3% THEN 1400: REM Corridor must be at least 3 wide/tall
1290 M%=0%: REM M% flags collision detected
1300 FOR E%=1% TO K%-1%: REM Check all existing rooms for overlap
1310 R%=P%(E%):S%=Q%(E%):T%=R%+U%(E%)-1%:O%=S%+V%(E%)-1%: REM Get existing room bounds
1320 W%=X%+U%(K%)-1%:J%=Y%+V%(K%)-1%: REM Get new room bounds
1330 IF (X%<T%) AND (W%>R%) AND (Y%<O%) AND (J%>S%) THEN M%=1%: REM Check rectangle intersection
1340 NEXT E%
1350 IF M%=1% THEN 1400: REM Try next position if collision found
1360 P%(K%)=X%:Q%(K%)=Y%: REM Save valid room position
1370 A%=B%:B%=K%:GOSUB 1700: REM Create corridor connection between rooms
1380 L%=1%: REM Mark successful placement
1390 GOTO 1420: REM Move to next room
1400 NEXT D%: REM End placement attempt loop
1410 IF L%=0% THEN GOTO 1000: REM If no room placed, regenerate entire dungeon
1420 NEXT K%: REM Next room to place
1430 E%=1%: REM E% = starting room (player entrance)
1440 F%=N%: REM F% = final room (exit/goal)
1450 RETURN: REM Return from dungeon generation

1700 REM === CORRIDOR CONNECTION SUBROUTINE ===
1705 REM Mark corridor between rooms A% and B% in connection matrix
1710 Z%(A%,B%)=1%: REM Bidirectional connection
1720 Z%(B%,A%)=1%
1730 RETURN

2000 REM === RENDER DUNGEON LEVEL ===
2005 REM Draw all rooms, walls, corridors, player start, and exit
2010 PRINT CHR$(12): REM Clear screen
2020 PRINT CUR(23,39);: REM Position cursor off-screen
2025 REM === Draw room walls ===
2030 FOR K%=1% TO N%: REM For each room
2040 C%=P%(K%):M%=Q%(K%):W%=U%(K%):S%=V%(K%): REM Load room position & size
2050 Y%=M%:GOSUB 2500: REM Draw top wall
2060 Y%=M%+S%-1%:GOSUB 2500: REM Draw bottom wall
2070 X%=C%:GOSUB 2700: REM Draw left wall
2080 X%=C%+W%-1%:GOSUB 2700: REM Draw right wall
2090 NEXT K%
2095 REM === Draw corridors connecting rooms ===
2100 FOR A%=1% TO N%-1%: REM Compare all room pairs
2110 FOR B%=A%+1% TO N%
2120 IF Z%(A%,B%)=0% THEN 2150: REM Skip if not connected
2130 IF (P%(A%)+U%(A%)-1%=P%(B%)) OR (P%(B%)+U%(B%)-1%=P%(A%)) THEN GOSUB 2300: REM Vertical corridor
2140 IF (Q%(A%)+V%(A%)-1%=Q%(B%)) OR (Q%(B%)+V%(B%)-1%=Q%(A%)) THEN GOSUB 2400: REM Horizontal corridor
2150 NEXT B%
2160 NEXT A%
2165 REM === Draw player starting position (@ symbol) ===
2170 X%=P%(E%)+INT(U%(E%)/2%):Y%=Q%(E%)+INT(V%(E%)/2%): REM Center of starting room
2180 O%=Y%-1%:I%=INT(O%/8%):T%=31744%+(I%*40%)+((O%-(I%*8%))*128%)+(X%-1%):POKE T%,70: REM Draw 'F' (ASCII 70 = @)
2185 REM === Draw exit position (E symbol) ===
2190 X%=P%(F%)+INT(U%(F%)/2%):Y%=Q%(F%)+INT(V%(F%)/2%): REM Center of final room
2200 O%=Y%-1%:I%=INT(O%/8%):T%=31744%+(I%*40%)+((O%-(I%*8%))*128%)+(X%-1%):POKE T%,69: REM Draw 'E' (ASCII 69 = E)
2210 RETURN

2300 REM === DRAW VERTICAL CORRIDOR ===
2305 REM Create a vertical corridor with door symbols (+) where rooms connect
2310 IF P%(A%)<P%(B%) THEN X%=P%(B%) ELSE X%=P%(A%): REM Find X coordinate at room edge
2320 J%=Q%(A%)+1%:K%=Q%(A%)+V%(A%)-2%: REM Get Y range of room A%
2330 L%=Q%(B%)+1%:M%=Q%(B%)+V%(B%)-2%: REM Get Y range of room B%
2340 IF J%<L% THEN J%=L%: REM Find overlap start
2350 IF K%>M% THEN K%=M%: REM Find overlap end
2360 IF K%-J%+1%<3% THEN RETURN: REM Corridor must be at least 3 tall
2370 Y%=J%+INT((K%-J%)/2%): REM Place door in middle of overlap
2380 GOSUB 2900: REM Draw vertical door symbol (+ in vertical orientation)
2390 RETURN

2400 REM === DRAW HORIZONTAL CORRIDOR ===
2405 REM Create a horizontal corridor with door symbols (+) where rooms connect
2410 IF Q%(A%)<Q%(B%) THEN Y%=Q%(B%) ELSE Y%=Q%(A%): REM Find Y coordinate at room edge
2420 J%=P%(A%)+1%:K%=P%(A%)+U%(A%)-2%: REM Get X range of room A%
2430 L%=P%(B%)+1%:M%=P%(B%)+U%(B%)-2%: REM Get X range of room B%
2440 IF J%<L% THEN J%=L%: REM Find overlap start
2450 IF K%>M% THEN K%=M%: REM Find overlap end
2460 IF K%-J%+1%<3% THEN RETURN: REM Corridor must be at least 3 wide
2470 X%=J%+INT((K%-J%)/2%): REM Place door in middle of overlap
2480 GOSUB 2800: REM Draw horizontal door symbol (+ in horizontal orientation)
2490 RETURN

2500 REM === DRAW HORIZONTAL WALL ===
2505 REM Draw horizontal wall line from X=C% to C%+W%-1 at Y% (top or bottom of room)
2510 R%=Y%-1%: REM Convert to memory offset (memory is 0-indexed)
2520 A%=INT(R%/8%):B%=R%-(A%*8%): REM Calculate row and bit offset in screen memory
2525 REM ABC80 screen memory is at 31744, organized as bitplanes
2530 T%=31744%+(A%*40%)+(B%*128%)+(C%-1%): REM Calculate screen memory address
2540 POKE T%,43: REM Draw corner (+ char = ASCII 43)
2550 FOR I%=1% TO W%-2%: REM Draw middle of wall
2560 POKE T%+I%,45: REM Draw horizontal line (- char = ASCII 45)
2570 NEXT I%
2580 POKE T%+W%-1,43: REM Draw other corner
2690 RETURN

2700 REM === DRAW VERTICAL WALL ===
2705 REM Draw vertical wall line from Y=M%+1 to M%+S%-2 at X% (left or right of room)
2710 FOR I%=M%+1% TO M%+S%-2%: REM For each Y position in wall
2720 R%=I%-1%: REM Convert to memory offset
2730 A%=INT(R%/8%):B%=R%-(A%*8%): REM Calculate row and bit offset
2740 T%=31744%+(A%*40%)+(B%*128%)+(X%-1%): REM Calculate screen memory address
2760 POKE T%,33: REM Draw vertical bar (! char = ASCII 33)
2770 NEXT I%
2780 RETURN

2800 REM === DRAW HORIZONTAL DOOR (+ CONNECTOR) ===
2805 REM Draw +   pattern horizontally (door in horizontal corridor)
2810 O%=Y%-1%: REM Convert to memory offset
2820 I%=INT(O%/8%): REM Calculate row
2830 T%=31744%+(I%*40%)+((O%-(I%*8%))*128%)+(X%-2%): REM Start address
2840 POKE T%,43: REM Draw left corner (+)
2850 POKE T%+1,32: REM Draw space in middle
2860 POKE T%+2,43: REM Draw right corner (+)
2870 RETURN

2900 REM === DRAW VERTICAL DOOR (+ CONNECTOR) ===
2905 REM Draw vertical +   pattern (door in vertical corridor)
2910 O%=Y%-2%: REM Calculate top position
2920 I%=INT(O%/8%): REM Calculate row
2930 T%=31744%+(I%*40%)+((O%-(I%*8%))*128%)+(X%-1%): REM Top cell address
2940 POKE T%,43: REM Draw top corner (+)
2950 O%=Y%-1%:I%=INT(O%/8%): REM Calculate middle position
2960 T%=31744%+(I%*40%)+((O%-(I%*8%))*128%)+(X%-1%): REM Middle cell address
2970 POKE T%,32: REM Draw space in middle
2980 O%=Y%:I%=INT(O%/8%): REM Calculate bottom position
2990 T%=31744%+(I%*40%)+((O%-(I%*8%))*128%)+(X%-1%): REM Bottom cell address
2992 POKE T%,43: REM Draw bottom corner (+)
2995 RETURN

3000 REM === DRAW STATUS PANEL ===
3005 REM Draw UI panel on right side of screen showing health, XP, level, inventory
3010 FOR Y%=0% TO 23%: REM Draw right border (vertical line at column 30)
3020 PRINT CUR(Y%,30)CHR$(151);: REM 151 = right border character
3030 NEXT Y%
3035 REM Draw graphics border around bottom status area (pixels at Y 62-79)
3040 FOR Y%=62% TO 79%: REM For each row in bottom graphics area
3050 SETDOT 0,Y%: REM Draw left edge pixel
3060 SETDOT 71,Y%: REM Draw right edge pixel
3070 NEXT Y%
3075 REM Draw top and bottom horizontal lines
3080 FOR X%=0% TO 71%: REM For each column
3090 SETDOT X%,62: REM Draw top line
3100 SETDOT X%,79: REM Draw bottom line
3110 NEXT X%
3115 REM Draw labels for status displays
3130 PRINT CUR(1,32)"HP"CHR$(135)"  "CHR$(151);: REM HP label
3140 PRINT CUR(2,32)"XP"CHR$(135)"  "CHR$(151);: REM XP label
3150 PRINT CUR(3,32)CHR$(135)"$  0"CHR$(151);: REM Gold label
3151 PRINT CUR(4,32)"LV"CHR$(135)"  "CHR$(151);: REM Level label
3155 GOSUB 3200: REM Draw inventory display
3157 GOSUB 3400: REM Update status values
3160 RETURN

3200 REM === DRAW INVENTORY DISPLAY ===
3205 REM Display inventory slots 1-8 and dedicated weapon and armor slots
3210 PRINT CUR(6,32)"INV": REM Inventory header
3220 FOR S%=1% TO 8%: REM Slots 1-8 are for general inventory
3230 R%=6%+S%: REM Calculate display row
3250 GOSUB 9100:A%=PEEK(T%): REM Get item character from hidden memory
3260 N$=CHR$(48%+S%):PRINT CUR(R%,32)CHR$(135)N$": "CHR$(A%);: REM Display slot and item
3270 PRINT CUR(R%,38)CHR$(151)"j": REM Right border
3280 NEXT S%
3285 S%=9%:GOSUB 9100:A%=PEEK(T%):PRINT CUR(16,32)"VAPEN  j";
3286 PRINT CUR(17,32)CHR$(135)CHR$(A%);:PRINT CUR(17,38)CHR$(151)"j"
3287 S%=10%:GOSUB 9100:A%=PEEK(T%):PRINT CUR(18,32)"SK\LD  j";
3288 PRINT CUR(19,32)CHR$(135)CHR$(A%);:PRINT CUR(19,38)CHR$(151)"j"
3290 RETURN

3300 REM === CLEAR HIDDEN INVENTORY STORAGE ===
3305 REM Initialize 10 hidden bytes that store inventory items (outside visible screen)
3310 FOR S%=1% TO 10%: REM For each inventory slot
3320 GOSUB 9100: REM Calculate hidden storage address in T%
3330 REM T% points to hidden inventory byte (accessible by POKE/PEEK but not visible)
3340 POKE T%,32: REM Store space (empty slot)
3350 NEXT S%
3360 RETURN

3400 REM === DRAW ALL STATUS VALUES ===
3405 GOSUB 3410:GOSUB 3450:GOSUB 3500:GOSUB 3560:RETURN
3408 REM === UPDATE HEALTH ===
3410 IF H%<1% THEN GOTO 7900: REM Game over if health reaches 0
3420 PRINT CUR(1,34)CHR$(135)H%" ";: REM Display health value
3430 PRINT CUR(1,38)CHR$(151)"j";:RETURN
3440 REM === UPDATE EXPERIENCE ===
3450 IF U%>99% THEN U%=99%: REM Cap experience at 99
3460 PRINT CUR(2,34)CHR$(135)U%;: REM Display experience value
3465 PRINT CUR(2,38)CHR$(151)"j";:RETURN
3485 REM === UPDATE GOLD ===
3500 PRINT CUR(3,35)Z%" ";: REM Display gold value
3510 PRINT CUR(3,38)CHR$(151)"j";:RETURN
3525 REM === UPDATE LEVEL ===
3560 PRINT CUR(4,34)CHR$(135)Q%" ";: REM Display level value
3565 PRINT CUR(4,38)CHR$(151)"j";:RETURN

4000 REM === PLACE RANDOM ITEMS IN DUNGEON ===
4005 REM Distribute various items throughout rooms with different probabilities
4010 C$="o":P%=40%:GOSUB 4200: REM 'o' = Br|d, 50% chance
4020 C$="q":P%=30%:GOSUB 4200: REM 'q' = Stek, 30% chance
4030 C$="*":P%=50%:GOSUB 4200: REM '*' = F|rsta hj{lp, 80% chance
4040 C$="I":P%=50%:GOSUB 4200: REM 'I' = Skriftrulle, 80% chance
4050 C$="d":P%=50%:GOSUB 4200: REM 'd' = Dryck, 80% chance
4060 C$="t":P%=20%:GOSUB 4200: REM 't' = Litet Sv{rd, 20% chance
4070 C$="T":P%=5%:GOSUB 4200: REM 'T' = Stort Sv{rd, 5% chance
4080 C$="k":P%=2%:GOSUB 4200: REM 'k' = Spikklubba, 2% chance
4090 C$="O":P%=20%:GOSUB 4200: REM 'O' = L{dersk|ld, 20% chance
4100 C$="0":P%=5%:GOSUB 4200: REM '0' = Tr{sk|ld, 5% chance
4105 REM Place gold piles (.) randomly
4110 G%=INT(RND(1)*8%): REM 0-4 gold piles
4120 C$="."
4130 FOR A%=1% TO G%: REM Place each gold pile
4140 R%=1%+INT(RND(1)*N%): REM Random room
4150 GOSUB 4300: REM Place item in room
4160 NEXT A%
4170 RETURN

4200 REM === PLACE SINGLE ITEM TYPE ===
4205 REM Try to place item character C$ with probability P% in random room
4210 IF INT(RND(1)*100%)+1%>P% THEN RETURN: REM Roll for spawn chance
4220 R%=1%+INT(RND(1)*N%): REM Pick random room
4230 GOSUB 4300: REM Place in room
4240 RETURN

4300 REM === PLACE ITEM ON EMPTY FLOOR TILE ===
4305 REM Try to place item C$ on an empty spot in room R% (try up to 20 times)
4310 FOR S%=1% TO 20%: REM Try different random positions
4320 X%=P%(R%)+1%+INT(RND(1)*(U%(R%)-2%)): REM Random X within room
4330 Y%=Q%(R%)+1%+INT(RND(1)*(V%(R%)-2%)): REM Random Y within room
4340 GOSUB 9000: REM Calculate screen address
4350 IF PEEK(T%)<>32% THEN 4370: REM Retry if tile is not empty
4360 POKE T%,ASC(C$):RETURN: REM Place item on empty tile
4370 NEXT S%: REM Try next position
4380 RETURN: REM Give up after 20 tries

5000 REM === MAIN GAME LOOP ===
5005 REM Main player loop: input handling, movement, item pickup, combat
5010 X%=P%(E%)+INT(U%(E%)/2%): REM Start at center of starting room
5020 Y%=Q%(E%)+INT(V%(E%)/2%)
5030 GOSUB 9000: REM Calculate screen address
5040 B%=PEEK(T%): REM Remember what's on current tile
5050 POKE T%,93: REM Display player (] char = ASCII 93)
5055 GOSUB 8800: REM Show item under player
5060 GET K$: REM Wait for keypress
5070 IF K$="" THEN 5060: REM Loop if no key
5075 REM === Handle special keys ===
5076 IF (ASC(K$)>=49%) AND (ASC(K$)<=56%) THEN 5350: REM Use inventory slot 1-8
5080 IF K$<>CHR$(13%) THEN 5110: REM CHR(13) = Enter key
5090 IF B%=69% THEN GOSUB 7400: REM If on exit (E), go to next level
5100 GOTO 5330: REM End turn without moving
5105 REM === Handle movement and actions ===
5110 J%=X%:K%=Y%: REM Save current position
5120 C%=X%:M%=Y%: REM Initialize new position
5130 IF (K$="P") OR (K$="p") THEN GOSUB 7200:GOTO 5330: REM P = Pick up item
5140 W%=0%: REM W% flags successful monster attack on player
5150 IF (K$="W") OR (K$="w") THEN M%=Y%-1%: REM W = Move up
5160 IF (K$="S") OR (K$="s") THEN M%=Y%+1%: REM S = Move down
5170 IF (K$="A") OR (K$="a") THEN C%=X%-1%: REM A = Move left
5180 IF (K$="D") OR (K$="d") THEN C%=X%+1%: REM D = Move right
5190 IF (C%=X%) AND (M%=Y%) THEN 5060: REM No movement input, wait again
5195 REM === Validate movement bounds ===
5200 IF (C%<1%) OR (C%>30%) OR (M%<1%) OR (M%>24%) THEN 5060: REM Out of bounds
5205 REM === Restore old tile and move to new position ===
5210 POKE T%,B%: REM Restore previous tile content
5220 X%=C%:Y%=M%: REM Update position
5230 GOSUB 9000: REM Get new tile address
5240 V%=PEEK(T%): REM Read what's on new tile
5245 REM === Check for items to interact with ===
5250 IF (V%=115%) OR (V%=83%) OR (V%=91%) OR (V%=125%) OR (V%=65%) THEN GOSUB 6700:GOTO 5280: REM Monster attack
5260 IF (V%=77%) OR (V%=109%) OR (V%=36%) OR (V%=38%) THEN GOSUB 6700:GOTO 5280: REM Monster attack
5270 GOTO 5300: REM Tile is walkable
5280 IF W%=1% THEN V%=32%:GOSUB 9000:GOTO 5300: REM Restore destination address after kill
5290 X%=J%:Y%=K%:GOSUB 9000:POKE T%,93:GOTO 5330: REM Move blocked, return to old position
5295 REM === Can't walk through walls ===
5300 IF (V%=33%) OR (V%=43%) OR (V%=45%) THEN X%=J%:Y%=K%:GOSUB 9000:POKE T%,93:GOTO 5330: REM Wall (!+-)
5310 B%=V%: REM Remember what's under player
5320 POKE T%,93: REM Draw player on new tile
5330 GOSUB 5800:GOSUB 8800: REM Update monsters and item status
5340 GOTO 5060: REM Next input
5350 GOSUB 7700: REM Try to use the selected inventory item
5360 IF W%=1% THEN 5330: REM Using an item takes a turn
5370 GOTO 5060: REM Empty or unusable slot

5500 REM === SPAWN THREE MONSTERS ===
5505 REM Store monster character set: s S [ } A M m $ &
5510 R$="sS[}AMm$&": REM 9 different monster types
5520 FOR S%=1% TO 3%: REM Clear hidden storage for 3 monsters
5530 FOR F%=1% TO 3%: REM Each monster has 3 bytes: X, Y, type
5540 GOSUB 9200:POKE T%,0: REM Clear byte (F%=1,2,3)
5550 NEXT F%
5560 NEXT S%
5565 REM === Try to spawn 3 monsters ===
5570 FOR S%=1% TO 3%: REM For each monster slot
5580 FOR D%=1% TO 40%: REM Try up to 40 times to place it
5590 C$=MID$(R$,1%+INT(RND(1)*9%),1%): REM Pick random monster type
5600 R%=1%+INT(RND(1)*N%): REM Pick random room
5610 X%=P%(R%)+1%+INT(RND(1)*(U%(R%)-2%)): REM Random X within room
5620 Y%=Q%(R%)+1%+INT(RND(1)*(V%(R%)-2%)): REM Random Y within room
5630 GOSUB 9000: REM Get screen address
5640 IF PEEK(T%)<>32% THEN 5690: REM If tile not empty, try again
5641 IF (X%=P%(R%)+1%) AND (PEEK(T%-1%)=32%) THEN 5690
5642 IF (X%=P%(R%)+U%(R%)-2%) AND (PEEK(T%+1%)=32%) THEN 5690
5643 W%=0%: REM Check wall tiles directly above or below
5644 IF Y%=Q%(R%)+1% THEN Y%=Y%-1%:GOSUB 5720:Y%=Y%+1%
5645 IF Y%=Q%(R%)+V%(R%)-2% THEN Y%=Y%+1%:GOSUB 5720:Y%=Y%-1%
5646 IF W%=1% THEN 5690: REM Retry if adjacent to a doorway
5647 IF (Y%=Q%(R%)+1%) OR (Y%=Q%(R%)+V%(R%)-2%) THEN GOSUB 9000
5650 POKE T%,ASC(C$): REM Display monster character on screen
5660 F%=1%:GOSUB 9200:POKE T%,X%: REM Store monster X position in hidden memory
5670 F%=2%:GOSUB 9200:POKE T%,Y%: REM Store monster Y position in hidden memory
5680 F%=3%:GOSUB 9200:POKE T%,ASC(C$):D%=40%: REM Store monster type, exit retry loop
5690 NEXT D%: REM Try next position
5700 NEXT S%: REM Next monster
5710 RETURN

5720 REM === CHECK WALL TILE FOR DOORWAY ===
5730 GOSUB 9000:IF PEEK(T%)=32% THEN W%=1%
5740 RETURN

5800 REM === MOVE MONSTERS ONE STEP TOWARD PLAYER ===
5805 REM If player and monsters in same room, monsters pathfind toward player
5810 C%=X%:M%=Y%: REM Save player position
5820 GOSUB 9400: REM Find the room containing the player
5860 IF R%=0% THEN 6150: REM If player not in any room, skip monster movement
5865 REM === Move each of 3 monsters ===
5870 FOR A%=1% TO 3%: REM For each monster
5880 S%=A%:F%=1%:GOSUB 9200:L%=PEEK(T%): REM Get monster X position
5890 S%=A%:F%=2%:GOSUB 9200:O%=PEEK(T%): REM Get monster Y position
5900 S%=A%:F%=3%:GOSUB 9200:P%=PEEK(T%): REM Get monster type (character)
5910 IF L%=0% THEN 6130: REM Skip if monster is dead (X=0)
5920 IF (L%<=P%(R%)) OR (L%>=P%(R%)+U%(R%)-1%) THEN 6130: REM Skip if outside room
5930 IF (O%<=Q%(R%)) OR (O%>=Q%(R%)+V%(R%)-1%) THEN 6130: REM Skip if outside room
5931 IF P%<>65% THEN 5940
5932 IF RND(1)<0.5 THEN 6130: REM 'A' skips movement half the time
5935 REM === Calculate direction to player ===
5940 D%=C%-L%:J%=M%-O%: REM D%=dx, J%=dy from monster to player
5950 IF (D%=0%) AND (J%=0%) THEN 6130: REM Already on player, don't move
5955 REM === Primary direction: whichever is larger ===
5960 G%=L%:K%=O%: REM Start with monster's current position
5970 IF ABS(D%)<ABS(J%) THEN 6000: REM If dy > dx, move vertically first
5980 IF D%>0% THEN G%=L%+1%: REM Move right toward player
5990 IF D%<0% THEN G%=L%-1%: REM Move left toward player
6000 GOTO 6010
6010 IF J%>0% THEN K%=O%+1%: REM Move down toward player
6020 IF J%<0% THEN K%=O%-1%: REM Move up toward player
6030 GOSUB 6300: REM Try to move monster to (G%,K%)
6035 REM === If primary move worked, try secondary direction ===
6040 IF W%=1% THEN 6130: REM If moved, don't try secondary move
6050 G%=L%:K%=O%: REM Reset to monster's current position
6060 IF ABS(D%)<ABS(J%) THEN 6100: REM If dy > dx, try horizontal now
6070 IF J%>0% THEN K%=O%+1%: REM Move down
6080 IF J%<0% THEN K%=O%-1%: REM Move up
6090 GOTO 6120
6100 IF D%>0% THEN G%=L%+1%: REM Move right
6110 IF D%<0% THEN G%=L%-1%: REM Move left
6120 GOSUB 6300: REM Try secondary move
6130 L%(A%)=L%:O%(A%)=O%:N%(A%)=P%: REM Cache the monster after movement
6132 NEXT A%: REM Next monster
6140 GOSUB 7000: REM Check if monsters can attack player
6150 X%=C%:Y%=M%:GOSUB 9000:POKE T%,93: REM Redraw player
6160 RETURN

6300 REM === MOVE MONSTER FROM (L%,O%) TO (G%,K%) ===
6305 REM Checks if destination is walkable, updates position if valid, sets W%=1 if moved
6310 W%=0%: REM W% flags successful move
6320 IF (G%=L%) AND (K%=O%) THEN RETURN: REM No movement
6325 IF (G%=C%) AND (K%=M%) THEN RETURN: REM Player occupies destination
6330 IF (G%<=P%(R%)) OR (G%>=P%(R%)+U%(R%)-1%) THEN RETURN: REM Out of room bounds
6340 IF (K%<=Q%(R%)) OR (K%>=Q%(R%)+V%(R%)-1%) THEN RETURN: REM Out of room bounds
6345 REM === Check if destination is empty ===
6350 X%=G%:Y%=K%:GOSUB 9000: REM Get destination address
6360 IF PEEK(T%)<>32% THEN RETURN: REM Occupied, can't move
6365 REM === Move monster: clear old position, draw at new position ===
6370 X%=L%:Y%=O%:GOSUB 9000:POKE T%,32: REM Erase monster from old position
6380 X%=G%:Y%=K%:GOSUB 9000:POKE T%,P%: REM Draw monster at new position
6385 REM === Update hidden storage with new position ===
6390 S%=A%:F%=1%:GOSUB 9200:POKE T%,G%: REM Store new X
6395 S%=A%:F%=2%:GOSUB 9200:POKE T%,K%: REM Store new Y
6396 L%=G%:O%=K%: REM Update local monster position
6397 W%=1%: REM Mark successful move
6400 RETURN

6500 REM === GET MONSTER ATTACK POWER ===
6505 REM Returns attack success W% and damage D% based on monster type P%
6510 W%=50%:D%=10%+2%*Q%: REM Default hit chance and level-based damage
6520 IF (P%=36%) OR (P%=38%) THEN W%=100%: REM '$' or '&': always hits
6530 IF (P%<>91%) AND (P%<>77%) THEN D%=INT(D%/2%): REM Other monsters deal half damage
6540 RETURN

6600 REM === GET MONSTER DEATH CHANCE ===
6605 REM Returns death probability W% when player attacks monster type P%
6610 W%=50%: REM Default: 50% kill chance
6620 IF P%=65% THEN W%=0%: REM 'A' cannot be killed
6630 IF (P%=91%) OR (P%=77%) THEN W%=30%: REM '[' or 'M': rare kill (30%)
6640 IF P%=38% THEN W%=15%: REM '&': very rare (15%)
6650 RETURN

6700 REM === PLAYER ATTACKS MONSTER ===
6705 REM Search for monster at player's attack position (C%,M%)
6710 W%=0%: REM W% = attack success flag
6720 FOR A%=1% TO 3%: REM Check each monster
6730 S%=A%:F%=1%:GOSUB 9200:L%=PEEK(T%): REM Get monster X
6740 S%=A%:F%=2%:GOSUB 9200:O%=PEEK(T%): REM Get monster Y
6750 S%=A%:F%=3%:GOSUB 9200:P%=PEEK(T%): REM Get monster type
6760 IF (L%<>C%) OR (O%<>M%) THEN 6860: REM If not at attack position, skip
6765 REM === Monster found, calculate kill chance ===
6770 GOSUB 6600: REM Get monster death chance W%
6771 IF W%=0% THEN RETURN: REM Monster cannot be killed
6772 S%=9%:GOSUB 9100:I%=PEEK(T%): REM Read equipped weapon
6773 W%=W%+INT(U%/5%)-2%*(Q%-1%): REM XP bonus and level penalty
6774 IF I%=116% THEN W%=W%+5%: REM 't': +5 percentage points
6775 IF I%=84% THEN W%=W%+10%: REM 'T': +10 percentage points
6776 IF I%=107% THEN W%=W%+15%: REM 'k': +15 percentage points
6778 IF W%<5% THEN W%=5%: REM Floor kill chance at 5%
6780 IF W%>95% THEN W%=95%: REM Cap kill chance at 95%
6790 IF INT(RND(1)*100%)+1%>W% THEN RETURN: REM Roll for kill success
6795 REM === Monster killed ===
6800 X%=C%:Y%=M%:GOSUB 9000:POKE T%,32: REM Clear monster from screen
6810 S%=A%:F%=1%:GOSUB 9200:POKE T%,0: REM Clear monster X (marks as dead)
6820 S%=A%:F%=2%:GOSUB 9200:POKE T%,0: REM Clear monster Y
6830 S%=A%:F%=3%:GOSUB 9200:POKE T%,0: REM Clear monster type
6832 GOSUB 9300: REM Award experience for the monster
6840 W%=1%: REM Mark success
6850 RETURN
6860 NEXT A%: REM Next monster
6870 RETURN: REM No monster at this position

7000 REM === MONSTERS ATTACK PLAYER IF ADJACENT ===
7005 REM Checks all monsters within 1 tile of player (Manhattan distance)
7010 FOR A%=1% TO 3%: REM For each monster
7020 L%=L%(A%):O%=O%(A%):P%=N%(A%): REM Use monster state from movement
7060 IF ABS(C%-L%)+ABS(M%-O%)<>1% THEN 7100: REM Only attack if adjacent (Manhattan distance 1)
7065 REM === Adjacent monster attacks ===
7070 GOSUB 6500: REM Get monster attack power (W% = hit%, D% = damage)
7080 IF INT(RND(1)*100%)+1%>W% THEN 7100: REM Roll for attack hit
7082 S%=10%:GOSUB 9100:I%=PEEK(T%): REM Read equipped armor
7084 IF I%=79% THEN D%=INT(D%*80%/100%): REM 'O': -20%
7086 IF I%=48% THEN D%=INT(D%*50%/100%): REM '0': -50%
7090 H%=H%-D%: REM Deal damage to player health
7092 IF D%>0% THEN S$="AJ":GOSUB 3410
7100 NEXT A%: REM Next monster
7120 RETURN

7200 REM === PICK UP ITEM UNDER PLAYER ===
7205 REM Try to pick up item at current position and store in inventory
7210 IF B%=46% THEN GOSUB 7600:RETURN: REM If gold (.), handle separately
7215 REM Check if item is pickupable:
7220 IF (B%=111%) OR (B%=113%) OR (B%=42%) OR (B%=73%) OR (B%=100%) THEN 7250: REM 'o','q','*','I','d'
7230 IF (B%=84%) OR (B%=107%) OR (B%=116%) THEN GOTO 7255: REM 'T','k','t' go to weapon slot
7232 IF (B%=79%) OR (B%=48%) THEN GOTO 7259: REM 'O','0' go to armor slot
7240 RETURN: REM Not a pickup able item
7250 C%=X%:M%=Y%:J%=B%:GOTO 7267: REM Save position and start general inventory search
7255 C%=X%:M%=Y%:J%=B%:S%=9%:GOSUB 9100:POKE T%,B%: REM Put weapon in slot 9
7256 PRINT CUR(17,32)CHR$(135)CHR$(B%);:PRINT CUR(17,38)CHR$(151)"j";
7257 B%=32%:X%=C%:Y%=M%:GOSUB 9000:POKE T%,93: REM Clear weapon and redraw player
7258 RETURN
7259 C%=X%:M%=Y%:J%=B%:S%=10%:GOSUB 9100:POKE T%,B%: REM Put armor in slot 10
7260 PRINT CUR(19,32)CHR$(135)CHR$(B%);:PRINT CUR(19,38)CHR$(151)"j";
7265 B%=32%:X%=C%:Y%=M%:GOSUB 9000:POKE T%,93: REM Clear armor and redraw player
7266 RETURN
7267 FOR S%=1% TO 8%: REM Search for empty general inventory slot
7270 GOSUB 9100: REM Calculate hidden inventory address for slot S%
7280 REM T% now points to hidden inventory byte
7290 IF PEEK(T%)<>32% THEN 7360: REM If slot occupied, try next
7295 REM === Add item to inventory ===
7300 POKE T%,B%: REM Store item in hidden memory
7310 R%=6%+S%:PRINT CUR(R%,35)CHR$(135)CHR$(B%);: REM Display item in inventory slot
7320 PRINT CUR(R%,38)CHR$(151)"j";: REM Right border
7330 B%=32%: REM Clear item from ground
7340 X%=C%:Y%=M%:GOSUB 9000:POKE T%,93: REM Redraw player
7350 RETURN: REM Done
7360 NEXT S%: REM Try next slot
7365 REM === Inventory full ===
7370 X%=C%:Y%=M%:B%=J%: REM Restore position and item
7380 GOSUB 9000: REM Get address
7390 RETURN: REM Item not picked up

7400 REM === DESCEND TO NEXT DUNGEON LEVEL ===
7405 REM Called when player steps on exit (E character)
7410 IF Q%>=10% THEN GOSUB 7950: REM If already at level 10, win game
7420 Q%=Q%+1%: REM Increment level
7430 PRINT CUR(22,32)"G]R NER";: REM Print "GOING DOWN"
7435 REM === Regenerate entire level ===
7440 GOSUB 1000: REM Create new dungeon
7450 GOSUB 2000: REM Draw rooms and corridors
7460 GOSUB 3000: REM Draw status panel
7470 GOSUB 4000: REM Place items
7480 GOSUB 5500: REM Spawn monsters
7490 X%=P%(E%)+INT(U%(E%)/2%): REM Start at center of first room
7500 Y%=Q%(E%)+INT(V%(E%)/2%)
7510 GOSUB 9000: REM Get address
7520 B%=PEEK(T%): REM Get starting tile content
7530 POKE T%,93: REM Display player on new level
7540 RETURN

7600 REM === PICK UP GOLD ===
7605 REM Gold (.) gives 1 gold pieces
7610 IF Z%<99% THEN Z%=Z%+1%:GOSUB 3500: REM Add and display gold
7640 B%=32%: REM Clear gold from ground
7650 RETURN

7700 REM === USE INVENTORY ITEM ===
7710 S%=ASC(K$)-48%:GOSUB 9100:A%=PEEK(T%):W%=0%
7720 IF (A%<>111%) AND (A%<>113%) AND (A%<>42%) AND (A%<>100%) AND (A%<>73%) THEN GOSUB 9000:RETURN
7730 IF (A%=111%) AND (H%<99%) THEN H%=H%+5%:GOSUB 3410: REM Bread
7740 IF (A%=113%) AND (H%<99%) THEN H%=H%+10%:GOSUB 3410: REM Steak
7745 IF (A%=42%) AND (H%<99%) THEN H%=H%+20%:GOSUB 3410: REM First aid
7750 POKE T%,32: REM Consume item
7760 PRINT CUR(6+S%,35)CHR$(135)" ";:PRINT CUR(6+S%,38)CHR$(151)"j";
7762 IF A%=100% THEN GOSUB 7800: REM Potion
7764 IF A%=73% THEN GOSUB 8500: REM Scroll
7770 W%=1%:GOSUB 9000:RETURN

7800 REM === USE POTION ===
7810 IF RND(1)>=0.2 THEN 7820
7812 IF H%<99% THEN H%=99%:GOSUB 3410
7814 RETURN
7820 IF U%<99% THEN U%=U%+5%:GOSUB 3450
7825 RETURN

7900 REM === PLAYER DIES ===
7905 REM Game over - player health reached 0
7910 PRINT CHR$(12)
7915 PRINT "Du dog! Vad kass du {r. Sk{ms!"
7920 END

7950 REM === PLAYER WINS ===
7955 REM Reached level 10 and descended past it
7960 PRINT CHR$(12)
7961 PRINT "Du klarade dig! Du fick ";
7962 IF Z%>=10% THEN PRINT CHR$(48%+INT(Z%/10%));
7963 PRINT CHR$(48%+Z%-10%*INT(Z%/10%));" guldmynt och"
7964 IF U%>=10% THEN PRINT CHR$(48%+INT(U%/10%));
7965 PRINT CHR$(48%+U%-10%*INT(U%/10%));" erfarenhetspo{ng!"
7970 END

8000 REM === DRAW INSTRUCTIONS ===
8010 PRINT CHR$(12)
8020 PRINT "Djupet"
8030 PRINT
8040 PRINT "G} eller attackera med:"
8050 PRINT "W Upp  S Ner  A V{nster  D H|ger"
8060 PRINT "1-8 Anv{nd sak i inventariet"
8070 PRINT
8090 PRINT "Saker (Plocka med P):  Monster:"
8100 PRINT "o Br|d                 s Liten Orm"
8110 PRINT "q Stek                 S Stor Orm"
8120 PRINT "* F|rsta hj{lp         } Liten Vakt"
8130 PRINT "I Skriftrulle          [ Tv}h|vdad Vakt"
8140 PRINT "t Litet Sv{rd          A Od|dlig Zombie"
8150 PRINT "T Stort Sv{rd          M Fult Monster"
8160 PRINT "k Spikklubba           m Litet Monster"
8170 PRINT "O L{dersk|ld           $ Spindel"
8180 PRINT "0 Tr{sk|ld             & Fladdermus"
8190 PRINT "d Dryck"
8200 PRINT ". Guld"
8210 PRINT:PRINT "E Trappa ner (Tryck Enter)"
8220 RETURN

8400 REM === WAIT FOR HELP DISMISSAL ===
8410 PRINT CUR(22,0)"TRYCK EN TANGENT F]R ATT FORTS[TTA";
8420 GET K$
8430 IF K$="" THEN 8420
8440 RETURN

8500 REM === USE SCROLL ===
8510 IF RND(1)<0.5 THEN GOSUB 8550:RETURN
8520 GOSUB 8700:RETURN

8550 REM === SCROLL KILLS MONSTERS IN THE ROOM ===
8555 GOSUB 9400:C%=X%:M%=Y%
8560 IF R%=0% THEN 8650
8570 FOR A%=1% TO 3%
8580 S%=A%:F%=1%:GOSUB 9200:L%=PEEK(T%)
8590 IF L%=0% THEN 8640
8600 S%=A%:F%=2%:GOSUB 9200:O%=PEEK(T%)
8610 IF (L%<=P%(R%)) OR (L%>=P%(R%)+U%(R%)-1%) THEN 8640
8620 IF (O%<=Q%(R%)) OR (O%>=Q%(R%)+V%(R%)-1%) THEN 8640
8621 S%=A%:F%=3%:GOSUB 9200:P%=PEEK(T%)
8622 X%=L%:Y%=O%:GOSUB 9000:POKE T%,32
8623 S%=A%:F%=1%:GOSUB 9200:POKE T%,0
8624 S%=A%:F%=2%:GOSUB 9200:POKE T%,0
8625 S%=A%:F%=3%:GOSUB 9200:POKE T%,0
8626 GOSUB 9300
8640 NEXT A%
8650 X%=C%:Y%=M%:H%=H%-5%-INT(RND(1)*6%):S$="AJ":GOSUB 3410:RETURN

8700 REM === SCROLL TELEPORTS PLAYER ===
8705 GOSUB 9400:C%=X%:M%=Y%:L%=0%:D%=1%+INT(RND(1)*N%)
8710 FOR A%=1% TO N%
8720 G%=D%+A%-1%:IF G%>N% THEN G%=G%-N%
8730 IF G%=R% THEN 8780
8740 FOR K%=Q%(G%)+1% TO Q%(G%)+V%(G%)-2%
8750 FOR J%=P%(G%)+1% TO P%(G%)+U%(G%)-2%
8760 X%=J%:Y%=K%:GOSUB 9000
8770 IF PEEK(T%)=32% THEN L%=X%:O%=Y%:J%=P%(G%)+U%(G%)-2%:K%=Q%(G%)+V%(G%)-2%:A%=N%
8772 NEXT J%
8774 NEXT K%
8780 NEXT A%
8790 X%=C%:Y%=M%:GOSUB 9000
8792 IF L%=0% THEN PRINT CUR(21,32)CHR$(135)"FULLT";:PRINT CUR(21,38)CHR$(151)"j";:RETURN
8794 POKE T%,B%
8796 X%=L%:Y%=O%:GOSUB 9000:B%=PEEK(T%):POKE T%,93
8798 RETURN

8800 REM === DISPLAY ITEM UNDER PLAYER ===
8810 N$=""
8815 IF B%=32% THEN 8895
8820 IF B%=111% THEN N$="BR\D"
8830 IF B%=113% THEN N$="STEK"
8840 IF B%=42% THEN N$="PL]STER"
8850 IF B%=73% THEN N$="RUNOR"
8860 IF B%=100% THEN N$="DRYCK"
8870 IF (B%=116%) OR (B%=84%) THEN N$="SV[RD"
8880 IF (B%=79%) OR (B%=48%) THEN N$="SK\LD"
8890 IF B%=107% THEN N$="KLUBBA"
8892 IF B%=46% THEN N$="GULD"
8894 IF (B%=69%) OR (B%=70%) THEN N$="TRAPPA"
8895 IF S$<>"" THEN N$=S$:S$=""
8900 PRINT CUR(22,32)"       ";
8910 PRINT CUR(22,32)N$;
8920 RETURN

9000 REM === CALCULATE SCREEN ADDRESS FROM X%,Y% ===
9005 REM ABC80 video memory layout: 31744 is base address
9010 REM I% = row group (Y/8), T% = final address
9015 REM Screen is 40 chars wide, 24 rows, organized in 8-row bitplanes
9025 I%=INT((Y%-1%)/8%): REM Which 8-row bitplane (0-2)
9030 T%=31744%+(I%*40%)+((Y%-1%-(I%*8%))*128%)+(X%-1%): REM Address = base + bitplane offset + row*128 + X
9040 RETURN

9100 REM === CALCULATE HIDDEN INVENTORY ADDRESS FROM SLOT S% ===
9105 REM Stores 10 inventory slots in hidden off-screen area
9120 I%=INT((S%-1%)/8%): REM Which bitplane
9130 T%=31744%+((S%-1%-(I%*8%))*128%)+120%+I%: REM Store at X=120+ (off-screen), Y at bitplane
9140 RETURN

9200 REM === CALCULATE HIDDEN MONSTER ADDRESS FROM S%,F% ===
9205 REM Stores 3 monsters x 3 bytes each = 9 bytes total in hidden memory
9210 REM S% = monster slot (1-3), F% = field (1=X, 2=Y, 3=type)
9220 T%=10%+((S%-1%)*3%)+F%-1%: REM T% = byte offset (0-8)
9230 T%=31744%+((T%-INT(T%/8%)*8%)*128%)+120%+INT(T%/8%): REM Convert to screen address
9240 RETURN

9300 REM === HANDLE MONSTER DEATH ===
9305 S$="HAHA"
9307 IF U%>=99% THEN RETURN
9310 IF (P%=115%) OR (P%=125%) OR (P%=109%) OR (P%=36%) THEN U%=U%+1%:GOSUB 3450:RETURN
9320 IF (P%=83%) OR (P%=91%) OR (P%=77%) THEN U%=U%+5%:GOSUB 3450
9330 RETURN

9400 REM === FIND PLAYER'S ROOM ===
9402 IF H%(1)=0% THEN 9410
9404 IF (X%>H%(2)) AND (X%<H%(3)) AND (Y%>H%(4)) AND (Y%<H%(5)) THEN R%=H%(1):RETURN
9410 R%=0%
9420 FOR A%=1% TO N%
9430 IF (X%>P%(A%)) AND (X%<P%(A%)+U%(A%)-1%) AND (Y%>Q%(A%)) AND (Y%<Q%(A%)+V%(A%)-1%) THEN R%=A%
9440 NEXT A%
9450 H%(1)=R%:IF R%=0% THEN RETURN
9460 H%(2)=P%(R%):H%(3)=P%(R%)+U%(R%)-1%
9470 H%(4)=Q%(R%):H%(5)=Q%(R%)+V%(R%)-1%
9480 RETURN
