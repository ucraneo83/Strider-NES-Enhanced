; RAM of the original game used by the patches (docs/MEMORY.md has the evidence)
keysNew     = $5A       ; buttons pressed this frame (A = bit 7)
playerX     = $0508     ; screen position, pixels
playerY     = $050B     ; feet, one line above the floor
topTile     = $050D
pad         = $050E     ; buttons held, left+right removed
velYlo      = $0514
velY        = $0515
facing      = $051B     ; 1 right, 2 left
jumpTimer   = $0527     ; counts down through the whole arc; 0 = not jumping
jumpKind    = $0528     ; row of the jump table: 0, 3, 6 or 9
noJump538   = $0538
climbing    = $0545     ; 0 no, 1 ceiling, 2 wall
headHeight  = $054B
tileBelow   = $054C
tileHead    = $0553     ; in front, head height
tileSide    = $055A     ; in front, feet height
tileFeet    = $055E
tileAhead   = $0562     ; 16 px ahead, below the feet
flags561    = $0561
lastJumpDir = $056D     ; direction of the last jump: no second jump the same way
lowRoof     = $037B
swing       = $0542     ; attack: counts 1 to 8
swordX      = $0550     ; what the enemies look at; 0 = no sword
swordY      = $0551
trick       = $0536
charge      = $055D     ; Up held: the aimed sword
sliding     = $054F
locked4D9   = $04D9
level       = $048B
keysHeld    = $048C     ; bits 80 to 08: keys 1 to 5; 01: Matic is beaten
filesHeld   = $048E     ; bits 80 to 04: files 1 to 6
filesAnalysed = $048F   ; the same bits, set by ANALYZE
; new variables
aBuffer     = $0564     ; frames for which an A press still counts
wallMemory  = $0565     ; frames since a wall was touched during a jump
; ROM routines
tileAtSide  = $C8E9     ; tile at the player, shifted 6 px to the moving or facing side
tileAt      = $C904     ; tile exactly at playerX, playerY
jumpRow     = $994C     ; Y = row of the jump table
jumpStart   = $99A0     ; first timer value per row
jumpApex    = $99A2     ; timer value where the arc turns down

bBuffer     = $0566     ; B presses of the last 6 frames, one bit each
bladeCount  = $05B5     ; bytes of the blade's sprites waiting for the end of the list
colsValid   = $05B6     ; not 0: the colours of both screens at $0380-$03FF are the ones the next columns need
doneCam     = $05B7     ; 4 bytes, $053B-$053E as they were at the end of the last step
shownCam    = $05BB     ; 4 bytes, the same for the sprites that are on the screen
bladeSprites = $0583    ; 32 bytes, 0 whenever nothing waits: the title draws $058E-05A4 as an empty line
tileTagA    = $05A5     ; the last 16 cells looked up (tilecache_a.s)
tileTagB    = $0640
tileShape   = $04E5     ; 17 bytes
swingNo     = $04F6     ; number of the swing, never 0
swordTest   = $04F7     ; the swing an enemy is being tested against; 0: a shot, or no swing
hitBySwing  = $38       ; in the 64 bytes of a figure (nothing in the game uses it): the swing that hit him last
spareReady  = $04FE     ; page of the copy of the sprite list while it is newer than the picture, else 0
SPARE       = $7F00     ; the copy: 256 bytes of the cartridge's memory
; Enhanced Plus
saveSlot    = $04FC     ; 0 = nothing is saved, 1 = the slot of the title (slotSel) is kept up to date, $80 = save at once
savedSum    = $04FD     ; sum of the progress when it was saved
SAVE_ENTRY  = $BFDB     ; the same place in banks 2 and 5
SLOT_AT     = $22EB     ; title, row 23
ERASE       = 120       ; pictures Select must be held
; battery memory for the map
arrowTiles  = $603C     ; the shape that is loaded: 1 up, 2 right, 3 up and right, 0 none
arrowShown  = $603E     ; the direction whose shape is loaded; $FF: none
arrowNext   = $603F     ; the last direction found
arrowDir    = $603D     ; 0 up, clockwise to 7; $FF: no arrow
arrowMark   = $7EE0     ; the directions at $6C00 are complete (arrow13.s)
ARROW_MARK  = $A7
arrowOff    = $7EE1     ; 1: the player does not want the arrow (map page: up or down)
place       = $6036     ; 0 to 8, order as in map5.s
stage       = $CB       ; the game: 0 Kazakh, 1 and 2 Egypt, 3 China, 4 Africa, 6 ship and Red Dragon, 7 and 8 Los Angeles, 9 Japan, 10 Australia
hereRow     = $6037     ; the room Strider is in ...
hereCol     = $6038
hereX       = $6039     ; ... and where in it, in map pixels
hereY       = $603A
visitBase   = $603B     ; first byte of this place in `visits`
visits      = $6080     ; slot x 80 + place x 8 + row: one bit per room; Egypt has a 9th row; the last byte is a mark
VISIT_SIZE  = 80
VISIT_MARK  = $4D
HINT_AT     = $2384     ; pause menu, last row of the DATA FILE box
MAP_CODE    = $6200     ; the map page's code runs here
lastTrick   = $0567     ; pause menu: the trick used last
A_BUFFER    = 6
WALL_MEMORY = 16
BLADE       = 26        ; the blade reaches this far below the original's hit point
CAMERA_R    = $88       ; screen columns where the camera starts to follow (original: $90 and $70). With no
CAMERA_L    = $78       ; slack at all it scrolls on every small turn, which costs dropped frames
