; Copyright Piranha 1986, CMTB Animation, 2026 ArcadeGeek LTD.
; Label naming is loosely based on Action_ActionName_SubAction e.g.
; Print_HighScore_Loop.

> $4000 @rom
> $4000 @org=$4000
> $4000 @start
> $4000 @writer=:linking.PiranhaAsmWriter
> $4000 @expand=#DEF1(#SKOOLKID(addr,anchor=0)(name)#HTML(<a rel="noopener nofollow" href="https://skoolkit.ca/disassemblies/rom/#IF({{mode[base]}}==16)(hex/)asm/#IF({{mode[base]}}==16)(#EVAL({addr},16,4),#EVAL({addr})).html#IF({anchor})(#CHR(35)#IF({{mode[base]}}==16)(#EVAL({anchor},16,4),#EVAL({anchor})))">){name}#HTML(</a>))
> $4000 @expand=#DEF(#POKE()(anchor,text) #LINK(Pokes#$anchor)($text))
> $4000 @expand=#DEF(#COLOUR(id)#LET(ink=$id&$07)#IF({ink}>=$00)(INK:#MAP({ink})(UNKNOWN,0:BLACK,1:BLUE,2:RED,3:MAGENTA,4:GREEN,5:CYAN,6:YELLOW,7:WHITE)), #LET(paper=$id>>$03&$07)#IF({paper}>=$00)(PAPER:#MAP({paper})(UNKNOWN,0:BLACK,1:BLUE,2:RED,3:MAGENTA,4:GREEN,5:CYAN,6:YELLOW,7:WHITE))#LET(bright=$id&$40)#IF({bright}>$00)( (BRIGHT))#LET(flash=$id&$80)#IF({flash}>$00)( (FLASH: ON)))
> $4000 @expand=#DEF(#INK(id)#LET(bright=$id&$40)#LET(flash=$id&$80)#LET(ink=$id&$07)#IF({ink}>=$00)(#MAP({ink})(UNKNOWN,0:BLACK,1:BLUE,2:RED,3:MAGENTA,4:GREEN,5:CYAN,6:YELLOW,7:WHITE))#IF({bright}>$00)( (BRIGHT))#IF({flash}>$00)( (FLASH: ON)))
; Link a graphic-set index to its base via #R$730B (set x #N$02).
; Matches #R$E9EF / #R$E841: entry 0 is set #N$00; live F4 sets are
; #N$01-#N$06.
> $4000 @expand=#DEF(#GRAPHICSET(n)#R(#PEEK($730B+$n*$02)+#PEEK($730B+$n*$02+$01)*$0100)(#N($n)))
; Tile step byte after a layout tile (see #R$E7A0 and #R$E78C):
; bits 0-6 encode the horizontal delta as (step-#N$20); values
; <= #N$20 also add one row down. When the tile paper is black,
; bit 7 set keeps black paper; bit 7 clear takes colour from the
; cell underneath (#R$E792). If that cell's bit 6 is set, #R$E797
; shifts its ink into the paper field; otherwise the cell's paper
; bits are used (#R$E79A).
> $4000 @expand=#DEF2(#TILESTEP(d,a)#LET(s=$d&$7F)#LET(paper=$a>>$03&$07)#LET(keep$=#IF({paper}==$00)(#IF($d&$80)(#CHR$2C keeping black paper,#CHR$2C keeping the background paper)))#IF({s}<$20)(left by #N($20-{s}) and down by #N$01#FORMAT0({keep$}))#IF({s}==$20)(down by #N$01#FORMAT0({keep$}))#IF({s}>$20)(right by #N({s}-$20)#FORMAT0({keep$})))
b $4000 Loading Screen
@ $4000 label=Loading
D $4000 Shown while the game is loading.
N $4000 #UDGTABLE
. { =h The Trap Door Loading Screen. }
. { #SCR$02(loading) }
. UDGTABLE#
  $4000,$1800,$20 Pixels.
  $5800,$0300,$20 Attributes.

i $5B00

t $5F65 Tape Header Remnant
@ $5F65 org=$5F65
@ $5F65 label=TapeHeaderRemnant
D $5F65 Leftover tape header name "TRAPDOOR".
  $5F65,$0A "TRAPDOOR".

i $5F6F

b $636D Data: Display Buffer Scratch
@ $636D org=$636D
@ $636D label=Data_DisplayBufferScratch
D $636D Small block of non-zero data immediately before the primary display
. buffer.
  $636D,$33

b $63A0 Primary Display Buffer
@ $63A0 label=PrimaryDisplayBuffer
D $63A0 #N$0780-byte off-screen display buffer. Swapped with #R$6B20 via
. #R$72EA.
  $63A0,$0780

b $6B20 Secondary Display Buffer
@ $6B20 label=SecondaryDisplayBuffer
D $6B20 The off-screen display buffer, which goes up to #R$729F. The menu music
. is loaded into the top part of it, at #R$6F04, and #R$AAB3 copies it to
. #R$FC6C before the buffer is used.
  $6B20,$03E4

b $6F04 Menu Music Source
@ $6F04 label=MenuMusicSource
D $6F04 The menu music, and the code which plays it. #R$AAB3 copies all of
. this to #R$FC6C before it's used, so see there for how it works.
. The code comes first, up to #R$6F04(#N$70D2). It's shown as data here, because
. its calls and jumps only make sense at the address it's copied to. The rest is
. the notes (#R$FE3B).
  $6F04,$038A

t $728E Leftover: Music.en
@ $728E label=Leftover_MusicEn
D $728E The end of the menu music (#R$6F04). The first byte is the terminator
. for channel two (#R$FFF6), but nothing uses the text after it.
B $728E,$01 Terminator.
  $728F,$08 "#STR(#PC,$04,$08)".

u $7297
D $7297 Final bytes of the secondary display buffer after the menu-music source.
B $7297,$09

c $72A0 Game Start Alias
@ $72A0 label=Alias_GameStart
D $72A0 Jumps to #R$AAB3.
E $72A0 View the equivalent code in;
. #LIST
. { #FLUNKY$6D60 }
. LIST#
  $72A0,$03 Jump to #R$AAB3 to restart the game.

g $72A3 Saved Entities Length
@ $72A3 label=SavedEntitiesLength
D $72A3 How many bytes the entities use. #R$AFA9 sets this when it saves them,
. and #R$AB31 uses it to restore them for a new game.
W $72A3,$02

g $72A5 Saved Game State Length
@ $72A5 label=SavedGameStateLength
D $72A5 How many bytes the game state uses. #R$AFA9 sets this when it saves
. it, and #R$AB31 uses it to restore it for a new game.
W $72A5,$02

g $72A7 Pointer: Saved Game State
@ $72A7 label=Pointer_SavedGameState
D $72A7 Where the saved game state starts, which is just after the saved
. entities (#R$FA0E).
W $72A7,$02

g $72A9 Flag: Learner Berk Mode
@ $72A9 label=Flag_LearnerBerkMode
D $72A9 Set by the main menu (#R$F43D): #N$00 = Super Berk, #N$01 = Learner
. Berk. #R$DE19 uses this to choose the message before the rating, which is
. #R$DDF7 or #R$DDD5.
N $72A9 See #POKE(learner_or_super_berk,Learner Or Super Berk).
B $72A9,$01

g $72AA Pointer: Last Entity Found
@ $72AA label=Pointer_LastEntityFound
D $72AA The address of whatever was found by the last overlap test (#R$F252,
. #R$F2C2, #R$F32A or #R$F38D).
W $72AA,$02

g $72AC Pointer: Held Entity
@ $72AC label=Pointer_HeldEntity
D $72AC The address of the entity that Berk is holding, or is about to pick
. up. It's only being held while his carrying flag is set (bit #N$04 of flags
. byte 3).
W $72AC,$02

g $72AE Current Task Index
@ $72AE label=CurrentTaskIndex
D $72AE The number of the task: worms (#N($01)), eggs, slimies, eyeballs, and
. then the final task (#N($05)). #N$00 means that there's no task at the
. moment, which is before the first one, between tasks and after the safe has
. been broken open.
N $72AE See #POKE(start_on_task,Start On Task).
B $72AE,$01

g $72AF Active Creature
@ $72AF label=ActiveCreature
D $72AF Which creature is out in the cave, chosen by #R$AB95. #N($02), #N$03 and
. #N$04 are the creatures updated by #R$BECD, #R$C378 and #R$CAA7. #N$00 means
. that one hasn't been chosen, #N$01 is used until the first task is over, and
. #N$05 is used in the final task.
B $72AF,$01

g $72B0 Completed Task Count
@ $72B0 label=CompletedTaskCount
D $72B0 How many tasks have been completed. #R$DE33 uses this to choose the
. player's rating.
B $72B0,$01

g $72B1 Pointer: Berk Script Position
@ $72B1 label=Pointer_BerkScriptPosition
D $72B1 Berk's place in his script (#R$B41A).
W $72B1,$02

g $72B3 Game Event Flags
@ $72B3 label=GameEventFlags
D $72B3 What is happening in the cave.
. #TABLE(default,centre,centre)
. { =h Bit | =h Meaning }
. { #N$00 | Something is falling (#R$B258) }
. { #N$01 | The trap door is open }
. { #N$02 | Something has been thrown into the air (#R$B1A9) }
. { #N$03 | There is something on the dumb waiter }
. { #N$04 | The trap door is locked, as something is coming through it }
. { #N$06 | An entity is being pushed into the open trap door }
. { #N$07 | A creature is out in the cave }
. TABLE#
B $72B3,$01

g $72B4 Task Status Flags
@ $72B4 label=TaskStatusFlags
D $72B4 Progress through the tasks.
. #TABLE(default,centre,centre)
. { =h Bit | =h Meaning }
. { #N$00 | The safe has been broken open, so the game is over }
. { #N$04 | The safe has been smashed (type #N$18) }
. { #N$05 | The safe has been opened }
. { #N$06 | The safe has been sent down }
. { #N$07 | Everything has been tidied up }
. TABLE#
B $72B4,$01

g $72B5 Task Two Flags
@ $72B5 label=TaskTwoFlags
D $72B5 Flags for the eggs task.
. #TABLE(default,centre,centre)
. { =h Bit | =h Meaning }
. { #N$01 | Something has hit the bird }
. { #N$02 | The bird has to leave }
. { #N$03 | An egg has landed on the floor }
. { #N$04 | The eggs are cooked }
. { #N$05 | The pan is hot }
. { #N$06 | All the eggs are in the pan }
. { #N$07 | There is an egg in the pan }
. TABLE#
N $72B5 Bits #N$04 to #N$07 choose what the Thing Upstairs says (#R$E2D0).
B $72B5,$01

g $72B6 Task Three Flags
@ $72B6 label=TaskThreeFlags
D $72B6 Flags for the slimies task.
. #TABLE(default,centre,centre)
. { =h Bit | =h Meaning }
. { #N$00 | Never set, but tested by #R$D921 }
. { #N$01 | Berk has picked up a slimy }
. { #N$02 | There is a slimy loose in the cave }
. { #N$04 | The slimies are boiled }
. { #N$05 | The cauldron is hot }
. { #N$06 | All the slimies are in the cauldron }
. { #N$07 | There is a slimy in the cauldron }
. TABLE#
N $72B6 Bits #N($00), #N($01), #N($02), #N$04 and #N$06 choose which hint Boney
. gives (#R$D8DE).
N $72B6 Bits #N$04 to #N$07 choose what the Thing Upstairs says (#R$E2D0).
B $72B6,$01

u $72B7
B $72B7,$01

g $72B8 Task One Flags
@ $72B8 label=TaskOneFlags
D $72B8 Flags for the worms task.
. #TABLE(default,centre,centre)
. { =h Bit | =h Meaning }
. { #N$06 | All the worms are in the can }
. { #N$07 | There is a worm in the can }
. TABLE#
N $72B8 These choose what the Thing Upstairs says (#R$E2D0).
B $72B8,$01

g $72B9 Task Four Flags
@ $72B9 label=TaskFourFlags
D $72B9 Flags for the eyeballs task.
. #TABLE(default,centre,centre)
. { =h Bit | =h Meaning }
. { #N$01 | A seed has been planted }
. { #N$02 | The juice missed the bottle (#R$CBCE) }
. { #N$03 | There is a plant to grow (#R$CE4B) }
. { #N$04 | An eyeball has been put in the vat, for Boney's hints }
. { #N$06 | The vat has had all the eyeballs }
. { #N$07 | An eyeball has been put in the vat, for the Thing Upstairs }
. TABLE#
N $72B9 Bits #N($01), #N$02 and #N$04 choose which hint Boney gives (#R$D930).
N $72B9 Bits #N$06 and #N$07 choose what the Thing Upstairs says (#R$E2D0).
B $72B9,$01

g $72BA Weight Flags
@ $72BA label=WeightFlags
D $72BA Flags for the weight and its lever.
. #TABLE(default,centre,centre)
. { =h Bit | =h Meaning }
. { #N$00 | The position of the weight's lever (#R$B005) }
. { #N$01 | Change the weight back to its normal picture }
. { #N$02 | The weight has squashed something }
. { #N$03 | Never set, but would stop Berk from pulling the lever (#R$B990) }
. TABLE#
B $72BA,$01

g $72BB Weight Fall Speed
@ $72BB label=WeightFallSpeed
D $72BB How many characters the weight falls in the next frame (#R$B034), or
. #N$00 when it isn't falling.
B $72BB,$01

g $72BC Worm Timer
@ $72BC label=WormTimer
D $72BC The timer of the worm which is being moved (#R$D45B). Bit #N$07 is set
. while the worm is looking for Drutt.
B $72BC,$01

g $72BD Worms In Can Count
@ $72BD label=WormsInCanCount
D $72BD How many worms are in the can. #R$D446 adds one, and #R$EDB1 takes one
. off when a worm is tipped out.
B $72BD,$01

g $72BE Slimies In Cauldron Count
@ $72BE label=SlimiesInCauldronCount
D $72BE How many slimies have been put in the cauldron (#R$C63B).
B $72BE,$01

g $72BF Eggs In Pan Count
@ $72BF label=EggsInPanCount
D $72BF How many eggs have landed in the pan (#R$C06E).
B $72BF,$01

g $72C0 Eggs Laid Count
@ $72C0 label=EggsLaidCount
D $72C0 How many eggs the bird has laid (#R$C027). It leaves after #N$04 of
. them.
B $72C0,$01

g $72C1 Bottle Fill Count
@ $72C1 label=BottleFillCount
D $72C1 How many crushed eyeballs are in the bottle (#R$CBCE). The task needs
. #N$03.
B $72C1,$01

g $72C2 Eyeballs In Vat Count
@ $72C2 label=EyeballsInVatCount
D $72C2 How many eyeballs are in the vat. #R$CF1E adds one, and #R$CBCE takes
. one off when the crusher crushes it.
B $72C2,$01

g $72C3 Cauldron Heat
@ $72C3 label=CauldronHeat
D $72C3 How hot the cauldron is. Each flame adds #N$32 (#R$C5D2), and #R$C378
. cools it down.
B $72C3,$01

g $72C4 Pan Heat
@ $72C4 label=PanHeat
D $72C4 How hot the pan is (#R$C095). The eggs cook at #N($32), and the pan is
. too hot to hold at #N$C8.
B $72C4,$01

g $72C5 Type Of Entity Sent Up
@ $72C5 label=TypeOfEntitySentUp
D $72C5 The type of whatever Berk has sent up on the dumb waiter (#R$AE5D). Used
. by #R$E2B7 to choose a message.
B $72C5,$01

g $72C6 Task Timer Frame Counter
@ $72C6 label=TaskTimerFrameCounter
D $72C6 How many frames are left until the next step of the task timer
. (#R$AC48).
B $72C6,$01

g $72C7 Boney's State
@ $72C7 label=BoneyState
D $72C7 What has just happened to Boney (#R$D7D3). #N$00 means that he has been
. picked up, so he gives a hint. #N$02 to #N$08 are the numbers of his messages
. at #R$DD54, #N$FE means that he has just said one, and #N$FF means that he has
. nothing to say.
B $72C7,$01

g $72C8 First Task Started Flag
@ $72C8 label=Flag_FirstTaskStarted
D $72C8 Set to #N$01 by #R$ABDF when the first task starts. The first task is
. always the same, and the others are chosen at random.
B $72C8,$01

g $72C9 Task Selection Table
@ $72C9 label=TaskSelectionTable
D $72C9 The tasks which #R$AB95 can choose from. Bit #N$07 is set once a task
. has been used. The final task (#N$05) is chosen separately, at #R$AC10.
B $72C9,$01 Worms. The number isn't needed, as this task is always first.
B $72CA,$01 Eggs.
B $72CB,$01 Slimies.
B $72CC,$01 Eyeballs.
B $72CD,$01 Terminator.

g $72CE Dumb Waiter Step
@ $72CE label=DumbWaiterStep
D $72CE How far the dumb waiter is through its trip (#R$ADA1), or #N$00 when it
. isn't moving. #R$F1DF sets it to #N$01 when Berk pulls the lever.
B $72CE,$01

g $72CF Pointer: Current Script Position
@ $72CF label=Pointer_CurrentScriptPosition
D $72CF The place in the script which is being run (#R$EC2E). Each creature
. keeps its own copy, e.g. #R$72D1 for the mobile flamer, which is copied here
. and back again.
W $72CF,$02

g $72D1 Pointer: Mobile Flamer Script Position
@ $72D1 label=Pointer_MobileFlamerScriptPosition
D $72D1 The mobile flamer's place in its script (#R$C2E8).
W $72D1,$02

g $72D3 Pointer: Drutt Script Position
@ $72D3 label=Pointer_DruttScriptPosition
D $72D3 Drutt's place in his script (#R$CF44).
W $72D3,$02

g $72D5 Pointer: Bird Script Position
@ $72D5 label=Pointer_BirdScriptPosition
D $72D5 The bird's place in its script (#R$BE6D).
W $72D5,$02

g $72D7 Pointer: Crusher Script Position
@ $72D7 label=Pointer_CrusherScriptPosition
D $72D7 The crusher's place in its script (#R$CA23).
W $72D7,$02

g $72D9 Pointer: Ghost Script Position
@ $72D9 label=Pointer_GhostScriptPosition
D $72D9 The ghost's place in its script (#R$BBE0).
W $72D9,$02

g $72DB Bonus
@ $72DB label=Bonus
D $72DB The bonus for the current task. It counts down while the task is being
. played, and what is left is paid into the score one point at a time by
. #R$AEE1.
W $72DB,$02

g $72DD Score
@ $72DD label=Score
D $72DD Current score.
W $72DD,$02

g $72DF Worm Script Positions And Timers
@ $72DF label=WormScriptPositionsAndTimers
D $72DF Three bytes for each of the three worms (#R$D45B). The first two are its
. place in the worm scripts at #R$D3C8, and the third is its timer.
B $72DF,$09,$03

g $72E8 Saved Depth
@ $72E8 label=SavedDepth
D $72E8 The depth of the container that Berk is emptying (#R$ED36), but
. nothing reads it. #R$AFC5 only uses the address, as the end of the game state
. to back up.
B $72E8,$01

g $72E9 Held Entity Y-Extent
@ $72E9 label=HeldEntityYExtent
D $72E9 Where the bottom of the held entity will be when it's put down on top
. of something (#R$B6D8), or #N$00 to put it on the floor (#R$F13E).
B $72E9,$01

g $72EA Current Display Buffer Flag
@ $72EA label=CurrentDisplayBufferFlag
D $72EA Which display buffer is the current one: #R$63A0 (#N$00) or #R$6B20
. (#N$01). They swap over after every frame (#R$AB10).
B $72EA,$01

g $72EB Current Task's Flags
@ $72EB label=CurrentTaskFlags
D $72EB A copy of the flags for the current task, made by #R$E27E. Used by
. #R$E2D0 to choose a message.
B $72EB,$01

g $72EC Container Emptying Delay
@ $72EC label=ContainerEmptyingDelay
D $72EC How long to wait before the next thing falls out of the container that
. Berk is emptying (#R$ECDB).
B $72EC,$01

g $72ED Held Entity Width
@ $72ED label=HeldEntityWidth
D $72ED How wide the held entity is, less one character (#R$F11C).
B $72ED,$01

g $72EE Held Entity Height
@ $72EE label=HeldEntityHeight
D $72EE How tall the held entity is, less one character (#R$F11C).
B $72EE,$01

u $72EF
B $72EF,$01

g $72F0 Task Timer
@ $72F0 label=TaskTimer
D $72F0 How much of the time for the task has gone. #R$AC62 adds to this, and
. the time runs out at #N$A0 (#R$AC69). It also sets the colour of the bar at
. the bottom of the screen (#R$ACA2).
B $72F0,$01

g $72F1 Number Of Extra Bonuses
@ $72F1 label=NumberOfExtraBonuses
D $72F1 How many extra bonuses to pay for what was sent up, e.g. one for each
. worm. #R$E2CA sets it from the message, and if it's #N$00 then the task isn't
. complete (#R$AE6A).
B $72F1,$01

g $72F2 Game Tick Counter
@ $72F2 label=GameTickCounter
D $72F2 How many frames are left to wait before the next task starts (#R$ABC0).
B $72F2,$01

g $72F3 High Score
@ $72F3 label=HighScore
D $72F3 The high score (#R$F6A6). Like the score, this leaves out the last two
. zeros.
W $72F3,$02

g $72F5 Pointer: Current Display Buffer
@ $72F5 label=Pointer_CurrentDisplayBuffer
D $72F5 Which display buffer is being drawn in (#R$E73F), either #R$63A0 or
. #R$6B20.
W $72F5,$02

g $72F7 Base Position
@ $72F7 label=BasePosition
D $72F7 Where the layout which is being drawn starts, so that it can go back
. there (#R$E866). The low byte is the row, and the high byte is the column.
W $72F7,$02

g $72F9 Pointer: Current Character Set
@ $72F9 label=Pointer_CurrentCharacterSet
D $72F9 The address of the character set used by #R$EB67.
W $72F9,$02

g $72FB Camera Edges
@ $72FB label=CameraEdges
D $72FB The x-coordinates of the left and right edges of what the camera can
. see. They are #N$20 characters apart.
B $72FB,$01 Left edge.
B $72FC,$01 Right edge.

g $72FD Pointer: Script Loop Start
@ $72FD label=Pointer_ScriptLoopStart
D $72FD Where the current script loop starts (#R$EC53).
W $72FD,$02

g $72FF Pointer: Graphic Layout Loop Start
@ $72FF label=Pointer_GraphicLayoutLoopStart
D $72FF Where the current layout loop starts (#R$E7F9).
W $72FF,$02

g $7301 Script Loop Counter
@ $7301 label=ScriptLoopCounter
D $7301 How many times the current script loop has left to run (#R$EC61).
B $7301,$01

g $7302 Graphic Layout Loop Counter
@ $7302 label=GraphicLayoutLoopCounter
D $7302 How many times the current layout loop has left to run (#R$E808).
B $7302,$01

g $7303 Berk X Coordinate Copy
@ $7303 label=BerkXCoordinateCopy
D $7303 A copy of Berk's left edge (#R$B424).
B $7303,$01

g $7304 Berk X-Extent Copy
@ $7304 label=BerkXExtentCopy
D $7304 A copy of Berk's right edge (#R$B42A).
B $7304,$01

g $7305 Berk Depth Copy
@ $7305 label=BerkDepthCopy
D $7305 A copy of Berk's depth (#R$B41E), from #N$00 at the back to #N$05 at
. the front.
B $7305,$01

g $7306 Current Graphic Set
@ $7306 label=CurrentGraphicSet
D $7306 The graphic set which tiles are being drawn from (#R$E83E). It is
. stored in the display buffer with each tile.
B $7306,$01

g $7307 Current Text Attribute
@ $7307 label=CurrentTextAttribute
D $7307 The colour used by #R$EB67.
B $7307,$01

g $7308 Current Attribute
@ $7308 label=CurrentAttribute
D $7308 The attribute for every tile in a layout (#R$E835), or #N$00 if each
. tile has its own.
B $7308,$01

g $7309 Pending Sound Index
@ $7309 label=PendingSoundIndex
D $7309 The sound which #R$F9AF plays next, or #N$00 if there isn't one. Bit
. #N$07 is set if it replaces any other sound (#R$F8F9).
B $7309,$01

g $730A Camera Delay
@ $730A label=CameraDelay
D $730A How many frames the camera has to stay where it is (#R$F1F3), so that
. Berk can be seen flying off the screen (#R$EA73).
B $730A,$01

w $730B Table: Graphic Sets
@ $730B label=Table_GraphicSets
D $730B The address of each graphic set, used by #R$E9EF.
. #TABLE(default,centre,centre,centre,centre)
. { =h Set | =h Address | =h Tiles | =h Used for }
. { #N$00 | #N($0000,$04,$04) | None | Unused }
. { #N$01 | #R$7C51 | #N$B3 | Scenery and props }
. { #N$02 | #R$81E9 | #N$8F | More scenery and props }
. { #N$03 | #R$7419 | #N$A8 | Berk, Drutt, the worms and most other entities }
. { #N$04 | #R$7959 | #N$5F | More scenery }
. { #N$05 | #R$8661 | #N$65 | The trap door and more scenery }
. { #N$06 | #R$8989 | #N$3C | Extra tiles }
. TABLE#
E $730B View the equivalent data in;
. #LIST
. { #FLUNKY$E546 }
. LIST#
W $730B,$02 Graphic set #N$00 (unused).
W $730D,$02 Graphic set #N((#PC-$730B)/$02).
L $730D,$02,$06

b $7319 Bitmap Mirror Image Lookup Table
@ $7319 label=BitmapMirrorLookup
D $7319 Entry n holds n with its eight bits in reverse order, so bit #N$07
. swaps with bit #N($00), bit #N$06 with bit #N($01), and so on. #R$EA23
. passes each of a tile's eight bitmap bytes through it when the tile's
. attribute bit #N$07 is set, which draws the tile mirrored left to right, so
. one copy of the graphics serves both facing directions.
E $7319 View the equivalent data in;
. #LIST
. { #FLUNKY$E562 }
. LIST#
  $7319,$0100,b8

b $7419 Graphics: Entities
@ $7419 label=Graphics_Entities
D $7419 Graphic set #N($03), for Berk, Drutt, the worms and most other
. entities (#R$730B).
  $7419,$08 #UDGTABLE(default,centre,centre)
. { #N((#PC-$7419)/$08) | #UDG(#PC) }
. UDGTABLE#
L $7419,$08,$A8

b $7959 Graphics: Extra Scenery
@ $7959 label=Graphics_ExtraScenery
D $7959 Graphic set #N($04), for more scenery (#R$730B).
  $7959,$08 #UDGTABLE(default,centre,centre)
. { #N((#PC-$7959)/$08) | #UDG(#PC) }
. UDGTABLE#
L $7959,$08,$5F

b $7C51 Graphics: Scenery
@ $7C51 label=Graphics_Scenery
D $7C51 Graphic set #N($01), for scenery and props (#R$730B).
  $7C51,$08 #UDGTABLE(default,centre,centre)
. { #N((#PC-$7C51)/$08) | #UDG(#PC) }
. UDGTABLE#
L $7C51,$08,$B3

b $81E9 Graphics: More Scenery
@ $81E9 label=Graphics_MoreScenery
D $81E9 Graphic set #N($02), for more scenery and props (#R$730B).
  $81E9,$08 #UDGTABLE(default,centre,centre)
. { #N((#PC-$81E9)/$08) | #UDG(#PC) }
. UDGTABLE#
L $81E9,$08,$8F

b $8661 Graphics: Trap Door
@ $8661 label=Graphics_TrapDoor
D $8661 Graphic set #N($05), for the trap door and more scenery (#R$730B).
  $8661,$08 #UDGTABLE(default,centre,centre)
. { #N((#PC-$8661)/$08) | #UDG(#PC) }
. UDGTABLE#
L $8661,$08,$65

b $8989 Graphics: Extra Tiles
@ $8989 label=Graphics_ExtraTiles
D $8989 Graphic set #N($06), which has a few extra tiles (#R$730B).
  $8989,$08 #UDGTABLE(default,centre,centre)
. { #N((#PC-$8989)/$08) | #UDG(#PC) }
. UDGTABLE#
L $8989,$08,$3C

b $8B69 State Data: Simple Entities
@ $8B69 label=StateData_SimpleEntities
D $8B69 The simple entities, which are mostly fixed scenery. They are followed
. by the complex entities (#R$8EE9) and the rest of the scenery (#R$90B7), and
. most routines treat them all as one long list. It ends with #N$FF. Bit #N$07
. of the type is set when an entity is hidden, or inside a container.
N $8B69 These are the bits in flags byte 1.
. #TABLE(default,centre,centre)
. { =h Bit | =h Meaning }
. { #N$00 | Can be hit (#R$F2C2) }
. { #N$01 | Can be used from in front (#R$F25F) }
. { #N$02 | Blocks the way (#R$F32A and #R$F38D) }
. { #N$03 | Can be pushed }
. { #N$04 | Can be picked up }
. { #N$05 | Ignored, as it's held or in a container }
. { #N$06 | On the dumb waiter }
. { #N$07 | Falling (#R$B258) }
. TABLE#
N $8B69 These are the bits in flags byte 2.
. #TABLE(default,centre,centre)
. { =h Bit | =h Meaning }
. { #N$00 | Thrown into the air (#R$B1A9) }
. { #N$01 | A container, which things can fall into }
. { #N$02 | Things can be put on top of it }
. { #N$03 | Too hot, so Berk drops it }
. { #N$04 | Sliding into the trap door (#R$B21E) }
. { #N$05 | Falling through the trap door (#R$B258) }
. { #N$06 | Being tipped up (#R$ECDB) }
. { #N$07 | The ghost takes it (#R$BC81) }
. TABLE#
N $8B69 Blue staircase (type #N($32), depth #N($00), layout #R$A839).
N $8B77 Blue staircase (type #N($32), depth #N($00), layout #R$A839).
N $8B85 Blue staircase (type #N($32), depth #N($00), layout #R$A839).
N $8B93 Blue staircase (type #N($32), depth #N($00), layout #R$A839).
N $8BA1 Blue staircase (type #N($32), depth #N($00), layout #R$A839).
N $8BAF Blue staircase (type #N($32), depth #N($00), layout #R$A839).
N $8BBD Blue staircase (type #N($50), depth #N($00), layout #R$A839).
N $8BCB Water dripping in the Swamp (type #N($32), depth #N($00), layout
. #R$A929).
N $8BD9 Shelf (type #N($36), depth #N($00), layout #R$A64F).
N $8BE7 Shelf (type #N($36), depth #N($00), layout #R$A64F).
N $8BF5 Way out of the Swamp, which isn't drawn (type #N($66), depth #N($00),
. layout #R$A272).
N $8C03 Patio railings (type #N($32), depth #N($01), layout #R$A2A8).
N $8C11 Floor (type #N($32), depth #N($01), layout #R$A2F1).
N $8C1F Loose stones in the wall (type #N($32), depth #N($01), layout #R$A28B).
N $8C2D Way out, which isn't drawn (type #N($64), depth #N($01), layout
. #R$A272).
N $8C3B Way out, which isn't drawn (type #N($64), depth #N($01), layout
. #R$A272).
N $8C49 Green stone pillar (type #N($32), depth #N($01), layout #R$A5E9).
N $8C57 Way out, with a green stone pillar (type #N($64), depth #N($01), layout
. #R$A5B6).
N $8C65 Green stone pillar (type #N($32), depth #N($01), layout #R$A5B6).
N $8C73 Green stone pillar (type #N($32), depth #N($01), layout #R$A5E9).
N $8C81 Floor (type #N($32), depth #N($01), layout #R$A2F1).
N $8C8F Way out, which isn't drawn (type #N($64), depth #N($01), layout
. #R$A272).
N $8C9D Upper level ledge (type #N($32), depth #N($01), layout #R$A6BB).
N $8CAB Way out, with a green stone pillar (type #N($64), depth #N($01), layout
. #R$A5B6).
N $8CB9 Green stone pillar (type #N($32), depth #N($01), layout #R$A5B6).
N $8CC7 Shelf (type #N($36), depth #N($01), layout #R$A64F).
N $8CD5 Shelf (type #N($36), depth #N($01), layout #R$A64F).
N $8CE3 Shelf (type #N($36), depth #N($01), layout #R$A64F).
N $8CF1 Rough end of a wall (type #N($32), depth #N($01), layout #R$A8CC).
N $8CFF Loose stones in the wall (type #N($32), depth #N($01), layout #R$A237).
N $8D0D Boney's alcove (type #N($32), depth #N($01), layout #R$A65B).
N $8D1B Boney's ledge (type #N($36), depth #N($01), layout #R$A6AC).
N $8D29 Floor around the trap door (type #N($32), depth #N($01), layout
. #R$A2F6).
N $8D37 Floor (type #N($32), depth #N($01), layout #R$A2F1).
N $8D45 Rough end of a wall (type #N($32), depth #N($01), layout #R$A8F6).
N $8D53 Way out, which isn't drawn (type #N($64), depth #N($01), layout
. #R$A272).
N $8D61 Loose stones in the wall (type #N($32), depth #N($01), layout #R$A28B).
N $8D6F Stove (type #N($15), depth #N($02), layout #R$9FDC).
N $8D7D Dumb waiter (type #N($3D), depth #N($00), layout #R$A7DA). The
. extra-state word at #R$8D89 is the address of the last entity put on it (see
. #R$ADA1).
@ $8D7D label=StateData_DumbWaiter
@ $8D89 label=Pointer_LastEntityOnDumbWaiter
N $8D8B Dumb waiter's lever (type #N($38), depth #N($01), layout #R$A827).
@ $8D8B label=StateData_DumbWaiterLever
N $8D99 Dumb waiter's shaft (type #N($32), depth #N($01), layout #R$A90B).
N $8DA7 Loose stones above the dumb waiter (type #N($32), depth #N($01), layout
. #R$A273).
N $8DB5 Arch in front of the dumb waiter (type #N($68), depth #N($01), layout
. #R$A77A).
N $8DC3 Way out, with the bottom of a green arch (type #N($64), depth #N($01),
. layout #R$A4BD).
N $8DD1 Floor (type #N($32), depth #N($01), layout #R$A2F1).
N $8DDF Way out, which isn't drawn (type #N($64), depth #N($01), layout
. #R$A272).
N $8DED Green arch bottom (type #N($32), depth #N($01), layout #R$A4BD).
N $8DFB Way out, which isn't drawn (type #N($64), depth #N($01), layout
. #R$A272).
N $8E09 Rough end of a wall (type #N($32), depth #N($01), layout #R$A8CC).
N $8E17 End of the Swamp, which isn't drawn (type #N($33), depth #N($05), layout
. #R$A272).
N $8E25 End of the Swamp, which isn't drawn (type #N($33), depth #N($05), layout
. #R$A272).
N $8E33 Scenery which isn't drawn (type #N($32), depth #N($01), layout #R$A272).
N $8E41 Back edge of the Swamp, which isn't drawn (type #N($33), depth #N($01),
. layout #R$A272).
N $8E4F Green arch top (type #N($32), depth #N($01), layout #R$A46C).
N $8E5D Green arch bottom (type #N($32), depth #N($01), layout #R$A4BD).
N $8E6B Green stone pillar (type #N($32), depth #N($01), layout #R$A5E9).
N $8E79 Way out, with a green stone pillar (type #N($64), depth #N($01), layout
. #R$A5B6).
N $8E87 Hole under the open trap door (type #N($B2), depth #N($02), layout
. #R$A453).
@ $8E87 label=StateData_OpenTrapDoorHole
N $8E95 Part of the open trap door which isn't drawn (type #N($B2), depth
. #N($03), layout #R$A272).
N $8EA3 Part of the open trap door which isn't drawn (type #N($B2), depth
. #N($03), layout #R$A272).
N $8EB1 Lid of the open trap door (type #N($B2), depth #N($04), layout #R$A426).
N $8EBF Part of the open trap door which isn't drawn (type #N($B2), depth
. #N($04), layout #R$A272).
N $8ECD Closed trap door (type #N($3A), depth #N($02), layout #R$A3F3).
N $8EDB Front edge of the trap door (type #N($32), depth #N($04), layout
. #R$A3D8).
  $8B69,$01 Type: #N(#PEEK(#PC)).
  $8B6A,$01 Flags byte 1: #N(#PEEK(#PC)).
  $8B6B,$01 Flags byte 2: #N(#PEEK(#PC)).
  $8B6C,$01 Flags byte 3: #N(#PEEK(#PC)).
  $8B6D,$01 Depth: #N(#PEEK(#PC)).
  $8B6E,$01 Y coordinate: #N(#PEEK(#PC)).
  $8B6F,$01 Y extent: #N(#PEEK(#PC)).
  $8B70,$01 X coordinate: #N(#PEEK(#PC)).
  $8B71,$01 X extent: #N(#PEEK(#PC)).
  $8B72,$01 Direction / state: #N(#PEEK(#PC)).
W $8B73,$02 Layout: #R(#PEEK(#PC)+#PEEK(#PC+$01)*$0100).
W $8B75,$02 Extra state.
L $8B69,$0E,$40,$02

b $8EE9 State Data: Boney
@ $8EE9 label=StateData_Boney
D $8EE9 Boney is the first of the complex entities. These are the ones which
. can move around, and they are backed up by #R$AFA9 to #R$FA0E. The fields are
. the same as those at #R$8B69.
N $8EE9 These are the bits in flags byte 3.
. #TABLE(default,centre,centre)
. { =h Bit | =h Meaning }
. { #N$00 | Locked to its script, so it can't make decisions }
. { #N$01 | Facing away }
. { #N$02 | Stepping sideways to line up with something }
. { #N$03 | Pushing something }
. { #N$04 | Carrying something }
. { #N$05 | A worm which is waiting below the trap door }
. { #N$06 | Has to move right by two characters (#R$EE30) }
. { #N$07 | Has to move right by one character (#R$EE30) }
. TABLE#
N $8EE9 The direction is #N$01 for right, #N$02 for left, #N$04 for closer or
. #N$08 for further away.
N $8EE9 Boney (type #N($01), depth #N($01), layout #R$9C9E).
  $8EE9,$01 Type: #N(#PEEK(#PC)).
  $8EEA,$01 Flags byte 1: #N(#PEEK(#PC)).
  $8EEB,$01 Flags byte 2: #N(#PEEK(#PC)).
  $8EEC,$01 Flags byte 3: #N(#PEEK(#PC)).
  $8EED,$01 Depth: #N(#PEEK(#PC)).
  $8EEE,$01 Y coordinate: #N(#PEEK(#PC)).
  $8EEF,$01 Y extent: #N(#PEEK(#PC)).
  $8EF0,$01 X coordinate: #N(#PEEK(#PC)).
  $8EF1,$01 X extent: #N(#PEEK(#PC)).
  $8EF2,$01 Direction / state: #N(#PEEK(#PC)).
@ $8EF3 label=Pointer_BoneyGraphicLayout
W $8EF3,$02 Layout: #R(#PEEK(#PC)+#PEEK(#PC+$01)*$0100).
W $8EF5,$02 Extra state.

b $8EF7 State Data: Complex Entities
@ $8EF7 label=StateData_Bullet
D $8EF7 Complex entity state records after Boney (#N($000E,$04,$04) bytes
. each). The table begins at #R$8EE9 and is backed up to #R$FA0E by #R$AFA9.
. Field names match #R$8B69 and #R$8EE9.
  $8EF7,$0E Bullet (type #N($87), depth #N($05), layout #R$9E37).
@ $8F05 label=StateData_Inactive
  $8F05,$0E Inactive slot (type #N($00), depth #N$04).
@ $8F13 label=StateData_Slimies_First
  $8F13,$0E Slimies (type #N($89), depth #N($05), layout #R$A1F8).
@ $8F21 label=StateData_Slimies_Second
  $8F21,$0E Slimies (type #N($89), depth #N($05), layout #R$A1F8).
@ $8F2F label=StateData_Slimies_Third
  $8F2F,$0E Slimies (type #N($89), depth #N($05), layout #R$A1F8).
@ $8F3D label=StateData_Slimies_Fourth
  $8F3D,$0E Slimies (type #N($89), depth #N($05), layout #R$A1F8).
@ $8F4B label=StateData_Seed_First
  $8F4B,$0E Seed (type #N($8D), depth #N($00), layout #R$A033). It's in the
. seed box, and #R$CEE1 turns it into an eyeball.
@ $8F59 label=StateData_Seed_Second
  $8F59,$0E Seed (type #N($8D), depth #N($00), layout #R$A033).
@ $8F67 label=StateData_Seed_Third
  $8F67,$0E Seed (type #N($8D), depth #N($00), layout #R$A033).
@ $8F75 label=StateData_PlantPot_First
  $8F75,$0E Plant pot (type #N($0F), depth #N($04), layout #R$A082).
@ $8F83 label=StateData_PlantPot_Second
  $8F83,$0E Plant pot (type #N($0F), depth #N($03), layout #R$A082).
@ $8F91 label=StateData_PlantPot_Third
  $8F91,$0E Plant pot (type #N($0F), depth #N($04), layout #R$A082).
@ $8F9F label=StateData_Worm_First
  $8F9F,$0E Worm which isn't out yet (type #N($00), depth #N$00).
@ $8FAD label=StateData_Worm_Second
  $8FAD,$0E Worm which isn't out yet (type #N($00), depth #N$00).
@ $8FBB label=StateData_Worm_Third
  $8FBB,$0E Worm which isn't out yet (type #N($00), depth #N$00).
@ $8FC9 label=StateData_Drutt
  $8FC9,$0E Drutt (type #N($0C), depth #N($05), layout #R$D234).
@ $8FD7 label=StateData_Egg
  $8FD7,$0E Egg (type #N($86), depth #N($03), layout #R$9DB3).
@ $8FE5 label=StateData_Bird
  $8FE5,$0E Bird (type #N($A1), depth #N($03), layout #R$C102).
@ $8FF3 label=StateData_Crusher
  $8FF3,$0E Crusher (type #N($A3), depth #N($03), layout #R$CCBA).
@ $9001 label=StateData_Ghost
  $9001,$0E Inactive slot (type #N($00), depth #N($03), ghost layout #R$BDC3).
@ $900F label=StateData_EmptyBottle
  $900F,$0E Empty bottle (type #N($11), depth #N($01), layout #R$A051).
@ $901D label=StateData_SeedBox
  $901D,$0E Seed box (type #N($90), depth #N($05), layout #R$A13F).
@ $902B label=StateData_WormCan
  $902B,$0E Worm can (type #N($08), depth #N($01), layout #R$9DA2).
@ $9039 label=StateData_YellowCup
  $9039,$0E Yellow cup (type #N($05), depth #N($00), layout #R$9D69).
@ $9047 label=StateData_Basket
  $9047,$0E Basket (type #N($03), depth #N($00), layout #R$9D0F).
@ $9055 label=StateData_Pan
  $9055,$0E Pan (type #N($04), depth #N($01), layout #R$9E07).
@ $9063 label=StateData_Cauldron
  $9063,$0E Cauldron (type #N($14), depth #N($03), layout #R$9F9D).
@ $9071 label=StateData_Vat
  $9071,$0E Vat (type #N($16), depth #N($04), layout #R$A18B).
@ $907F label=StateData_Safe
  $907F,$0E Inactive slot (type #N($00), depth #N($00), layout #R$9EE2).
@ $908D label=StateData_WeightChain
  $908D,$0E Weight chain (type #N($37), depth #N($03), layout #R$9E61).
@ $909B label=StateData_Berk
  $909B,$0E Berk (type #N($1F), depth #N($04), layout #R$9647). Camera-follow
. entity that holds Berk's live layout pointer.
@ $90A9 label=StateData_MobileFlamer
  $90A9,$0E Inactive slot (type #N($00), depth #N($03), mobile flamer layout
. #R$C70E).

b $90B7 State Data: Scenery Entities
@ $90B7 label=StateData_SceneryEntities
D $90B7 The rest of the scenery, which isn't backed up by #R$AFA9. The fields
. are the same as those at #R$8B69. #R$EDDB and #R$EDF8 change the layout of the
. trap door's lever (#R$9177), and #R$AFDC and #R$B01E change the one for the
. weight (#R$91AF).
N $90B7 Green stone pillar (type #N($32), depth #N($01), layout #R$A5E9).
N $90C5 Green stone pillar on the upper level (type #N($35), depth #N($01),
. layout #R$A5B6).
N $90D3 Green stone pillar on the upper level (type #N($35), depth #N($01),
. layout #R$A5B6).
N $90E1 Edge of the upper level, which isn't drawn (type #N($35), depth #N($01),
. layout #R$A272).
N $90EF Upper level ledge (type #N($3E), depth #N($01), layout #R$A6BB).
N $90FD Green stone pillar on the upper level (type #N($35), depth #N($01),
. layout #R$A5E9).
N $910B Upper level ledge (type #N($3E), depth #N($01), layout #R$A6BB).
N $9119 Green arch top (type #N($32), depth #N($01), layout #R$A46C).
N $9127 Upper level ledge (type #N($3E), depth #N($01), layout #R$A6BB).
N $9135 Green arch top (type #N($32), depth #N($01), layout #R$A46C).
N $9143 White stone pillar (type #N($33), depth #N($05), layout #R$A61C).
N $9151 White stone pillar (type #N($33), depth #N($05), layout #R$A61C).
N $915F White stone pillar (type #N($32), depth #N($05), layout #R$A61C).
N $916D Trap door's lever (type #N($39), depth #N($05), layout #R$A809).
@ $916D label=StateData_TrapDoorLever
N $917B White arch (type #N($65), depth #N($05), layout #R$A508).
@ $917B label=StateData_WhiteArch
N $9189 White stone pillar (type #N($33), depth #N($05), layout #R$A61C).
N $9197 White stone pillar (type #N($33), depth #N($05), layout #R$A61C).
N $91A5 Weight's lever (type #N($3B), depth #N($05), layout #R$A827).
@ $91A5 label=StateData_WeightLever
N $91B3 Swamp surface (type #N($32), depth #N($01), layout #R$AA28).
N $91C1 Swamp surface (type #N($32), depth #N($02), layout #R$AA28).
N $91CF Swamp surface (type #N($32), depth #N($03), layout #R$AA28).
N $91DD Swamp surface (type #N($32), depth #N($04), layout #R$AA28).
N $91EB Swamp surface (type #N($32), depth #N($05), layout #R$AA28).
N $91F9 Red strip at the bottom of the Swamp (type #N($32), depth #N($05),
. layout #R$A921).
@ $9177 label=Pointer_TrapDoorLayout
@ $91AF label=Pointer_WeightLeverLayout
  $90B7,$01 Type: #N(#PEEK(#PC)).
  $90B8,$01 Flags byte 1: #N(#PEEK(#PC)).
  $90B9,$01 Flags byte 2: #N(#PEEK(#PC)).
  $90BA,$01 Flags byte 3: #N(#PEEK(#PC)).
  $90BB,$01 Depth: #N(#PEEK(#PC)).
  $90BC,$01 Y coordinate: #N(#PEEK(#PC)).
  $90BD,$01 Y extent: #N(#PEEK(#PC)).
  $90BE,$01 X coordinate: #N(#PEEK(#PC)).
  $90BF,$01 X extent: #N(#PEEK(#PC)).
  $90C0,$01 Direction / state: #N(#PEEK(#PC)).
W $90C1,$02 Layout: #R(#PEEK(#PC)+#PEEK(#PC+$01)*$0100).
W $90C3,$02 Extra state.
L $90B7,$0E,$18,$02
  $9207,$01 Terminator.

b $9208 Graphic Layout: Berk
@ $9208 label=GraphicLayout_Berk
D $9208 Berk walking to the right, used by his scripts at #R$B9A9 and #R$BA77.
. He's also pulling levers here (#R$9245), and the parts of his body which these
. pictures share start at #R$9288.
N $9208 Berk walking right.
N $9208 #UDGTABLE { #LAYOUT$08,$92(layout-9208) } UDGTABLE#
  $9208,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $920B,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $920E,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $9211,$03 Jump to the layout at #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100).
N $9214 Stepping right, with the other foot out.
N $9214 #UDGTABLE { #LAYOUT$14,$92(layout-9214) } UDGTABLE#
@ $9214 label=GraphicLayout_BerkWalkingRight_SecondStep
  $9214,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $9217,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $921A,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $921D,$03 Jump to the layout at #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100).
N $9220 Berk pushing something to the right (#R$BAF1).
N $9220 #UDGTABLE { #LAYOUT$20,$92(layout-9220) } UDGTABLE#
@ $9220 label=GraphicLayout_BerkPushingRight
  $9220,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $9223,$03 Jump to the layout at #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100).
N $9226 Berk walking right (#R$BA77).
N $9226 #UDGTABLE { #LAYOUT$26,$92(layout-9226) } UDGTABLE#
@ $9226 label=GraphicLayout_BerkWalkingRight_Animated
  $9226,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $9229,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $922C,$03 Jump to the layout at #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100).
N $922F Legs and feet, walking right.
N $922F #UDGTABLE { #LAYOUT$2F,$92,$00,$01(layout-922f) } UDGTABLE#
@ $922F label=GraphicLayout_BerkWalkingRight_Legs
  $922F,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $9232,$11,$11 Increment the index and jump to one of #R$92F8, #R$931A,
. #R$933F, #R$9367, #R$9395, #R$93BA, #R$93E2.
  $9243,$02 Unused, as it's past the end of the list.
N $9245 Berk after he has pulled the lever for the dumb waiter (#R$BB19) or the
. weight (#R$BB29).
N $9245 #UDGTABLE { #LAYOUT$45,$92(layout-9245) } UDGTABLE#
@ $9245 label=GraphicLayout_BerkPulledLever
  $9245,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $9248,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $924B,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $924E,$03 Jump to the layout at #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100).
N $9251 Berk reaching for the lever for the dumb waiter or the weight, before he
. pulls it.
N $9251 #UDGTABLE { #LAYOUT$51,$92(layout-9251) } UDGTABLE#
@ $9251 label=GraphicLayout_BerkReachingForLever
  $9251,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $9254,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $9257,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $925A,$03 Jump to the layout at #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100).
N $925D Berk with his hand up at the trap door's lever, which is where it is
. while the trap door is open (#R$BB33 and #R$BB41).
N $925D #UDGTABLE { #LAYOUT$5D,$92(layout-925d) } UDGTABLE#
@ $925D label=GraphicLayout_BerkTrapDoorLever_HandUp
  $925D,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $9260,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $9263,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $9266,$03 Jump to the layout at #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100).
N $9269 Berk with his hand level with the trap door's lever, which is where it
. is while the trap door is closed.
N $9269 #UDGTABLE { #LAYOUT$69,$92(layout-9269) } UDGTABLE#
@ $9269 label=GraphicLayout_BerkTrapDoorLever_HandLevel
  $9269,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $926C,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $926F,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $9272,$03 Jump to the layout at #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100).
N $9275 Arms swinging, facing right.
N $9275 #UDGTABLE { #LAYOUT$75,$92,$00,$01(layout-9275) } UDGTABLE#
@ $9275 label=GraphicLayout_BerkWalkingRight_Arms
  $9275,$11,$11 Increment the index and jump to one of #R$92B1, #R$92B1,
. #R$92B1, #R$92B1, #R$92D3, #R$92D3, #R$92D3.
  $9286,$02 Unused, as it's past the end of the list.
N $9288 Head and back, facing right.
N $9288 #UDGTABLE { #LAYOUT$88,$92(layout-9288) } UDGTABLE#
@ $9288 label=GraphicLayout_BerkWalkingRight_Head
  $9288,$02 Set the graphic set to #GRAPHICSET(#PEEK(#PC+$01)).
  $928A,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically, and store as the base coordinates.
  $928D,$08 Set the next graphic index from a random list.
  $9295,$03 Draw a random tile from the list at #R$928D with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9298,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $929B,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $929E,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $92A1,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $92A4,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $92A7,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $92AA,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $92AD,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $92B0,$01 Load the stored coordinates and return.
N $92B1 Arms, frame #N$01.
N $92B1 #UDGTABLE { #LAYOUT$B1,$92,$00,$01(layout-92b1) } UDGTABLE#
@ $92B1 label=GraphicLayout_BerkWalkingRight_Arms_FirstFrame
  $92B1,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $92B4,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $92B7,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $92BA,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $92BD,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $92C0,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $92C3,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $92C6,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $92C9,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $92CC,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $92CF,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $92D2,$01 Load the stored coordinates and return.
N $92D3 Arms, frame #N$02.
N $92D3 #UDGTABLE { #LAYOUT$D3,$92,$00,$01(layout-92d3) } UDGTABLE#
@ $92D3 label=GraphicLayout_BerkWalkingRight_Arms_SecondFrame
  $92D3,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $92D6,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $92D9,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $92DC,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $92DF,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $92E2,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $92E5,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $92E8,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $92EB,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $92EE,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $92F1,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $92F4,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $92F7,$01 Load the stored coordinates and return.
N $92F8 Legs, frame #N$01.
N $92F8 #UDGTABLE { #LAYOUT$F8,$92,$00,$01(layout-92f8) } UDGTABLE#
@ $92F8 label=GraphicLayout_BerkWalkingRight_Legs_FirstFrame
  $92F8,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $92FB,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $92FE,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9301,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9304,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9307,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $930A,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $930D,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9310,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9313,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9316,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9319,$01 Load the stored coordinates and return.
N $931A Legs, frame #N$02.
N $931A #UDGTABLE { #LAYOUT$1A,$93,$00,$01(layout-931a) } UDGTABLE#
@ $931A label=GraphicLayout_BerkWalkingRight_Legs_SecondFrame
  $931A,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $931D,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9320,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9323,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9326,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9329,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $932C,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $932F,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9332,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9335,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9338,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $933B,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $933E,$01 Load the stored coordinates and return.
N $933F Legs, frame #N$03.
N $933F #UDGTABLE { #LAYOUT$3F,$93,$00,$01(layout-933f) } UDGTABLE#
@ $933F label=GraphicLayout_BerkWalkingRight_Legs_ThirdFrame
  $933F,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9342,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9345,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9348,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $934B,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $934E,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9351,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9354,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9357,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $935A,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $935D,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9360,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9363,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9366,$01 Load the stored coordinates and return.
N $9367 Legs, frame #N$04.
N $9367 #UDGTABLE { #LAYOUT$67,$93,$00,$01(layout-9367) } UDGTABLE#
@ $9367 label=GraphicLayout_BerkWalkingRight_Legs_FourthFrame
  $9367,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $936A,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $936D,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9370,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9373,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9376,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9379,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $937C,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $937F,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9382,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9385,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9388,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $938B,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $938E,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9391,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9394,$01 Load the stored coordinates and return.
N $9395 Legs, frame #N$05.
N $9395 #UDGTABLE { #LAYOUT$95,$93,$00,$01(layout-9395) } UDGTABLE#
@ $9395 label=GraphicLayout_BerkWalkingRight_Legs_FifthFrame
  $9395,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9398,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $939B,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $939E,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $93A1,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $93A4,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $93A7,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $93AA,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $93AD,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $93B0,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $93B3,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $93B6,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $93B9,$01 Load the stored coordinates and return.
N $93BA Legs, frame #N$06.
N $93BA #UDGTABLE { #LAYOUT$BA,$93,$00,$01(layout-93ba) } UDGTABLE#
@ $93BA label=GraphicLayout_BerkWalkingRight_Legs_SixthFrame
  $93BA,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $93BD,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $93C0,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $93C3,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $93C6,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $93C9,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $93CC,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $93CF,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $93D2,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $93D5,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $93D8,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $93DB,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $93DE,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $93E1,$01 Load the stored coordinates and return.
N $93E2 Legs, frame #N$07.
N $93E2 #UDGTABLE { #LAYOUT$E2,$93,$00,$01(layout-93e2) } UDGTABLE#
@ $93E2 label=GraphicLayout_BerkWalkingRight_Legs_SeventhFrame
  $93E2,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $93E5,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $93E8,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $93EB,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $93EE,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $93F1,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $93F4,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $93F7,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $93FA,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $93FD,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9400,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9403,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9406,$01 Load the stored coordinates and return.
  $9407,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $940A,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $940D,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9410,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9413,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9416,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9419,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $941C,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $941F,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9422,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9425,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9428,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $942B,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $942E,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9431,$01 Load the stored coordinates and return.
N $9432 Head and back, facing left.
N $9432 #UDGTABLE { #LAYOUT$32,$94,$00,$01(layout-9432) } UDGTABLE#
@ $9432 label=GraphicLayout_BerkWalkingLeft_Head
  $9432,$02 Set the graphic set to #GRAPHICSET(#PEEK(#PC+$01)).
  $9434,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically, and store as the base coordinates.
  $9437,$08 Set the next graphic index from a random list.
  $943F,$03 Draw a random tile from the list at #R$9437 with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9442,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9445,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9448,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $944B,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $944E,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9451,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9454,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9457,$01 Load the stored coordinates and return.

b $9458 Graphic Layout: Berk Walking Left
@ $9458 label=GraphicLayout_BerkWalkingLeft
D $9458 Berk walking to the left, used by his scripts at #R$B9C9 and #R$BA83.
N $9458 Stepping left, left foot out.
N $9458 #UDGTABLE { #LAYOUT$58,$94(layout-9458) } UDGTABLE#
  $9458,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $945B,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $945E,$03 Jump to the layout at #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100).
N $9461 Stepping left, with the other foot out.
N $9461 #UDGTABLE { #LAYOUT$61,$94(layout-9461) } UDGTABLE#
@ $9461 label=GraphicLayout_BerkWalkingLeft_SecondStep
  $9461,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $9464,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $9467,$03 Jump to the layout at #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100).
N $946A Berk pushing something to the left (#R$BB01).
N $946A #UDGTABLE { #LAYOUT$6A,$94(layout-946a) } UDGTABLE#
@ $946A label=GraphicLayout_BerkPushingLeft
  $946A,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $946D,$03 Jump to the layout at #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100).
N $9470 Berk walking left (#R$BA83).
N $9470 #UDGTABLE { #LAYOUT$70,$94(layout-9470) } UDGTABLE#
@ $9470 label=GraphicLayout_BerkWalkingLeft_Animated
  $9470,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $9473,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $9476,$03 Jump to the layout at #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100).
N $9479 Legs and feet, walking left.
N $9479 #UDGTABLE { #LAYOUT$79,$94,$00,$01(layout-9479) } UDGTABLE#
@ $9479 label=GraphicLayout_BerkWalkingLeft_Legs
  $9479,$11,$11 Increment the index and jump to one of #R$94E9, #R$950E,
. #R$9536, #R$9561, #R$9592, #R$95BA, #R$95E5.
  $948A,$02 Unused, as it's past the end of the list.
N $948C Arms swinging, facing left.
N $948C #UDGTABLE { #LAYOUT$8C,$94,$00,$01(layout-948c) } UDGTABLE#
@ $948C label=GraphicLayout_BerkWalkingLeft_Arms
  $948C,$11,$11 Increment the index and jump to one of #R$949F, #R$949F,
. #R$949F, #R$949F, #R$94C1, #R$94C1, #R$94C1.
  $949D,$02 Unused, as it's past the end of the list.
N $949F Arms, frame #N$01.
N $949F #UDGTABLE { #LAYOUT$9F,$94,$00,$01(layout-949f) } UDGTABLE#
@ $949F label=GraphicLayout_BerkWalkingLeft_Arms_FirstFrame
  $949F,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $94A2,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $94A5,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $94A8,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $94AB,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $94AE,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $94B1,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $94B4,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $94B7,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $94BA,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $94BD,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $94C0,$01 Load the stored coordinates and return.
N $94C1 Arms, frame #N$02.
N $94C1 #UDGTABLE { #LAYOUT$C1,$94,$00,$01(layout-94c1) } UDGTABLE#
@ $94C1 label=GraphicLayout_BerkWalkingLeft_Arms_SecondFrame
  $94C1,$03 Conditionally jump to #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), or
. skip that address.
  $94C4,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $94C7,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $94CA,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $94CD,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $94D0,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $94D3,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $94D6,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $94D9,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $94DC,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $94DF,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $94E2,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $94E5,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $94E8,$01 Load the stored coordinates and return.
N $94E9 Legs, frame #N$01.
N $94E9 #UDGTABLE { #LAYOUT$E9,$94,$00,$01(layout-94e9) } UDGTABLE#
@ $94E9 label=GraphicLayout_BerkWalkingLeft_Legs_FirstFrame
  $94E9,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $94EC,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $94EF,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $94F2,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $94F5,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $94F8,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $94FB,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $94FE,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9501,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9504,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9507,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $950A,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $950D,$01 Load the stored coordinates and return.
N $950E Legs, frame #N$02.
N $950E #UDGTABLE { #LAYOUT$0E,$95,$00,$01(layout-950e) } UDGTABLE#
@ $950E label=GraphicLayout_BerkWalkingLeft_Legs_SecondFrame
  $950E,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $9511,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9514,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9517,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $951A,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $951D,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9520,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9523,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9526,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9529,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $952C,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $952F,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9532,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9535,$01 Load the stored coordinates and return.
N $9536 Legs, frame #N$03.
N $9536 #UDGTABLE { #LAYOUT$36,$95,$00,$01(layout-9536) } UDGTABLE#
@ $9536 label=GraphicLayout_BerkWalkingLeft_Legs_ThirdFrame
  $9536,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $9539,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $953C,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $953F,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9542,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9545,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9548,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $954B,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $954E,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9551,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9554,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9557,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $955A,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $955D,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9560,$01 Load the stored coordinates and return.
N $9561 Legs, frame #N$04.
N $9561 #UDGTABLE { #LAYOUT$61,$95,$00,$01(layout-9561) } UDGTABLE#
@ $9561 label=GraphicLayout_BerkWalkingLeft_Legs_FourthFrame
  $9561,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $9564,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9567,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $956A,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $956D,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9570,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9573,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9576,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9579,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $957C,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $957F,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9582,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9585,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9588,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $958B,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $958E,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9591,$01 Load the stored coordinates and return.
N $9592 Legs, frame #N$05.
N $9592 #UDGTABLE { #LAYOUT$92,$95,$00,$01(layout-9592) } UDGTABLE#
@ $9592 label=GraphicLayout_BerkWalkingLeft_Legs_FifthFrame
  $9592,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $9595,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9598,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $959B,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $959E,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $95A1,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $95A4,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $95A7,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $95AA,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $95AD,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $95B0,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $95B3,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $95B6,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $95B9,$01 Load the stored coordinates and return.
N $95BA Legs, frame #N$06.
N $95BA #UDGTABLE { #LAYOUT$BA,$95,$00,$01(layout-95ba) } UDGTABLE#
@ $95BA label=GraphicLayout_BerkWalkingLeft_Legs_SixthFrame
  $95BA,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $95BD,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $95C0,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $95C3,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $95C6,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $95C9,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $95CC,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $95CF,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $95D2,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $95D5,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $95D8,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $95DB,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $95DE,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $95E1,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $95E4,$01 Load the stored coordinates and return.
N $95E5 Legs, frame #N$07.
N $95E5 #UDGTABLE { #LAYOUT$E5,$95,$00,$01(layout-95e5) } UDGTABLE#
@ $95E5 label=GraphicLayout_BerkWalkingLeft_Legs_SeventhFrame
  $95E5,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $95E8,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $95EB,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $95EE,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $95F1,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $95F4,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $95F7,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $95FA,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $95FD,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9600,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9603,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9606,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9609,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $960C,$01 Load the stored coordinates and return.
  $960D,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $9610,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9613,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9616,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9619,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $961C,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $961F,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9622,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9625,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9628,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $962B,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $962E,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9631,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9634,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9637,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $963A,$01 Load the stored coordinates and return.

b $963B Graphic Layout: Berk Facing Out
@ $963B label=GraphicLayout_BerkFacingOut
D $963B Berk facing out of the screen. The first picture is for when he picks
. something up (#R$BA23). The ones for standing still start at #R$9647, the ones
. for walking start at #R$9706, and the ones for holding something start at
. #R$9742.
N $963B Arms outstretched, animated.
N $963B #UDGTABLE { #LAYOUT$3B,$96(layout-963b) } UDGTABLE#
  $963B,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $963E,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $9641,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $9644,$03 Jump to the layout at #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100).
N $9647 Berk facing out of screen (idle).
N $9647 #UDGTABLE {
. #PUSHS
. #FOR$00,$03||$n|
. #POKES$969A,$n;$96CE,$00
. #LAYOUT$47,$96(*berk-eyes-$n)
. ||
. #FOR$01,$02||$n|
. #POKES$969A,$00;$96CE,$n
. #LAYOUT$47,$96(*berk-mouth-$n)
. ||
. #POPS
. #FRAMES(berk-eyes-0,32;berk-eyes-1,16;berk-eyes-0,32;berk-eyes-2,16;
. berk-eyes-0,32;berk-eyes-3,16;berk-eyes-0,32;berk-mouth-1,16;
. berk-mouth-2)({ScreenshotImagePath}/berk-idling)
. } UDGTABLE#
@ $9647 label=GraphicLayout_BerkFacingOut_Idle
  $9647,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $964A,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $964D,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
N $9650 Both feet.
N $9650 #UDGTABLE { #LAYOUT$50,$96,$00,$01(layout-9650) } UDGTABLE#
@ $9650 label=GraphicLayout_BerkFacingOut_Feet
  $9650,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
N $9653 Foot on the left of the picture.
N $9653 #UDGTABLE { #LAYOUT$53,$96,$00,$01(layout-9653) } UDGTABLE#
@ $9653 label=GraphicLayout_BerkFacingOut_FootOnLeft
  $9653,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
N $9656 The tiles for the foot on the left.
N $9656 #UDGTABLE { #LAYOUT$56,$96,$00,$01(layout-9656) } UDGTABLE#
@ $9656 label=GraphicLayout_BerkFacingOut_FootOnLeft_Tiles
  $9656,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9659,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $965C,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $965F,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9662,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9665,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9668,$01 Load the stored coordinates and return.
N $9669 Foot on the right of the picture.
N $9669 #UDGTABLE { #LAYOUT$69,$96,$00,$01(layout-9669) } UDGTABLE#
@ $9669 label=GraphicLayout_BerkFacingOut_FootOnRight
  $9669,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
N $966C The tiles for the foot on the right.
N $966C #UDGTABLE { #LAYOUT$6C,$96,$00,$01(layout-966c) } UDGTABLE#
@ $966C label=GraphicLayout_BerkFacingOut_FootOnRight_Tiles
  $966C,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $966F,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9672,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9675,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9678,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $967B,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $967E,$01 Load the stored coordinates and return.
N $967F Head and body, facing away.
N $967F #UDGTABLE { #LAYOUT$7F,$96(layout-967f) } UDGTABLE#
@ $967F label=GraphicLayout_BerkFacingIn_HeadAndBody
  $967F,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically, and store as the base coordinates.
  $9682,$02 Set the graphic set to #GRAPHICSET(#PEEK(#PC+$01)).
  $9684,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9687,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $968A,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $968D,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9690,$03 Jump to the layout at #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100).
N $9693 Head and body, with the eyes and the mouth picked at random.
N $9693 #UDGTABLE { #LAYOUT$93,$96(layout-9693) } UDGTABLE#
@ $9693 label=GraphicLayout_BerkFacingOut_HeadAndBody
  $9693,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically, and store as the base coordinates.
  $9696,$02 Set the graphic set to #GRAPHICSET(#PEEK(#PC+$01)).
  $9698,$13,$13 Jump to a time-weighted random layout address (#R$96C6,
. #R$96AB, #R$96B4, #R$96BD).
N $96AB Eyes looking left.
N $96AB #UDGTABLE { #LAYOUT$AB,$96,$00,$01(layout-96ab) } UDGTABLE#
@ $96AB label=GraphicLayout_BerkFacingOut_Eyes_LookingLeft
  $96AB,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $96AE,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $96B1,$03 Jump to the layout at #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100).
N $96B4 Eyes looking right.
N $96B4 #UDGTABLE { #LAYOUT$B4,$96,$00,$01(layout-96b4) } UDGTABLE#
@ $96B4 label=GraphicLayout_BerkFacingOut_Eyes_LookingRight
  $96B4,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $96B7,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $96BA,$03 Jump to the layout at #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100).
N $96BD Eyes closed.
N $96BD #UDGTABLE { #LAYOUT$BD,$96,$00,$01(layout-96bd) } UDGTABLE#
@ $96BD label=GraphicLayout_BerkFacingOut_Eyes_Closed
  $96BD,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $96C0,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $96C3,$03 Jump to the layout at #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100).
N $96C6 Eyes looking straight ahead.
N $96C6 #UDGTABLE { #LAYOUT$C6,$96,$00,$01(layout-96c6) } UDGTABLE#
@ $96C6 label=GraphicLayout_BerkFacingOut_Eyes_LookingAhead
  $96C6,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $96C9,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
N $96CC Mouth, with one of the shapes below picked at random.
N $96CC #UDGTABLE { #LAYOUT$CC,$96,$00,$01(layout-96cc) } UDGTABLE#
@ $96CC label=GraphicLayout_BerkFacingOut_Mouth
  $96CC,$0F,$0F Jump to a time-weighted random layout address (#R$96DB,
. #R$96ED, #R$96E4).
N $96DB Smiling to the right.
N $96DB #UDGTABLE { #LAYOUT$DB,$96,$00,$01(layout-96db) } UDGTABLE#
@ $96DB label=GraphicLayout_BerkFacingOut_Mouth_SmileRight
  $96DB,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $96DE,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $96E1,$03 Jump to the layout at #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100).
N $96E4 Mouth open.
N $96E4 #UDGTABLE { #LAYOUT$E4,$96,$00,$01(layout-96e4) } UDGTABLE#
@ $96E4 label=GraphicLayout_BerkFacingOut_Mouth_Open
  $96E4,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $96E7,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $96EA,$03 Jump to the layout at #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100).
N $96ED Smiling to the left.
N $96ED #UDGTABLE { #LAYOUT$ED,$96,$00,$01(layout-96ed) } UDGTABLE#
@ $96ED label=GraphicLayout_BerkFacingOut_Mouth_SmileLeft
  $96ED,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $96F0,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
N $96F3 Body below the mouth.
N $96F3 #UDGTABLE { #LAYOUT$F3,$96,$00,$01(layout-96f3) } UDGTABLE#
@ $96F3 label=GraphicLayout_BerkFacingOut_Body
  $96F3,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $96F6,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $96F9,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $96FC,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $96FF,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9702,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9705,$01 Load the stored coordinates and return.
N $9706 Berk walking forwards, out of the screen (#R$BAA5).
N $9706 #UDGTABLE { #LAYOUT$06,$97(layout-9706) } UDGTABLE#
@ $9706 label=GraphicLayout_BerkWalkingForwards_FirstFrame
  $9706,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $9709,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $970C,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $970F,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $9712,$03 Jump to the layout at #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100).
N $9715 #UDGTABLE { #LAYOUT$15,$97(layout-9715) } UDGTABLE#
@ $9715 label=GraphicLayout_BerkWalkingForwards_SecondFrame
  $9715,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $9718,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $971B,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $971E,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $9721,$03 Jump to the layout at #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100).
N $9724 #UDGTABLE { #LAYOUT$24,$97(layout-9724) } UDGTABLE#
@ $9724 label=GraphicLayout_BerkWalkingForwards_ThirdFrame
  $9724,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $9727,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $972A,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $972D,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $9730,$03 Jump to the layout at #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100).
N $9733 #UDGTABLE { #LAYOUT$33,$97(layout-9733) } UDGTABLE#
@ $9733 label=GraphicLayout_BerkWalkingForwards_FourthFrame
  $9733,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $9736,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $9739,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $973C,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $973F,$03 Jump to the layout at #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100).
N $9742 Berk holding something while he stands still (#R$B9BF).
N $9742 #UDGTABLE { #LAYOUT$42,$97(layout-9742) } UDGTABLE#
@ $9742 label=GraphicLayout_BerkHolding
  $9742,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $9745,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $9748,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $974B,$03 Jump to the layout at #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100).
N $974E Berk walking forwards while he's holding something (#R$BAE1).
N $974E #UDGTABLE { #LAYOUT$4E,$97(layout-974e) } UDGTABLE#
@ $974E label=GraphicLayout_BerkHolding_WalkingForwards_FirstFrame
  $974E,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $9751,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $9754,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $9757,$03 Jump to the layout at #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100).
N $975A #UDGTABLE { #LAYOUT$5A,$97(layout-975a) } UDGTABLE#
@ $975A label=GraphicLayout_BerkHolding_WalkingForwards_SecondFrame
  $975A,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $975D,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $9760,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $9763,$03 Jump to the layout at #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100).
N $9766 #UDGTABLE { #LAYOUT$66,$97(layout-9766) } UDGTABLE#
@ $9766 label=GraphicLayout_BerkHolding_WalkingForwards_ThirdFrame
  $9766,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $9769,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $976C,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $976F,$03 Jump to the layout at #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100).
N $9772 #UDGTABLE { #LAYOUT$72,$97(layout-9772) } UDGTABLE#
@ $9772 label=GraphicLayout_BerkHolding_WalkingForwards_FourthFrame
  $9772,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $9775,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $9778,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $977B,$03 Jump to the layout at #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100).
N $977E Arms round the held entity, chosen by its width (#R$72ED).
N $977E #UDGTABLE { #LAYOUT$7E,$97,$00,$01(layout-977e) } UDGTABLE#
@ $977E label=GraphicLayout_BerkHolding_Arms
  $977E,$09,$09 Jump using the carried-entity width to one of #R$9787, #R$97B5,
. #R$97E3, #R$981A.
N $9787 Arms round an entity which is #N$01 character wide.
N $9787 #UDGTABLE { #LAYOUT$87,$97,$00,$01(layout-9787) } UDGTABLE#
@ $9787 label=GraphicLayout_BerkHolding_Arms_OneWide
  $9787,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $978A,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $978D,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9790,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9793,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9796,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9799,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $979C,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $979F,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $97A2,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $97A5,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $97A8,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $97AB,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $97AE,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $97B1,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $97B4,$01 Load the stored coordinates and return.
N $97B5 Arms round an entity which is #N$02 characters wide.
N $97B5 #UDGTABLE { #LAYOUT$B5,$97,$00,$01(layout-97b5) } UDGTABLE#
@ $97B5 label=GraphicLayout_BerkHolding_Arms_TwoWide
  $97B5,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $97B8,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $97BB,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $97BE,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $97C1,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $97C4,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $97C7,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $97CA,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $97CD,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $97D0,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $97D3,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $97D6,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $97D9,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $97DC,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $97DF,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $97E2,$01 Load the stored coordinates and return.
N $97E3 Arms round an entity which is #N$03 characters wide.
N $97E3 #UDGTABLE { #LAYOUT$E3,$97,$00,$01(layout-97e3) } UDGTABLE#
@ $97E3 label=GraphicLayout_BerkHolding_Arms_ThreeWide
  $97E3,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $97E6,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $97E9,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $97EC,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $97EF,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $97F2,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $97F5,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $97F8,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $97FB,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $97FE,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9801,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9804,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9807,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $980A,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $980D,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9810,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9813,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9816,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9819,$01 Load the stored coordinates and return.
N $981A Arms round an entity which is #N$04 characters wide.
N $981A #UDGTABLE { #LAYOUT$1A,$98,$00,$01(layout-981a) } UDGTABLE#
@ $981A label=GraphicLayout_BerkHolding_Arms_FourWide
  $981A,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $981D,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9820,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9823,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9826,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9829,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $982C,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $982F,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9832,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9835,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9838,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $983B,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $983E,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9841,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9844,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9847,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $984A,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $984D,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9850,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9853,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9856,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9859,$01 Load the stored coordinates and return.

b $985A Graphic Layout: Berk Facing In
@ $985A label=GraphicLayout_BerkFacingIn
D $985A Berk facing into the screen, as he picks things up and puts them down
. (#R$B9EF, #R$BA0B, #R$BA47 and #R$BA61).
N $985A Arms out to the sides.
N $985A #UDGTABLE { #LAYOUT$5A,$98(layout-985a) } UDGTABLE#
  $985A,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $985D,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $9860,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $9863,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $9866,$03 Jump to the layout at #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100).
N $9869 Standing still, facing away.
N $9869 #UDGTABLE { #LAYOUT$69,$98(layout-9869) } UDGTABLE#
@ $9869 label=GraphicLayout_BerkFacingIn_Idle
  $9869,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $986C,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $986F,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $9872,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $9875,$03 Jump to the layout at #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100).
N $9878 Walking away, with the left foot raised.
N $9878 #UDGTABLE { #LAYOUT$78,$98(layout-9878) } UDGTABLE#
@ $9878 label=GraphicLayout_BerkWalkingAway_LeftFootRaised
  $9878,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $987B,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $987E,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $9881,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $9884,$03 Jump to the layout at #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100).
N $9887 Walking away, with the right foot down.
N $9887 #UDGTABLE { #LAYOUT$87,$98(layout-9887) } UDGTABLE#
@ $9887 label=GraphicLayout_BerkWalkingAway_RightFootDown
  $9887,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $988A,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $988D,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $9890,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $9893,$03 Jump to the layout at #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100).
N $9896 Walking away, with the right foot raised.
N $9896 #UDGTABLE { #LAYOUT$96,$98(layout-9896) } UDGTABLE#
@ $9896 label=GraphicLayout_BerkWalkingAway_RightFootRaised
  $9896,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $9899,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $989C,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $989F,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $98A2,$03 Jump to the layout at #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100).
N $98A5 Walking away, with the left foot down.
N $98A5 #UDGTABLE { #LAYOUT$A5,$98(layout-98a5) } UDGTABLE#
@ $98A5 label=GraphicLayout_BerkWalkingAway_LeftFootDown
  $98A5,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $98A8,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $98AB,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $98AE,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $98B1,$03 Jump to the layout at #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100).
N $98B4 Standing still while carrying an entity.
N $98B4 #UDGTABLE { #LAYOUT$B4,$98(layout-98b4) } UDGTABLE#
@ $98B4 label=GraphicLayout_BerkFacingIn_Carrying
  $98B4,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $98B7,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $98BA,$03 Jump to the layout at #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100).
N $98BD Pushing an entity away, with the left foot raised.
N $98BD #UDGTABLE { #LAYOUT$BD,$98(layout-98bd) } UDGTABLE#
@ $98BD label=GraphicLayout_BerkPushingAway_LeftFootRaised
  $98BD,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $98C0,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $98C3,$03 Jump to the layout at #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100).
N $98C6 Pushing an entity away, with the right foot down.
N $98C6 #UDGTABLE { #LAYOUT$C6,$98(layout-98c6) } UDGTABLE#
@ $98C6 label=GraphicLayout_BerkPushingAway_RightFootDown
  $98C6,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $98C9,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $98CC,$03 Jump to the layout at #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100).
N $98CF Pushing an entity away, with the right foot raised.
N $98CF #UDGTABLE { #LAYOUT$CF,$98(layout-98cf) } UDGTABLE#
@ $98CF label=GraphicLayout_BerkPushingAway_RightFootRaised
  $98CF,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $98D2,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $98D5,$03 Jump to the layout at #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100).
N $98D8 Pushing an entity away, with the left foot down.
N $98D8 #UDGTABLE { #LAYOUT$D8,$98(layout-98d8) } UDGTABLE#
@ $98D8 label=GraphicLayout_BerkPushingAway_LeftFootDown
  $98D8,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $98DB,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $98DE,$03 Jump to the layout at #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100).
N $98E1 Body with the arms in front, for carrying and pushing.
N $98E1 #UDGTABLE { #LAYOUT$E1,$98(layout-98e1) } UDGTABLE#
@ $98E1 label=GraphicLayout_BerkFacingIn_Carrying_Body
  $98E1,$02 Set the graphic set to #GRAPHICSET(#PEEK(#PC+$01)).
  $98E3,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically, and store as the base coordinates.
  $98E6,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $98E9,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $98EC,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $98EF,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $98F2,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $98F5,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $98F8,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $98FB,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $98FE,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9901,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9904,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9907,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $990A,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $990D,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9910,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9913,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9916,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9919,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $991C,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $991F,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9922,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9925,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9928,$01 Load the stored coordinates and return.

b $9929 Graphic Layout: Berk Body Parts
@ $9929 label=GraphicLayout_BerkBodyParts
D $9929 Berk's arms and body, which are shared by other pictures such as #R$9647
. and #R$985A.
N $9929 Right arm.
N $9929 #UDGTABLE { #LAYOUT$29,$99,$00,$01(layout-9929) } UDGTABLE#
  $9929,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $992C,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $992F,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9932,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9935,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9938,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $993B,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $993E,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9941,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9944,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9947,$01 Load the stored coordinates and return.
N $9948 Arm hanging down, on the right of the picture.
N $9948 #UDGTABLE { #LAYOUT$48,$99,$00,$01(layout-9948) } UDGTABLE#
@ $9948 label=GraphicLayout_BerkBodyParts_ArmDownOnRight
  $9948,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $994B,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $994E,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9951,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9954,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9957,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $995A,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $995D,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9960,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9963,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9966,$01 Load the stored coordinates and return.
N $9967 Arm raised, on the left of the picture.
N $9967 #UDGTABLE { #LAYOUT$67,$99,$00,$01(layout-9967) } UDGTABLE#
@ $9967 label=GraphicLayout_BerkBodyParts_ArmRaisedOnLeft
  $9967,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $996A,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $996D,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9970,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9973,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9976,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9979,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $997C,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $997F,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9982,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9985,$01 Load the stored coordinates and return.
N $9986 Arm raised, on the right of the picture.
N $9986 #UDGTABLE { #LAYOUT$86,$99,$00,$01(layout-9986) } UDGTABLE#
@ $9986 label=GraphicLayout_BerkBodyParts_ArmRaisedOnRight
  $9986,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $9989,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $998C,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $998F,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9992,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9995,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9998,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $999B,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $999E,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $99A1,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $99A4,$01 Load the stored coordinates and return.
N $99A5 Arm held out, on the left of the picture.
N $99A5 #UDGTABLE { #LAYOUT$A5,$99,$00,$01(layout-99a5) } UDGTABLE#
@ $99A5 label=GraphicLayout_BerkBodyParts_ArmOutOnLeft
  $99A5,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $99A8,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $99AB,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $99AE,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $99B1,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $99B4,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $99B7,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $99BA,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $99BD,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $99C0,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $99C3,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $99C6,$01 Load the stored coordinates and return.
N $99C7 Arm held out, on the right of the picture.
N $99C7 #UDGTABLE { #LAYOUT$C7,$99,$00,$01(layout-99c7) } UDGTABLE#
@ $99C7 label=GraphicLayout_BerkBodyParts_ArmOutOnRight
  $99C7,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $99CA,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $99CD,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $99D0,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $99D3,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $99D6,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $99D9,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $99DC,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $99DF,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $99E2,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $99E5,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $99E8,$01 Load the stored coordinates and return.
N $99E9 Lower foot on the left of the picture, when facing away.
N $99E9 #UDGTABLE { #LAYOUT$E9,$99,$00,$01(layout-99e9) } UDGTABLE#
@ $99E9 label=GraphicLayout_BerkBodyParts_FacingIn_FootForwardOnLeft
  $99E9,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
N $99EC Lower foot on the left of the picture.
N $99EC #UDGTABLE { #LAYOUT$EC,$99,$00,$01(layout-99ec) } UDGTABLE#
@ $99EC label=GraphicLayout_BerkBodyParts_FootForwardOnLeft
  $99EC,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $99EF,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $99F2,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $99F5,$03 Jump to the layout at #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100).
N $99F8 Lower foot on the right of the picture, when facing away.
N $99F8 #UDGTABLE { #LAYOUT$F8,$99,$00,$01(layout-99f8) } UDGTABLE#
@ $99F8 label=GraphicLayout_BerkBodyParts_FacingIn_FootForwardOnRight
  $99F8,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
N $99FB Lower foot on the right of the picture.
N $99FB #UDGTABLE { #LAYOUT$FB,$99,$00,$01(layout-99fb) } UDGTABLE#
@ $99FB label=GraphicLayout_BerkBodyParts_FootForwardOnRight
  $99FB,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $99FE,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9A01,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9A04,$03 Jump to the layout at #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100).
N $9A07 Higher foot on the right of the picture, when facing away.
N $9A07 #UDGTABLE { #LAYOUT$07,$9A,$00,$01(layout-9a07) } UDGTABLE#
@ $9A07 label=GraphicLayout_BerkBodyParts_FacingIn_FootBackOnRight
  $9A07,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
N $9A0A Higher foot on the right of the picture.
N $9A0A #UDGTABLE { #LAYOUT$0A,$9A,$00,$01(layout-9a0a) } UDGTABLE#
@ $9A0A label=GraphicLayout_BerkBodyParts_FootBackOnRight
  $9A0A,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $9A0D,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9A10,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9A13,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9A16,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9A19,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9A1C,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9A1F,$01 Load the stored coordinates and return.
N $9A20 Higher foot on the left of the picture, when facing away.
N $9A20 #UDGTABLE { #LAYOUT$20,$9A,$00,$01(layout-9a20) } UDGTABLE#
@ $9A20 label=GraphicLayout_BerkBodyParts_FacingIn_FootBackOnLeft
  $9A20,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
N $9A23 Higher foot on the left of the picture.
N $9A23 #UDGTABLE { #LAYOUT$23,$9A,$00,$01(layout-9a23) } UDGTABLE#
@ $9A23 label=GraphicLayout_BerkBodyParts_FootBackOnLeft
  $9A23,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $9A26,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9A29,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9A2C,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9A2F,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9A32,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9A35,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9A38,$01 Load the stored coordinates and return.
N $9A39 Sole of the raised foot, on the left of the picture.
N $9A39 #UDGTABLE { #LAYOUT$39,$9A,$00,$01(layout-9a39) } UDGTABLE#
@ $9A39 label=GraphicLayout_BerkBodyParts_SoleOnLeft
  $9A39,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $9A3C,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9A3F,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9A42,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9A45,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9A48,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9A4B,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9A4E,$01 Load the stored coordinates and return.
N $9A4F Sole of the raised foot, on the right of the picture.
N $9A4F #UDGTABLE { #LAYOUT$4F,$9A,$00,$01(layout-9a4f) } UDGTABLE#
@ $9A4F label=GraphicLayout_BerkBodyParts_SoleOnRight
  $9A4F,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $9A52,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9A55,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9A58,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9A5B,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9A5E,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9A61,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9A64,$01 Load the stored coordinates and return.
N $9A65 Raised foot on the left of the picture, when facing away.
N $9A65 #UDGTABLE { #LAYOUT$65,$9A,$00,$01(layout-9a65) } UDGTABLE#
@ $9A65 label=GraphicLayout_BerkBodyParts_FacingIn_FootRaisedOnLeft
  $9A65,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $9A68,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9A6B,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9A6E,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9A71,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9A74,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9A77,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9A7A,$01 Load the stored coordinates and return.
N $9A7B Raised foot on the right of the picture, when facing away.
N $9A7B #UDGTABLE { #LAYOUT$7B,$9A,$00,$01(layout-9a7b) } UDGTABLE#
@ $9A7B label=GraphicLayout_BerkBodyParts_FacingIn_FootRaisedOnRight
  $9A7B,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $9A7E,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9A81,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9A84,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9A87,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9A8A,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9A8D,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9A90,$01 Load the stored coordinates and return.
N $9A91 Arm down on the left of the picture, when facing away.
N $9A91 #UDGTABLE { #LAYOUT$91,$9A,$00,$01(layout-9a91) } UDGTABLE#
@ $9A91 label=GraphicLayout_BerkBodyParts_FacingIn_ArmDownOnLeft
  $9A91,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $9A94,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9A97,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9A9A,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9A9D,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9AA0,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9AA3,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9AA6,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9AA9,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9AAC,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9AAF,$01 Load the stored coordinates and return.
N $9AB0 Arm down on the right of the picture, when facing away.
N $9AB0 #UDGTABLE { #LAYOUT$B0,$9A,$00,$01(layout-9ab0) } UDGTABLE#
@ $9AB0 label=GraphicLayout_BerkBodyParts_FacingIn_ArmDownOnRight
  $9AB0,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $9AB3,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9AB6,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9AB9,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9ABC,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9ABF,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9AC2,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9AC5,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9AC8,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9ACB,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9ACE,$01 Load the stored coordinates and return.
N $9ACF Arm out on the right of the picture, when facing away.
N $9ACF #UDGTABLE { #LAYOUT$CF,$9A,$00,$01(layout-9acf) } UDGTABLE#
@ $9ACF label=GraphicLayout_BerkBodyParts_FacingIn_ArmOutOnRight
  $9ACF,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $9AD2,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9AD5,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9AD8,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9ADB,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9ADE,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9AE1,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9AE4,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9AE7,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9AEA,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9AED,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9AF0,$01 Load the stored coordinates and return.
N $9AF1 Arm out on the left of the picture, when facing away.
N $9AF1 #UDGTABLE { #LAYOUT$F1,$9A,$00,$01(layout-9af1) } UDGTABLE#
@ $9AF1 label=GraphicLayout_BerkBodyParts_FacingIn_ArmOutOnLeft
  $9AF1,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $9AF4,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9AF7,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9AFA,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9AFD,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9B00,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9B03,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9B06,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9B09,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9B0C,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9B0F,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9B12,$01 Load the stored coordinates and return.
N $9B13 Head and arms, pushing to the right.
N $9B13 #UDGTABLE { #LAYOUT$13,$9B(layout-9b13) } UDGTABLE#
@ $9B13 label=GraphicLayout_BerkBodyParts_PushingRight
  $9B13,$02 Set the graphic set to #GRAPHICSET(#PEEK(#PC+$01)).
  $9B15,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically, and store as the base coordinates.
  $9B18,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $9B1B,$06 Set the next graphic index from a random list.
  $9B21,$03 Draw a random tile from the list at #R$9B1B with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9B24,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9B27,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9B2A,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9B2D,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9B30,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9B33,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9B36,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9B39,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9B3C,$01 Load the stored coordinates and return.
N $9B3D Head and arms, pushing to the left.
N $9B3D #UDGTABLE { #LAYOUT$3D,$9B(layout-9b3d) } UDGTABLE#
@ $9B3D label=GraphicLayout_BerkBodyParts_PushingLeft
  $9B3D,$02 Set the graphic set to #GRAPHICSET(#PEEK(#PC+$01)).
  $9B3F,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically, and store as the base coordinates.
  $9B42,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $9B45,$06 Set the next graphic index from a random list.
  $9B4B,$03 Draw a random tile from the list at #R$9B45 with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9B4E,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9B51,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9B54,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9B57,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9B5A,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9B5D,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9B60,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9B63,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9B66,$01 Load the stored coordinates and return.

b $9B67 Graphic Layout: Berk In Action
@ $9B67 label=GraphicLayout_BerkInAction
D $9B67 Berk bending down and reaching up, as he picks things up and puts them
. down (#R$BA25).
N $9B67 Facing out of screen, bending down.
N $9B67 #UDGTABLE { #LAYOUT$67,$9B(layout-9b67) } UDGTABLE#
  $9B67,$02 Set the graphic set to #GRAPHICSET(#PEEK(#PC+$01)).
  $9B69,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $9B6C,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9B6F,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9B72,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9B75,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9B78,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9B7B,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9B7E,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9B81,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9B84,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9B87,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9B8A,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9B8D,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9B90,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9B93,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9B96,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9B99,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9B9C,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9B9F,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9BA2,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9BA5,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9BA8,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9BAB,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9BAE,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9BB1,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9BB4,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9BB7,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9BBA,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9BBD,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9BC0,$01 Load the stored coordinates and return.
N $9BC1 Back view, picking up or putting down.
N $9BC1 #UDGTABLE { #LAYOUT$C1,$9B(layout-9bc1) } UDGTABLE#
@ $9BC1 label=GraphicLayout_BerkInAction_BendingDownFacingIn
  $9BC1,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically, and store as the base coordinates.
  $9BC4,$02 Set the graphic set to #GRAPHICSET(#PEEK(#PC+$01)).
  $9BC6,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $9BC9,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $9BCC,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $9BCF,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9BD2,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9BD5,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9BD8,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9BDB,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9BDE,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9BE1,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9BE4,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9BE7,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9BEA,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9BED,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9BF0,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9BF3,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9BF6,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9BF9,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9BFC,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9BFF,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9C02,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9C05,$01 Load the stored coordinates and return.
N $9C06 Facing out of screen, arms raised.
N $9C06 #UDGTABLE { #LAYOUT$06,$9C(layout-9c06) } UDGTABLE#
@ $9C06 label=GraphicLayout_BerkInAction_ArmsRaised
  $9C06,$02 Set the graphic set to #GRAPHICSET(#PEEK(#PC+$01)).
  $9C08,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $9C0B,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9C0E,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9C11,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9C14,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9C17,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9C1A,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9C1D,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9C20,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9C23,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9C26,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9C29,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9C2C,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9C2F,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9C32,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9C35,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9C38,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9C3B,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9C3E,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9C41,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9C44,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9C47,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9C4A,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9C4D,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9C50,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9C53,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9C56,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9C59,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9C5C,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9C5F,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9C62,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9C65,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9C68,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9C6B,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9C6E,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9C71,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9C74,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9C77,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9C7A,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9C7D,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9C80,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9C83,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9C86,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9C89,$01 Load the stored coordinates and return.

b $9C8A Graphic Layout: Boney Talking
@ $9C8A label=GraphicLayout_BoneyTalking
D $9C8A Boney while he's speaking (#R$DA51). This switches between #R$9C91 and
. #R$9C9E, so that his mouth opens and closes.
N $9C8A #UDGTABLE {
. #LAYOUT$91,$9C(*boney-9c91)
. #LAYOUT$9E,$9C(*boney-9c9e)
. #FRAMES(boney-9c91,16;boney-9c9e)({ScreenshotImagePath}/boney-talking)
. } UDGTABLE#
  $9C8A,$07 Increment the index and jump to one of #R$9C91, #R$9C9E.
N $9C91 #UDGTABLE { #LAYOUT$91,$9C(layout-9c91) } UDGTABLE#
@ $9C91 label=GraphicLayout_BoneyTalking_OpenMouth
  $9C91,$02 Set the graphic set to #GRAPHICSET(#PEEK(#PC+$01)).
  $9C93,$0B,$0B Jump to a time-weighted random layout address (#R$9CAB,
. #R$9CDD).

b $9C9E Graphic Layout: Boney
@ $9C9E label=GraphicLayout_Boney
D $9C9E Boney, who is a skull. He goes back to this whenever he stops speaking
. (#R$D82F and #R$DA04).
N $9C9E #UDGTABLE { #LAYOUT$9E,$9C(layout-9c9e) } UDGTABLE#
  $9C9E,$02 Set the graphic set to #GRAPHICSET(#PEEK(#PC+$01)).
  $9CA0,$0B,$0B Jump to a time-weighted random layout address (#R$9CC4,
. #R$9CF6).
N $9CAB #UDGTABLE { #LAYOUT$AB,$9C(layout-9cab) } UDGTABLE#
@ $9CAB label=GraphicLayout_Boney_FrameA
  $9CAB,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9CAE,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9CB1,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9CB4,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9CB7,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9CBA,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9CBD,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9CC0,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9CC3,$01 Load the stored coordinates and return.
N $9CC4 #UDGTABLE { #LAYOUT$C4,$9C(layout-9cc4) } UDGTABLE#
@ $9CC4 label=GraphicLayout_Boney_FrameB
  $9CC4,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9CC7,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9CCA,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9CCD,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9CD0,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9CD3,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9CD6,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9CD9,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9CDC,$01 Load the stored coordinates and return.
N $9CDD #UDGTABLE { #LAYOUT$DD,$9C(layout-9cdd) } UDGTABLE#
@ $9CDD label=GraphicLayout_Boney_FrameC
  $9CDD,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9CE0,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9CE3,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9CE6,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9CE9,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9CEC,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9CEF,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9CF2,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9CF5,$01 Load the stored coordinates and return.
N $9CF6 #UDGTABLE { #LAYOUT$F6,$9C(layout-9cf6) } UDGTABLE#
@ $9CF6 label=GraphicLayout_Boney_FrameD
  $9CF6,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9CF9,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9CFC,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9CFF,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9D02,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9D05,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9D08,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9D0B,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9D0E,$01 Load the stored coordinates and return.

b $9D0F Graphic Layout: Basket
@ $9D0F label=GraphicLayout_Basket
D $9D0F The basket (#R$9047), the right way up.
N $9D0F #UDGTABLE { #LAYOUT$0F,$9D(layout-9d0f) } UDGTABLE#
  $9D0F,$02 Set the graphic set to #GRAPHICSET(#PEEK(#PC+$01)).
  $9D11,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9D14,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9D17,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9D1A,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9D1D,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9D20,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9D23,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9D26,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9D29,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9D2C,$01 Load the stored coordinates and return.

b $9D2D Graphic Layout: Basket Rim
@ $9D2D label=GraphicLayout_BasketRim
D $9D2D The basket tilted over by Berk, with its rim facing out of the screen
. (#R$EC72).
N $9D2D #UDGTABLE { #LAYOUT$2D,$9D(layout-9d2d) } UDGTABLE#
  $9D2D,$02 Set the graphic set to #GRAPHICSET(#PEEK(#PC+$01)).
  $9D2F,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9D32,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9D35,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9D38,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9D3B,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9D3E,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9D41,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9D44,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9D47,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9D4A,$01 Load the stored coordinates and return.

b $9D4B Graphic Layout: Basket Upside Down
@ $9D4B label=GraphicLayout_BasketUpsideDown
D $9D4B The basket upside down, as Berk empties it (#R$ECDB).
N $9D4B #UDGTABLE { #LAYOUT$4B,$9D(layout-9d4b) } UDGTABLE#
  $9D4B,$02 Set the graphic set to #GRAPHICSET(#PEEK(#PC+$01)).
  $9D4D,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9D50,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9D53,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9D56,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9D59,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9D5C,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9D5F,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9D62,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9D65,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9D68,$01 Load the stored coordinates and return.

b $9D69 Graphic Layout: Yellow Cup
@ $9D69 label=GraphicLayout_YellowCup
D $9D69 The yellow cup (#R$9039), the right way up.
N $9D69 #UDGTABLE { #LAYOUT$69,$9D(layout-9d69) } UDGTABLE#
  $9D69,$02 Set the graphic set to #GRAPHICSET(#PEEK(#PC+$01)).
  $9D6B,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9D6E,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9D71,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9D74,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9D77,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9D7A,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9D7D,$01 Load the stored coordinates and return.

b $9D7E Graphic Layout: Yellow Cup Rim
@ $9D7E label=GraphicLayout_YellowCupRim
D $9D7E The yellow cup tilted over by Berk, with its rim facing out of the
. screen (#R$EC72). The worm can uses this as well.
N $9D7E #UDGTABLE { #LAYOUT$7E,$9D(layout-9d7e) } UDGTABLE#
  $9D7E,$02 Set the graphic set to #GRAPHICSET(#PEEK(#PC+$01)).
  $9D80,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9D83,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9D86,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9D89,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9D8C,$01 Load the stored coordinates and return.

b $9D8D Graphic Layout: Yellow Cup Upside Down
@ $9D8D label=GraphicLayout_YellowCupUpsideDown
D $9D8D The yellow cup upside down, as Berk empties it (#R$ECDB).
N $9D8D #UDGTABLE { #LAYOUT$8D,$9D(layout-9d8d) } UDGTABLE#
  $9D8D,$02 Set the graphic set to #GRAPHICSET(#PEEK(#PC+$01)).
  $9D8F,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9D92,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9D95,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9D98,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9D9B,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9D9E,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9DA1,$01 Load the stored coordinates and return.

b $9DA2 Graphic Layout: Worm Can
@ $9DA2 label=GraphicLayout_WormCan
D $9DA2 The can which the worms go in (#R$902B). It looks the same upside down.
N $9DA2 #UDGTABLE { #LAYOUT$A2,$9D(layout-9da2) } UDGTABLE#
  $9DA2,$02 Set the graphic set to #GRAPHICSET(#PEEK(#PC+$01)).
  $9DA4,$02 Set the current attribute to
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))).
  $9DA6,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($9DA5)).
  $9DA8,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($9DA5)).
  $9DAA,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($9DA5)).
  $9DAC,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($9DA5)).
  $9DAE,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($9DA5)).
  $9DB0,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($9DA5)).
  $9DB2,$01 Load the stored coordinates and return.

b $9DB3 Graphic Layout: Egg
@ $9DB3 label=GraphicLayout_Egg
D $9DB3 An egg laid by the bird (#R$8FD7).
N $9DB3 #UDGTABLE { #LAYOUT$B3,$9D(layout-9db3) } UDGTABLE#
  $9DB3,$02 Set the graphic set to #GRAPHICSET(#PEEK(#PC+$01)).
  $9DB5,$02 Set the current attribute to
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))).
  $9DB7,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($9DB6)).
  $9DB9,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($9DB6)).
  $9DBB,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($9DB6)).
  $9DBD,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($9DB6)).
  $9DBF,$01 Load the stored coordinates and return.

b $9DC0 Graphic Layout: Broken Egg
@ $9DC0 label=GraphicLayout_BrokenEgg
D $9DC0 An egg which has landed on the floor (#R$B3EB).
N $9DC0 #UDGTABLE { #LAYOUT$C0,$9D(layout-9dc0) } UDGTABLE#
  $9DC0,$02 Set the graphic set to #GRAPHICSET(#PEEK(#PC+$01)).
  $9DC2,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $9DC5,$02 Set the current attribute to
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))).
  $9DC7,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($9DC6)).
  $9DC9,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($9DC6)).
  $9DCB,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($9DC6)).
  $9DCD,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($9DC6)).
  $9DCF,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($9DC6)).
  $9DD1,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($9DC6)).
  $9DD3,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($9DC6)).
  $9DD5,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($9DC6)).
  $9DD7,$01 Load the stored coordinates and return.

b $9DD8 Graphic Layout: Hot Pan
@ $9DD8 label=GraphicLayout_PanHot
D $9DD8 The pan when it has overheated, and is too hot for Berk to hold
. (#R$C0CA). It flashes between white (#R$9E07) and red (#R$9E1F).
N $9DD8 #UDGTABLE {
. #PUSHS
. #FOR$00,$01||$n|
. #POKES$9DD9,$n
. #LAYOUT$D8,$9D(*hot-pan-$n)
. ||
. #POPS
. #FRAMES(hot-pan-0,16;hot-pan-1)({ScreenshotImagePath}/hot-pan)
. } UDGTABLE#
  $9DD8,$0B,$0B Increment the index and jump to one of #R$9E07, #R$9E1F,
. #R$9E07, #R$9E1F.

b $9DE3 Graphic Layout: Pan Cooking
@ $9DE3 label=GraphicLayout_PanCooking
D $9DE3 The pan with steam coming out of it, as the eggs cook (#R$C0D6).
N $9DE3 #UDGTABLE {
. #PUSHS
. #FOR$00,$FC,$24||$n|
. #POKES$EAE2,$n;$EAE3,$n
. #LAYOUT$E3,$9D(*pan-$n)
. ||
. #POPS
. #FRAMES(pan-0,16;pan-36;pan-72;pan-108;pan-144;pan-180;pan-216;
. pan-252)({ScreenshotImagePath}/pan-cooking)
. } UDGTABLE#
  $9DE3,$02 Set the graphic set to #GRAPHICSET(#PEEK(#PC+$01)).
  $9DE5,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $9DE8,$04 Set the next graphic index from a random list.
  $9DEC,$03 Draw a random tile from the list at #R$9DE8 with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9DEF,$04 Set the next graphic index from a random list.
  $9DF3,$03 Draw a random tile from the list at #R$9DEF with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9DF6,$04 Set the next graphic index from a random list.
  $9DFA,$03 Draw a random tile from the list at #R$9DF6 with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9DFD,$04 Set the next graphic index from a random list.
  $9E01,$03 Draw a random tile from the list at #R$9DFD with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9E04,$03 Jump to the layout at #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100).

b $9E07 Graphic Layout: Pan
@ $9E07 label=GraphicLayout_Pan
D $9E07 The pan when it's cold (#R$9055).
N $9E07 #UDGTABLE { #LAYOUT$07,$9E(layout-9e07) } UDGTABLE#
  $9E07,$02 Set the graphic set to #GRAPHICSET(#PEEK(#PC+$01)).
  $9E09,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
N $9E0C #UDGTABLE { #LAYOUT$0C,$9E(layout-9e0c) } UDGTABLE#
@ $9E0C label=GraphicLayout_Pan_Body
  $9E0C,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9E0F,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9E12,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9E15,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9E18,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9E1B,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9E1E,$01 Load the stored coordinates and return.
N $9E1F #UDGTABLE { #LAYOUT$1F,$9E(layout-9e1f) } UDGTABLE#
@ $9E1F label=GraphicLayout_Pan_Red
  $9E1F,$02 Set the graphic set to #GRAPHICSET(#PEEK(#PC+$01)).
  $9E21,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $9E24,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9E27,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9E2A,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9E2D,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9E30,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9E33,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9E36,$01 Load the stored coordinates and return.

b $9E37 Graphic Layout: Bullet
@ $9E37 label=GraphicLayout_Bullet
D $9E37 The bullet (#R$8EF7). It starts off in the basket, and is one of Boney's
. hints for the eggs task (#R$DB6A).
N $9E37 #UDGTABLE { #LAYOUT$37,$9E(layout-9e37) } UDGTABLE#
  $9E37,$02 Set the graphic set to #GRAPHICSET(#PEEK(#PC+$01)).
  $9E39,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9E3C,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9E3F,$01 Load the stored coordinates and return.
N $9E40 The weight squashing the mobile flamer (#R$B088).
. #UDGTABLE { #LAYOUT$40,$9E(layout-9e40) } UDGTABLE#
@ $9E40 label=GraphicLayout_WeightSquashingMobileFlamer
  $9E40,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $9E43,$02 Set the current attribute to
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))).
  $9E45,$03 Jump to the layout at #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100).
N $9E48 The weight squashing anything else (#R$B080).
N $9E48 #UDGTABLE { #LAYOUT$48,$9E(layout-9e48) } UDGTABLE#
@ $9E48 label=GraphicLayout_WeightSquashingCreature
  $9E48,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $9E4B,$02 Set the current attribute to
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))).
N $9E4D What is left of the creature under the weight. This uses the same tiles
. as the broken egg (#R$9DC0).
. #UDGTABLE { #LAYOUT$4D,$9E,$02,$03,$08,$08,$18,$10(layout-9e4d) } UDGTABLE#
@ $9E4D label=GraphicLayout_SquashedCreature
  $9E4D,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $9E50,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($9E4C)).
  $9E52,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($9E4C)).
  $9E54,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($9E4C)).
  $9E56,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($9E4C)).
  $9E58,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($9E4C)).
  $9E5A,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($9E4C)).
  $9E5C,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($9E4C)).
  $9E5E,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($9E4C)).
  $9E60,$01 Load the stored coordinates and return.

b $9E61 Graphic Layout: Weight Chain
@ $9E61 label=GraphicLayout_WeightChain
D $9E61 The weight and its chain (type #N($37), at #R$908D). #R$B041 puts this
. picture back after the weight has squashed something, and #R$9E40 also uses
. it.
N $9E61 #UDGTABLE { #LAYOUT$61,$9E(layout-9e61) } UDGTABLE#
  $9E61,$02 Set the graphic set to #GRAPHICSET(#PEEK(#PC+$01)).
  $9E63,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $9E66,$02 Set the current attribute to
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))).
  $9E68,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($9E67)).
  $9E6A,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($9E67)).
  $9E6C,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($9E67)).
  $9E6E,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($9E67)).
  $9E70,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($9E67)).
  $9E72,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($9E67)).
  $9E74,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($9E67)).
  $9E76,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($9E67)).
  $9E78,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($9E67)).
  $9E7A,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($9E67)).
  $9E7C,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($9E67)).
  $9E7E,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($9E67)).
  $9E80,$02 Set the current attribute to
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))).
  $9E82,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9E85,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9E88,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9E8B,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9E8E,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9E91,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9E94,$02 Set the current attribute to
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))).
  $9E96,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($9E95)).
  $9E98,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($9E95)).
  $9E9A,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($9E95)).
  $9E9C,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($9E95)).
  $9E9E,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($9E95)).
  $9EA0,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($9E95)).
  $9EA2,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($9E95)).
  $9EA4,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($9E95)).
  $9EA6,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($9E95)).
  $9EA8,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($9E95)).
  $9EAA,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($9E95)).
  $9EAC,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($9E95)).
  $9EAE,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($9E95)).
  $9EB0,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($9E95)).
  $9EB2,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($9E95)).
  $9EB4,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($9E95)).
  $9EB6,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($9E95)).
  $9EB8,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($9E95)).
  $9EBA,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($9E95)).
  $9EBC,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($9E95)).
  $9EBE,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($9E95)).
  $9EC0,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $9EC3,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($9E95)).
  $9EC5,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($9E95)).
  $9EC7,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($9E95)).
  $9EC9,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($9E95)).
  $9ECB,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($9E95)).
  $9ECD,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($9E95)).
  $9ECF,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($9E95)).
  $9ED1,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($9E95)).
  $9ED3,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($9E95)).
  $9ED5,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($9E95)).
  $9ED7,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($9E95)).
  $9ED9,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($9E95)).
  $9EDB,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($9E95)).
  $9EDD,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($9E95)).
  $9EDF,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($9E95)).
  $9EE1,$01 Load the stored coordinates and return.

b $9EE2 Graphic Layout: Safe
@ $9EE2 label=GraphicLayout_Safe
D $9EE2 The safe (#R$907F), which comes down on the dumb waiter in the final
. task. It's followed by the pictures for when it has been opened (#R$9F06) and
. smashed (#R$9F55).
N $9EE2 #UDGTABLE { #LAYOUT$E2,$9E(layout-9ee2) } UDGTABLE#
  $9EE2,$02 Set the graphic set to #GRAPHICSET(#PEEK(#PC+$01)).
  $9EE4,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $9EE7,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $9EEA,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9EED,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9EF0,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9EF3,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9EF6,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9EF9,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9EFC,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9EFF,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9F02,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9F05,$01 Load the stored coordinates and return.
N $9F06 The safe after it has been opened (#R$B11E).
N $9F06 #UDGTABLE { #LAYOUT$06,$9F(layout-9f06) } UDGTABLE#
@ $9F06 label=GraphicLayout_OpenSafe
  $9F06,$02 Set the graphic set to #GRAPHICSET(#PEEK(#PC+$01)).
  $9F08,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $9F0B,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $9F0E,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9F11,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9F14,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9F17,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9F1A,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9F1D,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9F20,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9F23,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9F26,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9F29,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9F2C,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9F2F,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9F32,$01 Load the stored coordinates and return.
N $9F33 The body of the safe, which is the same when it is open.
N $9F33 #UDGTABLE { #LAYOUT$33,$9F(layout-9f33) } UDGTABLE#
@ $9F33 label=GraphicLayout_SafeBody
  $9F33,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9F36,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9F39,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9F3C,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9F3F,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9F42,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9F45,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9F48,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9F4B,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9F4E,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9F51,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9F54,$01 Load the stored coordinates and return.
N $9F55 The safe after it has been smashed (#R$B110).
N $9F55 #UDGTABLE { #LAYOUT$55,$9F(layout-9f55) } UDGTABLE#
@ $9F55 label=GraphicLayout_SmashedSafe
  $9F55,$02 Set the graphic set to #GRAPHICSET(#PEEK(#PC+$01)).
  $9F57,$02 Set the current attribute to
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))).
  $9F59,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $9F5C,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($9F58)).
  $9F5E,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($9F58)).
  $9F60,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($9F58)).
  $9F62,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($9F58)).
  $9F64,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($9F58)).
  $9F66,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($9F58)).
  $9F68,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($9F58)).
  $9F6A,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($9F58)).
  $9F6C,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($9F58)).
  $9F6E,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($9F58)).
  $9F70,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($9F58)).
  $9F72,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($9F58)).
  $9F74,$01 Load the stored coordinates and return.

b $9F75 Graphic Layout: Cauldron Boiling
@ $9F75 label=GraphicLayout_CauldronBoiling
D $9F75 The cauldron with steam coming out of it, after the mobile flamer has
. heated it (#R$C5E1).
N $9F75 #UDGTABLE {
. #PUSHS
. #FOR$00,$E0,$20||$n|
. #POKES$EAE2,$n;$EAE3,$n
. #LAYOUT$75,$9F(*cauldron-$n)
. ||
. #POPS
. #FRAMES(cauldron-0,16;cauldron-32;cauldron-64;cauldron-96;cauldron-128;
. cauldron-160;cauldron-192;
. cauldron-224)({ScreenshotImagePath}/cauldron-boiling)
. } UDGTABLE#
  $9F75,$02 Set the graphic set to #GRAPHICSET(#PEEK(#PC+$01)).
  $9F77,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $9F7A,$04 Set the next graphic index from a random list.
  $9F7E,$03 Draw a random tile from the list at #R$9F7A with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9F81,$04 Set the next graphic index from a random list.
  $9F85,$03 Draw a random tile from the list at #R$9F81 with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9F88,$04 Set the next graphic index from a random list.
  $9F8C,$03 Draw a random tile from the list at #R$9F88 with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9F8F,$04 Set the next graphic index from a random list.
  $9F93,$03 Draw a random tile from the list at #R$9F8F with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9F96,$04 Set the next graphic index from a random list.
  $9F9A,$03 Draw a random tile from the list at #R$9F96 with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).

b $9F9D Graphic Layout: Cauldron
@ $9F9D label=GraphicLayout_Cauldron
D $9F9D The cauldron (#R$9063), when it isn't boiling.
N $9F9D #UDGTABLE { #LAYOUT$9D,$9F(layout-9f9d) } UDGTABLE#
  $9F9D,$02 Set the graphic set to #GRAPHICSET(#PEEK(#PC+$01)).
  $9F9F,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9FA2,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9FA5,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9FA8,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9FAB,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9FAE,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9FB1,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9FB4,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9FB7,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9FBA,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9FBD,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9FC0,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9FC3,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9FC6,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9FC9,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9FCC,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9FCF,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9FD2,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9FD5,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9FD8,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9FDB,$01 Load the stored coordinates and return.

b $9FDC Graphic Layout: Stove Lit
@ $9FDC label=GraphicLayout_StoveLit
D $9FDC The stove (#R$8D6F), with a fire burning in it.
N $9FDC #UDGTABLE {
. #PUSHS
. #FOR$00,$E0,$20||$n|
. #POKES$EAE2,$n;$EAE3,$n
. #LAYOUT$DC,$9F(*stove-$n)
. ||
. #POPS
. #FRAMES(stove-0,16;stove-32;stove-64;stove-96;stove-128;stove-160;stove-192;
. stove-224)({ScreenshotImagePath}/stove-lit)
. } UDGTABLE#
  $9FDC,$02 Set the graphic set to #GRAPHICSET(#PEEK(#PC+$01)).
  $9FDE,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9FE1,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9FE4,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9FE7,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9FEA,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9FED,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9FF0,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9FF3,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9FF6,$06 Set the next graphic index from a random list.
  $9FFC,$03 Draw a random tile from the list at #R$9FF6 with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $9FFF,$06 Set the next graphic index from a random list.
  $A005,$03 Draw a random tile from the list at #R$9FFF with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A008,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A00B,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A00E,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A011,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A014,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A017,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A01A,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A01D,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A020,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A023,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A026,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A029,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A02C,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A02F,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A032,$01 Load the stored coordinates and return.

b $A033 Graphic Layout: Seed
@ $A033 label=GraphicLayout_Seed
D $A033 A seed. There are three of them (#R$8F4B, #R$8F59 and #R$8F67), which
. start off in the seed box.
N $A033 #UDGTABLE {
. #PUSHS
. #FOR$00,$84,$2C||$n|
. #POKES$EAE2,$n;$EAE3,$n
. #LAYOUT$33,$A0(*seed-$n)
. ||
. #POPS
. #FRAMES(seed-0,16;seed-44;seed-88;seed-132)({ScreenshotImagePath}/seed)
. } UDGTABLE#
  $A033,$02 Set the graphic set to #GRAPHICSET(#PEEK(#PC+$01)).
  $A035,$06 Set the next graphic index from a random list.
  $A03B,$03 Draw a random tile from the list at #R$A035 with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A03E,$01 Load the stored coordinates and return.
N $A03F The bottle (#R$900F) with #N$03 eyeballs in it.
@ $A03F label=GraphicLayout_Bottle_ThreeEyeballs
  $A03F,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $A042,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
N $A045 The bottle (#R$900F) with #N$02 eyeballs in it.
@ $A045 label=GraphicLayout_Bottle_TwoEyeballs
  $A045,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $A048,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
N $A04B The bottle (#R$900F) with #N$01 eyeball in it.
@ $A04B label=GraphicLayout_Bottle_OneEyeball
  $A04B,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $A04E,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.

b $A051 Graphic Layout: Empty Bottle
@ $A051 label=GraphicLayout_EmptyBottle
D $A051 The empty bottle (#R$900F), which has to catch the juice from the vat.
N $A051 #UDGTABLE { #LAYOUT$51,$A0(layout-a051) } UDGTABLE#
  $A051,$02 Set the graphic set to #GRAPHICSET(#PEEK(#PC+$01)).
  $A053,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A056,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A059,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A05C,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A05F,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A062,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A065,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A068,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A06B,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A06E,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A071,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A074,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A077,$01 Load the stored coordinates and return.
N $A078 One character of juice in the bottle.
N $A078 #UDGTABLE { #LAYOUT$78,$A0(layout-a078) } UDGTABLE#
@ $A078 label=GraphicLayout_Bottle_Juice
  $A078,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A07B,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A07E,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A081,$01 Load the stored coordinates and return.

b $A082 Graphic Layout: Plant Pot
@ $A082 label=GraphicLayout_PlantPot
D $A082 A red plant pot. There are three of them (#R$8F75, #R$8F83 and #R$8F91).
. The pictures of the plant and its eyeball follow.
N $A082 The plant growing (#R$CEC9), from an empty pot to a bare plant.
N $A082 #UDGTABLE {
. #LAYOUT$82,$A0,$00,$03,$24(*plant-a082)
. #LAYOUT$A0,$A0,$00,$03,$24(*plant-a0a0)
. #LAYOUT$A9,$A0,$00,$03,$24(*plant-a0a9)
. #LAYOUT$AF,$A0,$00,$03,$24(*plant-a0af)
. #LAYOUT$B5,$A0,$00,$03,$24(*plant-a0b5)
. #LAYOUT$BB,$A0,$00,$03,$24(*plant-a0bb)
. #LAYOUT$CE,$A0,$00,$03,$24(*plant-a0ce)
. #LAYOUT$DA,$A0,$00,$03,$24(*plant-a0da)
. #LAYOUT$E3,$A0,$00,$03,$24(*plant-a0e3)
. #LAYOUT$F2,$A0,$00,$03,$24(*plant-a0f2)
. #LAYOUT$F8,$A0,$00,$03,$24(*plant-a0f8)
. #FRAMES(plant-a082,32;plant-a0a0;plant-a0a9;plant-a0af;plant-a0b5;plant-a0bb;
. plant-a0ce;plant-a0da;plant-a0e3;plant-a0f2;
. plant-a0f8)({ScreenshotImagePath}/plant-growing)
. } UDGTABLE#
N $A082 #UDGTABLE { #LAYOUT$82,$A0(layout-a082) } UDGTABLE#
  $A082,$02 Set the graphic set to #GRAPHICSET(#PEEK(#PC+$01)).
  $A084,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A087,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A08A,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A08D,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A090,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A093,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A096,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A099,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A09C,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A09F,$01 Load the stored coordinates and return.
N $A0A0 Eyeball plant growth level #N$01.
N $A0A0 #UDGTABLE { #LAYOUT$A0,$A0(layout-a0a0) } UDGTABLE#
@ $A0A0 label=GraphicLayout_EyeballPlant_FirstLevel
  $A0A0,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $A0A3,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically, and store as the base coordinates.
  $A0A6,$03 Jump to the layout at #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100).
N $A0A9 Eyeball plant growth level #N$02.
N $A0A9 #UDGTABLE { #LAYOUT$A9,$A0(layout-a0a9) } UDGTABLE#
@ $A0A9 label=GraphicLayout_EyeballPlant_SecondLevel
  $A0A9,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $A0AC,$03 Jump to the layout at #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100).
N $A0AF Eyeball plant growth level #N$03.
N $A0AF #UDGTABLE { #LAYOUT$AF,$A0(layout-a0af) } UDGTABLE#
@ $A0AF label=GraphicLayout_EyeballPlant_ThirdLevel
  $A0AF,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $A0B2,$03 Jump to the layout at #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100).
N $A0B5 Eyeball plant growth level #N$04.
N $A0B5 #UDGTABLE { #LAYOUT$B5,$A0(layout-a0b5) } UDGTABLE#
@ $A0B5 label=GraphicLayout_EyeballPlant_FourthLevel
  $A0B5,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $A0B8,$03 Jump to the layout at #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100).
N $A0BB A small eyeball starts to grow at the top of the plant.
@ $A0BB label=GraphicLayout_EyeballPlant_FifthLevel
  $A0BB,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $A0BE,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $A0C1,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $A0C4,$06 Set the next graphic index from a random list.
  $A0CA,$03 Draw a random tile from the list at #R$A0C4 with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A0CD,$01 Load the stored coordinates and return.
N $A0CE The eyeball is fully grown.
@ $A0CE label=GraphicLayout_EyeballPlant_SixthLevel
  $A0CE,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
N $A0D1 The top of the plant with its eyeball, which the taller plants also use.
N $A0D1 #UDGTABLE { #LAYOUT$D1,$A0(layout-a0d1) } UDGTABLE#
@ $A0D1 label=GraphicLayout_PlantEyeball
  $A0D1,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $A0D4,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $A0D7,$03 Jump to the layout at #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100).
N $A0DA The plant carries on growing with its eyeball on top.
@ $A0DA label=GraphicLayout_EyeballPlant_SeventhLevel
  $A0DA,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $A0DD,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $A0E0,$03 Jump to the layout at #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100).
N $A0E3 The plant is taller again.
@ $A0E3 label=GraphicLayout_EyeballPlant_EighthLevel
  $A0E3,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $A0E6,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $A0E9,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $A0EC,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $A0EF,$03 Jump to the layout at #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100).
N $A0F2 The plant is as tall as it gets, with its eyeball on top.
@ $A0F2 label=GraphicLayout_EyeballPlant_NinthLevel
  $A0F2,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $A0F5,$03 Jump to the layout at #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100).
N $A0F8 The bare plant, after its eyeball has gone.
N $A0F8 #UDGTABLE { #LAYOUT$F8,$A0,$00,$03,$24(layout-a0f8) } UDGTABLE#
@ $A0F8 label=GraphicLayout_EyeballPlant_Bare
  $A0F8,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $A0FB,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $A0FE,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $A101,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $A104,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $A107,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
N $A10A Eyeball plant tip.
N $A10A #UDGTABLE { #LAYOUT$0A,$A1(layout-a10a) } UDGTABLE#
@ $A10A label=GraphicLayout_EyeballPlantTip
  $A10A,$02 Set the current attribute to
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))).
  $A10C,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically, and store as the base coordinates.
  $A10F,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $A112,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A10B)).
  $A114,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A10B)).
  $A116,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A10B)).
  $A118,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A10B)).
  $A11A,$01 Load the stored coordinates and return.
N $A11B The eyeball on its own, which is also used after it has fallen off the
. plant (#R$CEE1).
N $A11B #UDGTABLE { #LAYOUT$1B,$A1(layout-a11b) } UDGTABLE#
@ $A11B label=GraphicLayout_Eyeball
  $A11B,$02 Set the graphic set to #GRAPHICSET(#PEEK(#PC+$01)).
  $A11D,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A120,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A123,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A126,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A129,$06 Set the next graphic index from a random list.
  $A12F,$03 Draw a random tile from the list at #R$A129 with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A132,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A135,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A138,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A13B,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A13E,$01 Load the stored coordinates and return.

b $A13F Graphic Layout: Seed Box
@ $A13F label=GraphicLayout_SeedBox
D $A13F The box which the seeds are in (#R$901D). It's followed by the pictures
. for when Berk tilts it (#R$A14E) and turns it upside down (#R$A15B).
N $A13F #UDGTABLE { #LAYOUT$3F,$A1(layout-a13f) } UDGTABLE#
  $A13F,$02 Set the graphic set to #GRAPHICSET(#PEEK(#PC+$01)).
  $A141,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A144,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A147,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A14A,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A14D,$01 Load the stored coordinates and return.
N $A14E The seed box tilted over (#R$EC72). Every tile here is empty and
. black, so the box can't be seen while Berk is tilting it.
N $A14E #UDGTABLE { #LAYOUT$4E,$A1(layout-a14e) } UDGTABLE#
@ $A14E label=GraphicLayout_SeedBox_Tilted
  $A14E,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A151,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A154,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A157,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A15A,$01 Load the stored coordinates and return.
N $A15B The seed box upside down (#R$ECDB).
N $A15B #UDGTABLE { #LAYOUT$5B,$A1(layout-a15b) } UDGTABLE#
@ $A15B label=GraphicLayout_SeedBox_UpsideDown
  $A15B,$02 Set the current attribute to
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))).
  $A15D,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A15C)).
  $A15F,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A15C)).
  $A161,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A15C)).
  $A163,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A15C)).
  $A165,$01 Load the stored coordinates and return.

b $A166 Graphic Layout: Vat Pouring
@ $A166 label=GraphicLayout_Vat_Pouring
D $A166 The vat with eyeball juice coming out of its spout, after the crusher
. has landed on an eyeball (#R$CBDB).
N $A166 #UDGTABLE {
. #PUSHS
. #FOR$00,$01||$n|
. #POKES$A175,$n
. #LAYOUT$66,$A1(*vat-$n)
. ||
. #POPS
. #FRAMES(vat-0,16;vat-1)({ScreenshotImagePath}/vat-pouring)
. } UDGTABLE#
  $A166,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $A169,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $A16C,$02 Set the current attribute to
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))).
  $A16E,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A16D)).
  $A170,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A16D)).
  $A172,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A16D)).
  $A174,$07 Increment the index and jump to one of #R$A17B, #R$A182.
N $A17B Eyeball juice splash frame #N$01.
N $A17B #UDGTABLE { #LAYOUT$7B,$A1,$44,$03(layout-a17b) } UDGTABLE#
@ $A17B label=GraphicLayout_EyeballJuiceSplash_First
  $A17B,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A16D)).
  $A17D,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A16D)).
  $A17F,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A16D)).
  $A181,$01 Load the stored coordinates and return.
N $A182 Eyeball juice splash frame #N$02.
N $A182 #UDGTABLE { #LAYOUT$82,$A1,$44,$03(layout-a182) } UDGTABLE#
@ $A182 label=GraphicLayout_EyeballJuiceSplash_Second
  $A182,$02 Set the current attribute to
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))).
  $A184,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A183)).
  $A186,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A183)).
  $A188,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A183)).
  $A18A,$01 Load the stored coordinates and return.

b $A18B Graphic Layout: Vat
@ $A18B label=GraphicLayout_Vat
D $A18B The vat (#R$9071), when it isn't pouring.
N $A18B #UDGTABLE { #LAYOUT$8B,$A1(layout-a18b) } UDGTABLE#
  $A18B,$02 Set the graphic set to #GRAPHICSET(#PEEK(#PC+$01)).
  $A18D,$02 Set the current attribute to
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))).
  $A18F,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A18E)).
  $A191,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A18E)).
  $A193,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A18E)).
  $A195,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A18E)).
  $A197,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A18E)).
  $A199,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A18E)).
  $A19B,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A18E)).
  $A19D,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A18E)).
  $A19F,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A18E)).
  $A1A1,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A18E)).
  $A1A3,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A18E)).
  $A1A5,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A18E)).
  $A1A7,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A18E)).
  $A1A9,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A18E)).
  $A1AB,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A18E)).
  $A1AD,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A18E)).
  $A1AF,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A18E)).
  $A1B1,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A18E)).
  $A1B3,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A18E)).
  $A1B5,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A18E)).
  $A1B7,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A18E)).
  $A1B9,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A18E)).
  $A1BB,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A18E)).
  $A1BD,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A18E)).
  $A1BF,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A18E)).
  $A1C1,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A18E)).
  $A1C3,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A18E)).
  $A1C5,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A18E)).
  $A1C7,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A18E)).
  $A1C9,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A18E)).
  $A1CB,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A18E)).
  $A1CD,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A18E)).
  $A1CF,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A18E)).
  $A1D1,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A18E)).
  $A1D3,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A18E)).
  $A1D5,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A18E)).
  $A1D7,$02 Set the current attribute to
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))).
  $A1D9,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A1D8)).
  $A1DB,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A1D8)).
  $A1DD,$02 Set the current attribute to
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))).
  $A1DF,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A1DE)).
  $A1E1,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A1DE)).
  $A1E3,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A1DE)).
  $A1E5,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A1DE)).
  $A1E7,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A1DE)).
  $A1E9,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A1DE)).
  $A1EB,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A1DE)).
  $A1ED,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A1DE)).
  $A1EF,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A1DE)).
  $A1F1,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A1DE)).
  $A1F3,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A1DE)).
  $A1F5,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A1DE)).
  $A1F7,$01 Load the stored coordinates and return.

b $A1F8 Graphic Layout: Slimies
@ $A1F8 label=GraphicLayout_Slimies
D $A1F8 A slimy. There are four of them (#R$8F13, #R$8F21, #R$8F2F and #R$8F3D).
N $A1F8 This picks between a slimy with its eyes closed (#R$A205) and one with
. its eyes open (#R$A21E).
N $A1F8 #UDGTABLE {
. #PUSHS
. #FOR$00,$C0,$40||$n|
. #POKES$EAE2,$n;$EAE3,$n
. #LAYOUT$05,$A2(*slimies-a205-$n)
. ||
. #FOR$00,$C0,$40||$n|
. #POKES$EAE2,$n;$EAE3,$n
. #LAYOUT$1E,$A2(*slimies-a21e-$n)
. ||
. #POPS
. #FRAMES(slimies-a205-0,16;slimies-a205-64;slimies-a205-128;slimies-a205-192;
. slimies-a21e-0;slimies-a21e-64;slimies-a21e-128;
. slimies-a21e-192)({ScreenshotImagePath}/slimies)
. } UDGTABLE#
  $A1F8,$02 Set the graphic set to #GRAPHICSET(#PEEK(#PC+$01)).
  $A1FA,$0B,$0B Jump to a time-weighted random layout address (#R$A205,
. #R$A21E).
N $A205 A slimy with its eyes closed.
N $A205 #UDGTABLE { #LAYOUT$05,$A2(layout-a205) } UDGTABLE#
@ $A205 label=GraphicLayout_Slimies_EyesClosed
  $A205,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A208,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A20B,$06 Set the next graphic index from a random list.
  $A211,$03 Draw a random tile from the list at #R$A20B with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A214,$06 Set the next graphic index from a random list.
  $A21A,$03 Draw a random tile from the list at #R$A214 with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A21D,$01 Load the stored coordinates and return.
N $A21E A slimy with its eyes open.
N $A21E #UDGTABLE { #LAYOUT$1E,$A2(layout-a21e) } UDGTABLE#
@ $A21E label=GraphicLayout_Slimies_EyesOpen
  $A21E,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A221,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A224,$06 Set the next graphic index from a random list.
  $A22A,$03 Draw a random tile from the list at #R$A224 with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A22D,$06 Set the next graphic index from a random list.
  $A233,$03 Draw a random tile from the list at #R$A22D with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A236,$01 Load the stored coordinates and return.

b $A237 Graphic Layout: Trap Door Room Stones
@ $A237 label=GraphicLayout_TrapDoorRoomStones
D $A237 The loose stones in the wall of the trap door's room (#R$8CFF).
N $A237 #UDGTABLE { #LAYOUT$37,$A2(layout-a237) } UDGTABLE#
  $A237,$02 Set the graphic set to #GRAPHICSET(#PEEK(#PC+$01)).
  $A239,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $A23C,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A23F,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A242,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A245,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A248,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A24B,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A24E,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A251,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A254,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A257,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A25A,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A25D,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A260,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A263,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A266,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A269,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A26C,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A26F,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).

b $A272 Graphic Layout: Nothing
@ $A272 label=GraphicLayout_Nothing
D $A272 This ends straight away, so nothing is drawn. It's for parts of the
. scenery which can't be seen, but still do something, such as the ways out
. (#R$8C2D).
  $A272,$01 Load the stored coordinates and return.

b $A273 Graphic Layout: Dumb Waiter Stones
@ $A273 label=GraphicLayout_DumbWaiterStones
D $A273 The loose stones above the dumb waiter (#R$8DA7).
N $A273 #UDGTABLE { #LAYOUT$73,$A2(layout-a273) } UDGTABLE#
  $A273,$02 Set the graphic set to #GRAPHICSET(#PEEK(#PC+$01)).
  $A275,$02 Set the current attribute to
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))).
  $A277,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A276)).
  $A279,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A276)).
  $A27B,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A276)).
  $A27D,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A276)).
  $A27F,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $A282,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A276)).
  $A284,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A276)).
  $A286,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A276)).
  $A288,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A276)).
  $A28A,$01 Load the stored coordinates and return.

b $A28B Graphic Layout: Wall Stones
@ $A28B label=GraphicLayout_WallStones
D $A28B The loose stones in the walls of the Patio (#R$8C1F) and the Kitchen
. (#R$8D61).
N $A28B #UDGTABLE { #LAYOUT$8B,$A2(layout-a28b) } UDGTABLE#
  $A28B,$02 Set the graphic set to #GRAPHICSET(#PEEK(#PC+$01)).
  $A28D,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $A290,$02 Set the current attribute to
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))).
  $A292,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A291)).
  $A294,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A291)).
  $A296,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $A299,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A291)).
  $A29B,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A291)).
  $A29D,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A291)).
  $A29F,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A291)).
  $A2A1,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A291)).
  $A2A3,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A291)).
  $A2A5,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A291)).
  $A2A7,$01 Load the stored coordinates and return.

b $A2A8 Graphic Layout: Patio Railings
@ $A2A8 label=GraphicLayout_PatioRailings
D $A2A8 The railings on the Patio, with the sky behind them and a stone ledge
. underneath (#R$8C03).
N $A2A8 #UDGTABLE { #LAYOUT$A8,$A2(layout-a2a8) } UDGTABLE#
  $A2A8,$02 Set the graphic set to #GRAPHICSET(#PEEK(#PC+$01)).
  $A2AA,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $A2AD,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $A2B0,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $A2B3,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $A2B6,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $A2B9,$02 Set the current attribute to
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))).
  $A2BB,$02 Start a loop of count #N(#PEEK(#PC+$01)).
  $A2BD,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A2BA)).
  $A2BF,$01 End the current loop.
  $A2C0,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $A2C3,$02 Start a loop of count #N(#PEEK(#PC+$01)).
  $A2C5,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A2BA)).
  $A2C7,$01 End the current loop.
  $A2C8,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $A2CB,$02 Set the current attribute to
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))).
N $A2CD The stone ledge underneath the railings.
  $A2CD,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A2CC)).
  $A2CF,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A2CC)).
  $A2D1,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A2CC)).
  $A2D3,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A2CC)).
  $A2D5,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A2CC)).
  $A2D7,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A2CC)).
  $A2D9,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A2CC)).
  $A2DB,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A2CC)).
  $A2DD,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A2CC)).
  $A2DF,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A2CC)).
  $A2E1,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A2CC)).
  $A2E3,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A2CC)).
  $A2E5,$01 Load the stored coordinates and return.
N $A2E6 Sky.
N $A2E6 #UDGTABLE { #LAYOUT$E6,$A2,$00,$02(layout-a2e6) } UDGTABLE#
@ $A2E6 label=GraphicLayout_Sky
  $A2E6,$02 Set the current attribute to
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))).
  $A2E8,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically, and store as the base coordinates.
  $A2EB,$02 Start a loop of count #N(#PEEK(#PC+$01)).
  $A2ED,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A2E7)).
  $A2EF,$01 End the current loop.
  $A2F0,$01 Load the stored coordinates and return.

b $A2F1 Graphic Layout: Floor
@ $A2F1 label=GraphicLayout_Floor
D $A2F1 The paved floor, which is the same in every room apart from the Swamp
. and the trap door's room.
N $A2F1 #UDGTABLE { #LAYOUT$F1,$A2(layout-a2f1) } UDGTABLE#
  $A2F1,$02 Set the graphic set to #GRAPHICSET(#PEEK(#PC+$01)).
  $A2F3,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
N $A2F6 The floor of the trap door's room (#R$8D29). This leaves out the line
. down the middle, which is where the trap door is.
N $A2F6 #UDGTABLE { #LAYOUT$F6,$A2(layout-a2f6) } UDGTABLE#
@ $A2F6 label=GraphicLayout_TrapDoorRoomFloor
  $A2F6,$02 Set the graphic set to #GRAPHICSET(#PEEK(#PC+$01)).
  $A2F8,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A2FB,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A2FE,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A301,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A304,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A307,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A30A,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A30D,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A310,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A313,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A316,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A319,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A31C,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A31F,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A322,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A325,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A328,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A32B,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A32E,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A331,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A334,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A337,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A33A,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A33D,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A340,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A343,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A346,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A349,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A34C,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A34F,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A352,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A355,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A358,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A35B,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A35E,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A361,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A364,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A367,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $A36A,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A36D,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A370,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A373,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A376,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A379,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A37C,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A37F,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A382,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A385,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A388,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A38B,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A38E,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A391,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A394,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A397,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A39A,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A39D,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A3A0,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A3A3,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A3A6,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A3A9,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A3AC,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A3AF,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A3B2,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A3B5,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A3B8,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A3BB,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A3BE,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A3C1,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A3C4,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A3C7,$01 Load the stored coordinates and return.
N $A3C8 The paving, which #R$A2F1 also uses.
N $A3C8 #UDGTABLE { #LAYOUT$C8,$A3,$00,$02(layout-a3c8) } UDGTABLE#
@ $A3C8 label=GraphicLayout_FloorPaving
  $A3C8,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $A3CB,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A3CE,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A3D1,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A3D4,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A3D7,$01 Load the stored coordinates and return.

b $A3D8 Graphic Layout: Trap Door Edge
@ $A3D8 label=GraphicLayout_TrapDoorEdge
D $A3D8 The line along the front of the trap door (#R$8EDB).
N $A3D8 #UDGTABLE { #LAYOUT$D8,$A3(layout-a3d8) } UDGTABLE#
  $A3D8,$02 Set the graphic set to #GRAPHICSET(#PEEK(#PC+$01)).
  $A3DA,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A3DD,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A3E0,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A3E3,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A3E6,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A3E9,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A3EC,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A3EF,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A3F2,$01 Load the stored coordinates and return.

b $A3F3 Graphic Layout: Closed Trap Door
@ $A3F3 label=GraphicLayout_TrapDoorClosed
D $A3F3 The trap door when it's closed (#R$8ECD).
N $A3F3 #UDGTABLE { #LAYOUT$F3,$A3(layout-a3f3) } UDGTABLE#
  $A3F3,$02 Set the graphic set to #GRAPHICSET(#PEEK(#PC+$01)).
  $A3F5,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A3F8,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A3FB,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A3FE,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A401,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A404,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A407,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A40A,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A40D,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A410,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A413,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A416,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A419,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A41C,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A41F,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A422,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A425,$01 Load the stored coordinates and return.

b $A426 Graphic Layout: Open Trap Door
@ $A426 label=GraphicLayout_TrapDoorOpen
D $A426 The lid of the trap door, standing up while it's open (#R$8EB1).
N $A426 #UDGTABLE { #LAYOUT$26,$A4(layout-a426) } UDGTABLE#
  $A426,$02 Set the graphic set to #GRAPHICSET(#PEEK(#PC+$01)).
  $A428,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A42B,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A42E,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A431,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A434,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A437,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A43A,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A43D,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A440,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A443,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A446,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A449,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A44C,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A44F,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A452,$01 Load the stored coordinates and return.

b $A453 Graphic Layout: Trap Door Hole
@ $A453 label=GraphicLayout_TrapDoorHole
D $A453 What can be seen of the hole while the trap door is open (#R$8E87).
N $A453 #UDGTABLE { #LAYOUT$53,$A4(layout-a453) } UDGTABLE#
  $A453,$02 Set the graphic set to #GRAPHICSET(#PEEK(#PC+$01)).
  $A455,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $A458,$02 Set the current attribute to
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))).
  $A45A,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A459)).
  $A45C,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A459)).
  $A45E,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A459)).
  $A460,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A459)).
  $A462,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A459)).
  $A464,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A459)).
  $A466,$02 Set the current attribute to
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))).
  $A468,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A46B,$01 Load the stored coordinates and return.

b $A46C Graphic Layout: Green Arch Top
@ $A46C label=GraphicLayout_GreenArchTop
D $A46C The top of a green arch. The Kitchen, the Weight room and the Swamp each
. have one.
N $A46C #UDGTABLE { #LAYOUT$6C,$A4(layout-a46c) } UDGTABLE#
  $A46C,$02 Set the graphic set to #GRAPHICSET(#PEEK(#PC+$01)).
  $A46E,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A471,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A474,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A477,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A47A,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A47D,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A480,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A483,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A486,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A489,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A48C,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A48F,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A492,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A495,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A498,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A49B,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A49E,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A4A1,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A4A4,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A4A7,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A4AA,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A4AD,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A4B0,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A4B3,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A4B6,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A4B9,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A4BC,$01 Load the stored coordinates and return.

b $A4BD Graphic Layout: Green Arch Bottom
@ $A4BD label=GraphicLayout_GreenArchBottom
D $A4BD The two sides of a green arch, which go underneath #R$A46C.
N $A4BD #UDGTABLE { #LAYOUT$BD,$A4(layout-a4bd) } UDGTABLE#
  $A4BD,$02 Set the graphic set to #GRAPHICSET(#PEEK(#PC+$01)).
  $A4BF,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A4C2,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A4C5,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A4C8,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A4CB,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A4CE,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A4D1,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A4D4,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A4D7,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A4DA,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A4DD,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A4E0,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A4E3,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A4E6,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A4E9,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A4EC,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A4EF,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A4F2,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A4F5,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A4F8,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A4FB,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A4FE,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A501,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A504,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A507,$01 Load the stored coordinates and return.

b $A508 Graphic Layout: White Arch
@ $A508 label=GraphicLayout_WhiteArch
D $A508 The white arch in the Weight room, which leads to the Swamp (#R$917B).
N $A508 #UDGTABLE { #LAYOUT$08,$A5(layout-a508) } UDGTABLE#
  $A508,$02 Set the graphic set to #GRAPHICSET(#PEEK(#PC+$01)).
  $A50A,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $A50D,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A510,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A513,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A516,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A519,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A51C,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A51F,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A522,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A525,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A528,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A52B,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A52E,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A531,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A534,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A537,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A53A,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A53D,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A540,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A543,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A546,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A549,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A54C,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A54F,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A552,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A555,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A558,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A55B,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A55E,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A561,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A564,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A567,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A56A,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A56D,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A570,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A573,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A576,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A579,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A57C,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A57F,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A582,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A585,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A588,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A58B,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A58E,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A591,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A594,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A597,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A59A,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A59D,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A5A0,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A5A3,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A5A6,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A5A9,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A5AC,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A5AF,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A5B2,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A5B5,$01 Load the stored coordinates and return.

b $A5B6 Graphic Layout: Green Stone Pillar
@ $A5B6 label=GraphicLayout_GreenStonePillar
D $A5B6 A green stone pillar, which is used in most of the rooms.
N $A5B6 #UDGTABLE { #LAYOUT$B6,$A5(layout-a5b6) } UDGTABLE#
  $A5B6,$02 Set the graphic set to #GRAPHICSET(#PEEK(#PC+$01)).
  $A5B8,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A5BB,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A5BE,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A5C1,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A5C4,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A5C7,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A5CA,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A5CD,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A5D0,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A5D3,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A5D6,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A5D9,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A5DC,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A5DF,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A5E2,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A5E5,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A5E8,$01 Load the stored coordinates and return.

b $A5E9 Graphic Layout: Alternative Green Stone Pillar
@ $A5E9 label=GraphicLayout_AlternativeGreenStonePillar
D $A5E9 This has the same stones as #R$A5B6, but starts from a different one so
. that the pillars don't all look the same.
N $A5E9 #UDGTABLE { #LAYOUT$E9,$A5(layout-a5e9) } UDGTABLE#
  $A5E9,$02 Set the graphic set to #GRAPHICSET(#PEEK(#PC+$01)).
  $A5EB,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A5EE,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A5F1,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A5F4,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A5F7,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A5FA,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A5FD,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A600,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A603,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A606,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A609,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A60C,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A60F,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A612,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A615,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A618,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A61B,$01 Load the stored coordinates and return.

b $A61C Graphic Layout: White Stone Pillar
@ $A61C label=GraphicLayout_WhiteStonePillar
D $A61C A white stone pillar. These stand at the front, at the ends of some of
. the rooms.
N $A61C #UDGTABLE { #LAYOUT$1C,$A6(layout-a61c) } UDGTABLE#
  $A61C,$02 Set the graphic set to #GRAPHICSET(#PEEK(#PC+$01)).
  $A61E,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $A621,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
N $A624 The stones in the pillar.
N $A624 #UDGTABLE { #LAYOUT$24,$A6,$00,$02(layout-a624) } UDGTABLE#
@ $A624 label=GraphicLayout_WhiteStonePillar_Stones
  $A624,$02 Set the current attribute to
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))).
  $A626,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A625)).
  $A628,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A625)).
  $A62A,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A625)).
  $A62C,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A625)).
  $A62E,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A625)).
  $A630,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A625)).
  $A632,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A625)).
  $A634,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A625)).
  $A636,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A625)).
  $A638,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A625)).
  $A63A,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A625)).
  $A63C,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A625)).
  $A63E,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A625)).
  $A640,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A625)).
  $A642,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A625)).
  $A644,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A625)).
  $A646,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A625)).
  $A648,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A625)).
  $A64A,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A625)).
  $A64C,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A625)).
  $A64E,$01 Load the stored coordinates and return.

b $A64F Graphic Layout: Shelf
@ $A64F label=GraphicLayout_Shelf
D $A64F A small yellow shelf. There are five of them in the Storage Cupboard,
. for the containers.
N $A64F #UDGTABLE { #LAYOUT$4F,$A6(layout-a64f) } UDGTABLE#
  $A64F,$02 Set the graphic set to #GRAPHICSET(#PEEK(#PC+$01)).
  $A651,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A654,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A657,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A65A,$01 Load the stored coordinates and return.

b $A65B Graphic Layout: Boney's Alcove
@ $A65B label=GraphicLayout_BoneysAlcove
D $A65B The stones around the top and sides of the alcove which Boney starts in
. (#R$8D0D).
N $A65B #UDGTABLE { #LAYOUT$5B,$A6(layout-a65b) } UDGTABLE#
  $A65B,$02 Set the graphic set to #GRAPHICSET(#PEEK(#PC+$01)).
  $A65D,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A660,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A663,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A666,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A669,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A66C,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A66F,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A672,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A675,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A678,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A67B,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A67E,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A681,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A684,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A687,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A68A,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A68D,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A690,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A693,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A696,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A699,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A69C,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A69F,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A6A2,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A6A5,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A6A8,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A6AB,$01 Load the stored coordinates and return.

b $A6AC Graphic Layout: Boney's Ledge
@ $A6AC label=GraphicLayout_BoneysLedge
D $A6AC The ledge at the bottom of Boney's alcove (#R$8D1B).
N $A6AC #UDGTABLE { #LAYOUT$AC,$A6(layout-a6ac) } UDGTABLE#
  $A6AC,$02 Set the graphic set to #GRAPHICSET(#PEEK(#PC+$01)).
  $A6AE,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A6B1,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A6B4,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A6B7,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A6BA,$01 Load the stored coordinates and return.

b $A6BB Graphic Layout: Upper Level Ledge
@ $A6BB label=GraphicLayout_UpperLevelLedge
D $A6BB The row of stones along the edge of the upper level, with some loose
. stones below it.
N $A6BB #UDGTABLE { #LAYOUT$BB,$A6(layout-a6bb) } UDGTABLE#
  $A6BB,$02 Set the graphic set to #GRAPHICSET(#PEEK(#PC+$01)).
  $A6BD,$02 Set the current attribute to
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))).
  $A6BF,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A6BE)).
  $A6C1,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A6BE)).
  $A6C3,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A6BE)).
  $A6C5,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A6BE)).
  $A6C7,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A6BE)).
  $A6C9,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A6BE)).
  $A6CB,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A6BE)).
  $A6CD,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A6BE)).
  $A6CF,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A6BE)).
  $A6D1,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A6BE)).
  $A6D3,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A6BE)).
  $A6D5,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A6BE)).
  $A6D7,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A6BE)).
  $A6D9,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A6BE)).
  $A6DB,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A6BE)).
  $A6DD,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A6BE)).
  $A6DF,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A6BE)).
  $A6E1,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A6BE)).
  $A6E3,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A6BE)).
  $A6E5,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A6BE)).
  $A6E7,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A6BE)).
  $A6E9,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A6BE)).
  $A6EB,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A6BE)).
  $A6ED,$02 Set the current attribute to
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))).
  $A6EF,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A6F2,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A6F5,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A6F8,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A6FB,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A6FE,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A701,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A704,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A707,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A70A,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A70D,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A710,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A713,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A716,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A719,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A71C,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A71F,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A722,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A725,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A728,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A72B,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A72E,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A731,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A734,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A737,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A73A,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A73D,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A740,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A743,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A746,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A749,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A74C,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A74F,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A752,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A755,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A758,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A75B,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A75E,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A761,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A764,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A767,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A76A,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A76D,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A770,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A773,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A776,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A779,$01 Load the stored coordinates and return.

b $A77A Graphic Layout: Dumb Waiter Arch
@ $A77A label=GraphicLayout_DumbWaiterArch
D $A77A The green arch in front of the dumb waiter (#R$8DB5).
N $A77A #UDGTABLE { #LAYOUT$7A,$A7(layout-a77a) } UDGTABLE#
  $A77A,$02 Set the graphic set to #GRAPHICSET(#PEEK(#PC+$01)).
  $A77C,$02 Set the current attribute to
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))).
  $A77E,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A77D)).
  $A780,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A77D)).
  $A782,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A77D)).
  $A784,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A77D)).
  $A786,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A77D)).
  $A788,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A77D)).
  $A78A,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A77D)).
  $A78C,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A77D)).
  $A78E,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A77D)).
  $A790,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A77D)).
  $A792,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A77D)).
  $A794,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A77D)).
  $A796,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A77D)).
  $A798,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A77D)).
  $A79A,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A77D)).
  $A79C,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A77D)).
  $A79E,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A77D)).
  $A7A0,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A77D)).
  $A7A2,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A77D)).
  $A7A4,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A77D)).
  $A7A6,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A77D)).
  $A7A8,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A77D)).
  $A7AA,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A77D)).
  $A7AC,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A77D)).
  $A7AE,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A77D)).
  $A7B0,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A77D)).
  $A7B2,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A77D)).
  $A7B4,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A77D)).
  $A7B6,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A77D)).
  $A7B8,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A77D)).
  $A7BA,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A77D)).
  $A7BC,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $A7BF,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A77D)).
  $A7C1,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A77D)).
  $A7C3,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A77D)).
  $A7C5,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A77D)).
  $A7C7,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A77D)).
  $A7C9,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A77D)).
  $A7CB,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A77D)).
  $A7CD,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A77D)).
  $A7CF,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A77D)).
  $A7D1,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A77D)).
  $A7D3,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A77D)).
  $A7D5,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A77D)).
  $A7D7,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A77D)).
  $A7D9,$01 Load the stored coordinates and return.

b $A7DA Graphic Layout: Dumb Waiter
@ $A7DA label=GraphicLayout_DumbWaiter
D $A7DA The dumb waiter (#R$8D7D).
N $A7DA #UDGTABLE { #LAYOUT$DA,$A7(layout-a7da) } UDGTABLE#
  $A7DA,$02 Set the graphic set to #GRAPHICSET(#PEEK(#PC+$01)).
  $A7DC,$02 Set the current attribute to
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))).
  $A7DE,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A7DD)).
  $A7E0,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A7DD)).
  $A7E2,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A7DD)).
  $A7E4,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A7DD)).
  $A7E6,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A7DD)).
  $A7E8,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A7DD)).
  $A7EA,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $A7ED,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A7DD)).
  $A7EF,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A7DD)).
  $A7F1,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A7DD)).
  $A7F3,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A7DD)).
  $A7F5,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A7DD)).
  $A7F7,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A7DD)).
  $A7F9,$01 Load the stored coordinates and return.

b $A7FA Graphic Layout: Lever Open Facing Right
@ $A7FA label=GraphicLayout_LeverOpenRight
D $A7FA The trap door's lever while the trap door is open (#R$EDF8).
N $A7FA #UDGTABLE { #LAYOUT$FA,$A7(layout-a7fa) } UDGTABLE#
  $A7FA,$02 Set the graphic set to #GRAPHICSET(#PEEK(#PC+$01)).
  $A7FC,$02 Set the current attribute to
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))).
  $A7FE,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A7FD)).
  $A800,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A7FD)).
  $A802,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A7FD)).
  $A804,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A7FD)).
  $A806,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A7FD)).
  $A808,$01 Load the stored coordinates and return.

b $A809 Graphic Layout: Lever Closed Facing Right
@ $A809 label=GraphicLayout_LeverClosedRight
D $A809 The trap door's lever while the trap door is closed (#R$EDDB).
N $A809 #UDGTABLE { #LAYOUT$09,$A8(layout-a809) } UDGTABLE#
  $A809,$02 Set the graphic set to #GRAPHICSET(#PEEK(#PC+$01)).
  $A80B,$02 Set the current attribute to
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))).
  $A80D,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A80C)).
  $A80F,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A80C)).
  $A811,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A80C)).
  $A813,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A80C)).
  $A815,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A80C)).
  $A817,$01 Load the stored coordinates and return.

b $A818 Graphic Layout: Lever Open Facing Left
@ $A818 label=GraphicLayout_LeverOpenLeft
D $A818 The lever for the dumb waiter (#R$F1DF) or the weight (#R$B00E), after
. Berk has pulled it.
N $A818 #UDGTABLE { #LAYOUT$18,$A8(layout-a818) } UDGTABLE#
  $A818,$02 Set the graphic set to #GRAPHICSET(#PEEK(#PC+$01)).
  $A81A,$02 Set the current attribute to
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))).
  $A81C,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A81B)).
  $A81E,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A81B)).
  $A820,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A81B)).
  $A822,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A81B)).
  $A824,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A81B)).
  $A826,$01 Load the stored coordinates and return.

b $A827 Graphic Layout: Lever Closed Facing Left
@ $A827 label=GraphicLayout_LeverClosedLeft
D $A827 The lever for the dumb waiter (#R$ADDE) or the weight (#R$B013), when it
. isn't being pulled.
N $A827 #UDGTABLE { #LAYOUT$27,$A8(layout-a827) } UDGTABLE#
  $A827,$02 Set the graphic set to #GRAPHICSET(#PEEK(#PC+$01)).
  $A829,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $A82C,$02 Set the current attribute to
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))).
  $A82E,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A82D)).
  $A830,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A82D)).
  $A832,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A82D)).
  $A834,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A82D)).
  $A836,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A82D)).
  $A838,$01 Load the stored coordinates and return.

b $A839 Graphic Layout: Blue Staircase
@ $A839 label=GraphicLayout_BlueStaircase
D $A839 A blue staircase, which can be seen through the ways out. The first of
. these is at #R$8B69.
N $A839 #UDGTABLE { #LAYOUT$39,$A8(layout-a839) } UDGTABLE#
  $A839,$02 Set the graphic set to #GRAPHICSET(#PEEK(#PC+$01)).
  $A83B,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A83E,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A841,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A844,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A847,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A84A,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A84D,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A850,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A853,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A856,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A859,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A85C,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A85F,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A862,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A865,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A868,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A86B,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A86E,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A871,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A874,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A877,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A87A,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A87D,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A880,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A883,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A886,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A889,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A88C,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A88F,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A892,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A895,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A898,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A89B,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A89E,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A8A1,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A8A4,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A8A7,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A8AA,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A8AD,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A8B0,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A8B3,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A8B6,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A8B9,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A8BC,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A8BF,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A8C2,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A8C5,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A8C8,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A8CB,$01 Load the stored coordinates and return.

b $A8CC Graphic Layout: Rough Wall Facing Left
@ $A8CC label=GraphicLayout_RoughWallFacingLeft
D $A8CC The rough end of a wall on the upper level, in the trap door's room
. (#R$8CF1) and the Weight room (#R$8E09).
N $A8CC #UDGTABLE { #LAYOUT$CC,$A8(layout-a8cc) } UDGTABLE#
  $A8CC,$02 Set the graphic set to #GRAPHICSET(#PEEK(#PC+$01)).
  $A8CE,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A8D1,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A8D4,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A8D7,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A8DA,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A8DD,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A8E0,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A8E3,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A8E6,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A8E9,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A8EC,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A8EF,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A8F2,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A8F5,$01 Load the stored coordinates and return.

b $A8F6 Graphic Layout: Rough Wall Facing Right
@ $A8F6 label=GraphicLayout_RoughWallFacingRight
D $A8F6 The rough end of a wall on the upper level, in the Kitchen (#R$8D45).
N $A8F6 #UDGTABLE { #LAYOUT$F6,$A8(layout-a8f6) } UDGTABLE#
  $A8F6,$02 Set the graphic set to #GRAPHICSET(#PEEK(#PC+$01)).
  $A8F8,$02 Set the current attribute to
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))).
  $A8FA,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A8F9)).
  $A8FC,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A8F9)).
  $A8FE,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A8F9)).
  $A900,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A8F9)).
  $A902,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A8F9)).
  $A904,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A8F9)).
  $A906,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A8F9)).
  $A908,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A8F9)).
  $A90A,$01 Load the stored coordinates and return.

b $A90B Graphic Layout: Dumb Waiter Shaft
@ $A90B label=GraphicLayout_DumbWaiterShaft
D $A90B The dark shaft behind the dumb waiter (#R$8D99). This is all black, to
. cover whatever is behind it.
N $A90B #UDGTABLE { #LAYOUT$0B,$A9(layout-a90b) } UDGTABLE#
  $A90B,$02 Start a loop of count #N(#PEEK(#PC+$01)).
  $A90D,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A910,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A913,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A916,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A919,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A91C,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A91F,$01 End the current loop.
  $A920,$01 Load the stored coordinates and return.

b $A921 Graphic Layout: Swamp Bottom
@ $A921 label=GraphicLayout_SwampBottom
D $A921 The red strip along the bottom of the Swamp (#R$91F9).
  $A921,$02 Set the current attribute to
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))).
  $A923,$02 Start a loop of count #N(#PEEK(#PC+$01)).
  $A925,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A922)).
  $A927,$01 End the current loop.
  $A928,$01 Load the stored coordinates and return.

b $A929 Graphic Layout: Swamp Dripping Water
@ $A929 label=GraphicLayout_SwampDrippingWater
D $A929 The water which drips down at the back of the Swamp (#R$8BCB).
N $A929 #UDGTABLE { #LAYOUT$29,$A9(layout-a929) } UDGTABLE#
  $A929,$02 Set the graphic set to #GRAPHICSET(#PEEK(#PC+$01)).
  $A92B,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $A92E,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $A931,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $A934,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $A937,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $A93A,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically, and store as the base coordinates.
  $A93D,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $A940,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $A943,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $A946,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $A949,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $A94C,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $A94F,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $A952,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $A955,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $A958,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $A95B,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $A95E,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $A961,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $A964,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $A967,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $A96A,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $A96D,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $A970,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $A973,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $A976,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $A979,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $A97C,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $A97F,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $A982,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $A985,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $A988,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $A98B,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $A98E,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $A991,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $A994,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $A997,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $A99A,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $A99D,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $A9A0,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $A9A3,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $A9A6,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $A9A9,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $A9AC,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $A9AF,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $A9B2,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $A9B5,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $A9B8,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $A9BB,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $A9BE,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $A9C1,$01 Load the stored coordinates and return.
N $A9C2 A strip of water across the back of the Swamp.
N $A9C2 #UDGTABLE { #LAYOUT$C2,$A9,$00,$05(layout-a9c2) } UDGTABLE#
@ $A9C2 label=GraphicLayout_SwampDrippingWater_Strip
  $A9C2,$02 Set the current attribute to
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))).
  $A9C4,$02 Start a loop of count #N(#PEEK(#PC+$01)).
  $A9C6,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($A9C3)).
  $A9C8,$01 End the current loop.
  $A9C9,$01 Load the stored coordinates and return.
N $A9CA Drip #N($01), from the shortest to the longest.
N $A9CA #UDGTABLE { #LAYOUT$CA,$A9,$00,$05(layout-a9ca) } UDGTABLE#
@ $A9CA label=GraphicLayout_SwampDrippingWater_Drip_First
  $A9CA,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A9CD,$01 Load the stored coordinates and return.
N $A9CE Drip #N($02), from the shortest to the longest.
N $A9CE #UDGTABLE { #LAYOUT$CE,$A9,$00,$05(layout-a9ce) } UDGTABLE#
@ $A9CE label=GraphicLayout_SwampDrippingWater_Drip_Second
  $A9CE,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A9D1,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A9D4,$01 Load the stored coordinates and return.
N $A9D5 Drip #N($03), from the shortest to the longest.
N $A9D5 #UDGTABLE { #LAYOUT$D5,$A9,$00,$05(layout-a9d5) } UDGTABLE#
@ $A9D5 label=GraphicLayout_SwampDrippingWater_Drip_Third
  $A9D5,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A9D8,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A9DB,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A9DE,$01 Load the stored coordinates and return.
N $A9DF Drip #N($04), from the shortest to the longest.
N $A9DF #UDGTABLE { #LAYOUT$DF,$A9,$00,$05(layout-a9df) } UDGTABLE#
@ $A9DF label=GraphicLayout_SwampDrippingWater_Drip_Fourth
  $A9DF,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A9E2,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A9E5,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A9E8,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A9EB,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A9EE,$01 Load the stored coordinates and return.
N $A9EF Drip #N($05), from the shortest to the longest.
N $A9EF #UDGTABLE { #LAYOUT$EF,$A9,$00,$05(layout-a9ef) } UDGTABLE#
@ $A9EF label=GraphicLayout_SwampDrippingWater_Drip_Fifth
  $A9EF,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A9F2,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A9F5,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A9F8,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A9FB,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $A9FE,$01 Load the stored coordinates and return.
N $A9FF Drip #N($06), from the shortest to the longest.
N $A9FF #UDGTABLE { #LAYOUT$FF,$A9,$00,$05(layout-a9ff) } UDGTABLE#
@ $A9FF label=GraphicLayout_SwampDrippingWater_Drip_Sixth
  $A9FF,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $AA02,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $AA05,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $AA08,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $AA0B,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $AA0E,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $AA11,$01 Load the stored coordinates and return.
N $AA12 Drip #N($07), from the shortest to the longest.
N $AA12 #UDGTABLE { #LAYOUT$12,$AA,$00,$05(layout-aa12) } UDGTABLE#
@ $AA12 label=GraphicLayout_SwampDrippingWater_Drip_Seventh
  $AA12,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $AA15,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $AA18,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $AA1B,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $AA1E,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $AA21,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $AA24,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $AA27,$01 Load the stored coordinates and return.

b $AA28 Graphic Layout: Swamp Surface
@ $AA28 label=GraphicLayout_SwampSurface
D $AA28 The marks on the surface of the Swamp. They're picked at random, so that
. it looks like it's moving. There is a row of them at each depth (#R$91B3).
N $AA28 #UDGTABLE {
. #PUSHS
. #FOR$00,$E0,$20||$n|
. #POKES$EAE2,$n;$EAE3,$n
. #LAYOUT$28,$AA(*swamp-$n)
. ||
. #POPS
. #FRAMES(swamp-0,16;swamp-32;swamp-64;swamp-96;swamp-128;swamp-160;swamp-192;
. swamp-224)({ScreenshotImagePath}/swamp-surface)
. } UDGTABLE#
  $AA28,$02 Set the graphic set to #GRAPHICSET(#PEEK(#PC+$01)).
  $AA2A,$02 Jump into the following layout data at a random
. 3-byte entry (maximum index #N(#PEEK(#PC+$01))). Drawing then
. carries on through every later tile to the #N$FF.
  $AA2C,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $AA2F,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $AA32,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $AA35,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $AA38,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $AA3B,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $AA3E,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $AA41,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $AA44,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $AA47,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $AA4A,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $AA4D,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $AA50,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $AA53,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $AA56,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $AA59,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $AA5C,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $AA5F,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $AA62,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $AA65,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $AA68,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $AA6B,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $AA6E,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $AA71,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $AA74,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $AA77,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $AA7A,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $AA7D,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $AA80,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $AA83,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $AA86,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $AA89,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $AA8C,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $AA8F,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $AA92,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $AA95,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $AA98,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $AA9B,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $AA9E,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $AAA1,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $AAA4,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $AAA7,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $AAAA,$01 Load the stored coordinates and return.

c $AAAB Game Restart
@ $AAAB label=GameRestart
D $AAAB Re-enters the main loop after a completed game cycle: refreshes the high
. score, re-initialises entity data, then joins #R$AAB3 at #R$AAC2.
  $AAAB,$03 Call #R$F6A6 to update the high-score display.
  $AAAE,$03 Call #R$AB31 to initialise entity data.
  $AAB1,$02 Jump to #R$AAC2 to re-enter the main loop.

c $AAB3 Game Start
@ $AAB3 label=GameStart
D $AAB3 Relocates the menu-music code, shows the main menu, sets up a new game,
. then enters the main loop.
E $AAB3 View the equivalent code in;
. #LIST
. { #FLUNKY$882B }
. LIST#
  $AAB3,$01 Disable interrupts.
  $AAB4,$0B Copy the menu music code from #R$6F04 to #R$FC6C (#N$0393 bytes).
  $AABF,$03 Call #R$FC6C to play the menu music and wait for a key.
N $AAC2 Seed the random numbers from #SKOOLKID$5C78(FRAMES), so that they depend
. on how long the player took, then show the menu and start a game.
@ $AAC2 label=GameStart_MainLoopEntry
  $AAC2,$06 Copy #SKOOLKID$5C78(FRAMES) to the random number seed (#R$EAE2).
  $AAC8,$03 Call #R$F3EF to display and handle the main menu.
  $AACB,$03 Call #R$AF3C to initialise a new game.
N $AACE Everything from here to the end of the loop happens once per frame.
@ $AACE label=GameStart_FrameLoop
  $AACE,$03 Call #R$F603 to read the controls into #R$F5F8.
  $AAD1,$03 Call #R$F1F3 to update the camera follow.
N $AAD4 Update the current task and Berk.
  $AAD4,$03 Call #R$AB95 to update the current task.
  $AAD7,$03 Call #R$B41A to update Berk.
N $AADA Update the creatures and the other things which move by themselves.
  $AADA,$03 Call #R$BECD to update the pan and the bird.
  $AADD,$03 Call #R$C378 to update the slimies, the cauldron and the mobile
. flamer.
  $AAE0,$03 Call #R$CAA7 to update the plants and the crusher.
  $AAE3,$03 Call #R$BC12 to update the ghost.
  $AAE6,$03 Call #R$CF37 to update the worms and Drutt.
N $AAE9 Update the dumb waiter, the weight, anything which is falling and the
. dialogue.
  $AAE9,$03 Call #R$ADA1 to update the dumb waiter.
  $AAEC,$03 Call #R$B034 to update the weight.
  $AAEF,$03 Call #R$B258 to drop anything which is falling.
  $AAF2,$03 Call #R$B1A9 to raise anything which has been thrown into the air.
  $AAF5,$03 Call #R$B21E to slide entities into the trap door.
  $AAF8,$03 Call #R$D7D3 to update what Boney is saying.
  $AAFB,$03 Call #R$AF7F to check whether everything has been tidied up.
N $AAFE Draw the frame, then play any sound which is waiting.
  $AAFE,$03 Call #R$EA44 to clear the display buffer.
  $AB01,$03 Call #R$E6DB to populate the display buffer for visible entities.
  $AB04,$03 Call #R$E991 to blit the display buffer to the screen.
  $AB07,$03 Call #R$F9AF to play it.
N $AB0A Swap the display buffers, so that the next frame is drawn in the other
. one.
  $AB0A,$06 Point #REGhl at #R$63A0 and #REGde at #R$6B20.
  $AB10,$03 Fetch the display buffer select flag (#R$72EA).
  $AB13,$02,b$01 Flip bit #N$00.
  $AB15,$03 Write it back to *#R$72EA.
  $AB18,$03 Use the second buffer if the flag is now set.
N $AB1B Remember which buffer to use, then carry on until Berk is gone.
@ $AB1B label=GameStart_StoreBufferPointer
  $AB1B,$03 Store the active display-buffer pointer at #R$72F5.
  $AB1E,$07 Jump to #R$AACE for the next frame if Berk is still in the game (his
. type at #R$909B is non-zero).
N $AB25 Berk is gone, so tell the player, show the rating and start again.
  $AB25,$03 Call #R$DFB5 to print the death message.
  $AB28,$03 Call #R$E991 to blit the display buffer to the screen.
  $AB2B,$03 Call #R$DE19 to print the player's rating.
  $AB2E,$03 Jump to #R$AAAB to restart the game.

c $AB31 Initialise Entity Data
@ $AB31 label=Initialise_Entity_Data
D $AB31 Puts everything back to how it was at the start of the game, from the
. copy made by #R$AFA9.
E $AB31 View the equivalent code in;
. #LIST
. { #FLUNKY$8916 }
. LIST#
N $AB31 Restore the entities.
  $AB31,$0C Copy the saved entities from #R$FA0E back to #R$8EE9, using the
. length at #R$72A3.
N $AB3D Send the dumb waiter to the bottom, and get ready to close the trap
. door.
  $AB3D,$04 Point #REGix at the dumb-waiter entity (#R$8D7D).
  $AB41,$08 Put the top of the dumb waiter at #N$1D and the bottom at #N$23.
  $AB49,$07 Point #REGhl at the closed trap door types (#R$EDC9), and #REGix at
. the first of the trap door's parts (#R$8E87).
  $AB50,$05 There are #N$06 parts to change, and each record is
. #N($000E,$04,$04) bytes long.
N $AB55 Set each part of the trap door to its closed type.
@ $AB55 label=Initialise_Entity_Data_ApplyType
  $AB55,$05 Copy the next closed type to this part.
  $AB5A,$02 Move on to the next part.
  $AB5C,$02 Jump to #R$AB55 until all of the parts are closed.
N $AB5E Show the trap door's lever as closed, then restore the game state.
  $AB5E,$06 Point the lever's layout (#R$9177) at #R$A809.
  $AB64,$0C Copy the saved game state, which follows the saved entities, back to
. #R$72AE.
  $AB70,$01 Return.

b $AB71 Data: Creature Choices
@ $AB71 label=Data_CreatureChoices
D $AB71 The creatures which #R$AB95 can pick from at random. #N$00 means no
. creature, #N($02), #N($03) and #N$04 are the creatures for those tasks, and
. #N$40 marks the end of the table. #R$ACE4 sets bit #N$07 of each one as it is
. used.
  $AB71,$05

c $AB76 Make Plant Pots Movable
@ $AB76 label=Make_PlantPotsMovable
D $AB76 Empties the three plant pots and lets Berk push them and pick them up,
. so that they can be tidied away in the final task.
  $AB76,$07 Point #REGix at the first plant pot (#R$8F75). Each record is
. #N($000E,$04,$04) bytes long.
  $AB7D,$05 Point #REGhl at the empty plant pot (#R$A082), for #N$03 pots.
N $AB82 Change each pot in turn.
@ $AB82 label=Make_PlantPotsMovable_Loop
  $AB82,$04 Change it to a movable plant pot (type #N$12).
  $AB86,$04 Let Berk push it and pick it up (bits #N$03 and #N$04 of flags byte
. 1).
  $AB8A,$06 Show it as an empty pot.
  $AB90,$02 Move on to the next pot.
  $AB92,$02 Jump to #R$AB82 until all of the pots are done.
  $AB94,$01 Return.

c $AB95 Update Task
@ $AB95 label=Update_Task
D $AB95 Chooses which creature comes out next, starts the next task, and runs
. the task timer.
N $AB95 Only choose a creature when there isn't one already, and the trap door
. is closed.
  $AB95,$06 Jump to #R$ABC0 if there's already a creature (#R$72AF).
  $AB9B,$07 Jump to #R$ABC0 if the trap door is open (bit #N$01 of #R$72B3).
  $ABA2,$06 Jump to #R$ABAB if the first task has started (#R$72C8).
  $ABA8,$03 The first task always uses creature #N($01), so jump to #R$ABBD.
N $ABAB The final task has no creature of its own, and there is nothing to
. choose between tasks. Otherwise pick one of the creatures which hasn't been
. used.
@ $ABAB label=Update_Task_ChooseCreature
  $ABAB,$07 Jump to #R$ABBD if this is the final task (#N$05).
  $ABB2,$03 Jump to #R$ABC0 if there is no task at the moment.
  $ABB5,$08 Call #R$ACE4 to pick one of the #N$04 choices at #R$AB71.
N $ABBD Remember the choice.
@ $ABBD label=Update_Task_SetCreature
  $ABBD,$03 Set the active creature (#R$72AF).
N $ABC0 There is a short wait between tasks. Nothing below happens until it is
. over.
@ $ABC0 label=Update_Task_Wait
  $ABC0,$04 Fetch what is left of the wait from #R$72F2.
N $ABC4 See #POKE(no_game_tick_delay,No Game Tick Delay).
  $ABC4,$03 Jump to #R$ABC9 if the wait is over.
  $ABC7,$01 Take one off the wait.
  $ABC8,$01 Return.
N $ABC9 The wait is over. If there is no task, start one or finish the game.
@ $ABC9 label=Update_Task_TestForTask
  $ABC9,$06 Jump to #R$AC48 to run the timer if there's a task (#R$72AE).
  $ABCF,$07 Jump to #R$AC29 if the safe has been broken open (bit #N$00 of
. #R$72B4), as the game is over.
  $ABD6,$03 Point #REGhl at the task selection table (#R$72C9).
  $ABD9,$06 Jump to #R$ABE5 if the first task has started (#R$72C8).
  $ABDF,$06 Note that it has now. The first task is always #N($01), so jump to
. #R$AC15 with that in #REGa.
N $ABE5 After the first task, start from a random entry in the table.
@ $ABE5 label=Update_Task_RandomTask
  $ABE5,$09 Call #R$EAE5 to pick a random number from #N$00 to #N($03), and move
. that far through the table.
  $ABEE,$02 There are #N$04 tasks to try.
N $ABF0 Look for a task which hasn't been used, going back to the start of the
. table after the last one.
@ $ABF0 label=Update_Task_FindTask
  $ABF0,$04 Jump to #R$AC14 to take it if this task is unused (bit #N$07 reset).
  $ABF4,$01 Move on to the next task.
  $ABF5,$04 Jump to #R$ABFC if this isn't the end of the table (bit #N$06).
  $ABF9,$03 Go back to the first task (#R$72C9).
N $ABFC All four tasks have to be completed as Super Berk to reach the final
. task. Anything less ends the game.
@ $ABFC label=Update_Task_NextTask
  $ABFC,$03 Jump to #R$ABF0 until all four tasks have been tried.
  $ABFF,$08 Jump to #R$AC29 if fewer than #N$04 tasks have been completed
. (#R$72B0), as the game is over.
  $AC07,$06 Jump to #R$AC29 if this is Learner Berk (#R$72A9), as the game is
. over.
  $AC0D,$03 Call #R$AB76 to let Berk move the plant pots.
  $AC10,$04 Jump to #R$AC17 to start the final task (#N$05).
N $AC14 This task hasn't been used, so take it.
@ $AC14 label=Update_Task_TakeTask
  $AC14,$01 Fetch the task number.
N $AC15 Make sure that the task isn't chosen again.
@ $AC15 label=Update_Task_MarkTaskUsed
  $AC15,$02 Mark the task as used (bit #N$07).
N $AC17 Start the task: tell the player what is wanted, and reset the timer and
. the bonus.
@ $AC17 label=Update_Task_StartTask
  $AC17,$03 Set the current task index (#R$72AE).
  $AC1A,$03 Call #R$DE51 to print what the Thing Upstairs wants.
  $AC1D,$03 Call #R$AD47 to reset the task timer.
  $AC20,$05 Set the bonus (#R$72DB) to #N$A0.
  $AC25,$03 Call #R$AF01 to print the score and the bonus.
  $AC28,$01 Return.
N $AC29 The game is over. Pay what is left of the bonus, with an extra #N$C8 if
. the safe was opened without being smashed.
@ $AC29 label=Update_Task_GameOver
  $AC29,$03 Call #R$AECC to pay the bonus.
  $AC2C,$03 Call #R$AD98 to pause.
  $AC2F,$07 Jump to #R$AC41 unless the safe was opened without being smashed
. (bit #N$05 of #R$72B4).
  $AC36,$05 Set the bonus (#R$72DB) to #N$C8.
  $AC3B,$03 Call #R$AF01 to print the score and the bonus.
  $AC3E,$03 Call #R$AECC to pay the bonus.
N $AC41 Show the player's rating, then go back to the start.
@ $AC41 label=Update_Task_PrintRating
  $AC41,$03 Call #R$DE19 to print the rating.
  $AC44,$01 Discard the return address, as the main loop is being left.
  $AC45,$03 Jump to #R$AAAB to restart the game.
N $AC48 A task is being played. Its timer stops while the dumb waiter is moving,
. and otherwise takes a step every #N$0F frames (#N$14 for Learner Berk).
@ $AC48 label=Update_Task_Timer
  $AC48,$05 Return if the dumb waiter is moving (#R$72CE).
  $AC4D,$08 Take one off the frames left before the timer's next step (#R$72C6),
. and return if there are any left.
  $AC55,$06 Jump to #R$AC5D with #N$00 in #REGa if this is Super Berk (#R$72A9).
  $AC5B,$02 Give Learner Berk another #N$05 frames.
N $AC5D Set the frames until the next step, then move the timer on.
@ $AC5D label=Update_Task_TimerStep
  $AC5D,$05 Set the frames until the next step (#R$72C6) to #N($0F), plus any
. extra.
  $AC62,$07 Add one to the task timer (#R$72F0).
N $AC69 See #POKE(infinite_time,Infinite Time).
  $AC69,$04 Jump to #R$ACA2 if there's any time left (the timer is less than
. #N$A0).
N $AC6D #HTML(#AUDIO0(task-fanfare.wav)(#INCLUDE(TaskFanfare)))
  $AC6D,$08 Play sound #N$0B (using #R$F8F9 and #R$F9AF).
  $AC75,$08 Jump to #R$AC41 if this was the final task (#N$05), as the game is
. over.
  $AC7D,$03 Fetch the Learner Berk mode flag (#R$72A9).
N $AC80 See #POKE(never_fired_on_task_timeout,Never Fired On Task Timeout).
  $AC80,$04 Jump to #R$AC41 if this is Super Berk, as he doesn't get another
. chance.
  $AC84,$04 End the task by clearing #R$72AE.
  $AC88,$07 Jump to #R$AC93 if creature #N$01 isn't active (#R$72AF).
  $AC8F,$04 Clear the active creature.
N $AC93 Learner Berk only loses the task, so tell him that he was too late and
. wait before starting the next one.
@ $AC93 label=Update_Task_TooLate
  $AC93,$03 Call #R$DDA3 to print the "too late" message.
  $AC96,$03 Call #R$AD47 to reset the task timer.
  $AC99,$03 Call #R$AECC to pay what is left of the bonus.
  $AC9C,$05 Wait for #N$46 frames before the next task (#R$72F2).
  $ACA1,$01 Return.
N $ACA2 The timer is a bar across the bottom of the screen. Its colour changes
. as the time runs out, and it flashes at the end.
@ $ACA2 label=Update_Task_BarColour
  $ACA2,$07 Jump to #R$ACAD if the timer is less than #N$9C.
  $ACA9,$04 Jump to #R$ACB7 to use #COLOUR$C7.
N $ACAD Use a different INK for every #N$17 steps of the timer.
@ $ACAD label=Update_Task_BarInk
  $ACAD,$03 Start counting in #REGb from #N($00), with #N$17 in #REGc.
N $ACB0 Divide the timer by #N($17), which gives an INK from #INK$01 to #INK$07.
@ $ACB0 label=Update_Task_DivideLoop
  $ACB0,$04 Count how many times #N$17 can be taken from the timer.
  $ACB4,$03 Add BRIGHT to the INK, with a #INK$00 PAPER.
N $ACB7 Colour the whole bar.
@ $ACB7 label=Update_Task_ColourBar
  $ACB7,$05 The bar starts at #N$5AA4 (attribute buffer), and is #N$14
. characters wide.
N $ACBC Colour each character of the bar.
@ $ACBC label=Update_Task_ColourBarLoop
  $ACBC,$04 Write the colour, and jump to #R$ACBC until the bar is done.
  $ACC0,$05 Point #REGhl at the bar's pixels, at #N$51A4 (screen buffer). Only
. the first #N$13 characters need to be searched.
N $ACC5 Find the first character which isn't full.
@ $ACC5 label=Update_Task_FindBarEnd
  $ACC5,$05 Jump to #R$ACCD if this character isn't full (#N$FF).
  $ACCA,$03 Move right and jump to #R$ACC5 until the last character.
N $ACCD This is the end of the bar, so make it one pixel longer.
@ $ACCD label=Update_Task_ExtendBar
  $ACCD,$02 The bar is #N$06 pixels high.
N $ACCF Add the pixel to each row, then take one off the bonus if there is any
. left.
@ $ACCF label=Update_Task_ExtendBarLoop
  $ACCF,$03 Rotate another set pixel into this row of the bar.
  $ACD2,$01 Move down one row of pixels.
  $ACD3,$02 Jump to #R$ACCF until all of the rows are done.
  $ACD5,$06 Return if there is no bonus left (#R$72DB).
N $ACDB See #POKE(maximum_bonus,Maximum Bonus).
  $ACDB,$01 Take one off the bonus.
  $ACDC,$03 Write the new bonus back to *#R$72DB.
  $ACDF,$03 Jump to #R$AF1E to reprint the bonus.

g $ACE2 Pointer: Random Table Base
@ $ACE2 label=Pointer_RandomTableBase
D $ACE2 Start of the table which #R$ACE4 is picking from.
W $ACE2,$02

c $ACE4 Pick Random Table Entry
@ $ACE4 label=Pick_RandomTableEntry
D $ACE4 Picks a random entry which hasn't been used from a table, and marks it
. as used. When they have all been used, they are all made available again.
R $ACE4 HL Address of the table
R $ACE4 A Number of entries in the table
R $ACE4 O:A The entry which was picked
  $ACE4,$06 Store the address of the table at #R$ACE2 and the number of entries
. at #R$AD02(#N$AD03).
N $ACEA Start from a random entry.
@ $ACEA label=Pick_RandomTableEntry_Start
  $ACEA,$01 Stash #REGaf on the stack.
  $ACEB,$07 Call #R$EAE5 to pick a random number, and move that many entries
. through the table.
  $ACF2,$01 Restore #REGaf from the stack.
N $ACF3 Look for an entry which hasn't been used, going back to the start of the
. table after the last one.
@ $ACF3 label=Pick_RandomTableEntry_Find
  $ACF3,$04 Jump to #R$AD13 to take it if this entry is unused (bit #N$07
. reset).
  $ACF7,$01 Move on to the next entry.
  $ACF8,$04 Jump to #R$ACFF if this isn't the end of the table (bit #N$06).
  $ACFC,$03 Go back to the start of the table (#R$ACE2).
N $ACFF Count down the entries which are left to try.
@ $ACFF label=Pick_RandomTableEntry_Next
  $ACFF,$03 Jump to #R$ACF3 until every entry has been tried.
N $AD02 Every entry has been used, so make them all available again. The number
. of entries here is written by the code at #R$ACE4.
  $AD02,$02 Set a counter for the number of entries in the table.
  $AD04,$04 Point #REGhl at the start of the table (#R$ACE2), and stash it on
. the stack.
N $AD08 Mark the entry as unused.
@ $AD08 label=Pick_RandomTableEntry_Reset
  $AD08,$02 Reset the "used" flag (bit #N$07).
  $AD0A,$03 Move on to the next entry, and jump to #R$AD08 while there are any
. to reset.
  $AD0D,$01 Restore the start of the table from the stack.
  $AD0E,$03 Fetch the number of entries from #R$AD02(#N$AD03).
  $AD11,$02 Jump to #R$ACEA to try again.
N $AD13 This entry hasn't been used, so take it.
@ $AD13 label=Pick_RandomTableEntry_Take
  $AD13,$01 Fetch the entry for the return value.
  $AD14,$02 Mark it as used (bit #N$07).
  $AD16,$01 Return.

b $AD17 Graphics: Menu Glyphs
@ $AD17 label=Graphics_MenuGlyphs
D $AD17 The glyphs used in the panel at the bottom of the screen: a blank, the
. picture beside the timer, and the two backgrounds. #R$AD47 and #R$AF56 use
. them as the character set (#R$72F9).
  $AD17,$08 #N((#PC-$AD17)/$08): #UDG(#PC)
L $AD17,$08,$06

c $AD47 Reset Task Timer
@ $AD47 label=Reset_TaskTimer
D $AD47 Resets the task timer, and draws it as an empty bar.
  $AD47,$04 Write #N$00 to the task timer (#R$72F0).
  $AD4B,$06 Use the glyphs at #R$AD17 as the character set (#R$72F9).
  $AD51,$03 Call #R$AD6F to print the picture beside the bar.
N $AD54 The text stream printed by the call above. #R$AD6F pops its return
. address to find it.
B $AD54,$01 Attribute-file address low byte (#N$A1).
B $AD55,$01 Attribute-file address high byte (#N$5A).
B $AD56,$01 Text attribute (#COLOUR(#PEEK(#PC))).
B $AD57,$03 Glyphs #N$01 to #N$03 from #R$AD17:
. #UDGARRAY$03,$70($AD1F-$AD2F-$08)(status-glyphs).
B $AD5A,$01 Terminator.
N $AD5B The text printer comes back here.
  $AD5B,$05 Set the text attribute (#R$7307) to #COLOUR$02.
  $AD60,$08 Print glyph #N$00 in #N$14 characters from #N$5AA4 (attribute
. buffer).
N $AD68 Clear each character of the bar.
@ $AD68 label=Reset_TaskTimer_Loop
  $AD68,$03 Call #R$EB67 to print the glyph.
  $AD6B,$03 Move right and jump to #R$AD68 until the bar is empty.
  $AD6E,$01 Return.

c $AD6F Print Menu Strings
@ $AD6F label=Print_Menu_Strings
D $AD6F Prints the text which follows the call to this routine. It starts with
. an attribute buffer address and an attribute, and #CHR$26 is followed by
. another address and attribute. #CHR$5D ends the text, and the code after it is
. then run. The text uses the character set at #R$72F9.
E $AD6F Continue on to #R$AD98.
N $AD6F The return address is the address of the text.
  $AD6F,$01 Fetch the address of the text from the stack.
N $AD70 Fetch where to print, and in which colour.
@ $AD70 label=Print_Menu_Strings_Position
  $AD70,$06 Fetch the attribute buffer address into #REGhl.
  $AD76,$05 Set the text attribute (#R$7307) from the next byte.
  $AD7B,$02 Character codes are a single byte, so clear #REGd.
N $AD7D Print each character until one of the control characters is found.
@ $AD7D label=Print_Menu_Strings_FetchGlyph
  $AD7D,$02 Fetch the next character and move past it.
  $AD7F,$04 Jump to #R$AD70 for a new position if it's #CHR$26.
  $AD83,$04 Jump to #R$AD89 to print it if it isn't #CHR$5D.
  $AD87,$01 Stash the address after the text on the stack, to use as the return
. address.
  $AD88,$01 Return.
N $AD89 This is an ordinary character.
@ $AD89 label=Print_Menu_Strings_PrintGlyph
  $AD89,$04 Call #R$EB67 to print it.
  $AD8D,$01 Move right one character.
  $AD8E,$02 Jump to #R$AD7D for the next one.
N $AD90 Unused code, which would continue on to #R$AD98. Nothing jumps here,
. and the jump above always goes back.
  $AD90,$03 Call #R$EA3C to clear both display buffers.
  $AD93,$05 Call #R$EA52 to fill the attribute buffer with #COLOUR$12.

c $AD98 Pause
@ $AD98 label=Pause
D $AD98 Waits for about half a second.
  $AD98,$03 Start from #N($0000,$04,$04), which gives #N$10000 passes of the
. loop.
N $AD9B Count down without doing anything else.
@ $AD9B label=Pause_Loop
  $AD9B,$05 Jump to #R$AD9B until the count is back to zero.
  $ADA0,$01 Return.

c $ADA1 Update Dumb Waiter
@ $ADA1 label=Update_DumbWaiter
D $ADA1 Moves the dumb waiter once Berk has pulled its lever. It goes up for
. #N$0D frames, whatever is on it is checked against the current task, and then
. it comes back down.
  $ADA1,$05 Return if the dumb waiter isn't moving (#R$72CE).
  $ADA6,$04 Point #REGix at the dumb-waiter entity (#R$8D7D).
  $ADAA,$04 Jump to #R$ADEC if it isn't back at the bottom (step #N$1C).
N $ADAE The trip is over. Anything left on the dumb waiter was not wanted.
  $ADAE,$04 Write #N$00 to the dumb waiter's step (#R$72CE).
  $ADB2,$04 Point #REGix at the last entity put on the dumb waiter (#R$8D89).
  $ADB6,$07 Jump to #R$ADDE if its type is less than #N($14), as Berk can lift
. it off.
  $ADBD,$06 Jump to #R$ADDE if it's no longer on the dumb waiter (bit #N$06 of
. flags byte 1).
N $ADC3 Berk can't pick up the larger entities, so this one has to be put back
. on the floor.
  $ADC3,$04 Mark it as being off the dumb waiter.
  $ADC7,$12 Move it two steps closer and two characters down.
  $ADD9,$05 Note that the dumb waiter is empty (bit #N$03 of #R$72B3).
N $ADDE Put the lever back, so that Berk can pull it again.
@ $ADDE label=Update_DumbWaiter_ResetLever
  $ADDE,$0D Point the lever's layout (at #R$8D8B) at the closed lever (#R$A827).
  $ADEB,$01 Return.
N $ADEC Count the steps of the trip. The dumb waiter is at the top on step
. #N$0F.
@ $ADEC label=Update_DumbWaiter_Step
  $ADEC,$04 Add one to the dumb waiter's step (#R$72CE).
  $ADF0,$05 Jump to #R$AE2A if it's at the top (step #N$0F).
  $ADF5,$01 Stash the result of that test on the stack.
N $ADF6 #HTML(#AUDIO0(timed-event.wav)(#INCLUDE(TimedEvent)))
  $ADF6,$05 Call #R$F8F9 to choose sound #N$0C.
  $ADFB,$01 Restore the result from the stack.
  $ADFC,$02 Jump to #R$AE14 to bring it down if it has already been to the top.
N $ADFE The dumb waiter is on its way up, and takes its load with it.
  $ADFE,$06 Move the dumb waiter up one character.
  $AE04,$09 Return unless there is something on it (bit #N$06 of flags byte 1 of
. the entity at #R$8D89).
  $AE0D,$06 Move that up one character too.
  $AE13,$01 Return.
N $AE14 The dumb waiter is on its way down, with anything which wasn't wanted.
@ $AE14 label=Update_DumbWaiter_Down
  $AE14,$06 Move the dumb waiter down one character.
  $AE1A,$09 Return unless there is something on it (bit #N$06 of flags byte 1 of
. the entity at #R$8D89).
  $AE23,$06 Move that down one character too.
  $AE29,$01 Return.
N $AE2A The dumb waiter is at the top. In the final task it should be empty: if
. everything has been tidied up, Berk's wages are sent down in the safe.
@ $AE2A label=Update_DumbWaiter_AtTop
  $AE2A,$05 Return if there is no task (#R$72AE).
  $AE2F,$04 Jump to #R$AE54 if this isn't the final task (#N$05).
  $AE33,$06 Return if the safe has already been sent down (bit #N$06 of
. #R$72B4).
  $AE39,$04 Jump to #R$AE63 unless everything has been tidied up (bit #N$07).
  $AE3D,$05 Note that the safe has been sent down.
  $AE42,$08 Bring the safe (#R$907F) into the game as type #N$17.
  $AE4A,$08 Put it on the dumb waiter.
  $AE52,$02 Jump to #R$AE63 to print "HERE ARE YOUR WAGES".
N $AE54 In the other tasks, see what Berk has sent up.
@ $AE54 label=Update_DumbWaiter_CheckEntity
  $AE54,$09 Return unless there is something on the dumb waiter (bit #N$06 of
. flags byte 1 of the entity at #R$8D89).
  $AE5D,$06 Copy its type to #R$72C5, to choose the right message.
N $AE63 Print a message about what was sent. #R$E286 finds out from the message
. whether it was good enough, and sets how many times the bonus is paid.
@ $AE63 label=Update_DumbWaiter_PrintMessage
  $AE63,$02 Stash #REGix on the stack.
  $AE65,$03 Call #R$E25E to print the message.
  $AE68,$02 Restore #REGix from the stack.
  $AE6A,$05 Return if the task hasn't been completed (#R$72F1 is zero).
N $AE6F The task has been completed. If it was the first one, get rid of the
. three entities at #R$8F9F as well.
  $AE6F,$08 Note that the dumb waiter is empty (bit #N$03 of #R$72B3).
  $AE77,$07 Jump to #R$AE96 if this task wasn't #N$01.
  $AE7E,$04 Clear the active creature (#R$72AF).
  $AE82,$09 Point #REGiy at the first of the #N$03 entities (#R$8F9F). Each
. record is #N($000E,$04,$04) bytes long.
N $AE8B Remove each one.
@ $AE8B label=Update_DumbWaiter_RemoveLoop
  $AE8B,$07 Make the entity inactive, and take it out of any container (bit
. #N$05 of flags byte 1).
  $AE92,$04 Move on to the next one, and jump to #R$AE8B until they are all
. gone.
N $AE96 Finish the task, and pay what is left of its bonus.
@ $AE96 label=Update_DumbWaiter_TaskDone
  $AE96,$04 Remove the entity which was sent up.
  $AE9A,$03 Clear the current task (#R$72AE).
  $AE9D,$07 Add one to the number of completed tasks (#R$72B0).
  $AEA4,$03 Call #R$AECC to pay the bonus.
  $AEA7,$03 Call #R$AD47 to reset the task timer.
  $AEAA,$05 Wait for #N$50 frames before the next task (#R$72F2).
N $AEAF Each extra payment is worth #N($19), or twice that for Super Berk.
@ $AEAF label=Update_DumbWaiter_ExtraBonus
  $AEAF,$03 Start with a bonus of #N($0019,$04,$04).
  $AEB2,$06 Jump to #R$AEB9 if this is Learner Berk (#R$72A9).
  $AEB8,$01 Double the bonus.
N $AEB9 Pay it, and carry on until all of the payments have been made.
@ $AEB9 label=Update_DumbWaiter_PayExtraBonus
  $AEB9,$03 Set the bonus (#R$72DB).
  $AEBC,$03 Call #R$AF01 to print the score and the bonus.
  $AEBF,$03 Call #R$AECC to pay the bonus.
  $AEC2,$09 Take one off the number of payments (#R$72F1), and jump to #R$AEAF
. if there are any left.
  $AECB,$01 Return.

c $AECC Pay Bonus
@ $AECC label=Pay_Bonus
D $AECC Highlights the bonus, plays a fanfare, then moves the bonus (#R$72DB)
. into the score one point at a time.
  $AECC,$05 The bonus is #N$06 characters wide, and starts at #N$5AB9 (attribute
. buffer).
N $AED1 Highlight the bonus.
@ $AED1 label=Pay_Bonus_HighlightLoop
  $AED1,$05 Write #COLOUR($78), and jump to #R$AED1 until the whole bonus is
. highlighted.
N $AED6 #HTML(#AUDIO0(berk-action.wav)(#INCLUDE(BerkAction)))
  $AED6,$08 Play sound #N$02 (using #R$F8F9 and #R$F9AF).
  $AEDE,$03 Call #R$AD98 to pause.
N $AEE1 Move the bonus into the score one point at a time, until there is no
. bonus left.
@ $AEE1 label=Pay_Bonus_Loop
  $AEE1,$08 Jump to #R$AF01 if there isn't any bonus left (#R$72DB).
  $AEE9,$04 Take one off the bonus.
  $AEED,$07 Add one to the score (#R$72DD).
  $AEF4,$03 Call #R$AF01 to print the score and the bonus.
N $AEF7 #HTML(#AUDIO0(score.wav)(#INCLUDE(Score)))
  $AEF7,$08 Play sound #N$01 (using #R$F8F9 and #R$F9AF).
  $AEFF,$02 Jump to #R$AEE1 to pay the next point.

c $AF01 Print Score And Bonus
@ $AF01 label=Print_ScoreAndBonus
D $AF01 Prints the score and the bonus. Each is written into the text stream
. which follows the call to #R$AD6F, and then that stream is printed.
  $AF01,$0A Call #R$EB20 to write the score (#R$72DD) into its text at #R$AF17.
  $AF0B,$06 Use #SKOOLKID$3D00(CHARSET)-#N$0100 as the character set (#R$72F9).
  $AF11,$03 Call #R$AD6F to print the score.
N $AF14 The score text stream printed by the call above. #R$EB20 writes four
. characters at #R$AF17, and the last two zeros never change.
B $AF14,$01 Attribute-file address low byte (#N$D9).
B $AF15,$01 Attribute-file address high byte (#N$5A).
B $AF16,$01 Text attribute (#COLOUR(#PEEK(#PC))).
@ $AF17 label=Print_ScoreAndBonus_ScoreText
T $AF17,$06 "#STR(#PC,$04,$06)".
B $AF1D,$01 Terminator.
N $AF1E Printing the score carries on here. Now print the bonus in the same way.
@ $AF1E label=Print_Bonus
  $AF1E,$0A Call #R$EB20 to write the bonus (#R$72DB) into its text at #R$AF34.
  $AF28,$06 Use #SKOOLKID$3D00(CHARSET)-#N$0100 as the character set (#R$72F9).
  $AF2E,$03 Call #R$AD6F to print the bonus.
N $AF31 The bonus text stream printed by the call above. #R$EB20 writes four
. characters at #R$AF34, and the last two zeros never change.
B $AF31,$01 Attribute-file address low byte (#N$B9).
B $AF32,$01 Attribute-file address high byte (#N$5A).
B $AF33,$01 Text attribute (#COLOUR(#PEEK(#PC))).
@ $AF34 label=Print_Bonus_Text
T $AF34,$06 "#STR(#PC,$04,$06)".
B $AF3A,$01 Terminator.
N $AF3B #R$AD6F returns here, after the end of the stream.
  $AF3B,$01 Return.

c $AF3C Initialise New Game
@ $AF3C label=Initialise_New_Game
D $AF3C Saves the entities and the game state so that they can be restored
. later, clears the screen, and draws the panel at the bottom.
  $AF3C,$03 Call #R$AFA9 to save the entities and the game state.
  $AF3F,$0A Start with the first display buffer (#R$63A0), and reset the display
. buffer select flag (#R$72EA).
  $AF49,$05 Wait for #N$64 frames before the first task (#R$72F2).
  $AF4E,$03 Call #R$EA3C to clear both display buffers.
  $AF51,$05 Set the border colour to #INK$02.
N $AF56 The panel is filled with one glyph. Its shape and colour show whether
. this is Learner Berk or Super Berk.
@ $AF56 label=Initialise_New_Game_Panel
  $AF56,$06 Use the glyphs at #R$AD17 as the character set (#R$72F9).
  $AF5C,$02 Learner Berk uses glyph #N$04.
  $AF5E,$06 Jump to #R$AF68 if this is Super Berk (#R$72A9).
  $AF64,$04 Jump to #R$AF6B to use #COLOUR$7A.
N $AF68 Super Berk uses glyph #N$05 in #COLOUR$68.
@ $AF68 label=Initialise_New_Game_SuperBerk
  $AF68,$03 Choose that colour and glyph.
N $AF6B Get ready to fill the bottom four rows of the screen.
@ $AF6B label=Initialise_New_Game_WriteTextAttribute
  $AF6B,$03 Set the text attribute (#R$7307).
  $AF6E,$07 There are #N$80 characters to print, from #N$5A80 (attribute
. buffer).
N $AF75 Fill the panel.
@ $AF75 label=Initialise_New_Game_PanelLoop
  $AF75,$03 Call #R$EB67 to print the glyph.
  $AF78,$03 Move on to the next character, and jump to #R$AF75 until the panel
. is full.
  $AF7B,$03 Call #R$AF01 to print the score and the bonus.
  $AF7E,$01 Return.

c $AF7F Check Everything Is Tidy
@ $AF7F label=Check_EverythingIsTidy
D $AF7F In the final task, checks whether Berk has got rid of everything. Only
. Boney can be left, along with anything which is inside a container.
  $AF7F,$06 Return unless this is the final task (#R$72AE is #N$05).
  $AF85,$06 Return if everything has already been tidied up (bit #N$07 of
. #R$72B4).
  $AF8B,$06 Point #REGhl at the first complex entity (#R$8EE9). Each record is
. #N($000E,$04,$04) bytes long.
N $AF91 Look for anything which has been left out, up to the weight.
@ $AF91 label=Check_EverythingIsTidy_Loop
  $AF91,$05 Jump to #R$AFA3 if this is the weight (type #N$37), as nothing was
. found.
  $AF96,$04 Jump to #R$AFA0 if it's Boney (type #N$01).
  $AF9A,$04 Jump to #R$AFA0 if it's inside a container (bit #N$07).
  $AF9E,$02 Return if there is anything else here, as it still has to be tidied
. up.
N $AFA0 This one doesn't matter.
@ $AFA0 label=Check_EverythingIsTidy_Next
  $AFA0,$03 Move on to the next entity and jump to #R$AF91.
N $AFA3 Everything has gone, so the player has earned the wages.
@ $AFA3 label=Check_EverythingIsTidy_Done
  $AFA3,$05 Set "everything has been tidied up" (bit #N$07 of #R$72B4).
  $AFA8,$01 Return.

c $AFA9 Backup Entity And Game State
@ $AFA9 label=Backup_Entity_And_Game_State
D $AFA9 Saves the entities and the game state at #R$FA0E, so that #R$AB31 can
. restore them for the next game.
E $AFA9 View the equivalent code in;
. #LIST
. { #FLUNKY$88DA }
. LIST#
N $AFA9 Save the entities, from #R$8EE9 up to #R$90B7.
  $AFA9,$0C Store the length of the entities at #R$72A3.
  $AFB5,$0A Copy that many bytes from #R$8EE9 to #R$FA0E.
  $AFBF,$06 Store where the game state will be saved at #R$72A7, and stash it on
. the stack.
N $AFC5 Save the game state after the entities.
  $AFC5,$0B Store the length of the game state, from #R$72AE up to #R$72E8, at
. #R$72A5.
  $AFD0,$08 Copy that many bytes from #R$72AE to the address on the stack.
  $AFD8,$01 Return.

g $AFD9 Pointer: Entity Under Weight
@ $AFD9 label=Pointer_EntityUnderWeight
D $AFD9 Address of the entity which the weight has just hit (#R$B034).
W $AFD9,$02

g $AFDB Squashed Entity Type
@ $AFDB label=SquashedEntityType
D $AFDB Type of the entity which the weight has just hit (#R$B034).
B $AFDB,$01

c $AFDC Script Routine: (#N$1B) Raise Weight
@ $AFDC label=Script_RaiseWeight
D $AFDC Raises the weight by one character while Berk holds its lever, moving
. the lever each time. The weight is dropped when it reaches the top.
  $AFDC,$07 Jump to #R$EC2E if the weight is falling (#R$72BB), as it can't be
. raised.
N $AFE3 #HTML(#AUDIO0(timed-event.wav)(#INCLUDE(TimedEvent)))
  $AFE3,$05 Call #R$F8F9 to choose sound #N$0C.
  $AFE8,$0A Move the weight (#R$908D) up one character.
  $AFF2,$07 Jump to #R$B002 if it isn't at the top (y-extent #N$16).
N $AFF9 The weight can't go any higher. #REGix points at Berk here, so #R$B01E
. stores his y-extent as the height it fell from, and not the weight's.
  $AFF9,$03 Call #R$B01E to drop the weight.
  $AFFC,$04 Write #N$00 to the weight flags (#R$72BA).
  $B000,$02 Jump to #R$B013 to close the lever.
N $B002 Switch the lever between its two positions each time.
@ $B002 label=RaiseWeight_MoveLever
  $B002,$03 Fetch the weight flags (#R$72BA).
  $B005,$02,b$01 Flip the lever position (bit #N$00).
  $B007,$03 Write them back to *#R$72BA.
  $B00A,$04 Jump to #R$B013 if the lever position is now zero.
  $B00E,$05 Jump to #R$B016 to use the open lever (#R$A818).
N $B013 Use the closed lever.
@ $B013 label=RaiseWeight_CloseLever
  $B013,$03 Point #REGbc at the closed lever (#R$A827).
N $B016 Show the lever, then carry on with Berk's script.
@ $B016 label=RaiseWeight_SetLever
  $B016,$04 Store it as the lever's layout (#R$91AF).
  $B01A,$03 Jump to #R$EC2E to run the next script instruction.

g $B01D Weight Drop Height
@ $B01D label=WeightDropHeight
D $B01D How far down the weight was when it was dropped (#R$B01E). #R$B0F6 uses
. this to decide what happens to the safe.
B $B01D,$01

c $B01E Drop Weight
@ $B01E label=Drop_Weight
D $B01E Starts the weight falling, and puts its lever back.
R $B01E IX Address of the weight
  $B01E,$06 Store the bottom of the weight at #R$B01D.
  $B024,$04 Write #N$00 to the weight flags (#R$72BA).
  $B028,$04 Set the weight's fall speed (#R$72BB) to #N$01.
  $B02C,$07 Point the lever's layout (#R$91AF) at the closed lever (#R$A827).
  $B033,$01 Return.

c $B034 Update Weight
@ $B034 label=Update_Weight
D $B034 Moves the weight which hangs over the right-hand side of the cave. It
. drops by itself when something is under it, and squashes whatever it lands on.
N $B034 If the weight squashed something in the last frame, go back to its
. normal picture.
  $B034,$04 Point #REGix at the weight (#R$908D).
  $B038,$03 Point #REGhl at the weight flags (#R$72BA).
  $B03B,$04 Jump to #R$B049 if the picture doesn't need to be changed back (bit
. #N$01).
  $B03F,$02 Note that this has been done.
  $B041,$07 Write the normal picture (#R$9E61) to the weight's layout
. (#R$908D(#N$9097)).
  $B048,$01 Return.
N $B049 The weight falls faster each frame, as #R$72BB is both its speed and the
. number of characters to move.
@ $B049 label=Update_Weight_TestFalling
  $B049,$07 Jump to #R$B14F if the weight isn't falling (#R$72BB).
  $B050,$01 Keep the number of characters to move in #REGb.
  $B051,$04 Make it fall one character faster in the next frame.
N $B055 Move the weight down, checking for the floor each time.
@ $B055 label=Update_Weight_Fall
  $B055,$06 Move the weight down one character.
  $B05B,$07 Jump to #R$B0A3 if it hasn't reached the floor yet (y-extent #N$25).
N $B062 #HTML(#AUDIO0(thump.wav)(#INCLUDE(Thump)))
  $B062,$05 Call #R$F8F9 to choose sound #N($0E), whatever else is waiting.
  $B067,$04 Stop the weight by writing #N$00 to #R$72BB.
  $B06B,$07 Point the lever's layout (#R$91AF) at the closed lever (#R$A827).
  $B072,$03 Return unless the weight has squashed something (bit #N$02).
  $B075,$02 Note that this has been dealt with.
  $B077,$02 Change the picture back in the next frame (bit #N$01).
  $B079,$07 Jump to #R$B085 if it was creature #N$03 (type #N$20 at #R$AFDB).
  $B080,$05 Jump to #R$B08B to use the picture at #R$9E48.
N $B085 The weight is the way to get rid of creature #N$03.
@ $B085 label=Update_Weight_SquashCreature
  $B085,$03 Call #R$C60D to remove the creature.
  $B088,$03 Point #REGhl at the picture at #R$9E40.
N $B08B Show the squashed picture for one frame.
@ $B08B label=Update_Weight_SetPicture
  $B08B,$03 Write it to the weight's layout (#R$908D(#N$9097)).
N $B08E Remove everything which is left under the weight. Berk is only flung
. somewhere else.
@ $B08E label=Update_Weight_ClearUnder
  $B08E,$04 Call #R$B16E to look for an entity under the weight, and return if
. there isn't one.
  $B092,$07 Jump to #R$B09D if it isn't Berk (type #N$1F).
  $B099,$03 Call #R$EA73 to fling Berk to a random position.
  $B09C,$01 Return.
N $B09D Anything else is removed.
@ $B09D label=Update_Weight_RemoveEntity
  $B09D,$04 Remove the entity.
  $B0A1,$02 Jump to #R$B08E to look for another.
N $B0A3 The weight is still in the air. If it has already hit something, remove
. that once the weight is half way through it.
@ $B0A3 label=Update_Weight_InAir
  $B0A3,$04 Jump to #R$B0C4 if it hasn't hit anything yet (bit #N$02).
  $B0A7,$04 Point #REGiy at the entity which was hit (#R$AFD9).
  $B0AB,$0C Work out the middle of the entity, from its y-coordinate and
. y-extent.
  $B0B7,$06 Jump to #R$B0C1 if the bottom of the weight hasn't reached that.
  $B0BD,$04 Remove the entity.
N $B0C1 Carry on falling until the weight has moved far enough for this frame.
@ $B0C1 label=Update_Weight_NextCharacter
  $B0C1,$02 Jump to #R$B055 if the weight has further to fall.
  $B0C3,$01 Return.
N $B0C4 The weight hasn't hit anything yet, so see if it has now.
@ $B0C4 label=Update_Weight_TestHit
  $B0C4,$05 Call #R$B16E to look for an entity under the weight. If there isn't
. one, jump to #R$B0C1.
  $B0C9,$09 Jump to #R$B0C1 if the weight isn't resting on top of the entity.
  $B0D2,$04 Remember which entity it is (#R$AFD9).
  $B0D6,$08 Jump to #R$B0E4 if the entity is more than one character high.
  $B0DE,$04 Remove it straight away.
  $B0E2,$02 Jump to #R$B13A. #REGa holds the entity's y-coordinate here, not its
. type.
N $B0E4 See what the weight has hit. It can't squash the vat or a safe that has
. already been smashed.
@ $B0E4 label=Update_Weight_HitEntity
  $B0E4,$06 Fetch the entity's type, and store it at #R$AFDB.
  $B0EA,$04 Jump to #R$B130 if it's the vat (type #N$16).
  $B0EE,$04 Jump to #R$B130 if it's the smashed safe (type #N$18).
  $B0F2,$04 Jump to #R$B13A if it isn't the safe (type #N$17).
N $B0F6 The safe only opens cleanly if the weight fell from exactly the right
. height.
  $B0F6,$07 Jump to #R$B11E if the bottom of the weight was at #N$1C when it was
. dropped (#R$B01D).
  $B0FD,$02 Jump to #R$B130 if it was lower than that, as it did no damage.
  $B0FF,$02 It fell too far, so the safe is crushed by #N$03 characters.
N $B101 Move the weight down with the top of the safe.
@ $B101 label=Update_Weight_SmashSafe
  $B101,$06 Move the weight down one character.
  $B107,$03 Lower the top of the safe by one character.
  $B10A,$02 Jump to #R$B101 until the safe has been crushed.
  $B10C,$04 Change it to the smashed safe (type #N$18).
  $B110,$07 Write the smashed picture (#R$9F55) to the safe's layout
. (#R$907F(#N$9089)).
  $B117,$05 Set "the safe has been smashed" (bit #N$04 of #R$72B4).
  $B11C,$02 Jump to #R$B12A to finish the game.
N $B11E The weight fell from the right height, so the safe opens.
@ $B11E label=Update_Weight_OpenSafe
  $B11E,$07 Write the open picture (#R$9F06) to the safe's layout
. (#R$907F(#N$9089)).
  $B125,$05 Set "the safe has been opened" (bit #N$05 of #R$72B4).
N $B12A Either way, the game is now over.
@ $B12A label=Update_Weight_GameOver
  $B12A,$02 Set "the safe has been broken open" (bit #N$00 of #R$72B4).
  $B12C,$04 Clear the current task (#R$72AE), so that #R$ABC9 ends the game.
N $B130 #HTML(#AUDIO0(thump.wav)(#INCLUDE(Thump)))
@ $B130 label=Update_Weight_Stop
  $B130,$05 Call #R$F8F9 to choose sound #N($0E), whatever else is waiting.
  $B135,$04 Stop the weight by writing #N$00 to #R$72BB.
  $B139,$01 Return.
N $B13A Anything else is squashed, apart from Berk.
@ $B13A label=Update_Weight_TestBerk
  $B13A,$04 Jump to #R$B14A if it isn't Berk (type #N$1F).
  $B13E,$03 Call #R$EA73 to fling Berk to a random position.
  $B141,$04 Clear the type stored at #R$AFDB.
  $B145,$02 Nothing has been squashed (bit #N$02 of #R$72BA).
  $B147,$03 Jump to #R$B0C1 to carry on falling.
N $B14A The entity is removed as the weight passes through it.
@ $B14A label=Update_Weight_Squash
  $B14A,$02 Set "the weight has squashed something" (bit #N$02 of #R$72BA).
  $B14C,$03 Jump to #R$B0C1 to carry on falling.
N $B14F The weight isn't falling. Drop it if it has been raised, Berk is nearby,
. and there is something under it.
@ $B14F label=Update_Weight_TestDrop
  $B14F,$06 Return if the bottom of the weight is at #N$1E or lower.
  $B155,$06 Return if Berk (#R$7303) is to the left of #N$A0.
  $B15B,$03 Return if he is at #N$E0 or further right.
  $B15E,$04 Call #R$B16E to look for an entity under the weight, and return if
. there isn't one.
  $B162,$09 Return unless there is at least one character between the weight and
. the entity.
  $B16B,$03 Jump to #R$B01E to drop the weight.

c $B16E Find Entity Under Weight
@ $B16E label=Find_EntityUnderWeight
D $B16E Looks through the complex entities for one which is directly under the
. weight.
R $B16E O:IY Address of the entity
R $B16E O:A Type of the entity
R $B16E O:F Zero flag set if there isn't one
  $B16E,$07 Start from the first complex entity (#R$8EE9). Each record is
. #N($000E,$04,$04) bytes long.
N $B175 Rule out anything which can't be hit.
@ $B175 label=Find_EntityUnderWeight_Loop
  $B175,$06 Return if this is the end of the complex entities (type #N$32).
  $B17B,$02 Jump to #R$B1A5 if it's part of the scenery (any higher type).
  $B17D,$03 Jump to #R$B1A5 if this record is unused.
  $B180,$04 Jump to #R$B1A5 if it's inside a container (bit #N$07).
  $B184,$07 Jump to #R$B1A5 if it isn't at depth #N($03), the same as the
. weight.
  $B18B,$07 Jump to #R$B1A5 if its left edge is to the left of the weight
. (#N$AB).
  $B192,$07 Jump to #R$B1A5 if its right edge is to the right of the weight
. (#N$B1).
  $B199,$06 Jump to #R$B1A5 if it's being ignored, because it's held or in a
. container (bit #N$05 of flags byte 1).
  $B19F,$02 Reset the zero flag, to show that an entity was found.
  $B1A1,$03 Fetch its type for the return value.
  $B1A4,$01 Return.
N $B1A5 This one isn't under the weight.
@ $B1A5 label=Find_EntityUnderWeight_Next
  $B1A5,$04 Move on to the next entity and jump to #R$B175.

c $B1A9 Raise Thrown Entities
@ $B1A9 label=Raise_ThrownEntities
D $B1A9 Moves everything which was thrown into the air by the trap door opening
. (#R$EE30).
  $B1A9,$03 Point #REGhl at the game event flags (#R$72B3).
  $B1AC,$03 Return if nothing is being thrown (bit #N$02 of #R$72B3).
  $B1AF,$02 Reset that for now. #R$B1E3 sets it again if anything is still going
. up.
  $B1B1,$07 Point #REGix at the first entity (#R$8B69). Each record is
. #N($000E,$04,$04) bytes long.
N $B1B8 Move each one up by three characters, unless it has to stop first.
@ $B1B8 label=Raise_ThrownEntities_Loop
  $B1B8,$06 Return at the end of the entities (type #N$FF).
  $B1BE,$06 Jump to #R$B1D3 if this entity hasn't been thrown (bit #N$00 of
. flags byte 2).
  $B1C4,$05 Call #R$B1E3 to move it up. If it has to stop, jump to #R$B1D7.
  $B1C9,$05 Call #R$B1E3 to move it up again. If it has to stop, jump to
. #R$B1D7.
  $B1CE,$05 Call #R$B1E3 to move it up again. If it has to stop, jump to
. #R$B1D7.
N $B1D3 This entity is done.
@ $B1D3 label=Raise_ThrownEntities_Next
  $B1D3,$04 Move on to the next entity and jump to #R$B1B8.
N $B1D7 It can't go any higher, so it starts to fall instead.
@ $B1D7 label=Raise_ThrownEntities_StartFalling
  $B1D7,$04 It is no longer going up (bit #N$00 of flags byte 2).
  $B1DB,$04 Mark it as falling (bit #N$07 of flags byte 1).
  $B1DF,$02 Tell #R$B258 that there is something to drop (bit #N$00 of #R$72B3).
  $B1E1,$02 Jump to #R$B1D3 for the next entity.

c $B1E3 Raise Thrown Entity
@ $B1E3 label=Raise_ThrownEntity
D $B1E3 Moves a thrown entity up by one character. It stops at the top of the
. cave, or if it hits the bird.
R $B1E3 IX Address of complex state data for an entity
R $B1E3 O:F Carry flag set if it can go higher
  $B1E3,$05 Call #R$F2C2, and jump to #R$B1F6 if it hasn't hit anything.
  $B1E8,$04 Jump to #R$B1F6 if it wasn't the bird (type #N$21).
  $B1EC,$08 Tell the creature that it has been hit (bit #N$01 of #R$72B5).
  $B1F4,$01 Reset the carry flag, as the entity has to stop.
  $B1F5,$01 Return.
N $B1F6 There is nothing in the way.
@ $B1F6 label=Raise_ThrownEntity_MoveUp
  $B1F6,$06 Move this entity one character up.
  $B1FC,$07 Jump to #R$B207 if it has reached the top (y-extent less than
. #N$0C).
  $B203,$02 Set "something is being thrown" (bit #N$02 of #R$72B3), so that it
. moves again in the next frame.
  $B205,$01 Set the carry flag, as it can go higher.
  $B206,$01 Return.
N $B207 Put the entity directly over the trap door, so that it falls back in.
@ $B207 label=Raise_ThrownEntity_OverTrapDoor
  $B207,$04 Move it to depth #N$03.
  $B20B,$07 Work out how wide the entity is.
  $B212,$05 Move its left edge to #N$6D.
  $B217,$04 Set its right edge to keep it the same width.
  $B21B,$01 Discard the return address, to go straight back to the loop at
. #R$B1D7.
  $B21C,$02 Jump to #R$B1D7 to let it fall.

c $B21E Slide Entities Into Trap Door
@ $B21E label=Slide_EntitiesIntoTrapDoor
D $B21E Moves an entity that has been pushed over the edge of the open trap door
. to the right, one character at a time, until it is over the opening. It then
. falls.
  $B21E,$03 Point #REGhl at the game event flags (#R$72B3).
  $B221,$03 Return if nothing is sliding into the trap door (bit #N$06 of
. #R$72B3).
  $B224,$02 Reset that for now. It is set again below if anything is still
. sliding.
  $B226,$07 Point #REGix at the first entity (#R$8B69). Each record is
. #N($000E,$04,$04) bytes long.
N $B22D Look for the entity which is sliding.
@ $B22D label=Slide_EntitiesIntoTrapDoor_Scan
  $B22D,$06 Return at the end of the entities (type #N$FF).
  $B233,$06 Jump to #R$B249 if this entity isn't sliding (bit #N$04 of flags
. byte 2).
  $B239,$07 Jump to #R$B24D if it's over the opening (x-coordinate #N$6D or
. higher).
  $B240,$06 Move this entity one character right.
  $B246,$02 Note that it is still sliding.
  $B248,$01 Return.
N $B249 This isn't the one which is sliding.
@ $B249 label=Slide_EntitiesIntoTrapDoor_NextEntity
  $B249,$04 Move on to the next entity and jump to #R$B22D.
N $B24D The entity is over the opening, so it falls in.
@ $B24D label=Slide_EntitiesIntoTrapDoor_StartFalling
  $B24D,$04 Clear the sliding flag (bit #N$04 of flags byte 2).
  $B251,$04 Set the falling flag (bit #N$05 of flags byte 2).
  $B255,$02 Tell #R$B258 that there is something to drop (bit #N$00 of #R$72B3).
  $B257,$01 Return.

c $B258 Drop Entities
@ $B258 label=Drop_Entities
D $B258 Moves everything which is falling, either onto the floor or through the
. trap door.
  $B258,$03 Point #REGhl at the game event flags (#R$72B3).
  $B25B,$03 Return if nothing is falling (bit #N$00 of #R$72B3).
  $B25E,$02 Reset that for now. It is set again if anything is still falling.
  $B260,$07 Point #REGix at the first complex entity (#R$8EE9). Each record is
. #N($000E,$04,$04) bytes long.
N $B267 Falling through the trap door is dealt with here. #R$B2AA does
. everything else.
@ $B267 label=Drop_Entities_Loop
  $B267,$06 Return at the end of the complex entities (type #N$32).
  $B26D,$06 Jump to #R$B298 if this entity isn't falling through the trap door
. (bit #N$05 of flags byte 2).
  $B273,$07 Jump to #R$B288 if its top can still be seen (y-coordinate less than
. #N$28).
  $B27A,$04 It has gone, so remove it.
  $B27E,$08 Reset both of its falling flags.
  $B286,$02 Jump to #R$B2A6 for the next entity.
N $B288 It is still going down.
@ $B288 label=Drop_Entities_ThroughTrapDoor
  $B288,$0C Move this entity two characters down.
  $B294,$02 Note that something is still falling.
  $B296,$02 Jump to #R$B2A6 for the next entity.
N $B298 Entities fall two characters each frame, unless they land after the
. first.
@ $B298 label=Drop_Entities_TestFalling
  $B298,$06 Jump to #R$B2A6 if this entity isn't falling (bit #N$07 of flags
. byte 1).
  $B29E,$05 Call #R$B2AA to move it down. If it has landed, jump to #R$B2A6.
  $B2A3,$03 Call #R$B2AA to move it down again.
N $B2A6 This entity is done.
@ $B2A6 label=Drop_Entities_Next
  $B2A6,$04 Move on to the next entity and jump to #R$B267.

c $B2AA Drop Entity
@ $B2AA label=Drop_Entity
D $B2AA Moves a falling entity down by one character. This also deals with
. whatever it lands in: the open trap door, a container, or the floor.
R $B2AA IX Address of complex state data for an entity
R $B2AA O:F Carry flag set if it has finished falling
  $B2AA,$06 Call #R$F2BD, and jump to #R$B3BE if it hasn't hit anything.
  $B2B0,$04 Jump to #R$B2E4 if it isn't the open trap door (type #N$41).
  $B2B4,$07 Jump to #R$B2BD if the right edge of the entity is before the end of
. the opening (#N$73).
  $B2BB,$02 It isn't completely over the opening, so jump to #R$B2E4.
N $B2BD If the entity is only just over the edge, move it across.
@ $B2BD label=Drop_Entity_OverTrapDoor
  $B2BD,$07 Jump to #R$B2D0 if the left edge of the entity isn't at #N$6B.
  $B2C4,$06 Move this entity one character up.
  $B2CA,$06 Move this entity one character right.
N $B2D0 The entity falls through the trap door.
@ $B2D0 label=Drop_Entity_FallThroughTrapDoor
  $B2D0,$04 Mark it as falling through the trap door (bit #N$05 of flags byte
. 2).
  $B2D4,$02 Note that something is still falling (bit #N$00 of #R$72B3).
  $B2D6,$07 Jump to #R$B2E2 if it isn't Boney (type #N$01).
  $B2DD,$05 Set Boney's state (#R$72C7) to #N$06.
N $B2E2 This frame's work on the entity is finished.
@ $B2E2 label=Drop_Entity_Finished
  $B2E2,$01 Set the carry flag, as it needn't be moved again.
  $B2E3,$01 Return.
N $B2E4 It has hit something else. See if that is a container which the entity
. fits into.
@ $B2E4 label=Drop_Entity_TestContainer
  $B2E4,$04 Point #REGiy at the entity which was hit (#R$72AA).
  $B2E8,$07 Jump to #R$B3BE if it isn't a container (bit #N$01 of flags byte 2).
  $B2EF,$09 Jump to #R$B3BE if the falling entity is past the container's left
. edge, as it misses.
  $B2F8,$09 Jump to #R$B3BE if it's past the container's right edge, as it
. misses.
  $B301,$07 Jump to #R$B31A if the container isn't the pan (type #N$04).
  $B308,$08 Jump to #R$B3BE if the falling entity isn't an egg (type #N$06), as
. it can't go in.
  $B310,$03 Call #R$C06E to add the egg to the pan.
  $B313,$04 Remove the egg.
  $B317,$03 Jump to #R$B3B3 to finish.
N $B31A The other containers have to be at least as tall as the entity.
@ $B31A label=Drop_Entity_CompareHeights
  $B31A,$08 Work out the height of the entity. If it's a single character, it
. always fits, so jump to #R$B32D.
  $B322,$0B Jump to #R$B3BE if the container is too short for it.
N $B32D The plant pot only takes a seed (type #N$0D), which then grows into a
. plant.
@ $B32D label=Drop_Entity_PlantPot
  $B32D,$07 Jump to #R$B357 if the container isn't a plant pot (type #N$0F).
  $B334,$08 Jump to #R$B3BE if the entity isn't type #N$0D.
  $B33C,$04 Remove the seed.
  $B340,$04 Nothing else can go in this pot (bit #N$01 of flags byte 2).
  $B344,$03 Start the first stage of the plant.
  $B347,$04 The next stage comes after #N$32 updates.
  $B34B,$0A Tell #R$CE4B that there is a plant to grow (bit #N$03 of #R$72B9),
. and set bit #N$01 for the dialogue.
  $B355,$02 Jump to #R$B3B3 to finish.
N $B357 The cauldron collects the slimies.
@ $B357 label=Drop_Entity_Cauldron
  $B357,$04 Jump to #R$B367 if the container isn't the cauldron (type #N$14).
  $B35B,$07 Jump to #R$B367 if the entity isn't a slimy (type #N$09).
  $B362,$03 Call #R$C63B to count it.
  $B365,$02 Jump to #R$B3A2 to put it in the cauldron.
N $B367 Apart from the cauldron, a slimy can only go in the yellow cup.
@ $B367 label=Drop_Entity_YellowCup
  $B367,$04 Jump to #R$B375 if the container is the yellow cup (type #N$05).
  $B36B,$07 Jump to #R$B3BE if the entity is a slimy (type #N$09).
  $B372,$03 Fetch the type of the container again.
N $B375 The can collects the worms (type #N$0B).
@ $B375 label=Drop_Entity_WormCan
  $B375,$04 Jump to #R$B385 if the container isn't the worm can (type #N$08).
  $B379,$07 Jump to #R$B385 if the entity isn't a worm.
  $B380,$03 Call #R$D446 to count it.
  $B383,$02 Jump to #R$B3A2 to put it in the can.
N $B385 The vat only takes the eyeballs which have grown in the plant pots (type
. #N$0E).
@ $B385 label=Drop_Entity_Vat
  $B385,$04 Jump to #R$B396 if the container isn't the vat (type #N$16).
  $B389,$08 Jump to #R$B3BE if the entity isn't type #N$0E.
  $B391,$03 Call #R$CF1E to count it.
  $B394,$02 Jump to #R$B3A2 to put it in the vat.
N $B396 Boney has something to say about being put in a container.
@ $B396 label=Drop_Entity_Boney
  $B396,$07 Jump to #R$B3A2 if the entity isn't Boney (type #N$01).
  $B39D,$05 Set Boney's state (#R$72C7) to #N$03.
N $B3A2 Hide the entity, and remember which container it is in.
@ $B3A2 label=Drop_Entity_PutInContainer
  $B3A2,$04 Ignore the entity when looking for collisions (bit #N$05 of flags
. byte 1).
  $B3A6,$09 Store the address of the container in the entity's extra state.
  $B3AF,$04 Mark it as being in a container (bit #N$07 of its type).
N $B3B3 The entity has landed in something.
@ $B3B3 label=Drop_Entity_LandInContainer
  $B3B3,$04 Mark it as no longer falling (bit #N$07 of flags byte 1).
N $B3B7 #HTML(#AUDIO0(entity-slot.wav)(#INCLUDE(EntitySlot)))
  $B3B7,$05 Call #R$F8F9 to choose sound #N($04), whatever else is waiting.
  $B3BC,$01 Set the carry flag, as it has finished falling.
  $B3BD,$01 Return.
N $B3BE Nothing caught the entity, so see if it has reached the floor. The
. floor is lower the closer it is.
@ $B3BE label=Drop_Entity_TestFloor
  $B3BE,$06 The floor is at the entity's depth plus #N$22.
  $B3C4,$05 Jump to #R$B410 if the bottom of the entity hasn't gone past that.
  $B3C9,$0F Put the bottom of the entity on the floor, and keep it the same
. height.
  $B3D8,$04 Mark it as no longer falling (bit #N$07 of flags byte 1).
  $B3DC,$07 Jump to #R$B3F4 if it isn't an egg (type #N$06).
  $B3E3,$08 Set "the egg has landed" (bit #N$03 of #R$72B5).
  $B3EB,$07 Change the egg's layout (#R$8FD7(#N$8FE1)) to a broken one
. (#R$9DC0).
  $B3F2,$02 Jump to #R$B409 to finish.
N $B3F4 Boney has something to say about being dropped.
@ $B3F4 label=Drop_Entity_BoneyOnFloor
  $B3F4,$04 Jump to #R$B3FD if it isn't Boney (type #N$01).
  $B3F8,$05 Set Boney's state (#R$72C7) to #N$02.
N $B3FD Boney's hint also changes when a slimy is on the floor.
@ $B3FD label=Drop_Entity_SlimyOnFloor
  $B3FD,$04 Jump to #R$B409 if it isn't a slimy (type #N$09).
  $B401,$08 Note that there is a slimy loose in the cave (bit #N$02 of #R$72B6).
N $B409 #HTML(#AUDIO0(entity-slot-wait.wav)(#INCLUDE(EntitySlotWait)))
@ $B409 label=Drop_Entity_QueueLandSound
  $B409,$05 Call #R$F8F9 to choose sound #N($07), whatever else is waiting.
  $B40E,$01 Set the carry flag, as it has finished falling.
  $B40F,$01 Return.
N $B410 The entity is still in the air.
@ $B410 label=Drop_Entity_MoveDown
  $B410,$06 Move this entity one character down.
  $B416,$02 Note that something is still falling (bit #N$00 of #R$72B3).
  $B418,$01 Reset the carry flag, as it can fall further.
  $B419,$01 Return.

c $B41A Update Berk
@ $B41A label=Update_Berk
D $B41A Keeps a copy of Berk's position, then uses the controls to choose what
. he does next.
E $B41A View the equivalent code in;
. #LIST
. { #FLUNKY$8C47 }
. LIST#
  $B41A,$04 Point #REGix at Berk (#R$909B).
  $B41E,$06 Copy his depth to #R$7305.
  $B424,$06 Copy his x-coordinate to #R$7303.
  $B42A,$06 Copy his x-extent to #R$7304.
  $B430,$06 Copy Berk's place in his script (#R$72B1) to #R$72CF, for the script
. routines.
  $B436,$03 Call #R$B440 to read the controls and run his script.
  $B439,$06 Copy the new place in his script back to #R$72B1.
  $B43F,$01 Return.

c $B440 Update Berk: Read Controls
@ $B440 label=Update_Berk_ReadControls
D $B440 Chooses Berk's next script from the controls at #R$F5F8. Some scripts
. have to finish before he can be controlled again.
R $B440 IX Address of Berk's state data (#R$909B)
E $B440 View the equivalent code in;
. #LIST
. { #FLUNKY$8C47 }
. LIST#
N $B440 See if Berk is busy, or has to let go of what he's carrying.
  $B440,$07 Jump to #R$EC2E to carry on with Berk's script if it's locked (bit
. #N$00 of flags byte 3).
  $B447,$06 Jump to #R$B45D if Berk isn't carrying anything.
  $B44D,$0A Jump to #R$B45D unless the entity he's holding (#R$72AC) has to be
. let go (bit #N$03 of its flags byte 2).
  $B457,$06 Run Berk's letting-go script (#R$BA31).
N $B45D Only one control is used at a time, in this order.
@ $B45D label=Berk_ReadControls_Dispatch
  $B45D,$03 Fetch the controls from #R$F5F8.
  $B460,$05 Jump to #R$B8C6 if "right" is being pressed.
  $B465,$05 Jump to #R$B810 if "left" is being pressed.
  $B46A,$05 Jump to #R$B6F9 if "down" is being pressed.
  $B46F,$05 Jump to #R$B560 if "up" is being pressed.
  $B474,$05 Jump to #R$B4A5 if "fire" is being pressed.
  $B479,$05 Jump to #R$B52E if the second fire key is being pressed.
N $B47E Nothing is being pressed, or Berk can't do what was asked, so he stands
. still.
@ $B47E label=Berk_ReadControls_Idle
  $B47E,$04 Berk isn't pushing anything (bit #N$03 of flags byte 3).
  $B482,$06 Jump to #R$B49F if Berk isn't facing away.
  $B488,$0A Reset bit #N$02 of flags byte 3, and jump to #R$B49F if he was
. stepping sideways to line up with something (if it was set).
  $B492,$07 Jump to #R$EC2E to carry on with his script if he wasn't walking
. away.
  $B499,$06 Run Berk's back-facing idle script (#R$B9CD).
N $B49F Berk stands facing forwards.
@ $B49F label=Berk_ReadControls_IdleFaceForwards
  $B49F,$06 Run Berk's forward-facing idle script (#R$B9AD).
N $B4A5 Fire puts down whatever Berk is carrying, if there is room for it.
@ $B4A5 label=Berk_ReadControls_PutDown
  $B4A5,$07 Jump to #R$B47E if Berk isn't carrying anything.
  $B4AC,$07 Jump to #R$B4B8 if he's on the upper level (y-extent #N$1B).
  $B4B3,$05 Jump to #R$B47E if he's still on his way between the levels
. (y-extent less than #N$23).
N $B4B8 When he's facing away, the entity goes down behind him.
@ $B4B8 label=Berk_ReadControls_PutDownBehind
  $B4B8,$06 Jump to #R$B4FF if Berk isn't facing away.
  $B4BE,$0B Call #R$F25F to see what is behind the entity he's holding
. (#R$72AC).
  $B4C9,$02 Jump to #R$B4F3 to put it down if there's nothing there.
  $B4CB,$04 Jump to #R$B4F9 if it isn't the dumb waiter (type #N$3D).
  $B4CF,$07 Jump to #R$B4F9 if there's already something on the dumb waiter (bit
. #N$03 of #R$72B3).
  $B4D6,$05 Note that there is now.
  $B4DB,$0C Mark the entity as being on the dumb waiter, and store its address
. at #R$8D89.
  $B4E7,$07 Jump to #R$B4F3 if it isn't Boney (type #N$01).
  $B4EE,$05 Set Boney's state (#R$72C7) to #N$08.
N $B4F3 There is room for the entity.
@ $B4F3 label=Berk_ReadControls_PutDownBehindScript
  $B4F3,$06 Run Berk's facing-away put-down script (#R$BA3F).
N $B4F9 There isn't any room, so Berk turns round instead.
@ $B4F9 label=Berk_ReadControls_PutDownTurnRound
  $B4F9,$06 Run Berk's turn-to-face-forwards script (#R$B9A5).
N $B4FF When he's facing forwards, the entity goes down in front of him. On the
. upper level that means dropping it over the edge.
@ $B4FF label=Berk_ReadControls_PutDownInFront
  $B4FF,$03 Fetch Berk's y-extent.
  $B502,$06 Stash #REGix on the stack, and point it at the entity he's holding
. (#R$72AC).
  $B508,$04 Jump to #R$B51E if Berk is on the upper level (#N$1B).
  $B50C,$05 Call #R$F2C2 to see what is in the way of the entity.
  $B511,$02 Jump to #R$B518 if there isn't anything there.
  $B513,$05 Jump to #R$B47E if it's something which can't be dropped onto (a
. type less than #N$32).
N $B518 There is room for the entity.
@ $B518 label=Berk_ReadControls_PutDownInFrontScript
  $B518,$06 Run Berk's letting-go script (#R$BA31).
N $B51E Berk is on the upper level. Only something like a pillar (type #N$35)
. stops the entity from being dropped to the level below.
@ $B51E label=Berk_ReadControls_PutDownOverEdge
  $B51E,$05 Call #R$F2C2 to see what is in the way of the entity.
  $B523,$05 Jump to #R$B47E if it's type #N$35.
  $B528,$06 Run Berk's script to drop the entity one step closer
. (#R$BA67).
N $B52E The second fire key tips up the entity Berk is carrying, so that things
. fall out of it.
@ $B52E label=Berk_ReadControls_SecondaryFire
  $B52E,$07 Jump to #R$B47E if Berk isn't carrying anything.
  $B535,$06 Jump to #R$B541 if Berk isn't facing away.
  $B53B,$06 Run Berk's turn-to-face-forwards script (#R$B9A5).
N $B541 Berk is facing forwards, so see if the entity can be tipped up.
@ $B541 label=Berk_ReadControls_SecondaryFireForwards
  $B541,$06 Stash #REGix on the stack, and point it at the entity he's holding
. (#R$72AC).
  $B547,$03 Fetch flags byte 2 of the entity.
  $B54A,$02,b$01 Keep only bits #N$01 (it's a container) and #N$06 (it's already
. being tipped).
  $B54C,$02 Jump to #R$B55B if they're both reset, as there is nothing to tip.
  $B54E,$05 Call #R$F2C2, and jump to #R$B55B if anything is in the way.
  $B553,$02 Restore #REGix from the stack.
  $B555,$06 Run Berk's tipping script (#R$BBA1).
N $B55B The entity can't be tipped up.
@ $B55B label=Berk_ReadControls_SecondaryFireAbort
  $B55B,$02 Restore #REGix from the stack.
  $B55D,$03 Jump to #R$B47E.
N $B560 Up walks Berk away, into the screen. He has to turn round first.
@ $B560 label=Berk_ReadControls_Up
  $B560,$07 Jump to #R$B56D if Berk is already facing away.
  $B567,$06 Run Berk's turn-to-face-back script (#R$B9C5).
N $B56D See what is behind Berk. Its type decides what happens next.
@ $B56D label=Berk_ReadControls_UpWalk
  $B56D,$09 Call #R$F252 to look for an entity behind Berk, starting one
. character higher than he is.
  $B576,$03 Jump to #R$B617 if there isn't anything there.
  $B579,$05 Jump to #R$B624 if it's a way out (type #N$64 or higher).
  $B57E,$05 Jump to #R$B6EA if it's the open trap door (type #N$41).
  $B583,$04 Jump to #R$B58C if it's part of the scenery (type #N$32 or higher).
  $B587,$05 Jump to #R$B986 if it's a creature (type #N$1E or higher).
N $B58C Berk has reached an entity. He puts things onto it if he's carrying
. something, and otherwise picks it up or pushes it.
@ $B58C label=Berk_ReadControls_UpInteract
  $B58C,$07 Jump to #R$B6AC if Berk is carrying something.
  $B593,$0C Jump to #R$B642 if it's a plant pot (type #N$0F).
  $B59F,$07 Jump to #R$B642 if it can be picked up (bit #N$04 of flags byte 1).
  $B5A6,$06 Jump to #R$B5F8 if it can't be pushed (bit #N$03 of flags byte 1).
  $B5AC,$09 Call #R$B7F3 to see if Berk is lined up. If he's too far right, jump
. to #R$B7A3 to walk left. If he's too far left, jump to #R$B7B4 to walk right.
  $B5B5,$06 Stash #REGix on the stack, and point it at the entity (#R$72AA).
  $B5BB,$06 Jump to #R$B5F6 if it's already as far back as it can go (depth
. #N$00).
  $B5C1,$04 Jump to #R$B5D4 if it isn't at depth #N($01), in front of the dumb
. waiter.
  $B5C5,$0D Put it on the dumb waiter: store its address at #R$8D89 and mark it
. as being there. Also set bit #N$03 of #R$72B3.
  $B5D2,$02 Jump to #R$B5FE to push it.
N $B5D4 The entity isn't at the back yet, so see what is behind it.
@ $B5D4 label=Berk_ReadControls_UpTestBehindEntity
  $B5D4,$05 Call #R$F25B to look one step further away. If there is nothing
. there, jump to #R$B5FE.
  $B5D9,$04 Jump to #R$B5FE if it's the dumb waiter (type #N$3D).
  $B5DD,$04 Jump to #R$B5F6 if it isn't the arch in front of the dumb waiter
. (type #N$68).
  $B5E1,$07 Jump to #R$B5F6 if there's already something on the dumb waiter (bit
. #N$03 of #R$72B3).
  $B5E8,$07 Jump to #R$B5F6 if the entity's left edge is to the left of the dumb
. waiter (#N$98).
  $B5EF,$07 Jump to #R$B5FE if its right edge is no further than #N($9D), as it
. fits.
N $B5F6 The entity can't be pushed any further.
@ $B5F6 label=Berk_ReadControls_UpRestore
  $B5F6,$02 Restore #REGix from the stack.
N $B5F8 Berk's way is blocked, so he stands facing away.
@ $B5F8 label=Berk_ReadControls_UpIdleFacingAway
  $B5F8,$06 Run Berk's facing-away idle script (#R$B9CD).
N $B5FE There is room behind the entity, so Berk pushes it. His script moves
. them both.
@ $B5FE label=Berk_ReadControls_UpPushEntity
  $B5FE,$0B Store the address of the entity in Berk's extra state.
  $B609,$04 Mark Berk as pushing (bit #N$03 of flags byte 3).
  $B60D,$04 He's no longer stepping sideways (bit #N$02 of flags byte 3).
  $B611,$06 Run Berk's push-away script (#R$BABB).
N $B617 There is nothing in Berk's way.
@ $B617 label=Berk_ReadControls_UpWalkAway
  $B617,$07 Jump to #R$EC2E to carry on with his script if Berk is already
. walking away.
  $B61E,$06 Run Berk's walk-away script (#R$BA8F).
N $B624 Berk has reached a way out, but he has to be lined up with it.
@ $B624 label=Berk_ReadControls_UpLineUp
  $B624,$08 Call #R$B7F3 to see if he's lined up. If he is, jump to #R$B62F. If
. he's too far left, jump to #R$B7B4.
  $B62C,$03 He's too far right, so jump to #R$B7A3.
N $B62F Type #N$66 leads out of the Swamp. The others are simply walked through.
@ $B62F label=Berk_ReadControls_UpTestWayOut
  $B62F,$05 Jump to #R$B617 if it isn't type #N$66.
  $B634,$01 Stash #REGhl on the stack.
  $B635,$08 Jump to #R$B781 with Berk's new position (#R$B63D), and #N$A0 as the
. camera's left edge.
N $B63D Berk's position after he leaves the Swamp, copied by #R$B781.
@ $B63D label=Data_ArrivalPositionFromSwamp
B $B63D,$01 Depth: #N(#PEEK(#PC)).
B $B63E,$01 Y coordinate: #N(#PEEK(#PC)).
B $B63F,$01 Y extent: #N(#PEEK(#PC)).
B $B640,$01 X coordinate: #N(#PEEK(#PC)).
B $B641,$01 X extent: #N(#PEEK(#PC)).
N $B642 Berk has reached something he can pick up, or a plant pot.
@ $B642 label=Berk_ReadControls_UpPickUp
  $B642,$09 Call #R$B7F3 to see if Berk is lined up. If he's too far right, jump
. to #R$B7A3 to walk left. If he's too far left, jump to #R$B7B4 to walk right.
  $B64B,$04 Keep the bottom row of Berk, less one, in #REGb.
  $B64F,$0B Jump to #R$B67C if it isn't a plant pot (type #N$0F).
  $B65A,$08 Jump to #R$B5F8 if the plant hasn't finished growing (stage #N$07).
N $B662 Berk picks the plant's eyeball, not the pot.
  $B662,$04 Move the plant on to stage #N$0B.
  $B666,$09 Change the pot's layout to the bare plant (#R$A0B5).
  $B66F,$0D Call #R$CEE1 with #REGix pointing at the pot, to make an eyeball
. #N$06 characters above it.
N $B67C This is what Berk will pick up.
@ $B67C label=Berk_ReadControls_UpHoldEntity
  $B67C,$04 Store it as the entity he's holding (#R$72AC).
  $B680,$06 Jump to #R$B68F if it isn't on the dumb waiter.
  $B686,$04 Mark it as being off the dumb waiter.
  $B68A,$05 Note that the dumb waiter is empty (bit #N$03 of #R$72B3).
N $B68F Berk bends or stretches to reach it, so the script depends on its
. height.
@ $B68F label=Berk_ReadControls_UpChoosePickUp
  $B68F,$08 Jump to #R$B6A6 if it's all above Berk's head.
  $B697,$03 Jump to #R$B6A0 if it's on the floor.
  $B69A,$06 Run Berk's middle-height pick-up script (#R$BA07).
N $B6A0 The entity is on the floor.
@ $B6A0 label=Berk_ReadControls_UpPickUpLow
  $B6A0,$06 Run Berk's low pick-up script (#R$B9EB).
N $B6A6 The entity is above Berk's head.
@ $B6A6 label=Berk_ReadControls_UpPickUpHigh
  $B6A6,$06 Run Berk's high pick-up script (#R$B9F9).
N $B6AC Berk is carrying something, so see if he can put it on the entity behind
. him.
@ $B6AC label=Berk_ReadControls_UpCarrying
  $B6AC,$0E Jump to #R$B5F8 if things can't be put on this entity (bit #N$02 of
. its flags byte 2).
  $B6BA,$04 Jump to #R$B6C8 if it isn't the stove (type #N$15).
  $B6BE,$0A Jump to #R$B5F8 if he isn't carrying the pan (type #N$04), as it
. can't go on the stove.
N $B6C8 Berk puts the entity on top. The script depends on how high that is.
@ $B6C8 label=Berk_ReadControls_UpPutDown
  $B6C8,$09 Call #R$B7F3 to see if Berk is lined up. If he's too far right, jump
. to #R$B7A3 to walk left. If he's too far left, jump to #R$B7B4 to walk right.
  $B6D1,$0A Set where the bottom of the entity will be (#R$72E9) to one
. character above the surface.
  $B6DB,$03 Jump to #R$B6E4 if that is above Berk's head.
  $B6DE,$06 Run Berk's middle-height put-down script (#R$BA5B).
N $B6E4 The surface is above Berk's head.
@ $B6E4 label=Berk_ReadControls_UpPutDownHigh
  $B6E4,$06 Run Berk's high put-down script (#R$BA4D).
N $B6EA The open trap door is behind Berk, and he's about to walk into it.
@ $B6EA label=Berk_ReadControls_UpWalkIntoTrapDoor
  $B6EA,$09 Call #R$B7F3 to see if Berk is lined up. If he's too far right, jump
. to #R$B7A3 to walk left. If he's too far left, jump to #R$B7B4 to walk right.
  $B6F3,$06 Run Berk's walk-away-into-trap-door script (#R$BB4F).
N $B6F9 Down walks Berk forwards, out of the screen. He has to turn round first.
@ $B6F9 label=Berk_ReadControls_Down
  $B6F9,$07 Jump to #R$B706 if Berk isn't facing away.
  $B700,$06 Run Berk's turn-to-face-forwards script (#R$B9A5).
N $B706 See what is in front of Berk. Its type decides what happens next.
@ $B706 label=Berk_ReadControls_DownWalk
  $B706,$05 Call #R$F2C7 to look one step closer. If there is nothing there,
. jump to #R$B764.
  $B70B,$05 Jump to #R$B771 if it's a way out (type #N$64 or higher).
  $B710,$05 Jump to #R$B7E6 if it's the open trap door (type #N$41).
  $B715,$05 Jump to #R$B47E if it's part of the scenery (type #N$32 or higher).
  $B71A,$05 Jump to #R$B986 if it's a creature (type #N$1E or higher).
  $B71F,$07 Jump to #R$B47E if Berk is carrying something, as he can't go any
. further.
  $B726,$0B Jump to #R$B7C5 if the entity can be picked up (bit #N$04 of flags
. byte 1).
  $B731,$05 Jump to #R$B47E if it can't be pushed (bit #N$03).
  $B736,$08 Call #R$B7F3 to see if Berk is lined up. If he's too far right, jump
. to #R$B7A3 to walk left. If he's too far left, jump to #R$B7B4 to walk right.
  $B73E,$06 Stash #REGix on the stack, and point it at the entity (#R$72AA).
  $B744,$07 Jump to #R$B750 if it's already as close as it can go (depth #N$04
. or higher).
  $B74B,$05 Call #R$F2C7 to look one step closer than the entity. If there is
. nothing there, jump to #R$B755.
N $B750 The entity can't be pushed any closer.
@ $B750 label=Berk_ReadControls_DownAbort
  $B750,$02 Restore #REGix from the stack.
  $B752,$03 Jump to #R$B47E.
N $B755 There is room in front of the entity, so Berk pushes it. The script
. moves them both.
@ $B755 label=Berk_ReadControls_DownPushEntity
  $B755,$0B Store the address of the entity in Berk's extra state.
  $B760,$04 Mark Berk as pushing (bit #N$03 of flags byte 3).
N $B764 Berk walks forwards.
@ $B764 label=Berk_ReadControls_DownScript
  $B764,$07 Jump to #R$EC2E to carry on with his script if Berk is already
. walking forwards.
  $B76B,$06 Run Berk's walk-forwards script (#R$BAA5).
N $B771 Berk has reached a way out. The white arch (type #N$65) leads to the
. Swamp, and the others are simply walked through.
@ $B771 label=Berk_ReadControls_DownWayOut
  $B771,$05 Call #R$B7F3, and jump to #R$B7A1 if Berk isn't lined up with it.
  $B776,$05 Jump to #R$B764 if it isn't type #N$65.
  $B77B,$01 Stash #REGhl on the stack.
  $B77C,$05 Point #REGhl at Berk's new position (#R$B79C), with #N$E0 as the
. camera's left edge.
N $B781 Move the camera and Berk at the same time.
@ $B781 label=Berk_ReadControls_MoveCamera
  $B781,$08 Store the camera's left edge and right edge (#N$1F further on) at
. #R$72FB.
  $B789,$08 Copy the #N$05 bytes of the new position over Berk's depth and
. coordinates (#R$909B(#N$909F)).
  $B791,$01 Restore #REGhl from the stack.
  $B792,$07 Call #R$F0E9 if Berk is carrying something, to bring it with him.
  $B799,$03 Jump to #R$B47E.

b $B79C Data: Swamp Arrival Position
@ $B79C label=Data_SwampArrivalPosition
D $B79C Berk's position when he enters the Swamp, copied by #R$B781.
  $B79C,$01 Depth: #N(#PEEK(#PC)).
  $B79D,$01 Y coordinate: #N(#PEEK(#PC)).
  $B79E,$01 Y extent: #N(#PEEK(#PC)).
  $B79F,$01 X coordinate: #N(#PEEK(#PC)).
  $B7A0,$01 X extent: #N(#PEEK(#PC)).

c $B7A1 Berk Read Controls: Down Branches
@ $B7A1 label=Berk_ReadControls_DownLineUp
D $B7A1 The rest of the routine at #R$B440. The first part steps Berk sideways
. until he's lined up with whatever he's trying to use.
N $B7A1 The carry flag from #R$B7F3 shows which side of it he's on.
  $B7A1,$02 Jump to #R$B7B4 if Berk is too far left.
N $B7A3 Berk is too far right.
@ $B7A3 label=Berk_ReadControls_DownWalkLeft
  $B7A3,$07 Jump to #R$EC2E to carry on with his script if he's already walking
. left.
N $B7AA Start walking left.
  $B7AA,$04 Note that he's stepping sideways (bit #N$02 of flags byte 3).
  $B7AE,$06 Run Berk's walk-left script (#R$BA83).
N $B7B4 Berk is too far left.
@ $B7B4 label=Berk_ReadControls_DownWalkRight
  $B7B4,$07 Jump to #R$EC2E to carry on with his script if he's already walking
. right.
N $B7BB Start walking right.
  $B7BB,$04 Note that he's stepping sideways (bit #N$02 of flags byte 3).
  $B7BF,$06 Run Berk's walk-right script (#R$BA77).
N $B7C5 Berk can pick up what's in front of him, unless he's still on his way
. between the levels.
@ $B7C5 label=Berk_ReadControls_DownTestHeight
  $B7C5,$07 Jump to #R$B7D1 if he's on the upper level (y-extent #N$1B).
  $B7CC,$05 Jump to #R$EC2E to carry on with his script if he's between the
. levels (y-extent less than #N$23).
N $B7D1 Line up with the entity, then pick it up.
@ $B7D1 label=Berk_ReadControls_DownPickUp
  $B7D1,$07 Call #R$B7F3 to see if Berk is lined up. If he's too far right, jump
. to #R$B7A3. If he's too far left, jump to #R$B7B4.
  $B7D8,$08 Store it as the entity he's holding (#R$72AC).
  $B7E0,$06 Run Berk's forward-facing pick-up script (#R$BA1F).
N $B7E6 The open trap door is in front of Berk, and he's about to walk into it.
@ $B7E6 label=Berk_ReadControls_DownWalkIntoTrapDoor
  $B7E6,$07 Call #R$B7F3 to see if Berk is lined up. If he's too far right, jump
. to #R$B7A3. If he's too far left, jump to #R$B7B4.
  $B7ED,$06 Run Berk's walk-forwards-into-trap-door script (#R$BB5D).

c $B7F3 Test Berk Lined Up
@ $B7F3 label=Test_BerkLinedUp
D $B7F3 Checks whether Berk is lined up with the middle of the entity he has
. reached (#R$72AA). The rest of this block is part of the routine at #R$B440.
R $B7F3 IX Address of Berk's state data
R $B7F3 O:C Type of the entity
R $B7F3 O:F Zero flag set if Berk is lined up, carry flag set if he's too far right
N $B7F3 Berk is lined up when his left edge is two characters to the left of the
. middle of the entity.
  $B7F3,$04 Point #REGiy at the entity (#R$72AA).
  $B7F7,$03 Fetch its type for the return value.
  $B7FA,$0B Work out the middle of the entity.
  $B805,$06 Return unless Berk's left edge is two characters to the left of
. that.
  $B80B,$04 He no longer has to step sideways (bit #N$02 of flags byte 3).
  $B80F,$01 Return.
N $B810 Left walks Berk to the left. When he's right at the back, he can only do
. that on the upper level.
@ $B810 label=Berk_WalkLeft
  $B810,$04 Berk is no longer facing away.
  $B814,$07 Jump to #R$B823 if he isn't as far back as he can go (depth #N$00).
  $B81B,$08 Jump to #R$EC2E to carry on with his script if he isn't on the upper
. level (y-extent #N$1B).
N $B823 See what is to the left of Berk.
@ $B823 label=Berk_WalkLeft_TestEntityOnLeft
  $B823,$05 Call #R$F32E to look for an entity on the left. If there is one,
. jump to #R$B835.
N $B828 There is nothing which stops Berk from walking left.
@ $B828 label=Berk_WalkLeft_Walk
  $B828,$07 Jump to #R$EC2E to carry on with his script if Berk is already
. walking left.
  $B82F,$06 Run Berk's walk-left script (#R$BA83).
N $B835 There is something on the left. Its type decides what happens.
@ $B835 label=Berk_WalkLeft_TestType
  $B835,$04 Jump to #R$B8AC if it's the trap door's lever (type #N$39).
  $B839,$04 Jump to #R$B84A if it isn't the side of the open trap door (type
. #N$40).
  $B83D,$07 Jump to #R$B47E unless Berk is already walking left.
  $B844,$03 Call #R$EDDB to close the trap door.
  $B847,$03 Jump to #R$EC2E to carry on with his script.
N $B84A See if it can be pushed.
@ $B84A label=Berk_WalkLeft_TestPushable
  $B84A,$05 Jump to #R$B47E if it's part of the scenery (type #N$32 or higher).
  $B84F,$06 Jump to #R$B828 if Berk is carrying something, as he walks past.
  $B855,$06 Fetch flags byte 1 of the entity (#R$72AA).
  $B85B,$02,b$01 Keep only bit #N$04 (it can be picked up).
  $B85D,$02 Jump to #R$B828 if it's set, as he walks past.
  $B85F,$06 Jump to #R$B86C if Berk is already pushing something.
  $B865,$07 Jump to #R$EC2E to carry on with his script if Berk is already
. walking left.
N $B86C Push the entity to the left.
@ $B86C label=Berk_WalkLeft_TryPush
  $B86C,$06 Call #R$B87C, and jump to #R$B47E if it can't move.
  $B872,$04 Mark Berk as pushing (bit #N$03 of flags byte 3).
  $B876,$06 Run Berk's push-left script (#R$BB01).

c $B87C Berk Push Entity Left
@ $B87C label=Berk_Push_Entity_Left
D $B87C Checks whether an entity (#R$72AA) can be pushed to the left, along with
. anything in its way. Every entity which can move is marked, and #R$EF8C then
. moves them all.
R $B87C IX Address of complex state data for an entity
R $B87C O:F Carry flag set if the entity can be pushed
  $B87C,$06 Fetch flags byte 1 of the entity (#R$72AA).
  $B882,$02,b$01 Keep only bit #N$03 (it can be pushed).
  $B884,$02 Jump to #R$B888 if it's set.
  $B886,$01 Reset the carry flag, as it can't be pushed.
  $B887,$01 Return.
N $B888 Entities can't be pushed past the left-hand end of the cave.
@ $B888 label=Berk_Push_Entity_Left_TestEdge
  $B888,$06 Stash #REGix on the stack, and point it at the entity (#R$72AA).
  $B88E,$07 Jump to #R$B898 if there's room to its left (x-coordinate #N$49 or
. higher).
  $B895,$01 Reset the carry flag, as it can't be pushed.
  $B896,$02 Jump to #R$B8A1 to finish.
N $B898 See if there is another entity in the way.
@ $B898 label=Berk_Push_Entity_Left_TestOnLeft
  $B898,$05 Call #R$F32A to look for an entity on the left. If there is one,
. jump to #R$B8A4.
N $B89D The entity can move.
@ $B89D label=Berk_Push_Entity_Left_MarkDirection
  $B89D,$04 Mark it as being pushed left (#N$82). The carry flag is already set.
N $B8A1 The carry flag shows whether the entity can be pushed.
@ $B8A1 label=Berk_Push_Entity_Left_RestoreReturn
  $B8A1,$02 Restore #REGix from the stack.
  $B8A3,$01 Return.
N $B8A4 There is another entity in the way, so it has to be pushed as well.
@ $B8A4 label=Berk_Push_Entity_Left_PushBlocker
  $B8A4,$05 Call this routine again for that one. If it can move, jump to
. #R$B89D.
  $B8A9,$02 Restore #REGix from the stack.
  $B8AB,$01 Return.
N $B8AC Berk has reached the trap door's lever. He can't use it while he's
. carrying something.
@ $B8AC label=Berk_WalkLeft_TrapDoorLever
  $B8AC,$07 Jump to #R$B47E if Berk is carrying something.
  $B8B3,$07 Jump to #R$B8C0 if the trap door is open (bit #N$01 of #R$72B3).
  $B8BA,$06 Run Berk's open-trap-door script (#R$BB33).
N $B8C0 The trap door is open, so close it.
@ $B8C0 label=Berk_WalkLeft_CloseTrapDoor
  $B8C0,$06 Run Berk's close-trap-door script (#R$BB41).
N $B8C6 Right walks Berk to the right. When he's right at the back, he can only
. do that on the upper level.
@ $B8C6 label=Berk_WalkRight
  $B8C6,$04 Berk is no longer facing away.
  $B8CA,$07 Jump to #R$B8D9 if he isn't as far back as he can go (depth #N$00).
  $B8D1,$08 Jump to #R$EC2E to carry on with his script if he isn't on the upper
. level (y-extent #N$1B).
N $B8D9 See what is to the right of Berk.
@ $B8D9 label=Berk_WalkRight_TestEntityOnRight
  $B8D9,$05 Call #R$F391 to look for an entity on the right. If there is one,
. jump to #R$B8EB.
N $B8DE There is nothing which stops Berk from walking right.
@ $B8DE label=Berk_WalkRight_Walk
  $B8DE,$07 Jump to #R$EC2E to carry on with his script if Berk is already
. walking right.
  $B8E5,$06 Run Berk's walk-right script (#R$BA77).
N $B8EB There is something on the right. Its type decides what happens.
@ $B8EB label=Berk_WalkRight_TestType
  $B8EB,$05 Jump to #R$B980 if it's the open trap door (type #N$41).
  $B8F0,$04 Jump to #R$B96C if it's the dumb waiter's lever (type #N$38).
  $B8F4,$05 Jump to #R$B990 if it's the weight's lever (type #N$3B).
  $B8F9,$05 Jump to #R$B47E if it's part of the scenery (type #N$32 or higher).
  $B8FE,$07 Jump to #R$B8DE if Berk is carrying something, as he walks past.
  $B905,$06 Fetch flags byte 1 of the entity (#R$72AA).
  $B90B,$02,b$01 Keep only bit #N$04 (it can be picked up).
  $B90D,$02 Jump to #R$B8DE if it's set, as he walks past.
  $B90F,$06 Jump to #R$B91C if Berk is already pushing something.
  $B915,$07 Jump to #R$EC2E to carry on with his script if Berk is already
. walking right.
N $B91C Push the entity to the right.
@ $B91C label=Berk_WalkRight_TryPush
  $B91C,$06 Call #R$B92C, and jump to #R$B47E if it can't move.
  $B922,$04 Mark Berk as pushing (bit #N$03 of flags byte 3).
  $B926,$06 Run Berk's push-right script (#R$BAF1).

c $B92C Berk Push Entity Right
@ $B92C label=Berk_Push_Entity_Right
D $B92C Checks whether an entity (#R$72AA) can be pushed to the right, along
. with anything in its way. Every entity which can move is marked, and #R$EFB1
. then moves them all.
R $B92C IX Address of complex state data for an entity
R $B92C O:F Carry flag set if the entity can be pushed
  $B92C,$06 Fetch flags byte 1 of the entity (#R$72AA).
  $B932,$02,b$01 Keep only bit #N$03 (it can be pushed).
  $B934,$02 Jump to #R$B938 if it's set.
  $B936,$01 Reset the carry flag, as it can't be pushed.
  $B937,$01 Return.
N $B938 Entities can't be pushed past the right-hand end of the cave.
@ $B938 label=Berk_Push_Entity_Right_TestEdge
  $B938,$06 Stash #REGix on the stack, and point it at the entity (#R$72AA).
  $B93E,$07 Jump to #R$B962 unless there's room to its right (x-extent less than
. #N$B4).
  $B945,$05 Call #R$F38D to look for an entity on the right. If there isn't one,
. jump to #R$B965.
  $B94A,$04 Jump to #R$B95D if it isn't the open trap door (type #N$41).
  $B94E,$04 Move the entity being pushed to depth #N($03), which is level with
. the trap door.
  $B952,$09 Mark it as sliding (bit #N$04 of flags byte 2, and bit #N$06 of
. #R$72B3), so that #R$B21E moves it into the trap door.
  $B95B,$02 Jump to #R$B965 to finish.
N $B95D There is another entity in the way, so it has to be pushed as well.
@ $B95D label=Berk_Push_Entity_Right_PushBlocker
  $B95D,$05 Call this routine again for that one. If it can move, jump to
. #R$B965.
N $B962 The entity can't be pushed, and the carry flag is already reset.
@ $B962 label=Berk_Push_Entity_Right_RestoreReturn
  $B962,$02 Restore #REGix from the stack.
  $B964,$01 Return.
N $B965 The entity can move.
@ $B965 label=Berk_Push_Entity_Right_MarkDirection
  $B965,$04 Mark it as being pushed right (#N$81). The carry flag is already
. set, unless it's sliding into the trap door. Berk stops pushing it then.
  $B969,$02 Restore #REGix from the stack.
  $B96B,$01 Return.
N $B96C Berk has reached the dumb waiter's lever. He can't use it while he's
. carrying something, or while the dumb waiter is moving.
@ $B96C label=Berk_WalkRight_DumbWaiterLever
  $B96C,$07 Jump to #R$B47E if Berk is carrying something.
  $B973,$07 Jump to #R$B47E if the dumb waiter is moving (#R$72CE).
  $B97A,$06 Run Berk's dumb waiter lever script (#R$BB11).
N $B980 Berk walks into the open trap door.
@ $B980 label=Berk_WalkRight_IntoTrapDoor
  $B980,$06 Run Berk's walk-right-into-trap-door script (#R$BB7B).
N $B986 Berk has touched a creature (types #N$1E to #N$31).
@ $B986 label=Berk_ReadControls_FlingBerk
  $B986,$03 Call #R$EA73 to fling him to a random position.
  $B989,$06 Copy the start of his new script (#R$72B1) to #R$72CF, where #R$B41A
. will look for it.
  $B98F,$01 Return.
N $B990 Berk has reached the weight's lever. He can't use it while he's carrying
. something.
@ $B990 label=Berk_WalkRight_WeightChainLever
  $B990,$07 Jump to #R$B47E if Berk is carrying something.
  $B997,$08 Jump to #R$B47E if the lever is disabled (bit #N$03 of #R$72BA).
  $B99F,$06 Run Berk's weight chain lever script (#R$BB21).

b $B9A5 Data: Berk Scripts
@ $B9A5 label=Data_BerkScripts
D $B9A5 Berk's scripts: idling, turning, walking, pushing, picking up, putting
. down, tipping, pulling levers and falling.
W $B9A5,$02 Script opcode #N$08 (set script lock).
W $B9A7,$02 Script opcode #N$13 (hold entity on the right).
  $B9A9,$02 Graphic-layout pointer #R$9208.
  $B9AB,$02 Graphic-layout pointer #R$9214.
N $B9AD Stand facing forwards.
@ $B9AD label=BerkScript_IdleForwards
W $B9AD,$02 Script opcode #N$0A (set direction none).
W $B9AF,$02 Script opcode #N$09 (clear script lock).
W $B9B1,$02 Script opcode #N$07 (clear facing away).
W $B9B3,$02 Script opcode #N$15 (jump if carrying).
  $B9B5,$02 Script address #R$B9BD.
N $B9B7 Keep standing still.
@ $B9B7 label=BerkScript_IdleForwards_Loop
  $B9B7,$02 Graphic-layout pointer #R$9647.
W $B9B9,$02 Script opcode #N$01 (jump).
  $B9BB,$02 Script address #R$B9B7.
N $B9BD Berk is carrying something, so hold it in front of him.
@ $B9BD label=BerkScript_IdleForwards_HoldInFront
W $B9BD,$02 Script opcode #N$10 (hold entity in front).
N $B9BF Stand facing forwards while carrying an entity.
@ $B9BF label=BerkScript_IdleForwardsCarrying
  $B9BF,$02 Graphic-layout pointer #R$9742.
W $B9C1,$02 Script opcode #N$01 (jump).
  $B9C3,$02 Script address #R$B9BD.
N $B9C5 Turn round to face away, into the screen.
@ $B9C5 label=BerkScript_TurnAway
W $B9C5,$02 Script opcode #N$08 (set script lock).
W $B9C7,$02 Script opcode #N$12 (hold entity on the left).
  $B9C9,$02 Graphic-layout pointer #R$9458.
  $B9CB,$02 Graphic-layout pointer #R$9461.
N $B9CD Stand facing away, into the screen.
@ $B9CD label=BerkScript_IdleAway
W $B9CD,$02 Script opcode #N$09 (clear script lock).
W $B9CF,$02 Script opcode #N$06 (set facing away).
W $B9D1,$02 Script opcode #N$0A (set direction none).
W $B9D3,$02 Script opcode #N$15 (jump if carrying).
  $B9D5,$02 Script address #R$BA11.
  $B9D7,$02 Graphic-layout pointer #R$9869.
  $B9D9,$02 Graphic-layout pointer #R$9869.
  $B9DB,$02 Graphic-layout pointer #R$9869.
  $B9DD,$02 Graphic-layout pointer #R$9869.
  $B9DF,$02 Graphic-layout pointer #R$9869.
  $B9E1,$02 Graphic-layout pointer #R$9869.
  $B9E3,$02 Graphic-layout pointer #R$9869.
  $B9E5,$02 Graphic-layout pointer #R$9869.
W $B9E7,$02 Script opcode #N$01 (jump).
  $B9E9,$02 Script address #R$B9A5.
N $B9EB Pick up an entity from the floor while facing away.
@ $B9EB label=BerkScript_PickUpLow
W $B9EB,$02 Script opcode #N$0A (set direction none).
W $B9ED,$02 Script opcode #N$08 (set script lock).
  $B9EF,$02 Graphic-layout pointer #R$985A.
  $B9F1,$02 Graphic-layout pointer #R$9BC1.
W $B9F3,$02 Script opcode #N$0F (pick up entity).
W $B9F5,$02 Script opcode #N$01 (jump).
  $B9F7,$02 Script address #R$BA11.
N $B9F9 Pick up an entity from above Berk's head while facing away.
@ $B9F9 label=BerkScript_PickUpHigh
W $B9F9,$02 Script opcode #N$0A (set direction none).
W $B9FB,$02 Script opcode #N$08 (set script lock).
  $B9FD,$02 Graphic-layout pointer #R$9C06.
  $B9FF,$02 Graphic-layout pointer #R$9C06.
W $BA01,$02 Script opcode #N$0F (pick up entity).
W $BA03,$02 Script opcode #N$01 (jump).
  $BA05,$02 Script address #R$BA11.
N $BA07 Pick up an entity from the middle height while facing away.
@ $BA07 label=BerkScript_PickUpMiddle
W $BA07,$02 Script opcode #N$0A (set direction none).
W $BA09,$02 Script opcode #N$08 (set script lock).
  $BA0B,$02 Graphic-layout pointer #R$985A.
  $BA0D,$02 Graphic-layout pointer #R$98B4.
W $BA0F,$02 Script opcode #N$0F (pick up entity).
N $BA11 Hold the entity behind Berk, then turn him round to face forwards.
@ $BA11 label=BerkScript_IdleAwayCarrying
W $BA11,$02 Script opcode #N$11 (hold entity behind).
  $BA13,$02 Graphic-layout pointer #R$98B4.
  $BA15,$02 Graphic-layout pointer #R$98B4.
  $BA17,$02 Graphic-layout pointer #R$98B4.
  $BA19,$02 Graphic-layout pointer #R$98B4.
W $BA1B,$02 Script opcode #N$01 (jump).
  $BA1D,$02 Script address #R$B9A5.
N $BA1F Pick up an entity while facing forwards.
@ $BA1F label=BerkScript_PickUpForwards
W $BA1F,$02 Script opcode #N$08 (set script lock).
W $BA21,$02 Script opcode #N$0A (set direction none).
  $BA23,$02 Graphic-layout pointer #R$963B.
  $BA25,$02 Graphic-layout pointer #R$9B67.
  $BA27,$02 Graphic-layout pointer #R$9B67.
  $BA29,$02 Graphic-layout pointer #R$9B67.
W $BA2B,$02 Script opcode #N$0F (pick up entity).
W $BA2D,$02 Script opcode #N$01 (jump).
  $BA2F,$02 Script address #R$B9AD.
N $BA31 Hold the entity in front of Berk, ready to let go of it.
@ $BA31 label=BerkScript_LetGoInFront
W $BA31,$02 Script opcode #N$08 (set script lock).
W $BA33,$02 Script opcode #N$10 (hold entity in front).
N $BA35 Let go of the held entity.
@ $BA35 label=BerkScript_LetGo
  $BA35,$02 Graphic-layout pointer #R$963B.
W $BA37,$02 Script opcode #N$18 (let go of held entity).
N $BA39 The held entity has gone, so return to idling.
@ $BA39 label=BerkScript_LetGo_Finish
  $BA39,$02 Graphic-layout pointer #R$963B.
W $BA3B,$02 Script opcode #N$01 (jump).
  $BA3D,$02 Script address #R$B9AD.
N $BA3F Put the held entity down on the floor while facing away.
@ $BA3F label=BerkScript_PutDownBehind
W $BA3F,$02 Script opcode #N$08 (set script lock).
W $BA41,$02 Script opcode #N$14 (put down held entity).
  $BA43,$02 Graphic-layout pointer #R$9BC1.
  $BA45,$02 Graphic-layout pointer #R$9BC1.
  $BA47,$02 Graphic-layout pointer #R$985A.
W $BA49,$02 Script opcode #N$01 (jump).
  $BA4B,$02 Script address #R$B9CD.
N $BA4D Put the held entity down on something above Berk's head.
@ $BA4D label=BerkScript_PutDownHigh
W $BA4D,$02 Script opcode #N$08 (set script lock).
W $BA4F,$02 Script opcode #N$11 (hold entity behind).
W $BA51,$02 Script opcode #N$14 (put down held entity).
  $BA53,$02 Graphic-layout pointer #R$9C06.
  $BA55,$02 Graphic-layout pointer #R$9C06.
W $BA57,$02 Script opcode #N$01 (jump).
  $BA59,$02 Script address #R$B9A5.
N $BA5B Put the held entity down on something at the middle height.
@ $BA5B label=BerkScript_PutDownMiddle
W $BA5B,$02 Script opcode #N$08 (set script lock).
W $BA5D,$02 Script opcode #N$11 (hold entity behind).
W $BA5F,$02 Script opcode #N$14 (put down held entity).
  $BA61,$02 Graphic-layout pointer #R$985A.
W $BA63,$02 Script opcode #N$01 (jump).
  $BA65,$02 Script address #R$B9A5.
N $BA67 Drop the held entity over the edge of the upper level.
@ $BA67 label=BerkScript_DropOverEdge
W $BA67,$02 Script opcode #N$08 (set script lock).
W $BA69,$02 Script opcode #N$10 (hold entity in front).
N $BA6B Move the held entity one step closer, then let go of it.
@ $BA6B label=BerkScript_DropCloser
  $BA6B,$02 Graphic-layout pointer #R$963B.
W $BA6D,$02 Script opcode #N$17 (move held entity closer).
  $BA6F,$02 Graphic-layout pointer #R$963B.
W $BA71,$02 Script opcode #N$18 (let go of held entity).
N $BA73 The held entity has gone, so return to idling.
@ $BA73 label=BerkScript_DropCloser_Finish
W $BA73,$02 Script opcode #N$01 (jump).
  $BA75,$02 Script address #R$B9AD.
N $BA77 Walk right.
N $BA77 #UDGTABLE {
. #PUSHS
. #FOR$00,$06||$n|
. #POKES$9233,$n;$9276,$n
. #LAYOUT$26,$92(*berk-right-$n)
. ||
. #POPS
. #FRAMES(berk-right-0,16;berk-right-1;berk-right-2;berk-right-3;berk-right-4;
. berk-right-5;berk-right-6)({ScreenshotImagePath}/berk-right)
. } UDGTABLE#
@ $BA77 label=BerkScript_WalkRight
W $BA77,$02 Script opcode #N$0C (set direction right).
W $BA79,$02 Script opcode #N$13 (hold entity on the right).
N $BA7B Take a step to the right and repeat.
@ $BA7B label=BerkScript_WalkRight_Loop
  $BA7B,$02 Graphic-layout pointer #R$9226.
W $BA7D,$02 Script opcode #N$03 (move right).
W $BA7F,$02 Script opcode #N$01 (jump).
  $BA81,$02 Script address #R$BA7B.
N $BA83 Walk left.
N $BA83 #UDGTABLE {
. #PUSHS
. #FOR$00,$06||$n|
. #POKES$947A,$n;$948D,$n
. #LAYOUT$70,$94(*berk-left-$n)
. ||
. #POPS
. #FRAMES(berk-left-0,16;berk-left-1;berk-left-2;berk-left-3;berk-left-4;
. berk-left-5;berk-left-6)({ScreenshotImagePath}/berk-left)
. } UDGTABLE#
@ $BA83 label=BerkScript_WalkLeft
W $BA83,$02 Script opcode #N$0B (set direction left).
W $BA85,$02 Script opcode #N$12 (hold entity on the left).
N $BA87 Keep walking left.
@ $BA87 label=BerkScript_WalkLeft_Loop
  $BA87,$02 Graphic-layout pointer #R$9470.
N $BA89 Take a step to the left and repeat.
@ $BA89 label=BerkScript_WalkLeft_Step
W $BA89,$02 Script opcode #N$02 (move left).
W $BA8B,$02 Script opcode #N$01 (jump).
  $BA8D,$02 Script address #R$BA87.
N $BA8F Walk away, into the screen.
N $BA8F #UDGTABLE {
. #LAYOUT$78,$98(*berk-away-9878)
. #LAYOUT$87,$98(*berk-away-9887)
. #LAYOUT$96,$98(*berk-away-9896)
. #LAYOUT$A5,$98(*berk-away-98a5)
. #FRAMES(berk-away-9878,16;berk-away-9887;berk-away-9896;
. berk-away-98a5)({ScreenshotImagePath}/berk-away)
. } UDGTABLE#
@ $BA8F label=BerkScript_WalkAway
W $BA8F,$02 Script opcode #N$0D (set direction away).
W $BA91,$02 Script opcode #N$15 (jump if carrying).
  $BA93,$02 Script address #R$BACD.
N $BA95 Keep walking away.
@ $BA95 label=BerkScript_WalkAway_Loop
  $BA95,$02 Graphic-layout pointer #R$9878.
W $BA97,$02 Script opcode #N$04 (move away).
  $BA99,$02 Graphic-layout pointer #R$9887.
  $BA9B,$02 Graphic-layout pointer #R$9896.
W $BA9D,$02 Script opcode #N$04 (move away).
  $BA9F,$02 Graphic-layout pointer #R$98A5.
W $BAA1,$02 Script opcode #N$01 (jump).
  $BAA3,$02 Script address #R$BA95.
N $BAA5 Walk forwards, out of the screen.
N $BAA5 #UDGTABLE {
. #LAYOUT$06,$97(*berk-closer-9706)
. #LAYOUT$15,$97(*berk-closer-9715)
. #LAYOUT$24,$97(*berk-closer-9724)
. #LAYOUT$33,$97(*berk-closer-9733)
. #FRAMES(berk-closer-9706,16;berk-closer-9715;berk-closer-9724;
. berk-closer-9733)({ScreenshotImagePath}/berk-closer)
. } UDGTABLE#
@ $BAA5 label=BerkScript_WalkForwards
W $BAA5,$02 Script opcode #N$0E (set direction closer).
W $BAA7,$02 Script opcode #N$15 (jump if carrying).
  $BAA9,$02 Script address #R$BADF.
N $BAAB Keep walking forwards.
@ $BAAB label=BerkScript_WalkForwards_Loop
  $BAAB,$02 Graphic-layout pointer #R$9706.
W $BAAD,$02 Script opcode #N$05 (move closer).
  $BAAF,$02 Graphic-layout pointer #R$9715.
  $BAB1,$02 Graphic-layout pointer #R$9724.
W $BAB3,$02 Script opcode #N$05 (move closer).
  $BAB5,$02 Graphic-layout pointer #R$9733.
W $BAB7,$02 Script opcode #N$01 (jump).
  $BAB9,$02 Script address #R$BAAB.
N $BABB Push an entity away, into the screen.
@ $BABB label=BerkScript_PushAway
W $BABB,$02 Script opcode #N$08 (set script lock).
  $BABD,$02 Graphic-layout pointer #R$98BD.
W $BABF,$02 Script opcode #N$04 (move away).
  $BAC1,$02 Graphic-layout pointer #R$98C6.
  $BAC3,$02 Graphic-layout pointer #R$98CF.
  $BAC5,$02 Graphic-layout pointer #R$98D8.
W $BAC7,$02 Script opcode #N$09 (clear script lock).
W $BAC9,$02 Script opcode #N$01 (jump).
  $BACB,$02 Script address #R$B9CD.
N $BACD Walk away while carrying an entity.
@ $BACD label=BerkScript_WalkAwayCarrying
W $BACD,$02 Script opcode #N$11 (hold entity behind).
N $BACF Keep walking away with the entity.
@ $BACF label=BerkScript_WalkAwayCarrying_Loop
  $BACF,$02 Graphic-layout pointer #R$98BD.
W $BAD1,$02 Script opcode #N$04 (move away).
  $BAD3,$02 Graphic-layout pointer #R$98C6.
  $BAD5,$02 Graphic-layout pointer #R$98CF.
W $BAD7,$02 Script opcode #N$04 (move away).
  $BAD9,$02 Graphic-layout pointer #R$98D8.
W $BADB,$02 Script opcode #N$01 (jump).
  $BADD,$02 Script address #R$BACF.
N $BADF Berk is carrying something, so hold it in front of him.
@ $BADF label=BerkScript_WalkForwards_HoldInFront
W $BADF,$02 Script opcode #N$10 (hold entity in front).
N $BAE1 Walk forwards while carrying an entity.
@ $BAE1 label=BerkScript_WalkForwardsCarrying
  $BAE1,$02 Graphic-layout pointer #R$974E.
W $BAE3,$02 Script opcode #N$05 (move closer).
  $BAE5,$02 Graphic-layout pointer #R$975A.
  $BAE7,$02 Graphic-layout pointer #R$9766.
W $BAE9,$02 Script opcode #N$05 (move closer).
  $BAEB,$02 Graphic-layout pointer #R$9772.
W $BAED,$02 Script opcode #N$01 (jump).
  $BAEF,$02 Script address #R$BAE1.
N $BAF1 Push an entity to the right.
@ $BAF1 label=BerkScript_PushRight
W $BAF1,$02 Script opcode #N$0C (set direction right).
W $BAF3,$02 Script opcode #N$08 (set script lock).
  $BAF5,$02 Graphic-layout pointer #R$9220.
W $BAF7,$02 Script opcode #N$03 (move right).
W $BAF9,$02 Script opcode #N$09 (clear script lock).
  $BAFB,$02 Graphic-layout pointer #R$9220.
W $BAFD,$02 Script opcode #N$01 (jump).
  $BAFF,$02 Script address #R$BAF1.
N $BB01 Push an entity to the left.
@ $BB01 label=BerkScript_PushLeft
W $BB01,$02 Script opcode #N$0B (set direction left).
W $BB03,$02 Script opcode #N$08 (set script lock).
  $BB05,$02 Graphic-layout pointer #R$946A.
W $BB07,$02 Script opcode #N$02 (move left).
W $BB09,$02 Script opcode #N$09 (clear script lock).
  $BB0B,$02 Graphic-layout pointer #R$946A.
W $BB0D,$02 Script opcode #N$01 (jump).
  $BB0F,$02 Script address #R$BB01.
N $BB11 Pull the lever for the dumb waiter.
@ $BB11 label=BerkScript_DumbWaiterLever
W $BB11,$02 Script opcode #N$08 (set script lock).
  $BB13,$02 Graphic-layout pointer #R$9251.
  $BB15,$02 Graphic-layout pointer #R$9251.
W $BB17,$02 Script opcode #N$16 (start dumb waiter).
  $BB19,$02 Graphic-layout pointer #R$9245.
  $BB1B,$02 Graphic-layout pointer #R$9245.
W $BB1D,$02 Script opcode #N$01 (jump).
  $BB1F,$02 Script address #R$B9AD.
N $BB21 Pull the lever for the weight chain.
@ $BB21 label=BerkScript_WeightChainLever
W $BB21,$02 Script opcode #N$08 (set script lock).
  $BB23,$02 Graphic-layout pointer #R$9251.
  $BB25,$02 Graphic-layout pointer #R$9251.
W $BB27,$02 Script opcode #N$1B (raise weight).
  $BB29,$02 Graphic-layout pointer #R$9245.
  $BB2B,$02 Graphic-layout pointer #R$9245.
W $BB2D,$02 Script opcode #N$1B (raise weight).
W $BB2F,$02 Script opcode #N$01 (jump).
  $BB31,$02 Script address #R$B9AD.
N $BB33 Pull the lever to open the trap door.
@ $BB33 label=BerkScript_OpenTrapDoor
W $BB33,$02 Script opcode #N$08 (set script lock).
  $BB35,$02 Graphic-layout pointer #R$9269.
  $BB37,$02 Graphic-layout pointer #R$9269.
W $BB39,$02 Script opcode #N$1A (open trap door).
  $BB3B,$02 Graphic-layout pointer #R$925D.
W $BB3D,$02 Script opcode #N$01 (jump).
  $BB3F,$02 Script address #R$B9AD.
N $BB41 Pull the lever to close the trap door.
@ $BB41 label=BerkScript_CloseTrapDoor
W $BB41,$02 Script opcode #N$08 (set script lock).
  $BB43,$02 Graphic-layout pointer #R$925D.
  $BB45,$02 Graphic-layout pointer #R$925D.
W $BB47,$02 Script opcode #N$1C (close trap door).
  $BB49,$02 Graphic-layout pointer #R$9269.
W $BB4B,$02 Script opcode #N$01 (jump).
  $BB4D,$02 Script address #R$B9AD.
N $BB4F Walk away, into the open trap door.
@ $BB4F label=BerkScript_WalkAwayIntoTrapDoor
W $BB4F,$02 Script opcode #N$08 (set script lock).
W $BB51,$02 Script opcode #N$11 (hold entity behind).
  $BB53,$02 Graphic-layout pointer #R$9878.
W $BB55,$02 Script opcode #N$04 (move away).
  $BB57,$02 Graphic-layout pointer #R$9887.
W $BB59,$02 Script opcode #N$01 (jump).
  $BB5B,$02 Script address #R$BB99.
N $BB5D Walk forwards into the open trap door.
@ $BB5D label=BerkScript_WalkForwardsIntoTrapDoor
W $BB5D,$02 Script opcode #N$08 (set script lock).
W $BB5F,$02 Script opcode #N$0E (set direction closer).
W $BB61,$02 Script opcode #N$15 (jump if carrying).
  $BB63,$02 Script address #R$BB6F.
  $BB65,$02 Graphic-layout pointer #R$9706.
W $BB67,$02 Script opcode #N$05 (move closer).
  $BB69,$02 Graphic-layout pointer #R$9715.
W $BB6B,$02 Script opcode #N$01 (jump).
  $BB6D,$02 Script address #R$BB99.
N $BB6F Berk is carrying something, so hold it in front of him.
@ $BB6F label=BerkScript_WalkForwardsIntoTrapDoor_HoldInFront
W $BB6F,$02 Script opcode #N$10 (hold entity in front).
N $BB71 Walk forwards into the open trap door while carrying an entity.
@ $BB71 label=BerkScript_WalkForwardsIntoTrapDoor_Carrying
  $BB71,$02 Graphic-layout pointer #R$974E.
W $BB73,$02 Script opcode #N$05 (move closer).
  $BB75,$02 Graphic-layout pointer #R$975A.
W $BB77,$02 Script opcode #N$01 (jump).
  $BB79,$02 Script address #R$BB99.
N $BB7B Walk right, into the open trap door.
@ $BB7B label=BerkScript_WalkRightIntoTrapDoor
W $BB7B,$02 Script opcode #N$08 (set script lock).
W $BB7D,$02 Script opcode #N$0C (set direction right).
W $BB7F,$02 Script opcode #N$13 (hold entity on the right).
  $BB81,$02 Graphic-layout pointer #R$9226.
W $BB83,$02 Script opcode #N$03 (move right).
  $BB85,$02 Graphic-layout pointer #R$9226.
W $BB87,$02 Script opcode #N$03 (move right).
  $BB89,$02 Graphic-layout pointer #R$9226.
W $BB8B,$02 Script opcode #N$03 (move right).
  $BB8D,$02 Graphic-layout pointer #R$9226.
W $BB8F,$02 Script opcode #N$03 (move right).
  $BB91,$02 Graphic-layout pointer #R$9226.
W $BB93,$02 Script opcode #N$03 (move right).
W $BB95,$02 Script opcode #N$10 (hold entity in front).
N $BB97 Fall into the open trap door.
@ $BB97 label=BerkScript_FallIntoTrapDoor
  $BB97,$02 Graphic-layout pointer #R$9706.
N $BB99 Every way into the trap door ends up here.
@ $BB99 label=BerkScript_FallIntoTrapDoor_Fall
W $BB99,$02 Script opcode #N$1D (fall through trap door).
N $BB9B Keep the same picture until the fall is over.
@ $BB9B label=BerkScript_FallIntoTrapDoor_Loop
  $BB9B,$02 Graphic-layout pointer #R$963B.
W $BB9D,$02 Script opcode #N$01 (jump).
  $BB9F,$02 Script address #R$BB9B.
N $BBA1 Hold the entity in front of Berk, ready to tip it up.
@ $BBA1 label=BerkScript_Tip
W $BBA1,$02 Script opcode #N$08 (set script lock).
W $BBA3,$02 Script opcode #N$10 (hold entity in front).
N $BBA5 Tip up the held entity, then turn it the right way up again.
@ $BBA5 label=BerkScript_TipHeldEntity
  $BBA5,$02 Graphic-layout pointer #R$9742.
W $BBA7,$02 Script opcode #N$1E (tilt held container).
N $BBA9 #R$EDBD comes back here until everything has fallen out.
@ $BBA9 label=BerkScript_TipHeldEntity_Empty
  $BBA9,$02 Graphic-layout pointer #R$9742.
W $BBAB,$02 Script opcode #N$1F (empty held container).
  $BBAD,$02 Graphic-layout pointer #R$9742.
  $BBAF,$02 Graphic-layout pointer #R$9742.
  $BBB1,$02 Graphic-layout pointer #R$9742.
W $BBB3,$02 Script opcode #N$1E (tilt held container).
  $BBB5,$02 Graphic-layout pointer #R$9742.
W $BBB7,$02 Script opcode #N$20 (turn held container upright).
N $BBB9 Finished tipping, so return to idling.
@ $BBB9 label=BerkScript_TipHeldEntity_Finish
W $BBB9,$02 Script opcode #N$01 (jump).
  $BBBB,$02 Script address #R$B9AD.
N $BBBD Berk has been flung, and is holding something.
@ $BBBD label=BerkScript_Flung
W $BBBD,$02 Script opcode #N$10 (hold entity in front).
N $BBBF Let go of the held entity after Berk has been flung by #R$EA73.
@ $BBBF label=BerkScript_Flung_LetGo
W $BBBF,$02 Script opcode #N$18 (let go of held entity).
N $BBC1 Spin Berk round after being flung, then return to idling.
@ $BBC1 label=BerkScript_Flung_Spin
  $BBC1,$02 Graphic-layout pointer #R$963B.
  $BBC3,$02 Graphic-layout pointer #R$9226.
  $BBC5,$02 Graphic-layout pointer #R$963B.
  $BBC7,$02 Graphic-layout pointer #R$9470.
  $BBC9,$02 Graphic-layout pointer #R$9878.
  $BBCB,$02 Graphic-layout pointer #R$9226.
  $BBCD,$02 Graphic-layout pointer #R$9BC1.
  $BBCF,$02 Graphic-layout pointer #R$9470.
  $BBD1,$02 Graphic-layout pointer #R$9C06.
  $BBD3,$02 Graphic-layout pointer #R$9226.
  $BBD5,$02 Graphic-layout pointer #R$9BC1.
  $BBD7,$02 Graphic-layout pointer #R$9226.
  $BBD9,$02 Graphic-layout pointer #R$9C06.
W $BBDB,$02 Script opcode #N$01 (jump).
W $BBDD,$02 Script address #R$B9AD.
@ $BBDF label=Ghost_StepsLeft
  $BBDF,$01 How many steps the ghost has left in the same direction.
N $BBE0 The ghost comes out of the trap door.
@ $BBE0 label=GhostScript_LeaveTrapDoor
W $BBE0,$02 Graphic-layout pointer #R$BDC3.
W $BBE2,$02 Script opcode #N$31 (raise the ghost).
W $BBE4,$02 Graphic-layout pointer #R$BDC3.
W $BBE6,$02 Script opcode #N$31 (raise the ghost).
W $BBE8,$02 Graphic-layout pointer #R$BDC3.
W $BBEA,$02 Script opcode #N$31 (raise the ghost).
W $BBEC,$02 Graphic-layout pointer #R$BDC3.
W $BBEE,$02 Script opcode #N$31 (raise the ghost).
W $BBF0,$02 Graphic-layout pointer #R$BDC3.
W $BBF2,$02 Script opcode #N$32 (the ghost leaves the trap door).
N $BBF4 The ghost floats around.
@ $BBF4 label=GhostScript_Move
W $BBF4,$02 Graphic-layout pointer #R$BDC3.
W $BBF6,$02 Script opcode #N$34 (move the ghost).
W $BBF8,$02 Script opcode #N$01 (jump).
W $BBFA,$02 Script address #R$BBF4.
N $BBFC The ghost has caught Berk, and flings him.
@ $BBFC label=GhostScript_CatchBerk
W $BBFC,$02 Graphic-layout pointer #R$BDD0.
W $BBFE,$02 Graphic-layout pointer #R$BDD0.

b $BC00 Data: Ghost Scripts (Continued)
@ $BC00 label=Data_GhostScripts_Continued
D $BC00 The rest of the ghost's scripts, which start at #R$BBE0.
W $BC00,$02 Graphic-layout pointer #R$BDC3.
W $BC02,$02 Script opcode #N$35 (the ghost flings Berk).
W $BC04,$02 Graphic-layout pointer #R$BDC3.
W $BC06,$02 Graphic-layout pointer #R$BDC3.
W $BC08,$02 Graphic-layout pointer #R$BDC3.
W $BC0A,$02 Script opcode #N$01 (jump).
W $BC0C,$02 Script address #R$BBF4.
N $BC0E The ghost has been given what it wanted, so it leaves.
@ $BC0E label=GhostScript_Leave
W $BC0E,$02 Graphic-layout pointer #R$BDC3.
W $BC10,$02 Script opcode #N$33 (remove the ghost).

c $BC12 Update Ghost
@ $BC12 label=Update_Ghost
D $BC12 Moves the ghost, or checks whether one should come out of the trap door.
. It only appears for Super Berk.
  $BC12,$05 Return if this is Learner Berk (#R$72A9).
  $BC17,$08 Jump to #R$BDA0 if the ghost isn't out (type #N$22 at #R$9001).
  $BC1F,$06 Fetch the ghost's place in its script (#R$72D9).
  $BC25,$03 Call #R$BC2F to run the script.
  $BC28,$06 Store the ghost's new place in its script (#R$72D9).
  $BC2E,$01 Return.

c $BC2F Run Ghost Script
@ $BC2F label=Run_GhostScript
D $BC2F Runs the next instruction of the ghost's script.
R $BC2F O:IX Address of the ghost's state data
  $BC2F,$04 Point #REGix at the ghost (#R$9001).
  $BC33,$03 Jump to #R$EC2E to run the next script instruction.

c $BC36 Script Routine: (#N$31) Raise Ghost
@ $BC36 label=Script_RaiseGhost
D $BC36 Moves the ghost up out of the trap door.
R $BC36 IX Address of the ghost's state data
  $BC36,$0C Move the ghost up two characters.
  $BC42,$03 Jump to #R$EC2E to run the next script instruction.

c $BC45 Script Routine: (#N$32) Ghost Leaves Trap Door
@ $BC45 label=Script_GhostLeavesTrapDoor
D $BC45 The ghost is clear of the trap door, so it can be opened and closed
. again.
R $BC45 IX Address of the ghost's state data
  $BC45,$08 Unlock the trap door (bit #N$04 of #R$72B3).
  $BC4D,$04 Move the ghost to depth #N($05), in front of everything else.
  $BC51,$03 Jump to #R$EC2E to run the next script instruction.

c $BC54 Script Routine: (#N$35) Ghost Flings Berk
@ $BC54 label=Script_GhostFlingsBerk
D $BC54 The ghost has caught Berk.
  $BC54,$03 Call #R$EA73 to fling Berk to a random position.
  $BC57,$03 Jump to #R$EC2E to run the next script instruction.

b $BC5A Data: Ghost Starting State
@ $BC5A label=Data_GhostStartingState
D $BC5A The first #N($000A,$04,$04) bytes of the ghost's state data. #R$BC64
. copies them to #R$9001 when the ghost goes.
  $BC5A,$0A

c $BC64 Script Routine: (#N$33) Remove Ghost
@ $BC64 label=Script_RemoveGhost
D $BC64 The ghost has been given what it wanted, so it disappears.
  $BC64,$05 Call #R$EA52 to flash the screen #COLOUR$36.
  $BC69,$06 Write the ghost's layout (#R$BDC3) to its script at #R$BBF4.
  $BC6F,$04 Remove the ghost.
  $BC73,$0C Copy its starting state (#R$BC5A) to #R$9001, using #REGde without
. changing it.
  $BC7F,$01 Restore #REGde from the stack.
  $BC80,$01 Return.

c $BC81 Script Routine: (#N$34) Move Ghost
@ $BC81 label=Script_MoveGhost
D $BC81 Moves the ghost around the cave until it touches Berk.
R $BC81 IX Address of the ghost's state data
  $BC81,$06 Call #R$BD72, and jump to #R$BCB5 if the ghost isn't touching Berk.
N $BC87 The ghost has caught Berk. It takes what Berk is holding if bit #N$07 of
. its flags byte 2 is set, such as a worm, a slimy or an eyeball.
  $BC87,$04 Point #REGiy at Berk (#R$909B).
  $BC8B,$04 Lock Berk's script, so that he can't be controlled.
  $BC8F,$06 Jump to #R$BCAF if Berk isn't carrying anything.
  $BC95,$04 Point #REGiy at the entity he's holding (#R$72AC).
  $BC99,$06 Jump to #R$BCAF if the ghost won't take it.
  $BC9F,$04 Remove the entity.
  $BCA3,$06 Make Berk let go of it, by changing his place in his script
. (#R$72B1) to #R$BA35.
  $BCA9,$06 Run the ghost's leaving script (#R$BC0E).
N $BCAF Berk has nothing for the ghost, so he gets flung.
@ $BCAF label=Script_MoveGhost_CatchBerk
  $BCAF,$06 Run the ghost's catch-Berk script (#R$BBFC).
N $BCB5 The ghost isn't touching Berk. It stays where it is three times in ten.
@ $BCB5 label=Script_MoveGhost_Wander
  $BCB5,$0A Call #R$EAE5 to pick a random number up to #N$09. If it's less than
. #N($03), jump to #R$EC2E to run the next script instruction.
  $BCBF,$06 Jump to #R$BCCA if there are any steps left in this direction
. (#R$BBDF).
  $BCC5,$03 Call #R$BD3C to pick a new direction.
  $BCC8,$02 Jump to #R$BCCE.
N $BCCA The ghost carries on in the same direction.
@ $BCCA label=Script_MoveGhost_CountStep
  $BCCA,$04 Take one off the steps which are left.
N $BCCE Each direction has its own bit, so the ghost can move diagonally.
@ $BCCE label=Script_MoveGhost_Move
  $BCCE,$03 Fetch the ghost's direction.
  $BCD1,$05 Call #R$BCE8 if it's moving right.
  $BCD6,$05 Call #R$BCFD if it's moving left.
  $BCDB,$05 Call #R$BD27 if it's moving down.
  $BCE0,$05 Call #R$BD12 if it's moving up.
  $BCE5,$03 Jump to #R$EC2E to run the next script instruction.
N $BCE8 Move the ghost right.
@ $BCE8 label=MoveGhost_Right
  $BCE8,$01 Stash the direction on the stack.
  $BCE9,$07 Jump to #R$BCF5 if there's room to move (right edge less than
. #N$FC).
  $BCF0,$03 Call #R$BD3C to pick a new direction.
  $BCF3,$02 Jump to #R$BCFB.
N $BCF5 There is room to move.
@ $BCF5 label=MoveGhost_Right_Step
  $BCF5,$06 Move the ghost right one character.
N $BCFB The ghost has moved, or it's at the edge.
@ $BCFB label=MoveGhost_Right_Finish
  $BCFB,$01 Restore the direction from the stack.
  $BCFC,$01 Return.
N $BCFD Move the ghost left.
@ $BCFD label=MoveGhost_Left
  $BCFD,$01 Stash the direction on the stack.
  $BCFE,$07 Jump to #R$BD0A if there's room to move (left edge at least #N$22).
  $BD05,$03 Call #R$BD3C to pick a new direction.
  $BD08,$02 Jump to #R$BD10.
N $BD0A There is room to move.
@ $BD0A label=MoveGhost_Left_Step
  $BD0A,$06 Move the ghost left one character.
N $BD10 The ghost has moved, or it's at the edge.
@ $BD10 label=MoveGhost_Left_Finish
  $BD10,$01 Restore the direction from the stack.
  $BD11,$01 Return.
N $BD12 Move the ghost up.
@ $BD12 label=MoveGhost_Up
  $BD12,$01 Stash the direction on the stack.
  $BD13,$07 Jump to #R$BD1F if there's room to move (top edge at least #N$14).
  $BD1A,$03 Call #R$BD3C to pick a new direction.
  $BD1D,$02 Jump to #R$BD25.
N $BD1F There is room to move.
@ $BD1F label=MoveGhost_Up_Step
  $BD1F,$06 Move the ghost up one character.
N $BD25 The ghost has moved, or it's at the edge.
@ $BD25 label=MoveGhost_Up_Finish
  $BD25,$01 Restore the direction from the stack.
  $BD26,$01 Return.
N $BD27 Move the ghost down.
@ $BD27 label=MoveGhost_Down
  $BD27,$01 Stash the direction on the stack.
  $BD28,$07 Jump to #R$BD34 if there's room to move (bottom edge less than
. #N$24).
  $BD2F,$03 Call #R$BD3C to pick a new direction.
  $BD32,$02 Jump to #R$BD3A.
N $BD34 There is room to move.
@ $BD34 label=MoveGhost_Down_Step
  $BD34,$06 Move the ghost down one character.
N $BD3A The ghost has moved, or it's at the edge.
@ $BD3A label=MoveGhost_Down_Finish
  $BD3A,$01 Restore the direction from the stack.
  $BD3B,$01 Return.

c $BD3C Pick Ghost Direction
@ $BD3C label=Pick_GhostDirection
D $BD3C Picks a random direction for the ghost, and how long to keep to it.
R $BD3C IX Address of the ghost's state data
  $BD3C,$0A Call #R$EAE5 to pick the number of steps (#R$BBDF), from #N$05 to
. #N$0E.
  $BD46,$09 Call #R$EAE5 to pick down (bit #N$02) or up (bit #N$03).
  $BD4F,$06 Call #R$EAE5 to pick a random number from #N$01 to #N$04.
  $BD55,$04 Jump to #R$BD5D to head for Berk if it's #N$03 or #N$04.
N $BD59 The random number would also choose left or right here, but the next
. instruction loses it. The ghost only moves up or down.
  $BD59,$02 Use only the vertical direction.
  $BD5B,$02 Jump to #R$BD6E.
N $BD5D The ghost moves towards Berk as well as up or down.
@ $BD5D label=Pick_GhostDirection_HeadForBerk
  $BD5D,$0A Jump to #R$BD6B if the ghost isn't to the left of Berk (#R$7303).
  $BD67,$02 Add right (bit #N$00) to its direction.
  $BD69,$02 Jump to #R$BD6D.
N $BD6B Berk is to the left of the ghost.
@ $BD6B label=Pick_GhostDirection_Left
  $BD6B,$02 Add left (bit #N$01) to its direction.
N $BD6D The direction towards Berk is ready.
@ $BD6D label=Pick_GhostDirection_Fetch
  $BD6D,$01 Fetch the finished direction.
N $BD6E Both kinds of direction finish here.
@ $BD6E label=Pick_GhostDirection_Store
  $BD6E,$03 Store the ghost's new direction.
  $BD71,$01 Return.

c $BD72 Test Ghost Touching Berk
@ $BD72 label=Test_GhostTouchingBerk
D $BD72 Checks whether the ghost overlaps Berk. He's safe at depth #N$00.
R $BD72 IX Address of the ghost's state data
R $BD72 O:A #N$00 if the ghost is touching Berk
  $BD72,$08 Return if the ghost is to the right of Berk (#R$7304), or only just
. touching him.
  $BD7A,$07 Return if the ghost is to the left of Berk (#R$7303).
  $BD81,$03 Fetch the bottom of the ghost.
  $BD84,$04 Point #REGiy at Berk (#R$909B).
  $BD88,$03 Fetch the bottom of Berk.
  $BD8B,$04 Return if the ghost is above him.
  $BD8F,$07 Return if the ghost is below him, or level with his feet.
  $BD96,$06 Jump to #R$BD9E if Berk isn't at depth #N$00 (#R$7305).
  $BD9C,$01 Berk is safe, so return a value other than #N$00.
  $BD9D,$01 Return.
N $BD9E The ghost is touching Berk.
@ $BD9E label=Test_GhostTouchingBerk_Touching
  $BD9E,$01 Return #N$00.
  $BD9F,$01 Return.
N $BDA0 #R$BC12 jumps here when the ghost isn't out. While the trap door is open
. there is a one in #N$3C chance in each frame that it appears.
@ $BDA0 label=Start_Ghost
  $BDA0,$06 Return if the trap door is closed (bit #N$01 of #R$72B3).
  $BDA6,$07 Call #R$EAE5 to pick a random number from #N$00 to #N($3B), and
. return unless it's #N$00.
N $BDAD #HTML(#AUDIO0(game-event.wav)(#INCLUDE(GameEvent)))
  $BDAD,$05 Call #R$F8F9 to choose sound #N($08), whatever else is waiting.
  $BDB2,$05 Lock the trap door while the ghost comes through it (bit #N$04 of
. #R$72B3).
  $BDB7,$06 Point the ghost's script (#R$72D9) at #R$BBE0.
  $BDBD,$05 Bring out the ghost (type #N$22).
  $BDC2,$01 Return.

b $BDC3 Graphic Layout: Ghost
@ $BDC3 label=GraphicLayout_Ghost
D $BDC3 The ghost, used by its scripts at #R$BBE0. It's followed by "BOO"
. (#R$BDD0), and then the parts which the ghost is made of.
N $BDC3 The ghost, switching between its two frames (#R$BDE8 and #R$BE03).
N $BDC3 #UDGTABLE {
. #LAYOUT$E8,$BD,$00,$04(*ghost-bde8)
. #LAYOUT$03,$BE,$00,$04(*ghost-be03)
. #FRAMES(ghost-bde8,16;ghost-be03)({ScreenshotImagePath}/layout-bdc3)
. } UDGTABLE#
  $BDC3,$02 Set the graphic set to #GRAPHICSET(#PEEK(#PC+$01)).
  $BDC5,$09,$09 Increment the index and jump to one of #R$BDE8, #R$BE03,
. #R$BDE8.
  $BDCE,$02 Unused, as it's past the end of the list.
N $BDD0 BOO.
N $BDD0 #UDGTABLE { #LAYOUT$D0,$BD(layout-bdd0) } UDGTABLE#
@ $BDD0 label=GraphicLayout_GhostBoo
  $BDD0,$02 Set the graphic set to #GRAPHICSET(#PEEK(#PC+$01)).
  $BDD2,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $BDD5,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $BDD8,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $BDDB,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $BDDE,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $BDE1,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $BDE4,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $BDE7,$01 Load the stored coordinates and return.
N $BDE8 Ghost frame #N$01.
N $BDE8 #UDGTABLE { #LAYOUT$E8,$BD,$00,$04(layout-bde8) } UDGTABLE#
@ $BDE8 label=GraphicLayout_Ghost_FirstFrame
  $BDE8,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $BDEB,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $BDEE,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $BDF1,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $BDF4,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $BDF7,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $BDFA,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $BDFD,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $BE00,$03 Jump to the layout at #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100).
N $BE03 Ghost frame #N$02.
N $BE03 #UDGTABLE { #LAYOUT$03,$BE,$00,$04(layout-be03) } UDGTABLE#
@ $BE03 label=GraphicLayout_Ghost_SecondFrame
  $BE03,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $BE06,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $BE09,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $BE0C,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $BE0F,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $BE12,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $BE15,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $BE18,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
N $BE1B Ghost body.
N $BE1B #UDGTABLE { #LAYOUT$1B,$BE,$00,$04(layout-be1b) } UDGTABLE#
@ $BE1B label=GraphicLayout_GhostBody
  $BE1B,$05 Set the next graphic index from a random list.
  $BE20,$03 Draw a random tile from the list at #R$BE1B with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $BE23,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $BE26,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $BE29,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $BE2C,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $BE2F,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $BE32,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $BE35,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $BE38,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $BE3B,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $BE3E,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $BE41,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $BE44,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $BE47,$0B,$0B Increment the index and jump to one of #R$BE52, #R$BE59,
. #R$BE52, #R$BE63.
N $BE52 Ghost tail pointing down.
N $BE52 #UDGTABLE { #LAYOUT$52,$BE,$00,$04(layout-be52) } UDGTABLE#
@ $BE52 label=GraphicLayout_GhostTailDown
  $BE52,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $BE55,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $BE58,$01 Load the stored coordinates and return.
N $BE59 Ghost tail pointing left.
N $BE59 #UDGTABLE { #LAYOUT$59,$BE,$00,$04(layout-be59) } UDGTABLE#
@ $BE59 label=GraphicLayout_GhostTailLeft
  $BE59,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $BE5C,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $BE5F,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $BE62,$01 Load the stored coordinates and return.
N $BE63 Ghost tail pointing right.
N $BE63 #UDGTABLE { #LAYOUT$63,$BE,$00,$04(layout-be63) } UDGTABLE#
@ $BE63 label=GraphicLayout_GhostTailRight
  $BE63,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $BE66,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $BE69,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $BE6C,$01 Load the stored coordinates and return.

b $BE6D Data: Bird Scripts
@ $BE6D label=Data_BirdScripts
D $BE6D The bird's scripts. They are chosen by #R$BEE6, #R$BF8F, #R$BFBF,
. #R$BFEA and #R$C000.
N $BE6D Wait below the trap door, then come out.
N $BE6D #UDGTABLE {
. #PUSHS
. #FOR$00,$03||$n|
. #POKES$C13B,$n
. #LAYOUT$02,$C1(*bird-flying-$n)
. ||
. #POPS
. #FRAMES(bird-flying-0,16;bird-flying-1;bird-flying-2;
. bird-flying-3)({ScreenshotImagePath}/bird-flying)
. } UDGTABLE#
  $BE6D,$02 Graphic-layout pointer #R$C102.
W $BE6F,$02 Script opcode #N$21 (start loop).
  $BE71,$02 Loop count #N$09 (#R$EC53 reads only the low byte).
  $BE73,$02 Graphic-layout pointer #R$C102.
W $BE75,$02 Script opcode #N$22 (end loop).
W $BE77,$02 Script opcode #N$28 (the bird comes out).
N $BE79 Fly up from the trap door.
@ $BE79 label=BirdScript_FlyUp
  $BE79,$02 Graphic-layout pointer #R$C102.
W $BE7B,$02 Script opcode #N$24 (move the bird up).
W $BE7D,$02 Script opcode #N$01 (jump).
W $BE7F,$02 Jump to script address #R$BE79.
N $BE81 Fly left.
@ $BE81 label=BirdScript_FlyLeft
  $BE81,$02 Graphic-layout pointer #R$C102.
W $BE83,$02 Script opcode #N$26 (move the bird left).
W $BE85,$02 Script opcode #N$01 (jump).
W $BE87,$02 Jump to script address #R$BE81.
N $BE89 Fly right.
@ $BE89 label=BirdScript_FlyRight
  $BE89,$02 Graphic-layout pointer #R$C102.
W $BE8B,$02 Script opcode #N$25 (move the bird right).
W $BE8D,$02 Script opcode #N$01 (jump).
W $BE8F,$02 Jump to script address #R$BE89.
N $BE91 Lay an egg after being hit. The bird flies to the right first, and
. #R$BF68 changes how far.
N $BE91 #UDGTABLE {
. #PUSHS
. #FOR$00,$03||$n|
. #POKES$C13B,$n
. #LAYOUT$2F,$C1(*bird-c12f-$n)
. ||
. #FOR$00,$03||$n|
. #POKES$C13B,$n
. #LAYOUT$19,$C1(*bird-c119-$n)
. ||
. #FOR$00,$03||$n|
. #POKES$C13B,$n
. #LAYOUT$24,$C1(*bird-c124-$n)
. ||
. #POPS
. #FRAMES(bird-c12f-0,16;bird-c12f-1;bird-c12f-2;bird-c12f-3;bird-c119-0;
. bird-c119-1;bird-c119-2;bird-c119-3;bird-c124-0;bird-c124-1;bird-c124-2;
. bird-c124-3)({ScreenshotImagePath}/bird-laying-egg)
. } UDGTABLE#
@ $BE91 label=BirdScript_LayEgg
W $BE91,$02 Script opcode #N$21 (start loop).
  $BE93,$02 Loop count #N$14 (#R$EC53 reads only the low byte).
  $BE95,$02 Graphic-layout pointer #R$C12F.
W $BE97,$02 Script opcode #N$22 (end loop).
W $BE99,$02 Script opcode #N$21 (start loop).
N $BE9B How far the bird flies before it lays the egg.
@ $BE9B label=BirdScript_LayEgg_Distance
  $BE9B,$02 Loop count #N$12 (rewritten by #R$BF68). #R$EC53 reads the low
. byte.
  $BE9D,$02 Graphic-layout pointer #R$C12F.
W $BE9F,$02 Script opcode #N$25 (move the bird right).
W $BEA1,$02 Script opcode #N$22 (end loop).
W $BEA3,$02 Script opcode #N$21 (start loop).
  $BEA5,$02 Loop count #N$28 (#R$EC53 reads only the low byte).
  $BEA7,$02 Graphic-layout pointer #R$C119.
W $BEA9,$02 Script opcode #N$22 (end loop).
W $BEAB,$02 Script opcode #N$21 (start loop).
  $BEAD,$02 Loop count #N$0A (#R$EC53 reads only the low byte).
  $BEAF,$02 Graphic-layout pointer #R$C124.
W $BEB1,$02 Script opcode #N$22 (end loop).
W $BEB3,$02 Script opcode #N$27 (lay an egg).
W $BEB5,$02 Script opcode #N$01 (jump).
W $BEB7,$02 Jump to script address #R$BE81.
N $BEB9 Fly down through the trap door.
@ $BEB9 label=BirdScript_FlyDown
  $BEB9,$02 Graphic-layout pointer #R$C102.
W $BEBB,$02 Script opcode #N$29 (move the bird down).
W $BEBD,$02 Script opcode #N$01 (jump).
W $BEBF,$02 Jump to script address #R$BEB9.
N $BEC1 Leave after being hit.
@ $BEC1 label=BirdScript_Leave
W $BEC1,$02 Script opcode #N$21 (start loop).
  $BEC3,$02 Loop count #N$10 (#R$EC53 reads only the low byte).
  $BEC5,$02 Graphic-layout pointer #R$C12F.
W $BEC7,$02 Script opcode #N$22 (end loop).
W $BEC9,$02 Script opcode #N$01 (jump).
W $BECB,$02 Jump to script address #R$BE89.

c $BECD Update Bird
@ $BECD label=Update_Bird
D $BECD Updates the pan, and then moves the bird if it's the active creature.
  $BECD,$03 Call #R$C095 to heat or cool the pan.
  $BED0,$06 Return unless the bird is the active creature (#R$72AF).
  $BED6,$06 Fetch the bird's place in its script (#R$72D5).
  $BEDC,$03 Call #R$BEE6 to move the bird.
  $BEDF,$06 Store the bird's new place in its script (#R$72D5).
  $BEE5,$01 Return.

c $BEE6 Move Bird
@ $BEE6 label=Move_Bird
D $BEE6 Brings the bird out of the trap door, and makes it lay an egg each time
. something is thrown at it.
R $BEE6 O:IX Address of the bird's state data
  $BEE6,$03 Point #REGhl at the task two flags (#R$72B5).
  $BEE9,$07 Jump to #R$BEF6 if this is task #N$02 (#R$72AE).
  $BEF0,$04 Jump to #R$BEF6 if the bird hasn't been hit (bit #N$01).
  $BEF4,$02 The eggs aren't needed in the other tasks, so make the bird leave
. (bit #N$02).
N $BEF6 A broken egg is only shown for a moment.
@ $BEF6 label=Move_Bird_TestBrokenEgg
  $BEF6,$04 Jump to #R$BF07 if no egg has landed on the floor (bit #N$03).
  $BEFA,$02 Note that this has been dealt with.
  $BEFC,$06 Change the egg's layout (#R$8FD7(#N$8FE1)) back to a whole egg
. (#R$9DB3).
  $BF02,$05 Hide the egg (bit #N$07 of its type at #R$8FD7).
N $BF07 Until the bird is out, what it does depends on the trap door.
@ $BF07 label=Move_Bird_TestTrapDoor
  $BF07,$04 Point #REGix at the bird (#R$8FE5).
  $BF0B,$03 Fetch the bird's place in its script (#R$72CF).
  $BF0E,$07 Jump to #R$BF50 if the bird is out in the cave (bit #N$07 of
. #R$72B3).
  $BF15,$06 Jump to #R$BF21 if the bird is hidden (bit #N$07 of its type).
  $BF1B,$04 Jump to #R$BF2B if the trap door has been closed (bit #N$01).
  $BF1F,$02 Jump to #R$BF50.
N $BF21 The bird waits below for the trap door to be opened.
@ $BF21 label=Move_Bird_Wait
  $BF21,$03 Return if the trap door is closed.
  $BF24,$04 Show the bird.
  $BF28,$03 Jump to #R$EC2E to run the next script instruction.
N $BF2B The bird has gone, or the trap door was closed before it came out.
. Another creature can be chosen now.
@ $BF2B label=Move_Bird_Reset
  $BF2B,$04 Hide the bird.
  $BF2F,$05 It's no longer out in the cave.
  $BF34,$04 There is no active creature (#R$72AF).
  $BF38,$06 Go back to the start of the bird's script (#R$BE6D).
  $BF3E,$01 Return.
N $BF3F The bird has flown back down through the trap door.
@ $BF3F label=Move_Bird_Gone
  $BF3F,$05 Unlock the trap door (bit #N$04 of #R$72B3).
  $BF44,$05 Wait for #N$28 frames before the next creature (#R$72F2).
  $BF49,$05 The bird can stay the next time it comes out.
  $BF4E,$02 Jump to #R$BF2B.
N $BF50 The bird lays an egg when it has been hit.
@ $BF50 label=Move_Bird_TestHit
  $BF50,$08 Jump to #R$EC2E to run the next script instruction if the bird
. hasn't been hit (bit #N$01 of #R$72B5).
  $BF58,$05 Note that this has been dealt with.
  $BF5D,$04 Jump to #R$BF71 if it's time for the bird to leave (bit #N$02).
  $BF61,$0A Call #R$EAE5 to pick how far the bird flies before it lays the egg
. (#R$BE9B), from #N$16 to #N$2D.
  $BF6B,$06 Run the bird's lay-an-egg script (#R$BE91).
N $BF71 The bird won't lay any more eggs.
@ $BF71 label=Move_Bird_Leave
  $BF71,$06 Run the bird's leaving script (#R$BEC1).

c $BF77 Script Routine: (#N$28) Bird Comes Out
@ $BF77 label=Script_BirdComesOut
D $BF77 The bird has started to come through the trap door.
  $BF77,$01 Stash the script position on the stack.
  $BF78,$05 The bird is out in the cave (bit #N$07 of #R$72B3).
  $BF7D,$02 Lock the trap door while it comes through (bit #N$04).
  $BF7F,$07 Jump to #R$BF8B if the bird hasn't laid #N$04 eggs yet (#R$72C0).
  $BF86,$05 Make it leave straight away (bit #N$02 of #R$72B5).
N $BF8B The flags are ready.
@ $BF8B label=Script_BirdComesOut_Finish
  $BF8B,$01 Restore the script position from the stack.
  $BF8C,$03 Jump to #R$EC2E to run the next script instruction.

c $BF8F Script Routine: (#N$24) Move Bird Up
@ $BF8F label=Script_MoveBirdUp
D $BF8F Moves the bird up from the trap door to the height it flies at.
R $BF8F IX Address of the bird's state data
  $BF8F,$04 Work out where the top of the bird will be.
  $BF93,$04 Jump to #R$BFAC if it's high enough (#N$15).
  $BF97,$04 Jump to #R$BFA3 if it isn't clear of the trap door (#N$1B).
  $BF9B,$08 Unlock the trap door (bit #N$04 of #R$72B3).
N $BFA3 The bird has further to go.
@ $BFA3 label=Script_MoveBirdUp_Step
  $BFA3,$06 Move the bird up one character.
  $BFA9,$03 Jump to #R$EC2E to run the next script instruction.
N $BFAC The bird is high enough to start flying around.
@ $BFAC label=Script_MoveBirdUp_Top
  $BFAC,$07 Jump to #R$BFB9 if it isn't time for the bird to leave (bit #N$02 of
. #R$72B5).
  $BFB3,$06 Run the bird's fly-down script (#R$BEB9).
N $BFB9 The bird can stay.
@ $BFB9 label=Script_MoveBirdUp_FlyLeft
  $BFB9,$06 Run the bird's fly-left script (#R$BE81).

c $BFBF Script Routine: (#N$29) Move Bird Down
@ $BFBF label=Script_MoveBirdDown
D $BFBF Moves the bird down through the trap door, as long as it's open.
R $BFBF IX Address of the bird's state data
  $BFBF,$07 Jump to #R$BFE4 if the trap door isn't open (bit #N$01 of #R$72B3).
  $BFC6,$04 Work out where the top of the bird will be.
  $BFCA,$05 Jump to #R$BF3F if it has gone (#N$27).
  $BFCF,$04 Jump to #R$BFDB if it hasn't reached the trap door (#N$1B).
  $BFD3,$08 Lock the trap door while the bird goes through it (bit #N$04).
N $BFDB The bird has further to go.
@ $BFDB label=Script_MoveBirdDown_Step
  $BFDB,$06 Move the bird down one character.
  $BFE1,$03 Jump to #R$EC2E to run the next script instruction.
N $BFE4 The trap door is closed, so the bird has to go back up.
@ $BFE4 label=Script_MoveBirdDown_FlyUp
  $BFE4,$06 Run the bird's fly-up script (#R$BE79).

c $BFEA Script Routine: (#N$25) Move Bird Right
@ $BFEA label=Script_MoveBirdRight
D $BFEA Moves the bird right, and turns it round at the edge.
R $BFEA IX Address of the bird's state data
  $BFEA,$07 Jump to #R$BFFA if it has gone far enough (right edge at #N$98).
  $BFF1,$06 Move the bird right one character.
  $BFF7,$03 Jump to #R$EC2E to run the next script instruction.
N $BFFA The bird turns round.
@ $BFFA label=Script_MoveBirdRight_FlyLeft
  $BFFA,$06 Run the bird's fly-left script (#R$BE81).

c $C000 Script Routine: (#N$26) Move Bird Left
@ $C000 label=Script_MoveBirdLeft
D $C000 Moves the bird left, and turns it round at the edge. When it's time to
. leave, it stops over the trap door instead.
R $C000 IX Address of the bird's state data
  $C000,$05 Test whether it's time for the bird to leave (bit #N$02 of
. #R$72B5).
  $C005,$05 Fetch the bird's left edge, and jump to #R$C00E if it isn't leaving.
  $C00A,$04 Jump to #R$C01B if it's over the trap door (#N$6E).
N $C00E Carry on to the left.
@ $C00E label=Script_MoveBirdLeft_Step
  $C00E,$04 Jump to #R$C021 if it has gone far enough (less than #N$63).
  $C012,$06 Move the bird left one character.
  $C018,$03 Jump to #R$EC2E to run the next script instruction.
N $C01B The bird is over the trap door.
@ $C01B label=Script_MoveBirdLeft_FlyDown
  $C01B,$06 Run the bird's fly-down script (#R$BEB9).
N $C021 The bird turns round.
@ $C021 label=Script_MoveBirdLeft_FlyRight
  $C021,$06 Run the bird's fly-right script (#R$BE89).

c $C027 Script Routine: (#N$27) Lay Egg
@ $C027 label=Script_LayEgg
D $C027 Drops an egg from underneath the bird.
R $C027 IX Address of the bird's state data
  $C027,$09 Fetch the bird's depth, bottom edge and left edge.
  $C030,$08 Point #REGiy at the egg (#R$8FD7) and show it (type #N$06).
  $C038,$03 Put it at the same depth as the bird.
  $C03B,$08 Place it one character in from the bird's left edge, and two
. characters wide.
  $C043,$08 Place it just below the bird, and two characters tall.
  $C04B,$04 Make it fall (bit #N$07 of flags byte 1).
  $C04F,$08 Tell #R$B258 that something is falling (bit #N$00 of #R$72B3).
  $C057,$07 Add one to the number of eggs laid (#R$72C0).
  $C05E,$05 Jump to #R$EC2E to run the next script instruction unless that's all
. #N$04 of them.
  $C063,$08 The bird can leave now (bit #N$02 of #R$72B5).
  $C06B,$03 Jump to #R$EC2E to run the next script instruction.

c $C06E Add Egg To Pan
@ $C06E label=Add_EggToPan
D $C06E Counts an egg which has landed in the pan. #R$B308 has already checked
. that it's an egg.
  $C06E,$01 Stash #REGhl on the stack.
  $C06F,$08 Set bit #N$07 of the pan's flags byte 2 (#R$9055).
  $C077,$05 Point #REGhl at the task two flags (#R$72B5), and note that the eggs
. aren't cooked (bit #N$04).
  $C07C,$02 It isn't hot either (bit #N$05).
  $C07E,$02 There is an egg in the pan (bit #N$07).
  $C080,$07 Add one to the number of eggs in the pan (#R$72BF).
  $C087,$04 Jump to #R$C08D unless that's all #N$04 of them.
  $C08B,$02 The pan is ready to cook (bit #N$06).
N $C08D Show the cold pan.
@ $C08D label=Add_EggToPan_Layout
  $C08D,$06 Write the pan's layout (#R$9E07) to #R$9055(#N$905F).
  $C093,$01 Restore #REGhl from the stack.
  $C094,$01 Return.

c $C095 Update Pan
@ $C095 label=Update_Pan
D $C095 Heats the pan while it's on the stove, and cools it down when it isn't.
. An overheated pan is too hot for Berk to hold.
  $C095,$05 Return if there is no pan (#R$9055).
  $C09A,$05 Return if there are no eggs in it (#R$72BF).
  $C09F,$01 Keep the number of eggs in #REGe.
  $C0A0,$04 Point #REGix at the pan (#R$9055).
  $C0A4,$03 Point #REGhl at the task two flags (#R$72B5).
  $C0A7,$07 Jump to #R$C0DD if the pan's left edge isn't where the stove is
. (#N$84).
  $C0AE,$07 Jump to #R$C0DD if it isn't at the height of the stove (#N$20).
  $C0B5,$06 Return if the pan can't get any hotter (#R$72C4 is #N$FF).
  $C0BB,$04 Heat the pan.
  $C0BF,$04 Jump to #R$C0CF if it has just started to cook (#N$32).
  $C0C3,$03 Return unless it has overheated (#N$C8 or more).
  $C0C6,$04 Make Berk drop it if he picks it up (bit #N$03 of flags byte 2).
  $C0CA,$03 Point #REGhl at the hot pan (#R$9DD8).
  $C0CD,$02 Jump to #R$C0D9 to show it.
N $C0CF The eggs have started to cook.
@ $C0CF label=Update_Pan_Cooked
  $C0CF,$03 Return if there are no eggs.
  $C0D2,$02 The eggs are cooked (bit #N$04).
  $C0D4,$02 The pan is hot (bit #N$05).
N $C0D6 The pan also comes here when it has cooled down enough to be held.
@ $C0D6 label=Update_Pan_CookingLayout
  $C0D6,$03 Point #REGhl at the cooking pan (#R$9DE3).
N $C0D9 Change the picture of the pan.
@ $C0D9 label=Update_Pan_Layout
  $C0D9,$03 Write the layout to #R$9055(#N$905F).
  $C0DC,$01 Return.
N $C0DD The pan isn't on the stove, so it cools down.
@ $C0DD label=Update_Pan_Cool
  $C0DD,$05 Return if it's already cold (#R$72C4).
  $C0E2,$04 Cool the pan.
  $C0E6,$04 Jump to #R$C0F5 if Berk can hold it now (#N$C8).
  $C0EA,$03 Return unless it has just stopped cooking (#N$32).
  $C0ED,$04 Jump to #R$C0FD if there aren't any eggs in the pan.
  $C0F1,$02 The pan is no longer hot (bit #N$05).
  $C0F3,$02 Jump to #R$C0FD.
N $C0F5 The pan is cool enough to hold.
@ $C0F5 label=Update_Pan_CoolEnoughToHold
  $C0F5,$04 Let Berk hold it (bit #N$03 of flags byte 2).
  $C0F9,$04 Jump to #R$C0D6 if there are any eggs in the pan.
N $C0FD The pan is cold.
@ $C0FD label=Update_Pan_Cold
  $C0FD,$03 Point #REGhl at the cold pan (#R$9E07).
  $C100,$02 Jump to #R$C0D9 to show it.

b $C102 Graphic Layouts: Bird
@ $C102 label=GraphicLayouts_BirdAnimation
D $C102 The bird's layouts, used by its scripts at #R$BE6D.
  $C102,$02 Set the graphic set to #GRAPHICSET(#PEEK(#PC+$01)).
  $C104,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $C107,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $C10A,$0F,$0F Jump to a time-weighted random layout address (#R$C145,
. #R$C175, #R$C197).
N $C119 Flying, with the head looking down.
@ $C119 label=GraphicLayout_Bird_LookingDown
  $C119,$02 Set the graphic set to #GRAPHICSET(#PEEK(#PC+$01)).
  $C11B,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $C11E,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $C121,$03 Jump to the layout at #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100).
N $C124 Laying an egg, with the head looking down.
@ $C124 label=GraphicLayout_Bird_LayingEgg
  $C124,$02 Set the graphic set to #GRAPHICSET(#PEEK(#PC+$01)).
  $C126,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $C129,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $C12C,$03 Jump to the layout at #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100).
N $C12F Flying, without looking around.
@ $C12F label=GraphicLayout_Bird_Flying
  $C12F,$02 Set the graphic set to #GRAPHICSET(#PEEK(#PC+$01)).
  $C131,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $C134,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $C137,$03 Jump to the layout at #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100).
N $C13A Wings flapping.
N $C13A #UDGTABLE { #LAYOUT$3A,$C1,$00,$04(layout-c13a) } UDGTABLE#
@ $C13A label=GraphicLayout_Bird_Wings
  $C13A,$0B,$0B Increment the index and jump to one of #R$C1B9, #R$C1D8,
. #R$C1FD, #R$C222.
N $C145 Head facing front.
N $C145 #UDGTABLE { #LAYOUT$45,$C1,$00,$04(layout-c145) } UDGTABLE#
@ $C145 label=GraphicLayout_Bird_HeadFront
  $C145,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $C148,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C14B,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C14E,$0B,$0B Jump to a time-weighted random layout address (#R$C159,
. #R$C162).
N $C159 Eyes open.
N $C159 #UDGTABLE { #LAYOUT$59,$C1,$00,$04(layout-c159) } UDGTABLE#
@ $C159 label=GraphicLayout_Bird_EyesOpen
  $C159,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C15C,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C15F,$03 Jump to the layout at #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100).
N $C162 Eyes closed.
N $C162 #UDGTABLE { #LAYOUT$62,$C1,$00,$04(layout-c162) } UDGTABLE#
@ $C162 label=GraphicLayout_Bird_EyesClosed
  $C162,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C165,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
N $C168 Beak facing front.
N $C168 #UDGTABLE { #LAYOUT$68,$C1,$00,$04(layout-c168) } UDGTABLE#
@ $C168 label=GraphicLayout_Bird_BeakFront
  $C168,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C16B,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C16E,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C171,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C174,$01 Load the stored coordinates and return.
N $C175 Head facing left.
N $C175 #UDGTABLE { #LAYOUT$75,$C1,$00,$04(layout-c175) } UDGTABLE#
@ $C175 label=GraphicLayout_Bird_HeadLeft
  $C175,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $C178,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C17B,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C17E,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C181,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C184,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C187,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C18A,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C18D,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C190,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C193,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C196,$01 Load the stored coordinates and return.
N $C197 Head facing right.
N $C197 #UDGTABLE { #LAYOUT$97,$C1,$00,$04(layout-c197) } UDGTABLE#
@ $C197 label=GraphicLayout_Bird_HeadRight
  $C197,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $C19A,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C19D,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C1A0,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C1A3,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C1A6,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C1A9,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C1AC,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C1AF,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C1B2,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C1B5,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C1B8,$01 Load the stored coordinates and return.
N $C1B9 Wings down.
N $C1B9 #UDGTABLE { #LAYOUT$B9,$C1,$00,$04(layout-c1b9) } UDGTABLE#
@ $C1B9 label=GraphicLayout_Bird_WingsDown
  $C1B9,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically, and store as the base coordinates.
  $C1BC,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $C1BF,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C1C2,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C1C5,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C1C8,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C1CB,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C1CE,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C1D1,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C1D4,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C1D7,$01 Load the stored coordinates and return.
N $C1D8 Wings level.
N $C1D8 #UDGTABLE { #LAYOUT$D8,$C1,$00,$04(layout-c1d8) } UDGTABLE#
@ $C1D8 label=GraphicLayout_Bird_WingsLevel
  $C1D8,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically, and store as the base coordinates.
  $C1DB,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $C1DE,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C1E1,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C1E4,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C1E7,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C1EA,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C1ED,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C1F0,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C1F3,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C1F6,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C1F9,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C1FC,$01 Load the stored coordinates and return.
N $C1FD Wings up.
N $C1FD #UDGTABLE { #LAYOUT$FD,$C1,$00,$04(layout-c1fd) } UDGTABLE#
@ $C1FD label=GraphicLayout_Bird_WingsUp
  $C1FD,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically, and store as the base coordinates.
  $C200,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $C203,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C206,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C209,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C20C,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C20F,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C212,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C215,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C218,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C21B,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C21E,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C221,$01 Load the stored coordinates and return.

b $C222 Graphic Layout: Bird Parts
@ $C222 label=GraphicLayout_BirdParts
D $C222 The bird's wings, head and body, which are used by the pictures at
. #R$C102.
N $C222 Wings.
N $C222 #UDGTABLE { #LAYOUT$22,$C2,$00,$04(layout-c222) } UDGTABLE#
  $C222,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $C225,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C228,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C22B,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C22E,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C231,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C234,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C237,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C23A,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C23D,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C240,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C243,$01 Load the stored coordinates and return.
N $C244 Head.
N $C244 #UDGTABLE { #LAYOUT$44,$C2,$00,$04(layout-c244) } UDGTABLE#
@ $C244 label=GraphicLayout_BirdHead
  $C244,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C247,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C24A,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C24D,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C250,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C253,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C256,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C259,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C25C,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C25F,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C262,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C265,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C268,$01 Load the stored coordinates and return.
N $C269 Head looking down.
N $C269 #UDGTABLE { #LAYOUT$69,$C2,$00,$04(layout-c269) } UDGTABLE#
@ $C269 label=GraphicLayout_BirdHeadLookingDown
  $C269,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C26C,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C26F,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C272,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C275,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C278,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C27B,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C27E,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C281,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C284,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C287,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C28A,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C28D,$01 Load the stored coordinates and return.
N $C28E Body.
N $C28E #UDGTABLE { #LAYOUT$8E,$C2,$00,$04(layout-c28e) } UDGTABLE#
@ $C28E label=GraphicLayout_BirdBody
  $C28E,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $C291,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C294,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C297,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C29A,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C29D,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C2A0,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C2A3,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C2A6,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C2A9,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C2AC,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C2AF,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C2B2,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C2B5,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C2B8,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C2BB,$01 Load the stored coordinates and return.
N $C2BC Body laying an egg.
N $C2BC #UDGTABLE { #LAYOUT$BC,$C2,$00,$04(layout-c2bc) } UDGTABLE#
@ $C2BC label=GraphicLayout_BirdBodyLayingEgg
  $C2BC,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $C2BF,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C2C2,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C2C5,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C2C8,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C2CB,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C2CE,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C2D1,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C2D4,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C2D7,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C2DA,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C2DD,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C2E0,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C2E3,$01 Load the stored coordinates and return.

g $C2E4 Mobile Flamer Variables
@ $C2E4 label=MobileFlamer_StepsLeft
D $C2E4 When the mobile flamer next heads for Berk, how quickly the cauldron
. cools down, and how far the flame reaches.
B $C2E4,$01 How many steps the mobile flamer has left before it heads for Berk
. again.
N $C2E5 The cauldron only cools down every #N$04 frames.
@ $C2E5 label=CauldronCoolingDelay
B $C2E5,$01
N $C2E6 The columns which the flame reaches. The low byte is the end nearest the
. mobile flamer, and the high byte is the other end.
@ $C2E6 label=MobileFlamer_FlameColumns
W $C2E6,$02

b $C2E8 Data: Mobile Flamer Scripts
@ $C2E8 label=Data_MobileFlamerScripts
D $C2E8 The mobile flamer's scripts. #R$C60D starts it from here.
N $C2E8 Wait below the trap door, then come out.
W $C2E8,$02 Graphic-layout pointer #R$C70E.
W $C2EA,$02 Script opcode #N$21 (start loop).
W $C2EC,$02 Loop count #N$0A (#R$EC53 reads only the low byte).
W $C2EE,$02 Graphic-layout pointer #R$C70E.
W $C2F0,$02 Script opcode #N$22 (end loop).
W $C2F2,$02 Script opcode #N$2A (the mobile flamer comes out).
W $C2F4,$02 Graphic-layout pointer #R$C70E.
W $C2F6,$02 Script opcode #N$21 (start loop).
W $C2F8,$02 Loop count #N$07 (#R$EC53 reads only the low byte).
W $C2FA,$02 Graphic-layout pointer #R$C70E.
W $C2FC,$02 Script opcode #N$2C (raise the mobile flamer).
W $C2FE,$02 Script opcode #N$22 (end loop).
W $C300,$02 Script opcode #N$2D (the mobile flamer leaves the trap door).
N $C302 Head for Berk.
@ $C302 label=MobileFlamerScript_HeadForBerk
W $C302,$02 Script opcode #N$0A (set direction none).
W $C304,$02 Script opcode #N$21 (start loop).
W $C306,$02 Loop count #N$0A (#R$EC53 reads only the low byte).
W $C308,$02 Graphic-layout pointer #R$C71E.
W $C30A,$02 Script opcode #N$22 (end loop).
W $C30C,$02 Script opcode #N$21 (start loop).
W $C30E,$02 Loop count #N$0A (#R$EC53 reads only the low byte).
W $C310,$02 Graphic-layout pointer #R$C732.
W $C312,$02 Script opcode #N$22 (end loop).
N $C314 Keep moving while facing out of the screen.
@ $C314 label=MobileFlamerScript_HeadForBerk_Move
W $C314,$02 Graphic-layout pointer #R$C70E.
W $C316,$02 Script opcode #N$2B (move the mobile flamer).
W $C318,$02 Script opcode #N$01 (jump).
W $C31A,$02 Jump to script address #R$C314.
N $C31C Move right.
@ $C31C label=MobileFlamerScript_Right
W $C31C,$02 Script opcode #N$0C (set direction right).
W $C31E,$02 Graphic-layout pointer #R$C746.
W $C320,$02 Script opcode #N$2B (move the mobile flamer).
W $C322,$02 Script opcode #N$01 (jump).
W $C324,$02 Jump to script address #R$C31C.
N $C326 Move left.
@ $C326 label=MobileFlamerScript_Left
W $C326,$02 Script opcode #N$0B (set direction left).
W $C328,$02 Graphic-layout pointer #R$C752.
W $C32A,$02 Script opcode #N$2B (move the mobile flamer).
W $C32C,$02 Script opcode #N$01 (jump).
W $C32E,$02 Jump to script address #R$C326.
N $C330 Move closer.
@ $C330 label=MobileFlamerScript_Closer
W $C330,$02 Script opcode #N$0E (set direction closer).
W $C332,$02 Graphic-layout pointer #R$C70E.
W $C334,$02 Script opcode #N$2B (move the mobile flamer).
W $C336,$02 Script opcode #N$01 (jump).
W $C338,$02 Jump to script address #R$C330.
N $C33A Move away.
@ $C33A label=MobileFlamerScript_Away
W $C33A,$02 Script opcode #N$0D (set direction away).
W $C33C,$02 Graphic-layout pointer #R$C716.
W $C33E,$02 Script opcode #N$2B (move the mobile flamer).
W $C340,$02 Script opcode #N$01 (jump).
W $C342,$02 Jump to script address #R$C33A.
N $C344 Shoot a flame to the left.
N $C344 #UDGTABLE {
. #PUSHS
. #LAYOUT$58,$C7(*flame-left-ready)
. #FOR$00,$03||$n|
. #POKES$C770,$n
. #LAYOUT$5E,$C7(*flame-left-$n)
. ||
. #POPS
. #FRAMES(flame-left-ready,96;flame-left-0,16;flame-left-1;flame-left-2;
. flame-left-3;flame-left-0;flame-left-1;flame-left-2;
. flame-left-3)({ScreenshotImagePath}/flamer-flame-left)
. } UDGTABLE#
@ $C344 label=MobileFlamerScript_FlameLeft
W $C344,$02 Script opcode #N$21 (start loop).
W $C346,$02 Loop count #N$06 (#R$EC53 reads only the low byte).
W $C348,$02 Graphic-layout pointer #R$C758.
W $C34A,$02 Script opcode #N$22 (end loop).
W $C34C,$02 Script opcode #N$30 (play the flame sound).
W $C34E,$02 Graphic-layout pointer #R$C75E.
W $C350,$02 Script opcode #N$2E (flame to the left).
W $C352,$02 Script opcode #N$21 (start loop).
W $C354,$02 Loop count #N$07 (#R$EC53 reads only the low byte).
W $C356,$02 Graphic-layout pointer #R$C75E.
W $C358,$02 Script opcode #N$22 (end loop).
W $C35A,$02 Script opcode #N$01 (jump).
W $C35C,$02 Jump to script address #R$C302.
N $C35E Shoot a flame to the right.
N $C35E #UDGTABLE {
. #PUSHS
. #LAYOUT$4C,$C7(*flame-right-ready)
. #FOR$00,$03||$n|
. #POKES$C78C,$n
. #LAYOUT$7A,$C7(*flame-right-$n)
. ||
. #POPS
. #FRAMES(flame-right-ready,96;flame-right-0,16;flame-right-1;flame-right-2;
. flame-right-3;flame-right-0;flame-right-1;flame-right-2;
. flame-right-3)({ScreenshotImagePath}/flamer-flame-right)
. } UDGTABLE#
@ $C35E label=MobileFlamerScript_FlameRight
W $C35E,$02 Script opcode #N$21 (start loop).
W $C360,$02 Loop count #N$06 (#R$EC53 reads only the low byte).
W $C362,$02 Graphic-layout pointer #R$C74C.
W $C364,$02 Script opcode #N$22 (end loop).
W $C366,$02 Script opcode #N$30 (play the flame sound).
W $C368,$02 Graphic-layout pointer #R$C77A.
W $C36A,$02 Script opcode #N$2F (flame to the right).
W $C36C,$02 Script opcode #N$21 (start loop).
W $C36E,$02 Loop count #N$07 (#R$EC53 reads only the low byte).
W $C370,$02 Graphic-layout pointer #R$C77A.
W $C372,$02 Script opcode #N$22 (end loop).
W $C374,$02 Script opcode #N$01 (jump).
W $C376,$02 Jump to script address #R$C302.

c $C378 Update Mobile Flamer
@ $C378 label=Update_MobileFlamer
D $C378 Updates the slimies and the cauldron, and then moves the mobile flamer
. if it's the active creature.
  $C378,$03 Call #R$C65C to move the slimies.
  $C37B,$06 Jump to #R$C39C if the cauldron isn't hot (#R$72C3).
  $C381,$06 Count down the frames until the cauldron cools (#R$C2E5). If there
. are any left, jump to #R$C39C.
  $C387,$02 Start counting again from #N$04.
N $C389 See #POKE(freeze_task_three_timer,Freeze Task Three Timer).
  $C389,$04 Cool the cauldron.
  $C38D,$04 Jump to #R$C39C if it's still hot enough to boil (#N$0A or more).
  $C391,$06 Change the cauldron's layout (#R$9063(#N$906D)) back to #R$9F9D.
  $C397,$05 The cauldron isn't boiling now (bit #N$05 of #R$72B6).
N $C39C The slimies and the cauldron are done.
@ $C39C label=Update_MobileFlamer_TestActive
  $C39C,$06 Return unless the mobile flamer is the active creature (#R$72AF).
  $C3A2,$06 Fetch the mobile flamer's place in its script (#R$72D1).
  $C3A8,$03 Call #R$C3B2 to move the mobile flamer.
  $C3AB,$06 Store the mobile flamer's new place in its script (#R$72D1).
  $C3B1,$01 Return.

c $C3B2 Move Mobile Flamer
@ $C3B2 label=Move_MobileFlamer
D $C3B2 Brings the mobile flamer out when the trap door is open, and then runs
. its script.
R $C3B2 O:IX Address of the mobile flamer's state data
  $C3B2,$04 Point #REGix at the mobile flamer (#R$90A9).
  $C3B6,$04 Fetch the game event flags (#R$72B3).
  $C3BA,$05 Jump to #R$EC2E to run the next script instruction if the mobile
. flamer is out in the cave (bit #N$07).
  $C3BF,$06 Jump to #R$C3CD if it's still waiting below the trap door (type
. #N$00).
  $C3C5,$05 Jump to #R$EC2E to run the next script instruction if the trap door
. is still open (bit #N$01).
  $C3CA,$03 The trap door was closed before it came out, so jump to #R$C60D to
. remove it.
N $C3CD The mobile flamer can only start to come out while the trap door is
. open.
@ $C3CD label=Move_MobileFlamer_Wait
  $C3CD,$03 Return if the trap door is closed (bit #N$01).
  $C3D0,$04 Show the mobile flamer (type #N$20).
  $C3D4,$03 Jump to #R$EC2E to run the next script instruction.

c $C3D7 Script Routine: (#N$30) Play Flame Sound
@ $C3D7 label=Script_PlayFlameSound
D $C3D7 The mobile flamer is about to shoot a flame.
N $C3D7 #HTML(#AUDIO0(task-three.wav)(#INCLUDE(TaskThree)))
  $C3D7,$05 Call #R$F8F9 to choose sound #N$14.
  $C3DC,$03 Jump to #R$EC2E to run the next script instruction.

c $C3DF Script Routine: (#N$2B) Move Mobile Flamer
@ $C3DF label=Script_MoveMobileFlamer
D $C3DF Heads for Berk, shooting a flame when he's close enough. When something
. is in the way, the mobile flamer goes in another direction for a while.
R $C3DF IX Address of the mobile flamer's state data
  $C3DF,$06 Jump to #R$C404 if it isn't going around something (bit #N$00 of
. flags byte 3).
  $C3E5,$06 Jump to #R$C404 if there aren't any steps left (#R$C2E4).
  $C3EB,$04 Take one off the steps which are left.
  $C3EF,$03 Fetch the direction it's moving in.
  $C3F2,$05 Jump to #R$C493 if it's moving right.
  $C3F7,$05 Jump to #R$C4DE if it's moving left.
  $C3FC,$04 Jump to #R$C412 if it's moving closer.
  $C400,$04 Jump to #R$C44D if it's moving away.
N $C404 Head for Berk. The mobile flamer gets to the same depth first.
@ $C404 label=MoveMobileFlamer_HeadForBerk
  $C404,$04 It isn't going around anything now.
  $C408,$08 Jump to #R$C47E if it's at the same depth as Berk (#R$7305).
  $C410,$02 Jump to #R$C44D if Berk is further away.
N $C412 Move closer.
@ $C412 label=MoveMobileFlamer_Closer
  $C412,$08 Jump to #R$C542 if it's already as close as it can go (depth #N$04).
  $C41A,$07 Jump to #R$C427 if it's already moving closer.
  $C421,$06 Run the mobile flamer's move-closer script (#R$C330).
N $C427 See if anything is in front of it.
@ $C427 label=MoveMobileFlamer_TestInFront
  $C427,$05 Call #R$F2C7 to look one step closer. If there is something there,
. jump to #R$C43B.
N $C42C #R$C443 also jumps here.
@ $C42C label=MoveMobileFlamer_CloserStep
  $C42C,$09 Move the mobile flamer one step closer, which is also one
. character down.
  $C435,$03 Call #R$C635 to choose its sound.
  $C438,$03 Jump to #R$EC2E to run the next script instruction.
N $C43B There is something in front of the mobile flamer.
@ $C43B label=MoveMobileFlamer_BlockedInFront
  $C43B,$05 Jump to #R$C59A if it's Berk (type #N$1F).
  $C440,$03 Jump to #R$C542 to go around it.

c $C443 Script Routine: (#N$2D) Mobile Flamer Leaves Trap Door
@ $C443 label=Script_MobileFlamerLeavesTrapDoor
D $C443 The mobile flamer moves off the trap door, so the trap door can be used
. again. The rest of this block belongs to #R$C3DF.
R $C443 IX Address of the mobile flamer's state data
  $C443,$08 Unlock the trap door (bit #N$04 of #R$72B3).
  $C44B,$02 Jump to #R$C42C to move closer.
N $C44D Move away.
@ $C44D label=MoveMobileFlamer_Away
  $C44D,$08 Jump to #R$C542 if it's already as far away as it can go (depth
. #N$02).
  $C455,$07 Jump to #R$C462 if it's already moving away.
  $C45C,$06 Run the mobile flamer's move-away script (#R$C33A).
N $C462 See if anything is behind it.
@ $C462 label=MoveMobileFlamer_TestBehind
  $C462,$05 Call #R$F252 to look behind it. If there is something there, jump to
. #R$C476.
  $C467,$09 Move the mobile flamer one step further away, which is also one
. character up.
  $C470,$03 Call #R$C635 to choose its sound.
  $C473,$03 Jump to #R$EC2E to run the next script instruction.
N $C476 There is something behind the mobile flamer.
@ $C476 label=MoveMobileFlamer_BlockedBehind
  $C476,$05 Jump to #R$C59A if it's Berk (type #N$1F).
  $C47B,$03 Jump to #R$C542 to go around it.
N $C47E The mobile flamer is at the same depth as Berk, so go left or right.
@ $C47E label=MoveMobileFlamer_SameDepth
  $C47E,$0A Jump to #R$C493 if Berk is to the right (#R$7303).
  $C488,$08 Jump to #R$C4DE if he's to the left (#R$7304).
  $C490,$03 The mobile flamer is touching him, so jump to #R$C59A.
N $C493 Move right, unless Berk is at the right distance for a flame.
@ $C493 label=MoveMobileFlamer_Right
  $C493,$08 Jump to #R$C4BA if Berk isn't at the same depth (#R$7305).
  $C49B,$03 Jump to #R$C4BA if that depth is #N$00.
  $C49E,$0D Work out which columns the flame would reach (#R$C2E6), from #N$03
. to #N$07 characters to the right.
  $C4AB,$09 Jump to #R$C4BA if Berk's left edge (#R$7303) isn't in between.
  $C4B4,$06 Run the mobile flamer's flame-to-the-right script (#R$C35E).
N $C4BA Berk isn't close enough for a flame.
@ $C4BA label=MoveMobileFlamer_RightWalk
  $C4BA,$07 Jump to #R$C529 if it has gone as far right as it can (#N$B6).
  $C4C1,$06 Jump to #R$C4CD if it's already moving right.
  $C4C7,$06 Run the mobile flamer's move-right script (#R$C31C).
N $C4CD See if anything is on its right.
@ $C4CD label=MoveMobileFlamer_TestRight
  $C4CD,$05 Call #R$F391 to look to the right. If there is something there, jump
. to #R$C529.
  $C4D2,$06 Move the mobile flamer right one character.
  $C4D8,$03 Call #R$C635 to choose its sound.
  $C4DB,$03 Jump to #R$EC2E to run the next script instruction.
N $C4DE Move left, unless Berk is at the right distance for a flame.
@ $C4DE label=MoveMobileFlamer_Left
  $C4DE,$08 Jump to #R$C505 if Berk isn't at the same depth (#R$7305).
  $C4E6,$03 Jump to #R$C505 if that depth is #N$00.
  $C4E9,$0D Work out which columns the flame would reach (#R$C2E6), from #N$03
. to #N$06 characters to the left.
  $C4F6,$09 Jump to #R$C505 if Berk's right edge (#R$7304) isn't in between.
  $C4FF,$06 Run the mobile flamer's flame-to-the-left script (#R$C344).
N $C505 Berk isn't close enough for a flame.
@ $C505 label=MoveMobileFlamer_LeftWalk
  $C505,$07 Jump to #R$C529 if it has gone as far left as it can (less than
. #N$49).
  $C50C,$06 Jump to #R$C518 if it's already moving left.
  $C512,$06 Run the mobile flamer's move-left script (#R$C326).
N $C518 See if anything is on its left.
@ $C518 label=MoveMobileFlamer_TestLeft
  $C518,$05 Call #R$F32E to look to the left. If there is something there, jump
. to #R$C529.
  $C51D,$06 Move the mobile flamer left one character.
  $C523,$03 Call #R$C635 to choose its sound.
  $C526,$03 Jump to #R$EC2E to run the next script instruction.
N $C529 It can't go any further to the left or right, so go around by moving
. closer or away.
@ $C529 label=MoveMobileFlamer_BlockedAtSide
  $C529,$05 Jump to #R$C59A if Berk is in the way (type #N$1F).
  $C52E,$05 Call #R$C556 to go around for #N$02 to #N$07 steps.
  $C533,$03 Jump to #R$C53C if closer was chosen.
  $C536,$06 Run the mobile flamer's move-away script (#R$C33A).
N $C53C Go around by moving closer.
@ $C53C label=MoveMobileFlamer_AroundCloser
  $C53C,$06 Run the mobile flamer's move-closer script (#R$C330).
N $C542 It can't get any closer or further away, so go around by moving left or
. right.
@ $C542 label=MoveMobileFlamer_BlockedAhead
  $C542,$05 Call #R$C556 to go around for #N$02 to #N$11 steps.
  $C547,$03 Jump to #R$C550 if right was chosen.
  $C54A,$06 Run the mobile flamer's move-left script (#R$C326).
N $C550 Go around by moving right.
@ $C550 label=MoveMobileFlamer_AroundRight
  $C550,$06 Run the mobile flamer's move-right script (#R$C31C).

c $C556 Go Around Obstacle
@ $C556 label=GoAroundObstacle
D $C556 Picks how long the mobile flamer goes in another direction for, and
. which of two directions that is.
R $C556 A How many different numbers of steps to choose from
R $C556 IX Address of the mobile flamer's state data
R $C556 O:A #N$00 or #N($01), for the direction to go in
  $C556,$08 Call #R$EAE5 to pick the number of steps (#R$C2E4), which is at
. least #N$02.
  $C55E,$04 The mobile flamer is going around something (bit #N$00 of flags byte
. 3).
  $C562,$05 Call #R$EAE5 to pick one of the two directions.
  $C567,$01 Return.

c $C568 Script Routine: (#N$2F) Flame To The Right
@ $C568 label=Script_FlameRight
D $C568 Works out what the flame hits on the right-hand side of the mobile
. flamer.
R $C568 IX Address of the mobile flamer's state data
  $C568,$08 Jump to #R$C5BA if Berk isn't at the same depth (#R$7305).
  $C570,$04 Fetch the columns which the flame reaches (#R$C2E6).
  $C574,$06 Jump to #R$C5BA if Berk's left edge (#R$7303) is past the end of it,
. as it misses.
  $C57A,$06 Jump to #R$C5BA if Berk's right edge (#R$7304) is before the start
. of it, as it misses.
  $C580,$02 The flame hits Berk, so jump to #R$C59A.

c $C582 Script Routine: (#N$2E) Flame To The Left
@ $C582 label=Script_FlameLeft
D $C582 Works out what the flame hits on the left-hand side of the mobile
. flamer. #R$C568 shares the end of this routine.
R $C582 IX Address of the mobile flamer's state data
  $C582,$08 Jump to #R$C5A0 if Berk isn't at the same depth (#R$7305).
  $C58A,$04 Fetch the columns which the flame reaches (#R$C2E6).
  $C58E,$06 Jump to #R$C5A0 if Berk's right edge (#R$7304) is before the end of
. it, as it misses.
  $C594,$06 Jump to #R$C5A0 if Berk's left edge (#R$7303) is past the start of
. it, as it misses.
N $C59A The mobile flamer also comes here when it touches Berk.
@ $C59A label=MobileFlamerHitsBerk
  $C59A,$03 Call #R$EA73 to fling Berk to a random position.
  $C59D,$03 Jump to #R$EC2E to run the next script instruction.
N $C5A0 The flame missed Berk, so see if it hits the cauldron. This compares
. the mobile flamer's depth with itself, so the cauldron can be at any depth.
. #R$C5BA compares it with the cauldron's depth.
@ $C5A0 label=FlameLeft_TestCauldron
  $C5A0,$04 Point #REGiy at the cauldron (#R$9063).
  $C5A4,$09 This jump to #R$EC2E is never made, as the two depths are always
. the same.
  $C5AD,$07 Jump to #R$EC2E to run the next script instruction if the cauldron's
. right edge is before the end of the flame.
  $C5B4,$04 Jump to #R$EC2E to run the next script instruction if it's past the
. start of the flame.
  $C5B8,$02 Jump to #R$C5D2.
N $C5BA See if a flame to the right hits the cauldron.
@ $C5BA label=FlameRight_TestCauldron
  $C5BA,$04 Point #REGiy at the cauldron (#R$9063).
  $C5BE,$09 Jump to #R$EC2E to run the next script instruction if it isn't at
. the same depth as the mobile flamer.
  $C5C7,$07 Jump to #R$EC2E to run the next script instruction if the cauldron's
. left edge is past the end of the flame.
  $C5CE,$04 Jump to #R$EC2E to run the next script instruction if it's before
. the start of the flame.
N $C5D2 The flame has hit the cauldron.
@ $C5D2 label=HeatCauldron
  $C5D2,$08 Jump to #R$EC2E to run the next script instruction if there aren't
. any slimies in the cauldron (bit #N$07 of #R$72B6).
  $C5DA,$02 They have been boiled (bit #N$04).
  $C5DC,$05 The cauldron is boiling (bit #N$05).
  $C5E1,$07 Change the cauldron's layout (#R$9063(#N$906D)) to #R$9F75.
  $C5E8,$08 Add #N$32 to the heat of the cauldron (#R$72C3). If that's more than
. it can hold, jump to #R$EC2E to run the next script instruction.
  $C5F0,$03 Store the new heat.
  $C5F3,$03 Jump to #R$EC2E to run the next script instruction.

c $C5F6 Script Routine: (#N$2C) Raise Mobile Flamer
@ $C5F6 label=Script_RaiseMobileFlamer
D $C5F6 Moves the mobile flamer up out of the trap door.
R $C5F6 IX Address of the mobile flamer's state data
  $C5F6,$06 Move the mobile flamer up one character.
  $C5FC,$03 Call #R$C635 to choose its sound.
  $C5FF,$03 Jump to #R$EC2E to run the next script instruction.

c $C602 Script Routine: (#N$2A) Mobile Flamer Comes Out
@ $C602 label=Script_MobileFlamerComesOut
D $C602 The mobile flamer has started to come through the trap door.
M $C602,$08 The mobile flamer is out in the cave (bit #N$07 of #R$72B3), and the
. trap door is locked while it comes through (bit #N$04).
  $C602,$03 Fetch #R$72B3.
  $C605,$02,b$01 Set bits #N$04 and #N$07.
  $C607,$03 Write it back to #R$72B3.
  $C60A,$03 Jump to #R$EC2E to run the next script instruction.

c $C60D Remove Mobile Flamer
@ $C60D label=Remove_MobileFlamer
D $C60D Removes the mobile flamer after the weight has squashed it (#R$B034), or
. when the trap door is closed before it comes out (#R$C3B2).
  $C60D,$04 There is no active creature (#R$72AF).
  $C611,$05 It's no longer out in the cave (bit #N$07 of #R$72B3).
  $C616,$09 Go back to the start of its script (#R$C2E8), in both #R$72CF and
. #R$72D1.
  $C61F,$0B Copy its starting state (#R$C62B) to #R$90A9.
  $C62A,$01 Return.

b $C62B Data: Mobile Flamer Starting State
@ $C62B label=Data_MobileFlamerStartingState
D $C62B The first #N($000A,$04,$04) bytes of the mobile flamer's state data.
. #R$C60D copies them to #R$90A9.
  $C62B,$0A

c $C635 Set Mobile Flamer Sound
@ $C635 label=Set_MobileFlamerSound
D $C635 The sound of the mobile flamer moving.
N $C635 #HTML(#AUDIO0(heater.wav)(#INCLUDE(Heater)))
  $C635,$05 Call #R$F8F9 to choose sound #N$12.
  $C63A,$01 Return.

c $C63B Count Slimy In Cauldron
@ $C63B label=Count_SlimyInCauldron
D $C63B Counts a slimy which has landed in the cauldron.
  $C63B,$01 Stash #REGhl on the stack.
  $C63C,$05 There isn't a slimy loose any more (bit #N$02 of #R$72B6).
  $C641,$04 The slimies haven't been boiled (bit #N$04), and the cauldron isn't
. boiling (bit #N$05).
  $C645,$02 There is a slimy in the cauldron (bit #N$07).
  $C647,$07 Add one to the number of slimies in the cauldron (#R$72BE).
  $C64E,$04 Jump to #R$C654 unless that's all #N$04 of them.
  $C652,$02 The cauldron is ready to boil (bit #N$06).
N $C654 Show the cold cauldron.
@ $C654 label=Count_SlimyInCauldron_Layout
  $C654,$06 Write the cauldron's layout (#R$9F9D) to #R$9063(#N$906D).
  $C65A,$01 Restore #REGhl from the stack.
  $C65B,$01 Return.

c $C65C Update Slimies
@ $C65C label=Update_Slimies
D $C65C Moves the four slimies around at random. In the Swamp they also hide and
. come back.
  $C65C,$04 Point #REGix at the first slimy (#R$8F13).
  $C660,$05 There are #N$04 slimies, #N($000E,$04,$04) bytes apart.
N $C665 Slimies which are being held, falling or on the dumb waiter don't move.
@ $C665 label=Update_Slimies_Loop
  $C665,$01 Stash the number of slimies left on the stack.
M $C666,$07 Jump to #R$C6E3 if the slimy is busy (bits #N$05 to #N$07 of flags
. byte 1).
  $C666,$03 Fetch flags byte 1.
  $C669,$02,b$01 Keep only bits 5-7.
  $C66B,$02 Jump if any of them are set.
  $C66D,$07 Jump to #R$C6E3 unless it's on the lower level (y-extent at least
. #N$22).
  $C674,$07 Call #R$C6F1 if it isn't hiding (bit #N$07 of its type).
  $C67B,$05 Call #R$EAE5 to pick a random number up to #N$14.
  $C680,$03 Jump to #R$C6EB to stop hiding if it's #N$00.
  $C683,$04 Jump to #R$C6B3 to move left if it's less than #N$06.
  $C687,$04 Jump to #R$C6CC to move right if it's less than #N$0B.
  $C68B,$04 Jump to #R$C6A1 to move away if it's less than #N$10.
  $C68F,$07 Jump to #R$C6E3 if the slimy is already as close as it can go (depth
. #N$05).
  $C696,$09 Move it one step closer, which is also one character down.
  $C69F,$02 Jump to #R$C6E3.
N $C6A1 Move the slimy away.
@ $C6A1 label=Update_Slimies_Away
  $C6A1,$07 Jump to #R$C6E3 if it's already as far away as it can go (depth
. #N$01).
  $C6A8,$09 Move it one step further away, which is also one character up.
  $C6B1,$02 Jump to #R$C6E3.
N $C6B3 Move the slimy left. It can't cross from the Swamp to the cave.
@ $C6B3 label=Update_Slimies_Left
  $C6B3,$07 Jump to #R$C6C0 unless it's in the Swamp (#N$E0 or more).
  $C6BA,$04 Jump to #R$C6E3 if it's at the edge of the Swamp (less than #N$E4).
  $C6BE,$02 Jump to #R$C6C4.
N $C6C0 The slimy is in the cave.
@ $C6C0 label=Update_Slimies_LeftInCave
  $C6C0,$04 Jump to #R$C6DD to move right instead if it's at the left edge of
. the cave (less than #N$43).
N $C6C4 There is room to move.
@ $C6C4 label=Update_Slimies_LeftStep
  $C6C4,$06 Move the slimy left one character.
  $C6CA,$02 Jump to #R$C6E3.
N $C6CC Move the slimy right.
@ $C6CC label=Update_Slimies_Right
  $C6CC,$07 Jump to #R$C6D9 if it isn't in the Swamp.
  $C6D3,$04 Jump to #R$C6E3 if it's at the far edge of the Swamp (#N$FB or
. more).
  $C6D7,$02 Jump to #R$C6DD.
N $C6D9 The slimy is in the cave.
@ $C6D9 label=Update_Slimies_RightInCave
  $C6D9,$04 Jump to #R$C6C4 to move left instead if it's at the right edge of
. the cave (#N$BB or more).
N $C6DD There is room to move.
@ $C6DD label=Update_Slimies_RightStep
  $C6DD,$06 Move the slimy right one character.
N $C6E3 This slimy is done.
@ $C6E3 label=Update_Slimies_Next
  $C6E3,$02 Move on to the next slimy.
  $C6E5,$05 Restore the number of slimies left from the stack, and jump to
. #R$C665 until they are all done.
  $C6EA,$01 Return.
N $C6EB The slimy comes back into view.
@ $C6EB label=Update_Slimies_StopHiding
  $C6EB,$04 Show the slimy.
  $C6EF,$02 Jump to #R$C6E3.
N $C6F1 Only slimies in the Swamp can hide.
@ $C6F1 label=Test_SlimyHiding
  $C6F1,$07 Jump to #R$C702 if the slimy is in the Swamp (#N$E0 or more).
  $C6F8,$04 Show the slimy.
  $C6FC,$05 There is a slimy loose in the cave (bit #N$02 of #R$72B6).
  $C701,$01 Return.
N $C702 There is a one in ten chance that the slimy hides.
@ $C702 label=Test_SlimyHiding_Swamp
  $C702,$07 Call #R$EAE5 to pick a random number up to #N($09), and return
. unless it's #N$00.
  $C709,$04 Hide the slimy.
  $C70D,$01 Return.

b $C70E Graphic Layout: Mobile Flamer
@ $C70E label=GraphicLayout_MobileFlamer
D $C70E The mobile flamer facing out of the screen (#R$90A9). Its other heads
. and its eyes start at #R$C79D.
N $C70E Facing out of the screen.
N $C70E #UDGTABLE { #LAYOUT$0E,$C7(layout-c70e) } UDGTABLE#
  $C70E,$02 Set the graphic set to #GRAPHICSET(#PEEK(#PC+$01)).
  $C710,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $C713,$03 Jump to the layout at #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100).
N $C716 Facing away, into the screen (#R$C33A).
@ $C716 label=GraphicLayout_MobileFlamer_Away
  $C716,$02 Set the graphic set to #GRAPHICSET(#PEEK(#PC+$01)).
  $C718,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $C71B,$03 Jump to the layout at #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100).
N $C71E Looking around before heading for Berk (#R$C302).
N $C71E #UDGTABLE {
. #PUSHS
. #FOR$00,$04||$n|
. #POKES$C726,$n
. #LAYOUT$1E,$C7(*flamer-looking-$n)
. ||
. #POPS
. #FRAMES(flamer-looking-0,16;flamer-looking-1;flamer-looking-2;
. flamer-looking-3;flamer-looking-4)({ScreenshotImagePath}/flamer-looking)
. } UDGTABLE#
@ $C71E label=GraphicLayout_MobileFlamer_LookingAround
  $C71E,$02 Choose sound #N(#PEEK(#PC+$01)).
  $C720,$02 Set the graphic set to #GRAPHICSET(#PEEK(#PC+$01)).
  $C722,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $C725,$0D,$0D Increment the index and jump to one of #R$C79D, #R$C7FD,
. #R$C7D7, #R$C832, #R$C79D.
N $C732 Looking around the other way.
@ $C732 label=GraphicLayout_MobileFlamer_LookingAroundOtherWay
  $C732,$02 Choose sound #N(#PEEK(#PC+$01)).
  $C734,$02 Set the graphic set to #GRAPHICSET(#PEEK(#PC+$01)).
  $C736,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $C739,$0D,$0D Increment the index and jump to one of #R$C79D, #R$C832,
. #R$C7D7, #R$C7FD, #R$C79D.
N $C746 Facing right (#R$C31C).
@ $C746 label=GraphicLayout_MobileFlamer_Right
  $C746,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $C749,$03 Jump to the layout at #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100).
N $C74C Getting ready to shoot a flame to the right (#R$C35E).
@ $C74C label=GraphicLayout_MobileFlamer_Right_GettingReady
  $C74C,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $C74F,$03 Jump to the layout at #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100).
N $C752 Facing left (#R$C326).
@ $C752 label=GraphicLayout_MobileFlamer_Left
  $C752,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $C755,$03 Jump to the layout at #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100).
N $C758 Getting ready to shoot a flame to the left (#R$C344).
@ $C758 label=GraphicLayout_MobileFlamer_Left_GettingReady
  $C758,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $C75B,$03 Jump to the layout at #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100).
N $C75E Shooting a flame to the left.
@ $C75E label=GraphicLayout_MobileFlamer_Left_Shooting
  $C75E,$02 Set the graphic set to #GRAPHICSET(#PEEK(#PC+$01)).
  $C760,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically, and store as the base coordinates.
  $C763,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $C766,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically, and store as the base coordinates.
  $C769,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $C76C,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $C76F,$0B,$0B Increment the index and jump to one of #R$C9A7, #R$C9E5,
. #R$C9C6, #R$CA04.
N $C77A Shooting a flame to the right.
@ $C77A label=GraphicLayout_MobileFlamer_Right_Shooting
  $C77A,$02 Set the graphic set to #GRAPHICSET(#PEEK(#PC+$01)).
  $C77C,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically, and store as the base coordinates.
  $C77F,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $C782,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically, and store as the base coordinates.
  $C785,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $C788,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $C78B,$0B,$0B Increment the index and jump to one of #R$C92B, #R$C969,
. #R$C94A, #R$C988.
N $C796 Wheel turning, as it moves to the side.
N $C796 #UDGTABLE { #LAYOUT$96,$C7,$00,$05(layout-c796) } UDGTABLE#
@ $C796 label=GraphicLayout_MobileFlamer_WheelTurning
  $C796,$07 Increment the index and jump to one of #R$C8ED, #R$C90C.
N $C79D Head facing front.
N $C79D #UDGTABLE { #LAYOUT$9D,$C7,$00,$05(layout-c79d) } UDGTABLE#
@ $C79D label=GraphicLayout_MobileFlamerHeadFront
  $C79D,$02 Set the graphic set to #GRAPHICSET(#PEEK(#PC+$01)).
  $C79F,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $C7A2,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $C7A5,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $C7A8,$13,$13 Jump to a time-weighted random layout address (#R$C7BB,
. #R$C7C9, #R$C7C2, #R$C7D0).
N $C7BB Eyes frame #N$01.
N $C7BB #UDGTABLE { #LAYOUT$BB,$C7,$00,$05(layout-c7bb) } UDGTABLE#
@ $C7BB label=GraphicLayout_MobileFlamerEyes_First
  $C7BB,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C7BE,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C7C1,$01 Load the stored coordinates and return.
N $C7C2 Eyes frame #N$02.
N $C7C2 #UDGTABLE { #LAYOUT$C2,$C7,$00,$05(layout-c7c2) } UDGTABLE#
@ $C7C2 label=GraphicLayout_MobileFlamerEyes_Second
  $C7C2,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C7C5,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C7C8,$01 Load the stored coordinates and return.
N $C7C9 Eyes frame #N$03.
N $C7C9 #UDGTABLE { #LAYOUT$C9,$C7,$00,$05(layout-c7c9) } UDGTABLE#
@ $C7C9 label=GraphicLayout_MobileFlamerEyes_Third
  $C7C9,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C7CC,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C7CF,$01 Load the stored coordinates and return.
N $C7D0 Eyes blinking.
N $C7D0 #UDGTABLE { #LAYOUT$D0,$C7,$00,$05(layout-c7d0) } UDGTABLE#
@ $C7D0 label=GraphicLayout_MobileFlamerEyesBlink
  $C7D0,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C7D3,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C7D6,$01 Load the stored coordinates and return.
N $C7D7 Head facing rear.
N $C7D7 #UDGTABLE { #LAYOUT$D7,$C7(layout-c7d7) } UDGTABLE#
@ $C7D7 label=GraphicLayout_MobileFlamerHeadRear
  $C7D7,$02 Set the graphic set to #GRAPHICSET(#PEEK(#PC+$01)).
  $C7D9,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $C7DC,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $C7DF,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C7E2,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C7E5,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C7E8,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C7EB,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C7EE,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C7F1,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C7F4,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C7F7,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C7FA,$03 Jump to the layout at #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100).
N $C7FD Head facing right.
N $C7FD #UDGTABLE { #LAYOUT$FD,$C7(layout-c7fd) } UDGTABLE#
@ $C7FD label=GraphicLayout_MobileFlamerHeadRight
  $C7FD,$02 Set the graphic set to #GRAPHICSET(#PEEK(#PC+$01)).
  $C7FF,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $C802,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C805,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C808,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C80B,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C80E,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C811,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C814,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C817,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C81A,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C81D,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C820,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C823,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C826,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C829,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C82C,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C82F,$03 Jump to the layout at #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100).
N $C832 Head facing left.
N $C832 #UDGTABLE { #LAYOUT$32,$C8(layout-c832) } UDGTABLE#
@ $C832 label=GraphicLayout_MobileFlamerHeadLeft
  $C832,$02 Set the graphic set to #GRAPHICSET(#PEEK(#PC+$01)).
  $C834,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $C837,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $C83A,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C83D,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C840,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C843,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C846,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C849,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C84C,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C84F,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C852,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C855,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C858,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C85B,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C85E,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C861,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C864,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C867,$03 Jump to the layout at #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100).
N $C86A Head with no features.
N $C86A #UDGTABLE { #LAYOUT$6A,$C8,$00,$05(layout-c86a) } UDGTABLE#
@ $C86A label=GraphicLayout_MobileFlamerHeadBlank
  $C86A,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C86D,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C870,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C873,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C876,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C879,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C87C,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
N $C87F Lower part of the head.
N $C87F #UDGTABLE { #LAYOUT$7F,$C8,$00,$05(layout-c87f) } UDGTABLE#
@ $C87F label=GraphicLayout_MobileFlamer_HeadLower
  $C87F,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C882,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C885,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C888,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
N $C88B Bottom of the head.
N $C88B #UDGTABLE { #LAYOUT$8B,$C8,$00,$05(layout-c88b) } UDGTABLE#
@ $C88B label=GraphicLayout_MobileFlamer_HeadBottom
  $C88B,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C88E,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C891,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C894,$01 Load the stored coordinates and return.
N $C895 Nozzle, from the front.
N $C895 #UDGTABLE { #LAYOUT$95,$C8,$00,$05(layout-c895) } UDGTABLE#
@ $C895 label=GraphicLayout_MobileFlamer_NozzleFront
  $C895,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $C898,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C89B,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C89E,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C8A1,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C8A4,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C8A7,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C8AA,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C8AD,$05 Set the next graphic index from a random list.
  $C8B2,$03 Draw a random tile from the list at #R$C8AD with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C8B5,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C8B8,$01 Load the stored coordinates and return.
N $C8B9 Middle of the head with no features.
N $C8B9 #UDGTABLE { #LAYOUT$B9,$C8,$00,$05(layout-c8b9) } UDGTABLE#
@ $C8B9 label=GraphicLayout_MobileFlamer_HeadMiddle
  $C8B9,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $C8BC,$02 Set the current attribute to
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))).
  $C8BE,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($C8BD)).
  $C8C0,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($C8BD)).
  $C8C2,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($C8BD)).
  $C8C4,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($C8BD)).
  $C8C6,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($C8BD)).
  $C8C8,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($C8BD)).
  $C8CA,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($C8BD)).
  $C8CC,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($C8BD)).
  $C8CE,$02 Draw tile #N(#PEEK(#PC)) and move
. #TILESTEP(#PEEK(#PC+$01),#PEEK($C8BD)).
  $C8D0,$01 Load the stored coordinates and return.
N $C8D1 Wheels from the front.
N $C8D1 #UDGTABLE { #LAYOUT$D1,$C8,$00,$05(layout-c8d1) } UDGTABLE#
@ $C8D1 label=GraphicLayout_MobileFlamer_WheelsFront
  $C8D1,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $C8D4,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C8D7,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C8DA,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C8DD,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C8E0,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C8E3,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C8E6,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C8E9,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C8EC,$01 Load the stored coordinates and return.
N $C8ED Wheel from the side.
N $C8ED #UDGTABLE { #LAYOUT$ED,$C8,$00,$05(layout-c8ed) } UDGTABLE#
@ $C8ED label=GraphicLayout_MobileFlamer_WheelSide
  $C8ED,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $C8F0,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C8F3,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C8F6,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C8F9,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C8FC,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C8FF,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C902,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C905,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C908,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C90B,$01 Load the stored coordinates and return.
N $C90C Wheel from the side, after turning a little.
N $C90C #UDGTABLE { #LAYOUT$0C,$C9,$00,$05(layout-c90c) } UDGTABLE#
@ $C90C label=GraphicLayout_MobileFlamer_WheelSideTurned
  $C90C,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $C90F,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C912,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C915,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C918,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C91B,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C91E,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C921,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C924,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C927,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C92A,$01 Load the stored coordinates and return.
N $C92B Yellow flame shooting to the right.
N $C92B #UDGTABLE { #LAYOUT$2B,$C9,$00,$05(layout-c92b) } UDGTABLE#
@ $C92B label=GraphicLayout_MobileFlamer_YellowFlameRight
  $C92B,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C92E,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C931,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C934,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C937,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C93A,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C93D,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C940,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C943,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C946,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C949,$01 Load the stored coordinates and return.
N $C94A Yellow flame shooting to the right, flickering.
N $C94A #UDGTABLE { #LAYOUT$4A,$C9,$00,$05(layout-c94a) } UDGTABLE#
@ $C94A label=GraphicLayout_MobileFlamer_YellowFlameRight_Flickering
  $C94A,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C94D,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C950,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C953,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C956,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C959,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C95C,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C95F,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C962,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C965,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C968,$01 Load the stored coordinates and return.
N $C969 White flame shooting to the right.
N $C969 #UDGTABLE { #LAYOUT$69,$C9,$00,$05(layout-c969) } UDGTABLE#
@ $C969 label=GraphicLayout_MobileFlamer_WhiteFlameRight
  $C969,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C96C,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C96F,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C972,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C975,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C978,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C97B,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C97E,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C981,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C984,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C987,$01 Load the stored coordinates and return.
N $C988 White flame shooting to the right, flickering.
N $C988 #UDGTABLE { #LAYOUT$88,$C9,$00,$05(layout-c988) } UDGTABLE#
@ $C988 label=GraphicLayout_MobileFlamer_WhiteFlameRight_Flickering
  $C988,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C98B,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C98E,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C991,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C994,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C997,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C99A,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C99D,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C9A0,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C9A3,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C9A6,$01 Load the stored coordinates and return.
N $C9A7 Yellow flame shooting to the left.
N $C9A7 #UDGTABLE { #LAYOUT$A7,$C9,$00,$05(layout-c9a7) } UDGTABLE#
@ $C9A7 label=GraphicLayout_MobileFlamer_YellowFlameLeft
  $C9A7,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C9AA,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C9AD,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C9B0,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C9B3,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C9B6,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C9B9,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C9BC,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C9BF,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C9C2,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C9C5,$01 Load the stored coordinates and return.
N $C9C6 Yellow flame shooting to the left, flickering.
N $C9C6 #UDGTABLE { #LAYOUT$C6,$C9,$00,$05(layout-c9c6) } UDGTABLE#
@ $C9C6 label=GraphicLayout_MobileFlamer_YellowFlameLeft_Flickering
  $C9C6,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C9C9,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C9CC,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C9CF,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C9D2,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C9D5,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C9D8,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C9DB,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C9DE,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C9E1,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C9E4,$01 Load the stored coordinates and return.
N $C9E5 White flame shooting to the left.
N $C9E5 #UDGTABLE { #LAYOUT$E5,$C9,$00,$05(layout-c9e5) } UDGTABLE#
@ $C9E5 label=GraphicLayout_MobileFlamer_WhiteFlameLeft
  $C9E5,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C9E8,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C9EB,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C9EE,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C9F1,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C9F4,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C9F7,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C9FA,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $C9FD,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $CA00,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $CA03,$01 Load the stored coordinates and return.
N $CA04 White flame shooting to the left, flickering.
N $CA04 #UDGTABLE { #LAYOUT$04,$CA,$00,$05(layout-ca04) } UDGTABLE#
@ $CA04 label=GraphicLayout_MobileFlamer_WhiteFlameLeft_Flickering
  $CA04,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $CA07,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $CA0A,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $CA0D,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $CA10,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $CA13,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $CA16,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $CA19,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $CA1C,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $CA1F,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $CA22,$01 Load the stored coordinates and return.

b $CA23 Data: Crusher Scripts
@ $CA23 label=Data_CrusherScripts
D $CA23 The crusher's scripts. They are chosen by #R$CAC4, #R$CAFE and #R$CB44.
N $CA23 Wait below the trap door, then come out.
W $CA23,$02 Graphic-layout pointer #R$CCBA.
W $CA25,$02 Script opcode #N$21 (start loop).
  $CA27,$02 Loop count #N$06 (#R$EC53 reads only the low byte).
W $CA29,$02 Graphic-layout pointer #R$CCBA.
W $CA2B,$02 Script opcode #N$22 (end loop).
W $CA2D,$02 Script opcode #N$4E (the crusher comes out).
W $CA2F,$02 Script opcode #N$49 (raise the crusher).
W $CA31,$02 Graphic-layout pointer #R$CCE6.
W $CA33,$02 Script opcode #N$49 (raise the crusher).
W $CA35,$02 Script opcode #N$4F (the crusher leaves the trap door).
W $CA37,$02 Script opcode #N$01 (jump).
W $CA39,$02 Jump to script address #R$CA43.
N $CA3B Get ready for the next jump.
@ $CA3B label=CrusherScript_GetReady
W $CA3B,$02 Graphic-layout pointer #R$CCC8.
W $CA3D,$02 Graphic-layout pointer #R$CCCE.
W $CA3F,$02 Graphic-layout pointer #R$CCD4.
W $CA41,$02 Graphic-layout pointer #R$CCDA.
N $CA43 Go up at the start of a jump.
@ $CA43 label=CrusherScript_JumpUp
W $CA43,$02 Script opcode #N$21 (start loop).
  $CA45,$02 Loop count #N$04 (#R$EC53 reads only the low byte).
W $CA47,$02 Graphic-layout pointer #R$CCE6.
W $CA49,$02 Script opcode #N$49 (raise the crusher).
W $CA4B,$02 Script opcode #N$22 (end loop).
N $CA4D Move sideways at the top of the jump, and come down on whatever is
. below.
@ $CA4D label=CrusherScript_JumpSideways
W $CA4D,$02 Script opcode #N$21 (start loop).
  $CA4F,$02 Loop count #N$05 (#R$EC53 reads only the low byte).
W $CA51,$02 Graphic-layout pointer #R$CCB9.
W $CA53,$02 Script opcode #N$22 (end loop).
W $CA55,$02 Script opcode #N$4B (the crusher jumps).
W $CA57,$02 Script opcode #N$21 (start loop).
  $CA59,$02 Loop count #N$02 (#R$EC53 reads only the low byte).
W $CA5B,$02 Graphic-layout pointer #R$CCE6.
W $CA5D,$02 Script opcode #N$4A (lower the crusher).
W $CA5F,$02 Script opcode #N$22 (end loop).
W $CA61,$02 Script opcode #N$48 (test the vat).
W $CA63,$02 Script opcode #N$21 (start loop).
  $CA65,$02 Loop count #N$02 (#R$EC53 reads only the low byte).
W $CA67,$02 Graphic-layout pointer #R$CCE6.
W $CA69,$02 Script opcode #N$4A (lower the crusher).
W $CA6B,$02 Script opcode #N$22 (end loop).
W $CA6D,$02 Script opcode #N$4C (the crusher lands).
W $CA6F,$02 Graphic-layout pointer #R$CCE0.
W $CA71,$02 Graphic-layout pointer #R$CCD4.
W $CA73,$02 Graphic-layout pointer #R$CCCE.
W $CA75,$02 Script opcode #N$01 (jump).
W $CA77,$02 Jump to script address #R$CA3B.
N $CA79 Land in the vat and crush an eyeball, then jump up again.
@ $CA79 label=CrusherScript_LandInVat
W $CA79,$02 Graphic-layout pointer #R$CCE6.
W $CA7B,$02 Script opcode #N$4A (lower the crusher).
W $CA7D,$02 Graphic-layout pointer #R$CCE0.
W $CA7F,$02 Graphic-layout pointer #R$CCD4.
W $CA81,$02 Graphic-layout pointer #R$CCCE.
W $CA83,$02 Graphic-layout pointer #R$CCC8.
W $CA85,$02 Script opcode #N$4D (crush an eyeball).
W $CA87,$02 Graphic-layout pointer #R$CCCE.
W $CA89,$02 Graphic-layout pointer #R$CCD4.
W $CA8B,$02 Graphic-layout pointer #R$CCDA.
W $CA8D,$02 Script opcode #N$21 (start loop).
  $CA8F,$02 Loop count #N$03 (#R$EC53 reads only the low byte).
W $CA91,$02 Graphic-layout pointer #R$CCE6.
W $CA93,$02 Script opcode #N$49 (raise the crusher).
W $CA95,$02 Script opcode #N$22 (end loop).
W $CA97,$02 Script opcode #N$01 (jump).
W $CA99,$02 Jump to script address #R$CA4D.
N $CA9B Fall through the open trap door.
@ $CA9B label=CrusherScript_FallThroughTrapDoor
W $CA9B,$02 Script opcode #N$21 (start loop).
  $CA9D,$02 Loop count #N$06 (#R$EC53 reads only the low byte).
W $CA9F,$02 Graphic-layout pointer #R$CCE6.
W $CAA1,$02 Script opcode #N$4A (lower the crusher).
W $CAA3,$02 Script opcode #N$22 (end loop).
W $CAA5,$02 Script opcode #N$50 (the crusher has gone).

c $CAA7 Update Crusher
@ $CAA7 label=Update_Crusher
D $CAA7 Updates the plants, and then moves the crusher if it's the active
. creature.
  $CAA7,$03 Call #R$CE4B to grow the plants.
  $CAAA,$06 Return unless the crusher is the active creature (#R$72AF).
  $CAB0,$06 Fetch the crusher's place in its script (#R$72D7).
  $CAB6,$04 Point #REGix at the crusher (#R$8FF3).
  $CABA,$03 Call #R$CAC4 to move the crusher.
  $CABD,$06 Store the crusher's new place in its script (#R$72D7).
  $CAC3,$01 Return.

c $CAC4 Move Crusher
@ $CAC4 label=Move_Crusher
D $CAC4 Brings the crusher out when the trap door is open, and then runs its
. script.
R $CAC4 IX Address of the crusher's state data
  $CAC4,$08 Jump to #R$EC2E to run the next script instruction if the crusher is
. out in the cave (bit #N$07 of #R$72B3).
  $CACC,$06 Jump to #R$CAE6 if it's hidden (bit #N$07 of its type).
  $CAD2,$05 Jump to #R$EC2E to run the next script instruction if the trap door
. is still open (bit #N$01).
N $CAD7 The crusher has gone, or the trap door was closed before it came out.
. Another creature can be chosen now.
@ $CAD7 label=Move_Crusher_Reset
  $CAD7,$04 Hide the crusher.
  $CADB,$04 There is no active creature (#R$72AF).
  $CADF,$06 Go back to the start of the crusher's script (#R$CA23).
  $CAE5,$01 Return.
N $CAE6 The crusher waits below for the trap door to be opened.
@ $CAE6 label=Move_Crusher_Wait
  $CAE6,$03 Return if the trap door is closed.
  $CAE9,$04 Show the crusher.
  $CAED,$03 Jump to #R$EC2E to run the next script instruction.

c $CAF0 Script Routine: (#N$50) Crusher Has Gone
@ $CAF0 label=Script_CrusherHasGone
D $CAF0 The crusher has fallen back down through the trap door.
R $CAF0 IX Address of the crusher's state data
  $CAF0,$05 The crusher is no longer out in the cave (bit #N$07 of #R$72B3).
  $CAF5,$02 Unlock the trap door (bit #N$04).
  $CAF7,$05 Wait for #N$28 frames before the next creature (#R$72F2).
  $CAFC,$02 Jump to #R$CAD7.

c $CAFE Script Routine: (#N$48) Test Vat
@ $CAFE label=Script_TestVat
D $CAFE Checks whether the crusher is about to land in the vat.
R $CAFE IX Address of the crusher's state data
  $CAFE,$04 Point #REGiy at the vat (#R$9071).
  $CB02,$09 Jump to #R$EC2E to run the next script instruction if their left
. edges aren't in the same place.
  $CB0B,$09 Jump to #R$EC2E to run the next script instruction if they aren't at
. the same depth.
  $CB14,$04 The crusher is in the vat (bit #N$02 of its last byte).
  $CB18,$06 Run the crusher's in-the-vat script (#R$CA79).

c $CB1E Script Routine: (#N$4F) Crusher Leaves Trap Door
@ $CB1E label=Script_CrusherLeavesTrapDoor
D $CB1E Picks how far the crusher jumps each time, and which way it goes first.
R $CB1E IX Address of the crusher's state data
  $CB1E,$04 The trap door is at the crusher's jump position #N$04.
  $CB22,$08 Call #R$EAE5 to pick how far it jumps, from #N$06 to #N$0A
. characters.
  $CB2A,$08 Call #R$EAE5 to pick a direction. If it's right, jump to #R$CB36.
  $CB32,$04 Make the distance negative, to jump left.
N $CB36 The distance is ready.
@ $CB36 label=Script_CrusherLeavesTrapDoor_Store
  $CB36,$03 Store the distance for each jump.
  $CB39,$08 Unlock the trap door (bit #N$04 of #R$72B3).
  $CB41,$03 Jump to #R$EC2E to run the next script instruction.

c $CB44 Script Routine: (#N$4B) Crusher Jumps
@ $CB44 label=Script_CrusherJumps
D $CB44 Moves the crusher sideways while it's in the air. It goes backwards and
. forwards between jump positions #N$00 and #N$0B. The trap door is position
. #N$04.
R $CB44 IX Address of the crusher's state data
  $CB44,$07 Jump to #R$CB52 if the crusher didn't miss the bottle (bit #N$04 of
. its last byte).
  $CB4B,$05 Note that this has been dealt with.
  $CB50,$02 Jump to #R$CB57.
N $CB52 The crusher jumps straight up and down while it's in the vat.
@ $CB52 label=Script_CrusherJumps_TestInVat
  $CB52,$05 Jump to #R$EC2E to run the next script instruction if the crusher is
. in the vat (bit #N$02).
N $CB57 Turn round at either end.
@ $CB57 label=Script_CrusherJumps_TestEnds
  $CB57,$08 Call #R$CBB8 to turn the crusher round if it's at position #N$0B.
  $CB5F,$04 Call #R$CBB8 to turn it round if it's at position #N$00.
N $CB63 #R$CBB6 also comes here, to jump over the vat.
@ $CB63 label=Script_CrusherJumps_Move
  $CB63,$07 Jump to #R$CB6D if the crusher is jumping left.
  $CB6A,$01 Move on to the next position.
  $CB6B,$02 Jump to #R$CB6E.
N $CB6D The crusher is jumping left.
@ $CB6D label=Script_CrusherJumps_Left
  $CB6D,$01 Go back to the last position.
N $CB6E Move the crusher by the distance of one jump.
@ $CB6E label=Script_CrusherJumps_Store
  $CB6E,$03 Store the new position.
  $CB71,$0E Add the distance to the crusher's left and right edges.
  $CB7F,$08 Unlock the trap door (bit #N$04 of #R$72B3).
  $CB87,$08 Jump to #R$EC2E to run the next script instruction if the crusher
. isn't over the trap door (left edge at #N$6C).
  $CB8F,$08 Lock the trap door again.
  $CB97,$04 Jump to #R$CBA1 if the trap door is closed (bit #N$01).
  $CB9B,$06 Run the crusher's fall-through-the-trap-door script (#R$CA9B).
N $CBA1 The crusher won't land in a vat which is standing on the trap door.
@ $CBA1 label=Script_CrusherJumps_TestVat
  $CBA1,$04 Point #REGiy at the vat (#R$9071).
  $CBA5,$09 Jump to #R$EC2E to run the next script instruction if it isn't at
. the same place as the crusher.
  $CBAE,$08 Jump to #R$EC2E to run the next script instruction if it isn't at
. depth #N$03.
  $CBB6,$02 Jump to #R$CB63 to move on by one more jump.
N $CBB8 Turn the crusher round.
@ $CBB8 label=TurnCrusherRound
  $CBB8,$01 Stash the jump position on the stack.
  $CBB9,$08 Reverse the distance for each jump.
  $CBC1,$01 Restore the jump position from the stack.
  $CBC2,$01 Return.

c $CBC3 Script Routine: (#N$4E) Crusher Comes Out
@ $CBC3 label=Script_CrusherComesOut
D $CBC3 The crusher has started to come through the trap door.
M $CBC3,$08 The crusher is out in the cave (bit #N$07 of #R$72B3), and the trap
. door is locked while it comes through (bit #N$04).
  $CBC3,$03 Fetch #R$72B3.
  $CBC6,$02,b$01 Set bits #N$04 and #N$07.
  $CBC8,$03 Write it back to #R$72B3.
  $CBCB,$03 Jump to #R$EC2E to run the next script instruction.

c $CBCE Script Routine: (#N$4D) Crush Eyeball
@ $CBCE label=Script_CrushEyeball
D $CBCE The crusher has landed in the vat. If there is an eyeball in there, its
. juice comes out of the spout, and the bottle has to be in the right place to
. catch it.
R $CBCE IX Address of the crusher's state data
  $CBCE,$06 Jump to #R$CBDB if there are any eyeballs in the vat (#R$72C2).
  $CBD4,$04 There is nothing to crush, so the crusher leaves the vat (bit #N$02
. of its last byte).
  $CBD8,$03 Jump to #R$EC2E to run the next script instruction.
N $CBDB Crush one eyeball.
@ $CBDB label=Script_CrushEyeball_Pour
  $CBDB,$04 Take one off the number of eyeballs.
  $CBDF,$0B Change the vat's layout (#R$9071(#N$907B)) to show it pouring
. (#R$A166).
  $CBEA,$04 Note that the vat is pouring (bit #N$03).
  $CBEE,$04 The bottle has to be next to the vat's right edge.
  $CBF2,$03 Fetch the vat's depth.
  $CBF5,$04 Point #REGiy at the bottle (#R$900F).
  $CBF9,$06 Jump to #R$CC12 if the bottle's left edge is in the right place.
N $CBFF The juice misses the bottle.
@ $CBFF label=Script_CrushEyeball_Miss
  $CBFF,$08 Set bit #N$02 of #R$72B9 for the dialogue.
  $CC07,$04 Note that the crusher missed (bit #N$04).
  $CC0B,$04 The crusher leaves the vat (bit #N$02).
  $CC0F,$03 Jump to #R$EC2E to run the next script instruction.
N $CC12 The bottle also has to be at the same depth as the vat.
@ $CC12 label=Script_CrushEyeball_TestDepth
  $CC12,$06 Jump to #R$CBFF if the bottle isn't at the same depth.
N $CC18 #HTML(#AUDIO0(vat.wav)(#INCLUDE(Vat)))
  $CC18,$05 Call #R$F8F9 to choose sound #N($11), whatever else is waiting.
  $CC1D,$04 There is something in the bottle now (bit #N$07 of flags byte 2).
  $CC21,$08 The juice didn't miss (bit #N$02 of #R$72B9).
  $CC29,$07 Add one to the number of crushed eyeballs in the bottle (#R$72C1).
  $CC30,$07 Move the bottle on to its next picture.
  $CC37,$0D Fetch the layout for that picture from the table at #R$CC4B.
  $CC44,$04 Write it to the bottle's layout (#R$900F(#N$9019)).
  $CC48,$03 Jump to #R$EC2E to run the next script instruction.
N $CC4B The bottle's layout for each number of eyeballs in it.
@ $CC4B label=Data_BottleLayouts
W $CC4B,$02 Graphic-layout pointer #R$A051.
W $CC4D,$02 Graphic-layout pointer #R$A04B.
W $CC4F,$02 Graphic-layout pointer #R$A045.
W $CC51,$02 Graphic-layout pointer #R$A03F.

c $CC53 Script Routine: (#N$49) Raise Crusher
@ $CC53 label=Script_RaiseCrusher
D $CC53 Moves the crusher up. If it has just made the vat pour, this also puts
. the vat back to normal.
R $CC53 IX Address of the crusher's state data
  $CC53,$10 Move the crusher up #N$04 characters.
  $CC63,$07 Jump to #R$EC2E to run the next script instruction if the vat isn't
. pouring (bit #N$03 of the crusher's last byte).
  $CC6A,$04 Note that it has stopped.
  $CC6E,$07 Change the vat's layout (#R$9071(#N$907B)) back to #R$A18B.
  $CC75,$03 Jump to #R$EC2E to run the next script instruction.

c $CC78 Script Routine: (#N$4A) Lower Crusher
@ $CC78 label=Script_LowerCrusher
D $CC78 Moves the crusher down.
R $CC78 IX Address of the crusher's state data
  $CC78,$10 Move the crusher down #N$04 characters.
  $CC88,$03 Jump to #R$EC2E to run the next script instruction.

c $CC8B Script Routine: (#N$4C) Crusher Lands
@ $CC8B label=Script_CrusherLands
D $CC8B The crusher has hit the floor, so this checks whether it has landed on
. Berk.
R $CC8B IX Address of the crusher's state data
N $CC8B #HTML(#AUDIO0(thump.wav)(#INCLUDE(Thump)))
  $CC8B,$05 Call #R$F8F9 to choose sound #N($0E), whatever else is waiting.
  $CC90,$08 Jump to #R$CC9F if Berk is at the same depth (#R$7305).
  $CC98,$07 Jump to #R$EC2E to run the next script instruction if he isn't one
. step further away.
N $CC9F Berk is near enough to be hit.
@ $CC9F label=Script_CrusherLands_TestBerk
  $CC9F,$09 Jump to #R$EC2E to run the next script instruction if Berk is to the
. left of the crusher (#R$7304).
  $CCA8,$0B Jump to #R$EC2E to run the next script instruction if he's to the
. right of it (#R$7303).
  $CCB3,$03 Call #R$EA73 to fling Berk to a random position.
  $CCB6,$03 Jump to #R$EC2E to run the next script instruction.

b $CCB9 Graphic Layouts: Crusher
@ $CCB9 label=GraphicLayouts_Crusher
D $CCB9 The crusher's layouts, used by its scripts at #R$CA23.
N $CCB9 #UDGTABLE {
. #LAYOUT$C8,$CC,$00,$04,$23(*crusher-ccc8)
. #LAYOUT$CE,$CC,$00,$04,$23(*crusher-ccce)
. #LAYOUT$D4,$CC,$00,$04,$23(*crusher-ccd4)
. #LAYOUT$DA,$CC,$00,$04,$23(*crusher-ccda)
. #LAYOUT$E6,$CC,$00,$04,$23(*crusher-cce6)
. #LAYOUT$E0,$CC,$00,$04,$23(*crusher-cce0)
. #FRAMES(crusher-ccc8,16;crusher-ccce;crusher-ccd4;crusher-ccda;crusher-cce6;
. crusher-cce0;crusher-ccd4;crusher-ccce)({ScreenshotImagePath}/crusher-jumping)
. } UDGTABLE#
  $CCB9,$01 Load the stored coordinates and return.
N $CCBA Waiting below the trap door, with the eyes moving up and down.
@ $CCBA label=GraphicLayout_Crusher_Waiting
  $CCBA,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically, and store as the base coordinates.
  $CCBD,$0B,$0B Increment the index and jump to one of #R$CCC8, #R$CCCE,
. #R$CCD4, #R$CCCE.
N $CCC8 Crouching, with the eyes down.
N $CCC8 #UDGTABLE { #LAYOUT$C8,$CC(layout-ccc8) } UDGTABLE#
@ $CCC8 label=GraphicLayout_Crusher_Crouching_EyesDown
  $CCC8,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $CCCB,$03 Jump to the layout at #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100).
N $CCCE Crouching, with the eyes halfway up.
N $CCCE #UDGTABLE { #LAYOUT$CE,$CC(layout-ccce) } UDGTABLE#
@ $CCCE label=GraphicLayout_Crusher_Crouching_EyesHalfway
  $CCCE,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $CCD1,$03 Jump to the layout at #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100).
N $CCD4 Crouching, with the eyes up.
N $CCD4 #UDGTABLE { #LAYOUT$D4,$CC(layout-ccd4) } UDGTABLE#
@ $CCD4 label=GraphicLayout_Crusher_Crouching_EyesUp
  $CCD4,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $CCD7,$03 Jump to the layout at #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100).
N $CCDA Legs half stretched, with the eyes down.
N $CCDA #UDGTABLE { #LAYOUT$DA,$CC,$00,$04(layout-ccda) } UDGTABLE#
@ $CCDA label=GraphicLayout_Crusher_HalfStretched_EyesDown
  $CCDA,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $CCDD,$03 Jump to the layout at #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100).
N $CCE0 Legs half stretched, with the eyes up.
N $CCE0 #UDGTABLE { #LAYOUT$E0,$CC,$00,$04(layout-cce0) } UDGTABLE#
@ $CCE0 label=GraphicLayout_Crusher_HalfStretched_EyesUp
  $CCE0,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $CCE3,$03 Jump to the layout at #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100).
N $CCE6 Legs fully stretched, with the eyes up.
N $CCE6 #UDGTABLE { #LAYOUT$E6,$CC,$00,$04,$23(layout-cce6) } UDGTABLE#
@ $CCE6 label=GraphicLayout_Crusher_FullyStretched
  $CCE6,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $CCE9,$03 Jump to the layout at #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100).
N $CCEC Body and legs while crouching.
N $CCEC #UDGTABLE { #LAYOUT$EC,$CC(layout-ccec) } UDGTABLE#
@ $CCEC label=GraphicLayout_Crusher_Crouching_Body
  $CCEC,$02 Set the graphic set to #GRAPHICSET(#PEEK(#PC+$01)).
  $CCEE,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $CCF1,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $CCF4,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $CCF7,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $CCFA,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $CCFD,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $CD00,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $CD03,$03 Jump to the layout at #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100).
N $CD06 Body and legs while half stretched.
N $CD06 #UDGTABLE { #LAYOUT$06,$CD,$00,$04(layout-cd06) } UDGTABLE#
@ $CD06 label=GraphicLayout_Crusher_HalfStretched_Body
  $CD06,$02 Set the graphic set to #GRAPHICSET(#PEEK(#PC+$01)).
  $CD08,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically, and store as the base coordinates.
  $CD0B,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $CD0E,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $CD11,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $CD14,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $CD17,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $CD1A,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $CD1D,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $CD20,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $CD23,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $CD26,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $CD29,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $CD2C,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $CD2F,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $CD32,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $CD35,$03 Jump to the layout at #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100).
N $CD38 Body and legs while fully stretched.
N $CD38 #UDGTABLE { #LAYOUT$38,$CD,$00,$04(layout-cd38) } UDGTABLE#
@ $CD38 label=GraphicLayout_Crusher_FullyStretched_Body
  $CD38,$02 Set the graphic set to #GRAPHICSET(#PEEK(#PC+$01)).
  $CD3A,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically, and store as the base coordinates.
  $CD3D,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $CD40,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $CD43,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $CD46,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $CD49,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $CD4C,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $CD4F,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $CD52,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $CD55,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $CD58,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $CD5B,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $CD5E,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $CD61,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $CD64,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $CD67,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $CD6A,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $CD6D,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $CD70,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $CD73,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $CD76,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $CD79,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $CD7C,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $CD7F,$01 Load the stored coordinates and return.
N $CD80 Feet.
N $CD80 #UDGTABLE { #LAYOUT$80,$CD,$00,$04(layout-cd80) } UDGTABLE#
@ $CD80 label=GraphicLayout_Crusher_Feet
  $CD80,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $CD83,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $CD86,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $CD89,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $CD8C,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $CD8F,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $CD92,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $CD95,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $CD98,$01 Load the stored coordinates and return.
N $CD99 Body, with one of the mouths below picked at random.
N $CD99 #UDGTABLE { #LAYOUT$99,$CD,$00,$04(layout-cd99) } UDGTABLE#
@ $CD99 label=GraphicLayout_Crusher_Mouth
  $CD99,$0F,$0F Jump to a time-weighted random layout address (#R$CDA8,
. #R$CDB4, #R$CDC0).
N $CDA8 Mouth open.
N $CDA8 #UDGTABLE { #LAYOUT$A8,$CD,$00,$04(layout-cda8) } UDGTABLE#
@ $CDA8 label=GraphicLayout_Crusher_Mouth_Open
  $CDA8,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $CDAB,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $CDAE,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $CDB1,$03 Jump to the layout at #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100).
N $CDB4 Mouth closed.
N $CDB4 #UDGTABLE { #LAYOUT$B4,$CD,$00,$04(layout-cdb4) } UDGTABLE#
@ $CDB4 label=GraphicLayout_Crusher_Mouth_Closed
  $CDB4,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $CDB7,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $CDBA,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $CDBD,$03 Jump to the layout at #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100).

b $CDC0 Graphic Layout: Crusher Face
@ $CDC0 label=GraphicLayout_CrusherFace
D $CDC0 The rest of the crusher's pictures (#R$CCB9). This is the last of three
. mouths. It's followed by the rest of the crusher's head and body, and then the
. eyes.
N $CDC0 #UDGTABLE { #LAYOUT$C0,$CD,$00,$04(layout-cdc0) } UDGTABLE#
  $CDC0,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $CDC3,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $CDC6,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
N $CDC9 The rest of the crusher's head and body.
N $CDC9 #UDGTABLE { #LAYOUT$C9,$CD,$00,$04(layout-cdc9) } UDGTABLE#
@ $CDC9 label=GraphicLayout_Crusher_HeadAndBody
  $CDC9,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $CDCC,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $CDCF,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $CDD2,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $CDD5,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $CDD8,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $CDDB,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $CDDE,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $CDE1,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $CDE4,$01 Load the stored coordinates and return.
N $CDE5 The crusher's eyes.
N $CDE5 #UDGTABLE { #LAYOUT$E5,$CD,$00,$04(layout-cde5) } UDGTABLE#
@ $CDE5 label=GraphicLayout_Crusher_EyesDown
  $CDE5,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $CDE8,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $CDEB,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $CDEE,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $CDF1,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $CDF4,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $CDF7,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $CDFA,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $CDFD,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $CE00,$01 Load the stored coordinates and return.
N $CE01 The eyes, starting to pop out on their springs.
N $CE01 #UDGTABLE { #LAYOUT$01,$CE,$00,$04(layout-ce01) } UDGTABLE#
@ $CE01 label=GraphicLayout_Crusher_EyesHalfway
  $CE01,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $CE04,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $CE07,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $CE0A,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $CE0D,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $CE10,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $CE13,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $CE16,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $CE19,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $CE1C,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $CE1F,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $CE22,$01 Load the stored coordinates and return.
N $CE23 The eyes, popped out as far as they go.
N $CE23 #UDGTABLE { #LAYOUT$23,$CE,$00,$04(layout-ce23) } UDGTABLE#
@ $CE23 label=GraphicLayout_Crusher_EyesUp
  $CE23,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $CE26,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $CE29,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $CE2C,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $CE2F,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $CE32,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $CE35,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $CE38,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $CE3B,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $CE3E,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $CE41,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $CE44,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $CE47,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $CE4A,$01 Load the stored coordinates and return.

c $CE4B Update Plants
@ $CE4B label=Update_Plants
D $CE4B Grows the plants in the three plant pots. A fully-grown plant which is
. left for too long drops its eyeball.
  $CE4B,$06 Return if there are no plants to grow (bit #N$03 of #R$72B9).
  $CE51,$02 Reset this. It's set again below if a plant is still growing.
  $CE53,$04 Point #REGix at the first plant pot (#R$8F75).
  $CE57,$02 There are #N$03 plant pots.
N $CE59 Stage #N$00 is an empty pot, and stage #N$0B is a bare plant.
@ $CE59 label=Update_Plants_Loop
  $CE59,$06 Jump to #R$CEBF if there isn't a plant in this pot.
  $CE5F,$04 Jump to #R$CEBF if it has finished (stage #N$0B).
  $CE63,$06 Jump to #R$CE6E if it's time for the next stage.
  $CE69,$03 Count down to the next stage.
  $CE6C,$02 Jump to #R$CEBD.
N $CE6E Move on to the next stage.
@ $CE6E label=Update_Plants_Grow
  $CE6E,$07 Jump to #R$CE8B if the plant isn't about to drop its eyeball (stage
. #N$0A).
  $CE75,$05 Call #R$CEE1 to make an eyeball #N$0C characters above the pot.
  $CE7A,$04 Make it fall (bit #N$07 of flags byte 1).
  $CE7E,$03 Move it one step closer, so that it lands in front of the pot.
  $CE81,$08 Tell #R$B258 that something is falling (bit #N$00 of #R$72B3).
  $CE89,$02 Go back to stage #N$0A.
N $CE8B Store the new stage, and show it.
@ $CE8B label=Update_Plants_NextStage
  $CE8B,$04 Move the plant on by one stage.
  $CE8F,$13 Fetch the layout for the stage from the table at #R$CEC9, and write
. it to the pot's state data. #REGhl is kept on the stack.
  $CEA2,$07 Jump to #R$CEAD if the plant hasn't just finished growing (stage
. #N$07).
  $CEA9,$04 The next stage comes after #N$05 updates, so jump to #R$CEB5.
N $CEAD The later the stage, the longer it takes.
@ $CEAD label=Update_Plants_PickDelay
  $CEAD,$08 Call #R$EAE5 to pick a random number of updates, between #N$08 and
. #N$10 times the stage.
N $CEB5 The delay is ready.
@ $CEB5 label=Update_Plants_StoreDelay
  $CEB5,$03 Store the number of updates until the next stage.
N $CEB8 #HTML(#AUDIO0(plant-growth.wav)(#INCLUDE(PlantGrowth)))
  $CEB8,$05 Call #R$F8F9 to choose sound #N$0F.
N $CEBD This plant isn't finished.
@ $CEBD label=Update_Plants_StillGrowing
  $CEBD,$02 There is still a plant to grow (bit #N$03 of #R$72B9).
N $CEBF This pot is done.
@ $CEBF label=Update_Plants_Next
  $CEBF,$05 Move on to the next pot.
  $CEC4,$04 Jump to #R$CE59 until all the pots are done.
  $CEC8,$01 Return.
N $CEC9 The plant pot's layout for each stage of the plant.
@ $CEC9 label=Data_PlantGrowthLayouts
W $CEC9,$02 Graphic-layout pointer #R$A082.
W $CECB,$02 Graphic-layout pointer #R$A082.
W $CECD,$02 Graphic-layout pointer #R$A0A0.
W $CECF,$02 Graphic-layout pointer #R$A0A9.
W $CED1,$02 Graphic-layout pointer #R$A0AF.
W $CED3,$02 Graphic-layout pointer #R$A0B5.
W $CED5,$02 Graphic-layout pointer #R$A0BB.
W $CED7,$02 Graphic-layout pointer #R$A0CE.
W $CED9,$02 Graphic-layout pointer #R$A0DA.
W $CEDB,$02 Graphic-layout pointer #R$A0E3.
W $CEDD,$02 Graphic-layout pointer #R$A0F2.
W $CEDF,$02 Graphic-layout pointer #R$A0F8.

c $CEE1 Create Eyeball
@ $CEE1 label=Create_Eyeball
D $CEE1 Makes an eyeball above a plant pot, using the slot of a seed which has
. been planted.
R $CEE1 C How many characters above the pot to make it
R $CEE1 IX Address of the plant pot's state data
R $CEE1 O:IY Address of the eyeball's state data
  $CEE1,$01 Stash #REGde on the stack.
  $CEE2,$07 Point #REGiy at the first seed (#R$8F4B). Each record is
. #N($000E,$04,$04) bytes long.
N $CEE9 There is always an unused slot, because the seed which grew this plant
. was removed.
@ $CEE9 label=Create_Eyeball_FindSlot
  $CEE9,$06 Jump to #R$CEF3 if this slot is unused (type #N$00).
  $CEEF,$04 Move on to the next slot, and jump to #R$CEE9.
N $CEF3 Turn the slot into an eyeball.
@ $CEF3 label=Create_Eyeball_FillSlot
  $CEF3,$04 Make it an eyeball (type #N$0E).
  $CEF7,$0C Place it above the pot, three characters tall.
  $CF03,$0B Line it up with the pot's left edge, three characters wide.
  $CF0E,$06 Put it at the same depth as the pot.
  $CF14,$08 Set its layout to #R$A11B.
  $CF1C,$01 Restore #REGde from the stack.
  $CF1D,$01 Return.

c $CF1E Count Eyeball In Vat
@ $CF1E label=Count_EyeballInVat
D $CF1E Counts an eyeball which has landed in the vat.
  $CF1E,$01 Stash #REGhl on the stack.
  $CF1F,$05 An eyeball has been put in the vat (bit #N$04 of #R$72B9).
  $CF24,$07 Add one to the number of eyeballs in the vat (#R$72C2).
  $CF2B,$04 Jump to #R$CF31 unless there are #N$03 of them.
  $CF2F,$02 The vat has all the eyeballs (bit #N$06).
N $CF31 The flags are ready.
@ $CF31 label=Count_EyeballInVat_Finish
  $CF31,$02 There is an eyeball in the vat (bit #N$07).
  $CF33,$01 Restore #REGhl from the stack.
  $CF34,$01 Return.

g $CF35 Pointer: Nearest Worm
@ $CF35 label=Pointer_NearestWorm
D $CF35 Address of the worm which Drutt is chasing. Found by #R$D074 and used by
. #R$D1FE.
W $CF35,$02

c $CF37 Update Worms And Drutt
@ $CF37 label=Update_WormsAndDrutt
D $CF37 Moves the worms, and then Drutt.
  $CF37,$03 Call #R$D45B to move the worms.
  $CF3A,$03 Call #R$D012 to move Drutt.
  $CF3D,$06 Store Drutt's new place in the script (#R$72D3).
  $CF43,$01 Return.

b $CF44 Data: Drutt Scripts
@ $CF44 label=Data_DruttScripts
D $CF44 Drutt's scripts. #R$D074 picks the next one each time that a script
. reaches opcode #N$3E.
N $CF44 Sit still. Drutt also does this while he's in the air.
N $CF44 #UDGTABLE {
. #LAYOUT$5C,$D2(*drutt-d25c)
. #LAYOUT$34,$D2(*drutt-d234)
. #LAYOUT$43,$D2(*drutt-d243)
. #FRAMES(drutt-d25c,16;drutt-d234;drutt-d243,32;drutt-d234,16;
. drutt-d243,32)({ScreenshotImagePath}/drutt-sitting)
. } UDGTABLE#
  $CF44,$02 Graphic-layout pointer #R$D25C.
N $CF46 This also sits still, but skips the first layout (#R$D11C).
@ $CF46 label=DruttScript_SitStill
  $CF46,$02 Graphic-layout pointer #R$D234.
  $CF48,$02 Graphic-layout pointer #R$D243.
  $CF4A,$02 Graphic-layout pointer #R$D243.
  $CF4C,$02 Graphic-layout pointer #R$D234.
  $CF4E,$02 Graphic-layout pointer #R$D243.
  $CF50,$02 Graphic-layout pointer #R$D243.
W $CF52,$02 Script opcode #N$3E (pick Drutt's next move).
N $CF54 Leap to the right.
N $CF54 #UDGTABLE {
. #LAYOUT$B1,$D2(*drutt-d2b1)
. #LAYOUT$C5,$D2(*drutt-d2c5)
. #LAYOUT$D2,$D2(*drutt-d2d2)
. #LAYOUT$DC,$D2(*drutt-d2dc)
. #FRAMES(drutt-d2b1,16;drutt-d2c5;drutt-d2d2;
. drutt-d2dc)({ScreenshotImagePath}/drutt-right)
. } UDGTABLE#
@ $CF54 label=DruttScript_LeapRight
  $CF54,$02 Graphic-layout pointer #R$D2B1.
W $CF56,$02 Script opcode #N$40 (move Drutt up and right).
  $CF58,$02 Graphic-layout pointer #R$D2C5.
W $CF5A,$02 Script opcode #N$40 (move Drutt up and right).
  $CF5C,$02 Graphic-layout pointer #R$D2D2.
W $CF5E,$02 Script opcode #N$43 (Drutt changes depth).
W $CF60,$02 Script opcode #N$42 (move Drutt down and right).
  $CF62,$02 Graphic-layout pointer #R$D2DC.
W $CF64,$02 Script opcode #N$42 (move Drutt down and right).
W $CF66,$02 Script opcode #N$3E (pick Drutt's next move).
W $CF68,$02 Script opcode #N$42 (move Drutt down and right).
  $CF6A,$02 Graphic-layout pointer #R$D2DC.
W $CF6C,$02 Script opcode #N$42 (move Drutt down and right).
  $CF6E,$02 Graphic-layout pointer #R$D2DC.
W $CF70,$02 Script opcode #N$44 (move Drutt down).
  $CF72,$02 Graphic-layout pointer #R$D2B1.
W $CF74,$02 Script opcode #N$3E (pick Drutt's next move).
N $CF76 Hop to the right.
@ $CF76 label=DruttScript_HopRight
  $CF76,$02 Graphic-layout pointer #R$D2B1.
W $CF78,$02 Script opcode #N$40 (move Drutt up and right).
  $CF7A,$02 Graphic-layout pointer #R$D2C5.
W $CF7C,$02 Script opcode #N$40 (move Drutt up and right).
  $CF7E,$02 Graphic-layout pointer #R$D2D2.
W $CF80,$02 Script opcode #N$42 (move Drutt down and right).
  $CF82,$02 Graphic-layout pointer #R$D2DC.
W $CF84,$02 Script opcode #N$44 (move Drutt down).
W $CF86,$02 Script opcode #N$3E (pick Drutt's next move).
N $CF88 Leap to the left.
N $CF88 #UDGTABLE {
. #LAYOUT$FB,$D2(*drutt-d2fb)
. #LAYOUT$0F,$D3(*drutt-d30f)
. #LAYOUT$1C,$D3(*drutt-d31c)
. #LAYOUT$26,$D3(*drutt-d326)
. #FRAMES(drutt-d2fb,16;drutt-d30f;drutt-d31c;
. drutt-d326)({ScreenshotImagePath}/drutt-left)
. } UDGTABLE#
@ $CF88 label=DruttScript_LeapLeft
  $CF88,$02 Graphic-layout pointer #R$D2FB.
W $CF8A,$02 Script opcode #N$3F (move Drutt up and left).
  $CF8C,$02 Graphic-layout pointer #R$D30F.
W $CF8E,$02 Script opcode #N$3F (move Drutt up and left).
  $CF90,$02 Graphic-layout pointer #R$D31C.
W $CF92,$02 Script opcode #N$43 (Drutt changes depth).
W $CF94,$02 Script opcode #N$41 (move Drutt down and left).
  $CF96,$02 Graphic-layout pointer #R$D326.
W $CF98,$02 Script opcode #N$41 (move Drutt down and left).
W $CF9A,$02 Script opcode #N$3E (pick Drutt's next move).
W $CF9C,$02 Script opcode #N$41 (move Drutt down and left).
  $CF9E,$02 Graphic-layout pointer #R$D326.
W $CFA0,$02 Script opcode #N$41 (move Drutt down and left).
  $CFA2,$02 Graphic-layout pointer #R$D326.
W $CFA4,$02 Script opcode #N$44 (move Drutt down).
  $CFA6,$02 Graphic-layout pointer #R$D2FB.
W $CFA8,$02 Script opcode #N$3E (pick Drutt's next move).
N $CFAA Hop to the left.
@ $CFAA label=DruttScript_HopLeft
  $CFAA,$02 Graphic-layout pointer #R$D2FB.
W $CFAC,$02 Script opcode #N$3F (move Drutt up and left).
  $CFAE,$02 Graphic-layout pointer #R$D30F.
W $CFB0,$02 Script opcode #N$3F (move Drutt up and left).
  $CFB2,$02 Graphic-layout pointer #R$D31C.
W $CFB4,$02 Script opcode #N$41 (move Drutt down and left).
  $CFB6,$02 Graphic-layout pointer #R$D326.
W $CFB8,$02 Script opcode #N$44 (move Drutt down).
W $CFBA,$02 Script opcode #N$3E (pick Drutt's next move).
N $CFBC Jump for a worm.
N $CFBC #UDGTABLE {
. #LAYOUT$75,$D2(*drutt-d275)
. #LAYOUT$8D,$D2(*drutt-d28d)
. #FRAMES(drutt-d275,16;drutt-d28d,64)({ScreenshotImagePath}/drutt-jumping)
. } UDGTABLE#
@ $CFBC label=DruttScript_JumpForWorm
  $CFBC,$02 Graphic-layout pointer #R$D275.
W $CFBE,$02 Script opcode #N$45 (move Drutt up).
W $CFC0,$02 Script opcode #N$45 (move Drutt up).
  $CFC2,$02 Graphic-layout pointer #R$D28D.
W $CFC4,$02 Script opcode #N$45 (move Drutt up).
W $CFC6,$02 Script opcode #N$45 (move Drutt up).
  $CFC8,$02 Graphic-layout pointer #R$D28D.
W $CFCA,$02 Script opcode #N$46 (Drutt eats the worm).
  $CFCC,$02 Graphic-layout pointer #R$D28D.
W $CFCE,$02 Script opcode #N$44 (move Drutt down).
W $CFD0,$02 Script opcode #N$44 (move Drutt down).
  $CFD2,$02 Graphic-layout pointer #R$D28D.
W $CFD4,$02 Script opcode #N$44 (move Drutt down).
W $CFD6,$02 Script opcode #N$44 (move Drutt down).
W $CFD8,$02 Script opcode #N$3E (pick Drutt's next move).
N $CFDA Jump up and down.
@ $CFDA label=DruttScript_Jump
  $CFDA,$02 Graphic-layout pointer #R$D234.
W $CFDC,$02 Script opcode #N$45 (move Drutt up).
W $CFDE,$02 Script opcode #N$45 (move Drutt up).
  $CFE0,$02 Graphic-layout pointer #R$D25C.
W $CFE2,$02 Script opcode #N$45 (move Drutt up).
W $CFE4,$02 Script opcode #N$45 (move Drutt up).
  $CFE6,$02 Graphic-layout pointer #R$D25C.
W $CFE8,$02 Script opcode #N$44 (move Drutt down).
W $CFEA,$02 Script opcode #N$44 (move Drutt down).
  $CFEC,$02 Graphic-layout pointer #R$D25C.
W $CFEE,$02 Script opcode #N$44 (move Drutt down).
W $CFF0,$02 Script opcode #N$44 (move Drutt down).
W $CFF2,$02 Script opcode #N$3E (pick Drutt's next move).
N $CFF4 Come back down with a worm.
@ $CFF4 label=DruttScript_LandWithWorm
W $CFF4,$02 Script opcode #N$44 (move Drutt down).
W $CFF6,$02 Script opcode #N$44 (move Drutt down).
  $CFF8,$02 Graphic-layout pointer #R$D28D.
W $CFFA,$02 Script opcode #N$44 (move Drutt down).
W $CFFC,$02 Script opcode #N$44 (move Drutt down).
N $CFFE Eat a worm.
N $CFFE #UDGTABLE {
. #PUSHS
. #FOR$00,$02||$n|
. #POKES$D3A8,$n
. #LAYOUT$89,$D3(*drutt-d389-$n)
. ||
. #FOR$00,$01||$n|
. #POKES$D383,$n
. #LAYOUT$71,$D3(*drutt-d371-$n)
. ||
. #POPS
. #FRAMES(drutt-d389-0,16;drutt-d389-1;drutt-d389-2;drutt-d389-0;drutt-d371-0;
. drutt-d371-1;drutt-d371-0;drutt-d371-1)({ScreenshotImagePath}/drutt-eating)
. } UDGTABLE#
@ $CFFE label=DruttScript_EatWorm
  $CFFE,$02 Graphic-layout pointer #R$D389.
W $D000,$02 Script opcode #N$47 (play Drutt's eating sound).
  $D002,$02 Graphic-layout pointer #R$D389.
  $D004,$02 Graphic-layout pointer #R$D389.
  $D006,$02 Graphic-layout pointer #R$D389.
  $D008,$02 Graphic-layout pointer #R$D371.
  $D00A,$02 Graphic-layout pointer #R$D371.
  $D00C,$02 Graphic-layout pointer #R$D371.
  $D00E,$02 Graphic-layout pointer #R$D371.
W $D010,$02 Script opcode #N$3E (pick Drutt's next move).

c $D012 Update Drutt
@ $D012 label=Update_Drutt
D $D012 Moves Drutt, who hops around the cave after the worms and eats them.
R $D012 O:IX Address of Drutt's state data
  $D012,$06 Fetch Drutt's place in his script (#R$72D3).
  $D018,$04 Point #REGix at Drutt (#R$8FC9).
  $D01C,$07 Jump to #R$D040 if Drutt isn't in the cave (type #N$0C).
  $D023,$06 Jump to #R$D030 if he's falling (bit #N$07 of flags byte 1).
  $D029,$07 Jump to #R$EC2E to run the next script instruction if he hasn't been
. thrown into the air (bit #N$00 of flags byte 2).
N $D030 Drutt can't hop while he's in the air.
@ $D030 label=Update_Drutt_InTheAir
  $D030,$06 Run Drutt's sitting script (#R$CF44).

b $D036 Data: Drutt's Starting State
@ $D036 label=Data_DruttStartingState
D $D036 The first #N($000A,$04,$04) bytes of Drutt's state data. #R$D040 copies
. them to #R$8FC9 when he comes back through the trap door.
  $D036,$0A

c $D040 Bring Drutt Back
@ $D040 label=BringDruttBack
D $D040 Drutt has gone down the trap door, so this waits for a while, and then
. brings him back the next time it's open.
R $D040 IX Address of Drutt's state data
  $D040,$03 Fetch the game event flags (#R$72B3).
  $D043,$06 Jump to #R$D05D if Drutt isn't ready to come back.
  $D049,$03 Return if the trap door is closed (bit #N$01).
  $D04C,$0B Copy Drutt's starting state (#R$D036) to #R$8FC9.
  $D057,$06 Run Drutt's leap-left script (#R$CF88).
N $D05D He only gets ready while the trap door is closed. There is a one in
. #N$3C chance of this in each frame.
@ $D05D label=BringDruttBack_GetReady
  $D05D,$03 Return if the trap door is open (bit #N$01).
  $D060,$07 Call #R$EAE5 to pick a random number from #N$00 to #N($3B), and
. return unless it's #N$00.
  $D067,$04 Drutt is ready to come back.
  $D06B,$01 Return.

c $D06C Script Routine: (#N$47) Play Drutt Eating Sound
@ $D06C label=Script_PlayDruttEatingSound
D $D06C Drutt has eaten a worm.
N $D06C #HTML(#AUDIO0(vat.wav)(#INCLUDE(Vat)))
  $D06C,$05 Call #R$F8F9 to choose sound #N$11.
  $D071,$03 Jump to #R$EC2E to run the next script instruction.

c $D074 Script Routine: (#N$3E) Pick Drutt's Next Move
@ $D074 label=Script_PickDruttMove
D $D074 Looks for the nearest worm, and hops towards it.
R $D074 IX Address of Drutt's state data
  $D074,$02 Start with a distance of #N($FF), as no worm has been found.
  $D076,$04 Point #REGiy at the first worm (#R$8F9F).
  $D07A,$02 There are #N$03 worms.
N $D07C See if this worm is the nearest.
@ $D07C label=PickDruttMove_Loop
  $D07C,$01 Stash the number of worms left on the stack.
  $D07D,$07 Jump to #R$D0A8 if this isn't a worm (type #N$0B).
  $D084,$06 Jump to #R$D0A8 if it's falling (bit #N$07 of flags byte 1).
  $D08A,$07 Jump to #R$D0A8 if it's on the upper level (top edge less than
. #N$1D).
  $D091,$09 Work out how far the worm is to the left of Drutt, and keep this in
. #REGd. If it's on the left, jump to #R$D09C.
  $D09A,$02 The worm is on the right, so make the distance positive.
N $D09C Drutt can only see so far.
@ $D09C label=PickDruttMove_TestDistance
  $D09C,$04 Jump to #R$D0A8 if it's #N$28 or more characters away.
  $D0A0,$03 Jump to #R$D0A8 if it's further away than the nearest worm so far.
  $D0A3,$01 Keep the new distance.
  $D0A4,$04 Store the address of the worm at #R$CF35.
N $D0A8 This worm is done.
@ $D0A8 label=PickDruttMove_Next
  $D0A8,$05 Move on to the next worm.
  $D0AD,$03 Restore the number of worms left from the stack, and jump to #R$D07C
. until they are all done.
  $D0B0,$06 Jump to #R$D124 if no worms were found.
  $D0B6,$04 Point #REGiy at the nearest worm (#R$CF35).
  $D0BA,$08 Jump to #R$D0D0 if it's at the same depth as Drutt.
  $D0C2,$02 Jump to #R$D0CA if it's closer than he is.
  $D0C4,$04 Make Drutt go further away in his next leap (bit #N$03 of his
. direction).
  $D0C8,$02 Jump to #R$D0F0.
N $D0CA The worm is closer than Drutt.
@ $D0CA label=PickDruttMove_Closer
  $D0CA,$04 Make Drutt come closer in his next leap (bit #N$02 of his
. direction).
  $D0CE,$02 Jump to #R$D0F0.
N $D0D0 They are at the same depth.
@ $D0D0 label=PickDruttMove_SameDepth
  $D0D0,$04 Jump to #R$D0F0 if the worm isn't level with Drutt.
  $D0D4,$08 Jump to #R$D0E6 if it's above him.
  $D0DC,$04 Drutt is on top of the worm, so remove it.
  $D0E0,$06 Run Drutt's eating script (#R$CFFE).
N $D0E6 Berk is holding the worm, or it's on top of something.
@ $D0E6 label=PickDruttMove_JumpForWorm
  $D0E6,$04 Drutt can eat the worm when he reaches it (bit #N$06 of his
. direction).
  $D0EA,$06 Run Drutt's jump-for-a-worm script (#R$CFBC).
N $D0F0 Hop towards the worm. #REGd is from the last worm which was checked, so
. with more than one worm this isn't always the way to the nearest.
@ $D0F0 label=PickDruttMove_Hop
  $D0F0,$04 Jump to #R$D108 if the worm is on the right.
  $D0F4,$08 Call #R$EAE5 to pick between a leap and a hop. If it's a hop, jump
. to #R$D102.
  $D0FC,$06 Run Drutt's leap-left script (#R$CF88).
N $D102 Take a shorter hop to the left.
@ $D102 label=PickDruttMove_HopLeft
  $D102,$06 Run Drutt's hop-left script (#R$CFAA).
N $D108 The worm is on the right.
@ $D108 label=PickDruttMove_Right
  $D108,$08 Call #R$EAE5 to pick between a leap and a hop. If it's a hop, jump
. to #R$D116.
  $D110,$06 Run Drutt's leap-right script (#R$CF54).
N $D116 Take a shorter hop to the right.
@ $D116 label=PickDruttMove_HopRight
  $D116,$06 Run Drutt's hop-right script (#R$CF76).
N $D11C Four scripts to pick from at random.
@ $D11C label=Data_RandomDruttScripts
W $D11C,$02 Script address #R$CF54.
W $D11E,$02 Script address #R$CF88.
W $D120,$02 Script address #R$CFDA.
W $D122,$02 Script address #R$CF46.
N $D124 There aren't any worms near Drutt, so he hops around at random.
@ $D124 label=PickDruttMove_NoWorms
  $D124,$08 Call #R$EAE5 to pick a random number up to #N$04. Unless it's
. #N($00), jump to #R$D13F.
  $D12C,$07 Jump to #R$D139 if Drutt is on the left of the cave (less than
. #N$70).
  $D133,$06 Run Drutt's hop-left script (#R$CFAA).
N $D139 Go towards the middle from the left.
@ $D139 label=PickDruttMove_LeapToMiddle
  $D139,$06 Run Drutt's leap-right script (#R$CF54).
N $D13F Pick any of the moves.
@ $D13F label=PickDruttMove_Random
  $D13F,$09 Call #R$EAE5 to pick one of the four scripts in the table at
. #R$D11C.
  $D148,$08 Fetch the address of the script.
  $D150,$03 Jump to #R$EC30 to run it.

c $D153 Script Routine: (#N$43) Drutt Changes Depth
@ $D153 label=Script_DruttChangesDepth
D $D153 Moves Drutt closer or further away in the middle of a leap. The floor at
. each depth is one character lower than the one behind it, so part of the
. script is skipped to make him land at the right height.
R $D153 IX Address of Drutt's state data
R $D153 HL Address of this script instruction
  $D153,$06 Jump to #R$D186 if Drutt wants to come closer (bit #N$02 of his
. direction).
  $D159,$07 Jump to #R$EC2E to run the next script instruction if he doesn't
. want to go further away (bit #N$03).
  $D160,$04 Note that this has been dealt with.
  $D164,$08 Jump to #R$EC2E to run the next script instruction if he's already
. as far away as he can go (depth #N$01).
  $D16C,$06 Call #R$F25F, and jump to #R$EC2E to run the next script instruction
. if he's inside something.
  $D172,$05 Call #R$F25B to look one step further away. If there is nothing
. there, jump to #R$D17C.
  $D177,$05 Jump to #R$EC2E to run the next script instruction if it's Berk
. (type #N$1F).
N $D17C There is nothing in the way, so move Drutt back.
@ $D17C label=DruttChangesDepth_Away
  $D17C,$04 Skip two words of the script.
  $D180,$03 Move Drutt one step further away.
  $D183,$03 Jump to #R$EC2E to run the next script instruction.
N $D186 Drutt wants to come closer.
@ $D186 label=DruttChangesDepth_TestCloser
  $D186,$04 Note that this has been dealt with.
  $D18A,$08 Jump to #R$EC2E to run the next script instruction if he's already
. as close as he can go (depth #N$05).
  $D192,$06 Call #R$F2C7 to look one step closer. If there is something there,
. jump to #R$EC2E to run the next script instruction.
  $D198,$05 Call #R$F2C2, and jump to #R$D1A2 if he isn't inside anything.
  $D19D,$05 Jump to #R$EC2E to run the next script instruction if it's Berk
. (type #N$1F).
N $D1A2 There is nothing in the way, so bring Drutt forward.
@ $D1A2 label=DruttChangesDepth_Closer
  $D1A2,$04 Skip four words of the script.
  $D1A6,$03 Move Drutt one step closer.
  $D1A9,$03 Jump to #R$EC2E to run the next script instruction.

c $D1AC Script Routine: (#N$40) Move Drutt Up And Right
@ $D1AC label=Script_MoveDruttUpAndRight
D $D1AC Moves Drutt up, and also right unless part of the scenery is in the way.
R $D1AC IX Address of Drutt's state data
  $D1AC,$05 Call #R$F38D to look to the right. If there is nothing there, jump
. to #R$D1B5.
  $D1B1,$04 Jump to #R$D1CC if it's part of the scenery (type #N$32 or higher).
N $D1B5 Drutt can move right.
@ $D1B5 label=Script_MoveDruttUpAndRight_Step
  $D1B5,$06 Move Drutt right one character.
  $D1BB,$02 Jump to #R$D1CC to move him up.

c $D1BD Script Routine: (#N$3F) Move Drutt Up And Left
@ $D1BD label=Script_MoveDruttUpAndLeft
D $D1BD Moves Drutt up, and also left unless part of the scenery is in the way.
R $D1BD IX Address of Drutt's state data
E $D1BD Continue on to #R$D1CC.
  $D1BD,$05 Call #R$F32A to look to the left. If there is nothing there, jump to
. #R$D1C6.
  $D1C2,$04 Jump to #R$D1CC if it's part of the scenery (type #N$32 or higher).
N $D1C6 Drutt can move left.
@ $D1C6 label=Script_MoveDruttUpAndLeft_Step
  $D1C6,$06 Move Drutt left one character.

c $D1CC Script Routine: (#N$45) Move Drutt Up
@ $D1CC label=Script_MoveDruttUp
D $D1CC Moves Drutt up.
R $D1CC IX Address of Drutt's state data
  $D1CC,$06 Move Drutt up one character.
  $D1D2,$03 Jump to #R$EC2E to run the next script instruction.

c $D1D5 Script Routine: (#N$42) Move Drutt Down And Right
@ $D1D5 label=Script_MoveDruttDownAndRight
D $D1D5 Moves Drutt down, and also right unless part of the scenery is in the
. way.
R $D1D5 IX Address of Drutt's state data
  $D1D5,$05 Call #R$F38D to look to the right. If there is nothing there, jump
. to #R$D1DE.
  $D1DA,$04 Jump to #R$D1F5 if it's part of the scenery (type #N$32 or higher).
N $D1DE Drutt can move right.
@ $D1DE label=Script_MoveDruttDownAndRight_Step
  $D1DE,$06 Move Drutt right one character.
  $D1E4,$02 Jump to #R$D1F5 to move him down.

c $D1E6 Script Routine: (#N$41) Move Drutt Down And Left
@ $D1E6 label=Script_MoveDruttDownAndLeft
D $D1E6 Moves Drutt down, and also left unless part of the scenery is in the
. way.
R $D1E6 IX Address of Drutt's state data
E $D1E6 Continue on to #R$D1F5.
  $D1E6,$05 Call #R$F32A to look to the left. If there is nothing there, jump to
. #R$D1EF.
  $D1EB,$04 Jump to #R$D1F5 if it's part of the scenery (type #N$32 or higher).
N $D1EF Drutt can move left.
@ $D1EF label=Script_MoveDruttDownAndLeft_Step
  $D1EF,$06 Move Drutt left one character.

c $D1F5 Script Routine: (#N$44) Move Drutt Down
@ $D1F5 label=Script_MoveDruttDown
D $D1F5 Moves Drutt down.
R $D1F5 IX Address of Drutt's state data
  $D1F5,$06 Move Drutt down one character.
  $D1FB,$03 Jump to #R$EC2E to run the next script instruction.

c $D1FE Script Routine: (#N$46) Drutt Eats Worm
@ $D1FE label=Script_DruttEatsWorm
D $D1FE Drutt has reached the top of his jump. If he was jumping for a worm, he
. eats it, even if Berk is holding it.
R $D1FE IX Address of Drutt's state data
  $D1FE,$07 Jump to #R$EC2E to run the next script instruction if he isn't
. jumping for a worm (bit #N$06 of his direction).
  $D205,$04 Note that this has been dealt with.
  $D209,$06 Stash #REGix on the stack, and point it at the worm (#R$CF35).
  $D20F,$04 Remove the worm.
  $D213,$06 Jump to #R$D227 if Berk isn't holding it (bit #N$05 of flags byte
. 1).
  $D219,$04 Point #REGix at Berk (#R$909B).
  $D21D,$04 Lock Berk's script, so that he can't be controlled.
  $D221,$06 Make Berk let go of the worm, by changing his place in his script
. (#R$72B1) to #R$BA35.
N $D227 The worm has gone.
@ $D227 label=Script_DruttEatsWorm_Finish
  $D227,$02 Restore #REGix from the stack.
N $D229 #HTML(#AUDIO0(vat.wav)(#INCLUDE(Vat)))
  $D229,$05 Call #R$F8F9 to choose sound #N$11.
  $D22E,$06 Run Drutt's landing script (#R$CFF4).

b $D234 Graphic Layouts: Drutt
@ $D234 label=GraphicLayouts_Drutt
D $D234 Drutt's layouts, used by his scripts at #R$CF44. The worms' scripts
. follow at #R$D3C8.
N $D234 Sitting, facing front.
N $D234 #UDGTABLE { #LAYOUT$34,$D2(layout-d234) } UDGTABLE#
  $D234,$02 Choose sound #N(#PEEK(#PC+$01)).
  $D236,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $D239,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $D23C,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $D23F,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $D242,$01 Load the stored coordinates and return.
N $D243 Starting to jump, facing front.
N $D243 #UDGTABLE { #LAYOUT$43,$D2(layout-d243) } UDGTABLE#
@ $D243 label=GraphicLayout_Drutt_StartingToJump
  $D243,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically, and store as the base coordinates.
  $D246,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $D249,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $D24C,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $D24F,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $D252,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $D255,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $D258,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $D25B,$01 Load the stored coordinates and return.
N $D25C In the air, facing front.
N $D25C #UDGTABLE { #LAYOUT$5C,$D2(layout-d25c) } UDGTABLE#
@ $D25C label=GraphicLayout_Drutt_InAir
  $D25C,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $D25F,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $D262,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $D265,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $D268,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $D26B,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $D26E,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $D271,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $D274,$01 Load the stored coordinates and return.
N $D275 Sitting, facing away.
N $D275 #UDGTABLE { #LAYOUT$75,$D2(layout-d275) } UDGTABLE#
@ $D275 label=GraphicLayout_Drutt_SittingFacingAway
  $D275,$02 Set the graphic set to #GRAPHICSET(#PEEK(#PC+$01)).
  $D277,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $D27A,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $D27D,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $D280,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $D283,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $D286,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $D289,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $D28C,$01 Load the stored coordinates and return.
N $D28D In the air, facing away.
N $D28D #UDGTABLE { #LAYOUT$8D,$D2(layout-d28d) } UDGTABLE#
@ $D28D label=GraphicLayout_Drutt_InAirFacingAway
  $D28D,$02 Set the graphic set to #GRAPHICSET(#PEEK(#PC+$01)).
  $D28F,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $D292,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $D295,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $D298,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $D29B,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $D29E,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $D2A1,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $D2A4,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $D2A7,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $D2AA,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $D2AD,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $D2B0,$01 Load the stored coordinates and return.
N $D2B1 Sitting, facing right.
N $D2B1 #UDGTABLE { #LAYOUT$B1,$D2(layout-d2b1) } UDGTABLE#
@ $D2B1 label=GraphicLayout_Drutt_SittingRight
  $D2B1,$02 Choose sound #N(#PEEK(#PC+$01)).
  $D2B3,$02 Set the graphic set to #GRAPHICSET(#PEEK(#PC+$01)).
  $D2B5,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $D2B8,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $D2BB,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $D2BE,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $D2C1,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $D2C4,$01 Load the stored coordinates and return.
N $D2C5 Leaping to the right, with the leg stretched out behind.
N $D2C5 #UDGTABLE { #LAYOUT$C5,$D2(layout-d2c5) } UDGTABLE#
@ $D2C5 label=GraphicLayout_Drutt_LeapingRight_LegBehind
  $D2C5,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $D2C8,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $D2CB,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $D2CE,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $D2D1,$01 Load the stored coordinates and return.
N $D2D2 Leaping to the right, with the leg tucked in.
N $D2D2 #UDGTABLE { #LAYOUT$D2,$D2(layout-d2d2) } UDGTABLE#
@ $D2D2 label=GraphicLayout_Drutt_LeapingRight_LegTucked
  $D2D2,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $D2D5,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $D2D8,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $D2DB,$01 Load the stored coordinates and return.
N $D2DC Leaping to the right, with the leg out in front.
N $D2DC #UDGTABLE { #LAYOUT$DC,$D2(layout-d2dc) } UDGTABLE#
@ $D2DC label=GraphicLayout_Drutt_LeapingRight_LegInFront
  $D2DC,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $D2DF,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $D2E2,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $D2E5,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $D2E8,$01 Load the stored coordinates and return.
N $D2E9 Body facing right.
N $D2E9 #UDGTABLE { #LAYOUT$E9,$D2,$00,$06(layout-d2e9) } UDGTABLE#
@ $D2E9 label=GraphicLayout_Drutt_BodyRight
  $D2E9,$02 Set the graphic set to #GRAPHICSET(#PEEK(#PC+$01)).
  $D2EB,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $D2EE,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $D2F1,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $D2F4,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $D2F7,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $D2FA,$01 Load the stored coordinates and return.
N $D2FB Sitting, facing left.
N $D2FB #UDGTABLE { #LAYOUT$FB,$D2(layout-d2fb) } UDGTABLE#
@ $D2FB label=GraphicLayout_Drutt_SittingLeft
  $D2FB,$02 Choose sound #N(#PEEK(#PC+$01)).
  $D2FD,$02 Set the graphic set to #GRAPHICSET(#PEEK(#PC+$01)).
  $D2FF,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $D302,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $D305,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $D308,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $D30B,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $D30E,$01 Load the stored coordinates and return.
N $D30F Leaping to the left, with the leg stretched out behind.
N $D30F #UDGTABLE { #LAYOUT$0F,$D3(layout-d30f) } UDGTABLE#
@ $D30F label=GraphicLayout_Drutt_LeapingLeft_LegBehind
  $D30F,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $D312,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $D315,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $D318,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $D31B,$01 Load the stored coordinates and return.
N $D31C Leaping to the left, with the leg tucked in.
N $D31C #UDGTABLE { #LAYOUT$1C,$D3(layout-d31c) } UDGTABLE#
@ $D31C label=GraphicLayout_Drutt_LeapingLeft_LegTucked
  $D31C,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $D31F,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $D322,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $D325,$01 Load the stored coordinates and return.
N $D326 Leaping to the left, with the leg out in front.
N $D326 #UDGTABLE { #LAYOUT$26,$D3(layout-d326) } UDGTABLE#
@ $D326 label=GraphicLayout_Drutt_LeapingLeft_LegInFront
  $D326,$03 Process the nested layout at
. #R(#PEEK(#PC+$01)+#PEEK(#PC+$02)*$0100), then return to the base coordinates.
  $D329,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $D32C,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $D32F,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $D332,$01 Load the stored coordinates and return.
N $D333 Body facing left.
N $D333 #UDGTABLE { #LAYOUT$33,$D3,$00,$06(layout-d333) } UDGTABLE#
@ $D333 label=GraphicLayout_Drutt_BodyLeft
  $D333,$02 Set the graphic set to #GRAPHICSET(#PEEK(#PC+$01)).
  $D335,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $D338,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $D33B,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $D33E,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $D341,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $D344,$01 Load the stored coordinates and return.
N $D345 Head facing front.
N $D345 #UDGTABLE { #LAYOUT$45,$D3(layout-d345) } UDGTABLE#
@ $D345 label=GraphicLayout_Drutt_Head
  $D345,$02 Set the graphic set to #GRAPHICSET(#PEEK(#PC+$01)).
  $D347,$05 Set the next graphic index from a random list.
  $D34C,$03 Draw a random tile from the list at #R$D347 with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $D34F,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $D352,$0B,$0B Jump to a time-weighted random layout address (#R$D35D,
. #R$D367).
N $D35D Eyes open.
N $D35D #UDGTABLE { #LAYOUT$5D,$D3,$00,$06(layout-d35d) } UDGTABLE#
@ $D35D label=GraphicLayout_Drutt_EyesOpen
  $D35D,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $D360,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $D363,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $D366,$01 Load the stored coordinates and return.
N $D367 Eyes closed.
N $D367 #UDGTABLE { #LAYOUT$67,$D3,$00,$06(layout-d367) } UDGTABLE#
@ $D367 label=GraphicLayout_Drutt_EyesClosed
  $D367,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $D36A,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $D36D,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $D370,$01 Load the stored coordinates and return.
N $D371 Smiling and blinking, after eating a worm.
N $D371 #UDGTABLE { #LAYOUT$71,$D3(layout-d371) } UDGTABLE#
@ $D371 label=GraphicLayout_Drutt_Smiling
  $D371,$02 Set the graphic set to #GRAPHICSET(#PEEK(#PC+$01)).
  $D373,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $D376,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $D379,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $D37C,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $D37F,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $D382,$07 Increment the index and jump to one of #R$D35D, #R$D367.
N $D389 Eating a worm, which is hanging out of the mouth.
N $D389 #UDGTABLE { #LAYOUT$89,$D3(layout-d389) } UDGTABLE#
@ $D389 label=GraphicLayout_Drutt_EatingWorm
  $D389,$02 Set the graphic set to #GRAPHICSET(#PEEK(#PC+$01)).
  $D38B,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $D38E,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $D391,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $D394,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $D397,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $D39A,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $D39D,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $D3A0,$04 Set the next graphic index from a random list.
  $D3A4,$03 Draw a random tile from the list at #R$D3A0 with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $D3A7,$09,$09 Increment the index and jump to one of #R$D3B0, #R$D3BA,
. #R$D3C1.
N $D3B0 Worm's head, swinging to the left.
N $D3B0 #UDGTABLE { #LAYOUT$B0,$D3,$00,$06(layout-d3b0) } UDGTABLE#
@ $D3B0 label=GraphicLayout_Drutt_WormHead_Left
  $D3B0,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $D3B3,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $D3B6,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $D3B9,$01 Load the stored coordinates and return.
N $D3BA Worm's head, hanging straight down.
N $D3BA #UDGTABLE { #LAYOUT$BA,$D3,$00,$06(layout-d3ba) } UDGTABLE#
@ $D3BA label=GraphicLayout_Drutt_WormHead_Down
  $D3BA,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $D3BD,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $D3C0,$01 Load the stored coordinates and return.
N $D3C1 Worm's head, swinging to the right.
N $D3C1 #UDGTABLE { #LAYOUT$C1,$D3,$00,$06(layout-d3c1) } UDGTABLE#
@ $D3C1 label=GraphicLayout_Drutt_WormHead_Right
  $D3C1,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $D3C4,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $D3C7,$01 Load the stored coordinates and return.
N $D3C8 The worms' scripts. The first one is for keeping still.
@ $D3C8 label=WormScript_KeepStill
  $D3C8,$02 Graphic-layout pointer #R$D792.
W $D3CA,$02 Script opcode #N$01 (jump).
  $D3CC,$02 Script address #R$D3C8.
N $D3CE Stand still and look for Drutt.
@ $D3CE label=WormScript_LookForDrutt
  $D3CE,$02 Graphic-layout pointer #R$D67D.
W $D3D0,$02 Script opcode #N$36 (the worm looks for Drutt).
W $D3D2,$02 Script opcode #N$01 (jump).
  $D3D4,$02 Script address #R$D3CE.
N $D3D6 Pick a direction.
@ $D3D6 label=WormScript_PickDirection
  $D3D6,$02 Graphic-layout pointer #R$D792.
W $D3D8,$02 Script opcode #N$37 (pick the worm's direction).
W $D3DA,$02 Script opcode #N$01 (jump).
  $D3DC,$02 Script address #R$D3D6.
N $D3DE Move right.
N $D3DE #UDGTABLE {
. #LAYOUT$B5,$D6(*worm-d6b5)
. #LAYOUT$C4,$D6(*worm-d6c4)
. #FRAMES(worm-d6b5,16;worm-d6c4)({ScreenshotImagePath}/worm-right)
. } UDGTABLE#
@ $D3DE label=WormScript_Right
  $D3DE,$02 Graphic-layout pointer #R$D6B5.
W $D3E0,$02 Script opcode #N$38 (move the worm right).
  $D3E2,$02 Graphic-layout pointer #R$D6C4.
W $D3E4,$02 Script opcode #N$01 (jump).
  $D3E6,$02 Script address #R$D3DE.
N $D3E8 Move left.
N $D3E8 #UDGTABLE {
. #LAYOUT$D6,$D6(*worm-d6d6)
. #LAYOUT$E5,$D6(*worm-d6e5)
. #FRAMES(worm-d6d6,16;worm-d6e5)({ScreenshotImagePath}/worm-left)
. } UDGTABLE#
@ $D3E8 label=WormScript_Left
  $D3E8,$02 Graphic-layout pointer #R$D6D6.
W $D3EA,$02 Script opcode #N$39 (move the worm left).
  $D3EC,$02 Graphic-layout pointer #R$D6E5.
W $D3EE,$02 Script opcode #N$01 (jump).
  $D3F0,$02 Script address #R$D3E8.
N $D3F2 Move away.
N $D3F2 #UDGTABLE {
. #LAYOUT$F7,$D6(*worm-d6f7)
. #LAYOUT$03,$D7(*worm-d703)
. #FRAMES(worm-d6f7,16;worm-d703)({ScreenshotImagePath}/worm-away)
. } UDGTABLE#
@ $D3F2 label=WormScript_Away
  $D3F2,$02 Graphic-layout pointer #R$D6F7.
W $D3F4,$02 Script opcode #N$3A (move the worm away).
  $D3F6,$02 Graphic-layout pointer #R$D703.
W $D3F8,$02 Script opcode #N$01 (jump).
  $D3FA,$02 Script address #R$D3F2.
N $D3FC Move closer.
N $D3FC #UDGTABLE {
. #LAYOUT$12,$D7(*worm-d712)
. #LAYOUT$1B,$D7(*worm-d71b)
. #FRAMES(worm-d712,16;worm-d71b)({ScreenshotImagePath}/worm-closer)
. } UDGTABLE#
@ $D3FC label=WormScript_Closer
  $D3FC,$02 Graphic-layout pointer #R$D712.
W $D3FE,$02 Script opcode #N$3B (move the worm closer).
  $D400,$02 Graphic-layout pointer #R$D71B.
W $D402,$02 Script opcode #N$01 (jump).
  $D404,$02 Script address #R$D3FC.
N $D406 Turn round and run to the right.
@ $D406 label=WormScript_RunRight
  $D406,$02 Graphic-layout pointer #R$D72A.
  $D408,$02 Graphic-layout pointer #R$D72A.
W $D40A,$02 Script opcode #N$01 (jump).
  $D40C,$02 Script address #R$D3DE.
N $D40E Turn round and run to the left.
@ $D40E label=WormScript_RunLeft
  $D40E,$02 Graphic-layout pointer #R$D739.
  $D410,$02 Graphic-layout pointer #R$D739.
W $D412,$02 Script opcode #N$01 (jump).
  $D414,$02 Script address #R$D3E8.
N $D416 Dangle while being held or falling.
N $D416 #UDGTABLE {
. #PUSHS
. #FOR$00,$03||$n|
. #POKES$D74E,$n
. #LAYOUT$48,$D7(*worm-dangling-$n)
. ||
. #POPS
. #FRAMES(worm-dangling-0,16;worm-dangling-1;worm-dangling-2;
. worm-dangling-3)({ScreenshotImagePath}/worm-dangling)
. } UDGTABLE#
@ $D416 label=WormScript_Dangle
  $D416,$02 Graphic-layout pointer #R$D748.
W $D418,$02 Script opcode #N$01 (jump).
  $D41A,$02 Script address #R$D416.
N $D41C Come out over the front edge of the trap door.
@ $D41C label=WormScript_ComeOutInFront
  $D41C,$02 Graphic-layout pointer #R$D703.
  $D41E,$02 Graphic-layout pointer #R$D67D.
W $D420,$02 Script opcode #N$3C (the worm climbs over the front edge).
W $D422,$02 Script opcode #N$3D (the worm is out).
  $D424,$02 Graphic-layout pointer #R$D712.
W $D426,$02 Script opcode #N$01 (jump).
  $D428,$02 Script address #R$D3D6.
N $D42A Come out over the back edge of the trap door.
@ $D42A label=WormScript_ComeOutBehind
  $D42A,$02 Graphic-layout pointer #R$D6FA.
  $D42C,$02 Graphic-layout pointer #R$D6FA.
W $D42E,$02 Script opcode #N$3D (the worm is out).
  $D430,$02 Graphic-layout pointer #R$D703.
  $D432,$02 Graphic-layout pointer #R$D6F7.
W $D434,$02 Script opcode #N$01 (jump).
  $D436,$02 Script address #R$D3D6.
N $D438 Come out over the left edge of the trap door.
@ $D438 label=WormScript_ComeOutOnLeft
  $D438,$02 Graphic-layout pointer #R$D780.
  $D43A,$02 Graphic-layout pointer #R$D780.
W $D43C,$02 Script opcode #N$3D (the worm is out).
  $D43E,$02 Graphic-layout pointer #R$D6E5.
  $D440,$02 Graphic-layout pointer #R$D6D6.
W $D442,$02 Script opcode #N$01 (jump).
  $D444,$02 Script address #R$D3D6.

c $D446 Count Worm In Can
@ $D446 label=Count_WormInCan
D $D446 Counts a worm which has landed in the can.
  $D446,$01 Stash #REGhl on the stack.
  $D447,$05 There is a worm in the can (bit #N$07 of #R$72B8).
  $D44C,$07 Add one to the number of worms in the can (#R$72BD).
  $D453,$04 Jump to #R$D459 unless that's all #N$03 of them.
  $D457,$02 The can is ready to send up (bit #N$06).
N $D459 The flags are ready.
@ $D459 label=Count_WormInCan_Finish
  $D459,$01 Restore #REGhl from the stack.
  $D45A,$01 Return.

c $D45B Update Worms
@ $D45B label=Update_Worms
D $D45B Moves each of the three worms. Each one has its own place in the worm
. scripts, and its own timer.
  $D45B,$03 Point #REGhl at the worms' script positions and timers (#R$72DF).
  $D45E,$04 Point #REGix at the first worm (#R$8F9F).
  $D462,$02 There are #N$03 worms.
N $D464 The timer and the script position are copied out before each worm is
. moved, and copied back afterwards.
@ $D464 label=Update_Worms_Loop
  $D464,$01 Stash the number of worms left on the stack.
  $D465,$04 Fetch the worm's place in its script.
  $D469,$04 Copy its timer to #R$72BC.
  $D46D,$04 Copy its place in its script to #R$72CF.
  $D471,$01 Stash the address of the timer on the stack.
  $D472,$03 Call #R$D48E to move the worm.
  $D475,$01 Restore the address of the timer from the stack.
  $D476,$04 Store the new timer.
  $D47A,$08 Store the worm's new place in its script.
  $D482,$03 Move on to the next script position.
  $D485,$05 Move on to the next worm.
  $D48A,$03 Restore the number of worms left from the stack, and jump to #R$D464
. until they are all done.
  $D48D,$01 Return.

c $D48E Move Worm
@ $D48E label=Move_Worm
D $D48E Brings a worm out of the trap door, or moves one which is already out.
R $D48E BC The worm's place in its script
R $D48E IX Address of the worm's state data
  $D48E,$04 Fetch the edges of the camera (#R$72FB), which aren't used.
  $D492,$02 Copy the script position to #REGhl.
  $D494,$04 Keep the game event flags (#R$72B3) in #REGb.
  $D498,$03 Fetch the type of the worm.
  $D49B,$03 Return if it's in a container (bit #N$07).
  $D49E,$03 Jump to #R$D4AF if this is an unused slot (type #N$00).
  $D4A1,$04 Jump to #R$D4C2 if the worm is out in the cave (type #N$0B).
N $D4A5 The worm is still coming out (type #N$0A).
  $D4A5,$05 Jump to #R$EC2E to run the next script instruction if the trap door
. is still open (bit #N$01).
  $D4AA,$04 The trap door was closed too soon, so remove the worm.
  $D4AE,$01 Return.
N $D4AF There isn't a worm in this slot yet.
@ $D4AF label=Move_Worm_TestReady
  $D4AF,$07 Jump to #R$D518 if there isn't one waiting below the trap door (bit
. #N$05 of flags byte 3).
  $D4B6,$03 Return if the trap door is closed (bit #N$01).
  $D4B9,$04 The worm starts to come out (type #N$0A).
  $D4BD,$04 It's no longer waiting.
  $D4C1,$01 Return.
N $D4C2 The worm is out in the cave.
@ $D4C2 label=Move_Worm_Out
  $D4C2,$07 Jump to #R$D4D4 if it's on the dumb waiter (bit #N$06 of flags byte
. 1).
M $D4C9,$04 Jump to #R$D4DA if it's being held or falling (bits #N$05 and
. #N$07).
  $D4C9,$02,b$01 Keep only bits 5 and 7.
  $D4CB,$02 Jump if either of them is set.
  $D4CD,$07 Jump to #R$D4E4 if it's on the floor of the cave (y-extent at least
. #N$23).
N $D4D4 The worm stays where it is.
@ $D4D4 label=Move_Worm_KeepStill
  $D4D4,$06 Run the worm's keep-still script (#R$D3C8).
N $D4DA The worm dangles in the air.
@ $D4DA label=Move_Worm_Dangle
  $D4DA,$04 Reset the worm's timer (#R$72BC).
  $D4DE,$06 Run the worm's dangling script (#R$D416).
N $D4E4 The worm is free to move around. Its timer has bit #N$07 set while it's
. looking for Drutt.
@ $D4E4 label=Move_Worm_TestTimer
  $D4E4,$08 Jump to #R$EC2E to run the next script instruction if it's looking
. for Drutt.
  $D4EC,$03 Jump to #R$D4F6 if its timer (#R$72BC) has run out.
  $D4EF,$04 Count the timer down.
  $D4F3,$03 Jump to #R$EC2E to run the next script instruction.
N $D4F6 It's time to stop and look for Drutt.
@ $D4F6 label=Move_Worm_LookForDrutt
  $D4F6,$0A Call #R$EAE5 to pick how long the worm looks for, which is #N$04 to
. #N$09 updates. Bit #N$07 is also set.
  $D500,$06 Run the worm's look-for-Drutt script (#R$D3CE).
N $D506 Three places where a worm can come out of the trap door.
@ $D506 label=Data_WormStartingPlaces
B $D506,$01 Random range added to the x coordinate: #N(#PEEK(#PC)).
B $D507,$01 X coordinate: #N(#PEEK(#PC)).
B $D508,$01 Y coordinate: #N(#PEEK(#PC)).
B $D509,$01 Depth: #N(#PEEK(#PC)).
W $D50A,$02 Script address #R$D42A.
B $D50C,$01 Random range added to the x coordinate: #N(#PEEK(#PC)).
B $D50D,$01 X coordinate: #N(#PEEK(#PC)).
B $D50E,$01 Y coordinate: #N(#PEEK(#PC)).
B $D50F,$01 Depth: #N(#PEEK(#PC)).
W $D510,$02 Script address #R$D41C.
B $D512,$01 Random range added to the x coordinate: #N(#PEEK(#PC)).
B $D513,$01 X coordinate: #N(#PEEK(#PC)).
B $D514,$01 Y coordinate: #N(#PEEK(#PC)).
B $D515,$01 Depth: #N(#PEEK(#PC)).
W $D516,$02 Script address #R$D438.
N $D518 A worm gets ready while the trap door is closed. There is a one in ten
. chance of this in each frame.
@ $D518 label=Move_Worm_GetReady
  $D518,$03 Return if the trap door is open.
  $D51B,$07 Call #R$EAE5 to pick a random number up to #N($09), and return
. unless it's #N$00.
  $D522,$04 The worm is now waiting below the trap door (bit #N$05 of flags byte
. 3).
  $D526,$0C Call #R$EAE5 to pick one of the three places in the table at
. #R$D506, which are #N$06 bytes each.
  $D532,$06 Point #REGiy at the place.
  $D538,$06 Jump to #R$D541 if the worm can't come out anywhere along this edge.
  $D53E,$03 Call #R$EAE5 to pick how far along.
N $D541 Copy the place to the worm's state data.
@ $D541 label=Move_Worm_SetPosition
  $D541,$09 Set the worm's left and right edges.
  $D54A,$09 Set the worm's top and bottom edges.
  $D553,$06 Set the worm's depth.
  $D559,$06 Fetch the address of the script which brings it out of this side.
  $D55F,$03 Jump to #R$EC30 to run it.

b $D562 Table: Worm Direction Scripts
@ $D562 label=Table_WormDirectionScripts
D $D562 The scripts for moving right, left, closer and away. Used by #R$D56A.
W $D562,$02 Script address #R$D3DE.
W $D564,$02 Script address #R$D3E8.
W $D566,$02 Script address #R$D3FC.
W $D568,$02 Script address #R$D3F2.

c $D56A Script Routine: (#N$37) Pick Worm Direction
@ $D56A label=Script_PickWormDirection
D $D56A Picks a random direction for the worm, but not the one it was already
. going in.
R $D56A IX Address of the worm's state data
  $D56A,$09 Call #R$EAE5 to pick one of the four directions.
  $D573,$02 Start with bit #N($07), which moves round to bit #N$00.
N $D575 Turn the direction into a bit.
@ $D575 label=Script_PickWormDirection_Loop
  $D575,$04 Move the bit round until it's in the right place.
  $D579,$05 Jump to #R$D56A to pick again if this is the way it was already
. going.
  $D57E,$03 Store the new direction.
  $D581,$02,b$01 Keep only right (bit 0) and left (bit 1).
  $D583,$02 Jump to #R$D589 if it's one of those.
  $D585,$02 Go closer or away for one or two steps.
  $D587,$02 Jump to #R$D58B.
N $D589 The worm goes further to the left or right.
@ $D589 label=Script_PickWormDirection_Sideways
  $D589,$02 Go for up to #N$1E steps.
N $D58B Pick the number of steps.
@ $D58B label=Script_PickWormDirection_Steps
  $D58B,$07 Call #R$EAE5 to set the worm's timer (#R$72BC).
  $D592,$09 Fetch the script for this direction from the table at #R$D562.
  $D59B,$03 Jump to #R$EC30 to run it.

c $D59E Script Routine: (#N$36) Worm Looks For Drutt
@ $D59E label=Script_WormLooksForDrutt
D $D59E The worm stands still and looks around. It runs away if Drutt is near.
R $D59E IX Address of the worm's state data
  $D59E,$07 Jump to #R$D5AB if there's any time left (#R$72BC).
  $D5A5,$06 Run the worm's pick-a-direction script (#R$D3D6).
N $D5AB See where Drutt is.
@ $D5AB label=Script_WormLooksForDrutt_Look
  $D5AB,$04 Count the timer down.
  $D5AF,$04 Point #REGiy at Drutt (#R$8FC9).
  $D5B3,$07 Jump to #R$EC2E to run the next script instruction if Drutt isn't in
. the cave.
  $D5BA,$07 Jump to #R$EC2E to run the next script instruction if Berk is
. holding him (bit #N$05 of flags byte 1).
  $D5C1,$07 Work out how far Drutt is to the right of the worm.
  $D5C8,$01 Stash which side he's on (the carry flag) on the stack.
  $D5C9,$02 Jump to #R$D5CD if he's on the right.
  $D5CB,$02 Make the distance positive.
N $D5CD Drutt has to be near for the worm to notice.
@ $D5CD label=Script_WormLooksForDrutt_TestDistance
  $D5CD,$04 Jump to #R$D5D5 if he's less than #N$0A characters away.
  $D5D1,$01 Discard which side he's on.
  $D5D2,$03 Jump to #R$EC2E to run the next script instruction.
N $D5D5 The worm runs away from Drutt.
@ $D5D5 label=Script_WormLooksForDrutt_RunAway
  $D5D5,$03 Restore which side he's on from the stack. If it's the left, jump to
. #R$D5DD.
  $D5D8,$03 Point #REGhl at the worm's run-left script (#R$D40E).
  $D5DB,$02 Jump to #R$D5E0.
N $D5DD Drutt is on the left.
@ $D5DD label=Script_WormLooksForDrutt_RunRight
  $D5DD,$03 Point #REGhl at the worm's run-right script (#R$D406).
N $D5E0 Pick how long it runs for.
@ $D5E0 label=Script_WormLooksForDrutt_SetTimer
  $D5E0,$0A Call #R$EAE5 to set the worm's timer (#R$72BC), from #N$0A to #N$3B.
  $D5EA,$03 Jump to #R$EC30 to run the script.

c $D5ED Script Routine: (#N$3D) Worm Is Out
@ $D5ED label=Script_WormIsOut
D $D5ED The worm has finished coming out of the trap door.
R $D5ED IX Address of the worm's state data
  $D5ED,$04 The worm is out in the cave (type #N$0B).
  $D5F1,$03 Jump to #R$EC2E to run the next script instruction.

c $D5F4 Script Routine: (#N$3C) Worm Climbs Over Front Edge
@ $D5F4 label=Script_WormClimbsOverFrontEdge
D $D5F4 The worm comes out over the front edge of the trap door.
R $D5F4 IX Address of the worm's state data
  $D5F4,$04 Stop the worm from picking closer next (bit #N$02).
  $D5F8,$06 Move the worm two steps closer.
  $D5FE,$03 Jump to #R$EC2E to run the next script instruction.

c $D601 Script Routine: (#N$38) Move Worm Right
@ $D601 label=Script_MoveWormRight
D $D601 Moves the worm right, unless part of the scenery is in the way.
R $D601 IX Address of the worm's state data
  $D601,$05 Call #R$F38D to look to the right. If there is nothing there, jump
. to #R$D614.
  $D606,$04 Jump to #R$D614 unless it's part of the scenery (type #N$32 or
. higher).
  $D60A,$04 Stop the worm from picking right again (bit #N$00).
  $D60E,$06 Run the worm's pick-a-direction script (#R$D3D6).
N $D614 The worm can move right.
@ $D614 label=Script_MoveWormRight_Step
  $D614,$06 Move the worm right one character.
  $D61A,$03 Jump to #R$EC2E to run the next script instruction.

c $D61D Script Routine: (#N$39) Move Worm Left
@ $D61D label=Script_MoveWormLeft
D $D61D Moves the worm left, unless part of the scenery is in the way.
R $D61D IX Address of the worm's state data
  $D61D,$05 Call #R$F32A to look to the left. If there is nothing there, jump to
. #R$D630.
  $D622,$04 Jump to #R$D630 unless it's part of the scenery (type #N$32 or
. higher).
  $D626,$04 Stop the worm from picking left again (bit #N$01).
  $D62A,$06 Run the worm's pick-a-direction script (#R$D3D6).
N $D630 The worm can move left.
@ $D630 label=Script_MoveWormLeft_Step
  $D630,$06 Move the worm left one character.
  $D636,$03 Jump to #R$EC2E to run the next script instruction.

c $D639 Script Routine: (#N$3A) Move Worm Away
@ $D639 label=Script_MoveWormAway
D $D639 Moves the worm further away, unless something is in the way.
R $D639 IX Address of the worm's state data
  $D639,$07 Jump to #R$D645 if it's already as far away as it can go (depth
. #N$01).
  $D640,$05 Call #R$F25B to look one step further away. If there is nothing
. there, jump to #R$D64F.
N $D645 The worm can't go any further.
@ $D645 label=Script_MoveWormAway_Blocked
  $D645,$04 Stop the worm from picking away again (bit #N$03).
  $D649,$06 Run the worm's pick-a-direction script (#R$D3D6).
N $D64F The worm can move away.
@ $D64F label=Script_MoveWormAway_Step
  $D64F,$09 Move the worm one step further away, which is also one character up.
  $D658,$03 Jump to #R$EC2E to run the next script instruction.

c $D65B Script Routine: (#N$3B) Move Worm Closer
@ $D65B label=Script_MoveWormCloser
D $D65B Moves the worm closer, unless something is in the way.
R $D65B IX Address of the worm's state data
  $D65B,$07 Jump to #R$D667 if it's already as close as it can go (depth #N$05).
  $D662,$05 Call #R$F2C7 to look one step closer. If there is nothing there,
. jump to #R$D671.
N $D667 The worm can't come any closer.
@ $D667 label=Script_MoveWormCloser_Blocked
  $D667,$04 Stop the worm from picking closer again (bit #N$02).
  $D66B,$06 Run the worm's pick-a-direction script (#R$D3D6).
N $D671 The worm can move closer.
@ $D671 label=Script_MoveWormCloser_Step
  $D671,$09 Move the worm one step closer, which is also one character down.
  $D67A,$03 Jump to #R$EC2E to run the next script instruction.

b $D67D Graphic Layouts: Worm
@ $D67D label=GraphicLayouts_Worm
D $D67D The worms' layouts, used by their scripts at #R$D3C8.
N $D67D #UDGTABLE {
. #LAYOUT$8E,$D6,$00,$06(*worm-d68e)
. #LAYOUT$9B,$D6,$00,$06(*worm-d69b)
. #LAYOUT$A8,$D6,$00,$06(*worm-d6a8)
. #FRAMES(worm-d68e,16;worm-d69b,32;worm-d68e,16;
. worm-d6a8,32)({ScreenshotImagePath}/worm-looking)
. } UDGTABLE#
  $D67D,$02 Set the graphic set to #GRAPHICSET(#PEEK(#PC+$01)).
  $D67F,$0F,$0F Increment the index and jump to one of #R$D68E, #R$D69B,
. #R$D69B, #R$D68E, #R$D6A8, #R$D6A8.
N $D68E Looking out of the screen.
N $D68E #UDGTABLE { #LAYOUT$8E,$D6,$00,$06(layout-d68e) } UDGTABLE#
@ $D68E label=GraphicLayout_Worm_LookingOut
  $D68E,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $D691,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $D694,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $D697,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $D69A,$01 Load the stored coordinates and return.
N $D69B Looking left.
N $D69B #UDGTABLE { #LAYOUT$9B,$D6,$00,$06(layout-d69b) } UDGTABLE#
@ $D69B label=GraphicLayout_Worm_LookingLeft
  $D69B,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $D69E,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $D6A1,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $D6A4,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $D6A7,$01 Load the stored coordinates and return.
N $D6A8 Looking right.
N $D6A8 #UDGTABLE { #LAYOUT$A8,$D6,$00,$06(layout-d6a8) } UDGTABLE#
@ $D6A8 label=GraphicLayout_Worm_LookingRight
  $D6A8,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $D6AB,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $D6AE,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $D6B1,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $D6B4,$01 Load the stored coordinates and return.
N $D6B5 Moving right, frame #N$01.
@ $D6B5 label=GraphicLayout_Worm_Right_FirstFrame
  $D6B5,$02 Set the graphic set to #GRAPHICSET(#PEEK(#PC+$01)).
  $D6B7,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $D6BA,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $D6BD,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $D6C0,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $D6C3,$01 Load the stored coordinates and return.
N $D6C4 Moving right, frame #N$02.
@ $D6C4 label=GraphicLayout_Worm_Right_SecondFrame
  $D6C4,$02 Set the graphic set to #GRAPHICSET(#PEEK(#PC+$01)).
  $D6C6,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $D6C9,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $D6CC,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $D6CF,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $D6D2,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $D6D5,$01 Load the stored coordinates and return.
N $D6D6 Moving left, frame #N$01.
@ $D6D6 label=GraphicLayout_Worm_Left_FirstFrame
  $D6D6,$02 Set the graphic set to #GRAPHICSET(#PEEK(#PC+$01)).
  $D6D8,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $D6DB,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $D6DE,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $D6E1,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $D6E4,$01 Load the stored coordinates and return.
N $D6E5 Moving left, frame #N$02.
@ $D6E5 label=GraphicLayout_Worm_Left_SecondFrame
  $D6E5,$02 Set the graphic set to #GRAPHICSET(#PEEK(#PC+$01)).
  $D6E7,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $D6EA,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $D6ED,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $D6F0,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $D6F3,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $D6F6,$01 Load the stored coordinates and return.
N $D6F7 Moving away, frame #N$01.
@ $D6F7 label=GraphicLayout_Worm_Away_FirstFrame
  $D6F7,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
N $D6FA Coming out over the back edge of the trap door (#R$D42A).
@ $D6FA label=GraphicLayout_Worm_ComingOutBehind
  $D6FA,$02 Set the graphic set to #GRAPHICSET(#PEEK(#PC+$01)).
  $D6FC,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $D6FF,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $D702,$01 Load the stored coordinates and return.
N $D703 Moving away, frame #N$02.
@ $D703 label=GraphicLayout_Worm_Away_SecondFrame
  $D703,$02 Set the graphic set to #GRAPHICSET(#PEEK(#PC+$01)).
  $D705,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $D708,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $D70B,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $D70E,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $D711,$01 Load the stored coordinates and return.
N $D712 Moving closer, frame #N$01.
@ $D712 label=GraphicLayout_Worm_Closer_FirstFrame
  $D712,$02 Set the graphic set to #GRAPHICSET(#PEEK(#PC+$01)).
  $D714,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $D717,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $D71A,$01 Load the stored coordinates and return.
N $D71B Moving closer, frame #N$02.
@ $D71B label=GraphicLayout_Worm_Closer_SecondFrame
  $D71B,$02 Set the graphic set to #GRAPHICSET(#PEEK(#PC+$01)).
  $D71D,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $D720,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $D723,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $D726,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $D729,$01 Load the stored coordinates and return.
N $D72A Turning round to run to the right (#R$D406).
@ $D72A label=GraphicLayout_Worm_TurningRight
  $D72A,$02 Set the graphic set to #GRAPHICSET(#PEEK(#PC+$01)).
  $D72C,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $D72F,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $D732,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $D735,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $D738,$01 Load the stored coordinates and return.
N $D739 Turning round to run to the left (#R$D40E).
@ $D739 label=GraphicLayout_Worm_TurningLeft
  $D739,$02 Set the graphic set to #GRAPHICSET(#PEEK(#PC+$01)).
  $D73B,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $D73E,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $D741,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $D744,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $D747,$01 Load the stored coordinates and return.
N $D748 Dangling while being held or falling (#R$D416).
@ $D748 label=GraphicLayout_Worm_Dangling
  $D748,$02 Set the graphic set to #GRAPHICSET(#PEEK(#PC+$01)).
  $D74A,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $D74D,$0B,$0B Increment the index and jump to one of #R$D758, #R$D762,
. #R$D76C, #R$D776.
N $D758 Dangling, curled to the left.
N $D758 #UDGTABLE { #LAYOUT$58,$D7,$00,$06(layout-d758) } UDGTABLE#
@ $D758 label=GraphicLayout_Worm_Dangling_CurledLeft
  $D758,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $D75B,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $D75E,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $D761,$01 Load the stored coordinates and return.
N $D762 Dangling, curled to the right.
N $D762 #UDGTABLE { #LAYOUT$62,$D7,$00,$06(layout-d762) } UDGTABLE#
@ $D762 label=GraphicLayout_Worm_Dangling_CurledRight
  $D762,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $D765,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $D768,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $D76B,$01 Load the stored coordinates and return.
N $D76C Dangling, bent one way.
N $D76C #UDGTABLE { #LAYOUT$6C,$D7,$00,$06(layout-d76c) } UDGTABLE#
@ $D76C label=GraphicLayout_Worm_Dangling_Bent
  $D76C,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $D76F,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $D772,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $D775,$01 Load the stored coordinates and return.
N $D776 Dangling, bent the other way.
N $D776 #UDGTABLE { #LAYOUT$76,$D7,$00,$06(layout-d776) } UDGTABLE#
@ $D776 label=GraphicLayout_Worm_Dangling_BentOtherWay
  $D776,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $D779,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $D77C,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $D77F,$01 Load the stored coordinates and return.
N $D780 Coming out over the left edge of the trap door (#R$D438).
@ $D780 label=GraphicLayout_Worm_ComingOutOnLeft
  $D780,$02 Set the graphic set to #GRAPHICSET(#PEEK(#PC+$01)).
  $D782,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $D785,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $D788,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $D78B,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $D78E,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $D791,$01 Load the stored coordinates and return.
N $D792 Keeping still, with one of the pictures below picked at random.
@ $D792 label=GraphicLayout_Worm_KeepingStill
  $D792,$02 Set the graphic set to #GRAPHICSET(#PEEK(#PC+$01)).
  $D794,$03 Move the cursor by
. #IF(#PEEK(#PC+$02)<$80)(#N(#PEEK(#PC+$02)),-#N($0100-#PEEK(#PC+$02)))
. horizontally and
. #IF(#PEEK(#PC+$01)<$80)(#N(#PEEK(#PC+$01)),-#N($0100-#PEEK(#PC+$01)))
. vertically.
  $D797,$0F,$0F Jump to a time-weighted random layout address (#R$D7A6,
. #R$D7B1, #R$D7BF).
N $D7A6 Keeping still.
N $D7A6 #UDGTABLE { #LAYOUT$A6,$D7,$00,$06(layout-d7a6) } UDGTABLE#
@ $D7A6 label=GraphicLayout_Worm_KeepingStill_TailIn
  $D7A6,$04 Set the next graphic index from a random list.
  $D7AA,$03 Draw a random tile from the list at #R$D7A6 with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $D7AD,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $D7B0,$01 Load the stored coordinates and return.
N $D7B1 Keeping still, with the tail out to the left.
N $D7B1 #UDGTABLE { #LAYOUT$B1,$D7,$00,$06(layout-d7b1) } UDGTABLE#
@ $D7B1 label=GraphicLayout_Worm_KeepingStill_TailLeft
  $D7B1,$04 Set the next graphic index from a random list.
  $D7B5,$03 Draw a random tile from the list at #R$D7B1 with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $D7B8,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $D7BB,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $D7BE,$01 Load the stored coordinates and return.
N $D7BF Keeping still, with the tail out to the right.
N $D7BF #UDGTABLE { #LAYOUT$BF,$D7,$00,$06(layout-d7bf) } UDGTABLE#
@ $D7BF label=GraphicLayout_Worm_KeepingStill_TailRight
  $D7BF,$04 Set the next graphic index from a random list.
  $D7C3,$03 Draw a random tile from the list at #R$D7BF with
. #COLOUR(#PEEK(#PC+$01)) (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $D7C6,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $D7C9,$03 Draw tile #N(#PEEK(#PC)) with
. #COLOUR(#PEEK(#PC+$01)&$7F), mirrored (#N(#PEEK(#PC+$01))) and move
. #TILESTEP(#PEEK(#PC+$02),#PEEK(#PC+$01)).
  $D7CC,$01 Load the stored coordinates and return.

g $D7CD Boney's Speech Flag
@ $D7CD label=BoneySpeechFlag
D $D7CD Bit #N$00 is set while Boney is part of the way through saying something
. (#R$D7D3).
B $D7CD,$01
N $D7CE Address of the next character which he's going to say.
@ $D7CE label=Pointer_BoneySpeechText
W $D7CE,$02
N $D7D0 Where that character goes in the attribute buffer.
@ $D7D0 label=Pointer_BoneySpeechPosition
W $D7D0,$02
N $D7D2 How many frames have passed since he was given something to say. He
. stops at #N$32.
@ $D7D2 label=BoneySpeechTimer
B $D7D2,$01

c $D7D3 Update Boney's Speech
@ $D7D3 label=Update_BoneySpeech
D $D7D3 Boney gives Berk a hint when he's picked up, and calls out when
. something happens to him. One character is printed in each frame.
  $D7D3,$06 Return if Boney has nothing to say (#R$72C7 is #N$FF).
  $D7D9,$06 Use the normal ZX Spectrum font (#SKOOLKID$3D00(CHARSET)) for the
. text (#R$72F9).
  $D7DF,$04 Count this frame (#R$D7D2).
  $D7E3,$03 Point #REGhl at Boney's speech flag (#R$D7CD).
  $D7E6,$06 Jump to #R$D810 to give a hint if he has just been picked up
. (#R$72C7 is #N$00).
N $D7EC Something else has happened to Boney.
  $D7EC,$01 Keep his state in #REGe.
  $D7ED,$07 Jump to #R$D826 if he has had long enough (#N$32 frames).
  $D7F4,$05 Jump to #R$DA1A to carry on if he's already speaking.
  $D7F9,$06 Return if he has finished (#N$FE). The words stay on the screen for
. a moment.
  $D7FF,$02 Note that he's speaking now.
  $D801,$03 Call #R$DA5B to clear the last thing he said.
  $D804,$01 Boney's state is the number of the message.
  $D805,$03 Point #REGhl at the start of the messages (#R$DD54).
N $D808 Find the message.
@ $D808 label=Update_BoneySpeech_FindRemark
  $D808,$03 Call #R$DA23 to skip a message.
  $D80B,$02 Jump to #R$D808 until the right one is reached.
  $D80D,$03 Jump to #R$D9C2 to start saying it.
N $D810 Boney only gives a hint while Berk is holding him. This loads #REGix
. with the first two bytes of his state data instead of their address, so it
. tests a byte in the ROM. The second byte is #N$1F normally and #N$3F when he's
. held. The bytes at #N$1F02 and #N$3F02 have the right values for it to work
. anyway.
@ $D810 label=Update_BoneySpeech_TestHeld
  $D810,$04 Load #REGix with the word at #R$8EE9.
  $D814,$06 Jump to #R$D826 if he isn't being held (bit #N$05).
  $D81A,$05 Jump to #R$DA1A to carry on if he's already speaking.
  $D81F,$07 Jump to #R$D838 if there's any time left (less than #N$32 frames).
N $D826 Boney goes quiet.
@ $D826 label=Update_BoneySpeech_Stop
  $D826,$04 Reset the timer (#R$D7D2).
  $D82A,$01 Reset the speech flag (#R$D7CD).
  $D82B,$04 Boney has nothing to say (#N$FF).
  $D82F,$06 Close his mouth, by changing his layout (#R$8EF3) to #R$9C9E.
  $D835,$03 Jump to #R$DA5B to clear what he said.
N $D838 The hint starts #N$06 frames after he's picked up. #REGb is the number
. of the hint, which starts at #N$01 and goes up by one each time that Berk has
. got further than that.
@ $D838 label=Update_BoneySpeech_StartHint
  $D838,$03 Return unless this is frame #N$06.
  $D83B,$02 Note that he's speaking now.
  $D83D,$03 Call #R$DA5B to clear the last thing he said.
  $D840,$07 Jump to #R$D863 if this is the worms task (#R$72AE is #N$01).
  $D847,$04 Jump to #R$D891 if it's the eggs task.
  $D84B,$05 Jump to #R$D8DE if it's the slimies task.
  $D850,$05 Jump to #R$D930 if it's the eyeballs task.
N $D855 It's the final task, or there's no task at the moment.
  $D855,$02 Start with "CLEAR THE LOT" and "DOWN THE HOLE".
  $D857,$08 Jump to #R$D971 unless everything has been tidied up (bit #N$07 of
. #R$72B4).
  $D85F,$01 Use "YOUR'RE ON YOUR OWN".
  $D860,$03 Jump to #R$D971.
N $D863 Pick a hint for the worms task.
@ $D863 label=Pick_WormsHint
  $D863,$02 Start with "GHOST !" and "GIVE IT A WORM".
  $D865,$07 Jump to #R$D971 if the ghost is out (#R$9001).
  $D86C,$01 Move on to "FETCH A CAN".
  $D86D,$06 Jump to #R$D882 if there are any worms in the can (#R$72BD).
  $D873,$04 Point #REGix at the worm can (#R$902B).
  $D877,$08 Jump to #R$D971 if it's still a long way from the trap door (left
. edge less than #N$5E).
  $D87F,$03 Fetch the number of worms in the can again.
N $D882 Berk has brought the can.
@ $D882 label=Pick_WormsHint_TestWorms
  $D882,$01 Move on to "CATCH WORMS" and "UNDER THE TRAP".
  $D883,$04 Jump to #R$D971 if the can is empty.
  $D887,$01 Move on to "MORE WORMS ?".
  $D888,$05 Jump to #R$D971 unless there are #N$03 worms in it.
  $D88D,$01 Use "SEND THEM UP".
  $D88E,$03 Jump to #R$D971.
N $D891 Pick a hint for the eggs task.
@ $D891 label=Pick_EggsHint
  $D891,$02 Start with "WRONG CREATURE".
  $D893,$07 Jump to #R$D8A2 if there's no creature out in the cave (bit #N$07 of
. #R$72B3).
  $D89A,$08 Jump to #R$D971 unless it's the bird (#R$72AF is #N$02).
N $D8A2 There is no other creature in the way.
@ $D8A2 label=Pick_EggsHint_TestPan
  $D8A2,$01 Move on to "YOU'LL NEED A PAN".
  $D8A3,$06 Jump to #R$D8B1 if there isn't a pan (#R$9055).
  $D8A9,$08 Jump to #R$D971 if it's still a long way from the trap door (left
. edge less than #N$5E at #R$9055(#N$905C)).
N $D8B1 Berk has brought the pan.
@ $D8B1 label=Pick_EggsHint_TestBird
  $D8B1,$01 Move on to "EGGS NEEDED" and "TRAP ?".
  $D8B2,$06 Jump to #R$D8C0 if the bird has laid any eggs (#R$72C0).
  $D8B8,$08 Jump to #R$D971 if the bird isn't out (bit #N$07 of #R$72B3).
N $D8C0 The bird is out, or it has already laid an egg.
@ $D8C0 label=Pick_EggsHint_TestEggs
  $D8C0,$01 Move on to "GET IT TO LAY", "BULLET" and "TRAP LID".
  $D8C1,$07 Jump to #R$D971 if the bird hasn't laid any eggs.
  $D8C8,$01 Move on to "IN THE PAN".
  $D8C9,$08 Jump to #R$D971 if they didn't all land in the pan (#R$72BF).
  $D8D1,$01 Move on to "MORE EGGS ?".
  $D8D2,$08 Jump to #R$D971 if the bird hasn't laid all #N$04 eggs.
  $D8DA,$01 Use "FRYING TONIGHT !".
  $D8DB,$03 Jump to #R$D971.
N $D8DE Pick a hint for the slimies task.
@ $D8DE label=Pick_SlimiesHint
  $D8DE,$02 Start with "GET RID OF IT".
  $D8E0,$07 Jump to #R$D8EF if there's no creature out in the cave (bit #N$07 of
. #R$72B3).
  $D8E7,$08 Jump to #R$D971 unless it's the mobile flamer (#R$72AF is #N$03).
N $D8EF There is no other creature in the way.
@ $D8EF label=Pick_SlimiesHint_TestCauldron
  $D8EF,$02 Move on to "POT" and "BIG POT". There is an unused separator before
. them, which counts as a hint.
  $D8F1,$04 Point #REGix at the cauldron (#R$9063).
  $D8F5,$08 Jump to #R$D971 if it's still a long way from the trap door (left
. edge less than #N$5E).
  $D8FD,$01 Move on to "SLIMIES".
  $D8FE,$08 Jump to #R$D971 if Berk hasn't picked up a slimy yet (bit #N$01 of
. #R$72B6).
  $D906,$01 Move on to "SLIMY LOOSE !".
  $D907,$05 Jump to #R$D971 if there's a slimy loose in the cave (bit #N$02).
  $D90C,$02 Move on to "TOO SOON ?" and "HOT STUFF", past an empty hint.
  $D90E,$07 Jump to #R$D91A if the mobile flamer isn't out (bit #N$07 of
. #R$72B3).
  $D915,$05 Jump to #R$D971 unless all the slimies are in the cauldron (bit
. #N$06 of #R$72B6).
N $D91A "BOIL'EM UP !", "FLAME ?" and "HE LIKES THEM HOT" are never given, as
. nothing sets bit #N$00 of #R$72B6.
@ $D91A label=Pick_SlimiesHint_TestSlimies
  $D91A,$01 Move on to "GOT ALL SLIMIES ?".
  $D91B,$05 Jump to #R$D971 unless all the slimies are in the cauldron.
  $D920,$01 Move on to "MOBILE HEATER" and "THE STOVE'S NO HELP".
  $D921,$05 Jump to #R$D971 if bit #N$00 of #R$72B6 isn't set.
  $D926,$01 Move on to "BOIL'EM UP !" and "FLAME ?".
  $D927,$05 Jump to #R$D971 if the slimies haven't been boiled (bit #N$04).
  $D92C,$01 Use "HE LIKES THEM HOT".
  $D92D,$03 Jump to #R$D971.
N $D930 Pick a hint for the eyeballs task.
@ $D930 label=Pick_EyeballsHint
  $D930,$02 Start with "SEND IT UP".
  $D932,$08 Jump to #R$D971 if there are #N$03 crushed eyeballs in the bottle
. (#R$72C1).
  $D93A,$01 Move on to "SOWING TIME", "PLANTPOTS ?" and "SNATCH THEIR EYES OFF
. !".
  $D93B,$08 Jump to #R$D971 if no seed has been planted (bit #N$01 of #R$72B9).
  $D943,$01 Move on to "VAT" and "GHOSTS LOVE EYES".
  $D944,$05 Jump to #R$D971 if no eyeball has been put in the vat (bit #N$04).
  $D949,$01 Move on to "CRUSHER WANTED".
  $D94A,$08 Jump to #R$D971 if there's no creature out in the cave (bit #N$07 of
. #R$72B3).
  $D952,$01 Move on to "IS THIS A CRUSHER ?".
  $D953,$08 Jump to #R$D971 unless it's the crusher (#R$72AF is #N$04).
  $D95B,$01 Move on to "BOTTLE ?".
  $D95C,$05 Jump to #R$D971 if the juice missed the bottle (bit #N$02 of
. #R$72B9).
  $D961,$01 Use "POSITION VAT".
  $D962,$03 Jump to #R$D971.

w $D965 Table: Boney's Hints
@ $D965 label=Table_BoneyHints
D $D965 Where the hints for each task start. Used by #R$D983. Task #N$00 isn't
. read from here.
  $D965,$02
  $D967,$02 Worms: #R$DAC3.
  $D969,$02 Eggs: #R$DB22.
  $D96B,$02 Slimies: #R$DBA6.
  $D96D,$02 Eyeballs: #R$DC56.
  $D96F,$02 Final task: #R$DCE9.

c $D971 Say Boney's Hint
@ $D971 label=Say_BoneyHint
D $D971 Finds the hint which was picked by #R$D7D3, and starts saying it. Boney
. doesn't give the same hint every time.
R $D971 B The number of the hint
  $D971,$06 Jump to #R$D983 if there's a task at the moment (#R$72AE).
  $D977,$05 Note that he's speaking now (#R$D7CD).
  $D97C,$03 Point #REGhl at the messages for when there's no task (#R$DA66).
  $D97F,$02 There are #N$06 of them.
  $D981,$02 Jump to #R$D9AE to pick one at random.
N $D983 Find the hints for this task.
@ $D983 label=Say_BoneyHint_FindTask
  $D983,$0C Fetch where they start from the table at #R$D965.
N $D98F Hints which are joined together by #CHR$26 count as one.
@ $D98F label=Say_BoneyHint_FindHint
  $D98F,$03 Call #R$DA23 to skip to the next message.
  $D992,$04 Jump to #R$D98F if it's joined to the last one.
  $D996,$02 Jump to #R$D98F until the right hint is reached.
N $D998 Each message starts with a counter. The message is only used when this
. has reached #N$00.
@ $D998 label=Say_BoneyHint_TestCounter
  $D998,$04 Jump to #R$D9BA if this message can be used.
  $D99C,$01 Take one off its counter.
  $D99D,$03 Call #R$DA23 to skip to the next message.
  $D9A0,$04 Jump to #R$D998 to try that instead if it's joined to this one.
  $D9A4,$05 Note that he's speaking now (#R$D7CD).
  $D9A9,$03 Point #REGhl at the messages which don't help (#R$DD1C).
  $D9AC,$02 There are #N$04 of them.
N $D9AE Pick one of the messages at random.
@ $D9AE label=Say_BoneyHint_PickRandom
  $D9AE,$05 Call #R$EAE5 to pick the number of the message, from #N$01.
N $D9B3 Find the message.
@ $D9B3 label=Say_BoneyHint_FindRandom
  $D9B3,$03 Call #R$DA23 to skip a message.
  $D9B6,$02 Jump to #R$D9B3 until the right one is reached.
  $D9B8,$02 Jump to #R$D9C2 to start saying it.
N $D9BA This message won't be used again for a while.
@ $D9BA label=Say_BoneyHint_SetCounter
  $D9BA,$07 Call #R$EAE5 to set its counter to between #N$01 and #N$03.
  $D9C1,$01 Move on to the text.
N $D9C2 Centre the text on its line. #R$D80D also comes here.
@ $D9C2 label=Say_BoneyMessage
  $D9C2,$01 Stash the address of the text on the stack.
  $D9C3,$02 Start counting the characters.
N $D9C5 Look for the end of the text.
@ $D9C5 label=Say_BoneyMessage_Measure
  $D9C5,$05 Jump to #R$D9D2 if this is the end of the message (#CHR$5B).
  $D9CA,$04 Jump to #R$D9D2 if it's the end of a joined message (#CHR$26).
  $D9CE,$01 Count this character.
  $D9CF,$03 Move on to the next one, and jump to #R$D9C5.
N $D9D2 The line is #N$17 characters wide.
@ $D9D2 label=Say_BoneyMessage_Centre
  $D9D2,$05 Work out how many characters are left over. If the text fits, jump
. to #R$D9D8.
  $D9D7,$01 The text is too long, so start at the edge.
N $D9D8 Half of the space goes on the left.
@ $D9D8 label=Say_BoneyMessage_Position
  $D9D8,$02 Halve the number of characters which are left over.
  $D9DA,$02 Restore the address of the text from the stack.
  $D9DC,$07 Add this to the start of the line (#N$5AC1 (attribute buffer)).
N $D9E3 Print one character.
@ $D9E3 label=Say_BoneyMessage_Print
  $D9E3,$05 Fetch the character.
  $D9E8,$03 Call #R$DA2D to print it.
  $D9EB,$03 Move on to the next character and the next column.
  $D9EE,$07 Store both of these for the next frame (#R$D7CE and #R$D7D0).
  $D9F5,$07 Jump to #R$D9FF if that was the end of the message (#CHR$5B).
  $D9FC,$03 Return unless it was the end of a joined message (#CHR$26).
N $D9FF Boney has finished speaking.
@ $D9FF label=Say_BoneyMessage_Finished
  $D9FF,$05 Note that he isn't speaking now (#R$D7CD).
  $DA04,$06 Close his mouth, by changing his layout (#R$8EF3) to #R$9C9E.
  $DA0A,$05 Return if that was a hint (#R$72C7 is #N$00).
  $DA0F,$05 Note that he has finished (#N$FE).
  $DA14,$05 Leave the words on the screen for a few more frames, by setting the
. timer (#R$D7D2) to #N$2F.
  $DA19,$01 Return.
N $DA1A Carry on with a message which was started in an earlier frame.
@ $DA1A label=Say_BoneyMessage_CarryOn
  $DA1A,$04 Fetch the address of the next character (#R$D7CE).
  $DA1E,$03 Fetch where it goes (#R$D7D0).
  $DA21,$02 Jump to #R$D9E3 to print it.

c $DA23 Skip Boney's Message
@ $DA23 label=Skip_BoneyMessage
D $DA23 Moves past the end of a message.
R $DA23 HL Address of the message
R $DA23 O:A How it ended (#CHR($5B), or #CHR$26 if another message is joined to it)
R $DA23 O:HL Address of the next message
  $DA23,$02 Fetch a character, and move on to the next one.
  $DA25,$03 Return if this is the end of the message (#CHR$5B).
  $DA28,$03 Return if it's the end of a joined message (#CHR$26).
  $DA2B,$02 Jump to #R$DA23 until the end is reached.

c $DA2D Print Boney's Character
@ $DA2D label=Print_BoneyCharacter
D $DA2D Prints one character of what Boney is saying, in bold, and opens his
. mouth.
R $DA2D E Character to print
R $DA2D HL Attribute buffer address to print it at
  $DA2D,$03 Stash #REGde, #REGhl and #REGbc on the stack.
  $DA30,$03 Write #COLOUR$47 to the attribute buffer.
N $DA33 Work out the address in the screen buffer.
M $DA33,$07 Change the high byte of the attribute buffer address into the one
. for the same place in the screen buffer.
  $DA33,$04 Multiply the high byte by #N$08.
  $DA37,$02,b$01 Keep only the bits which are needed.
  $DA39,$01 Write it back.
  $DA3A,$01 Stash the screen buffer address on the stack.
  $DA3B,$09 Point #REGhl at the character in the font (#R$72F9).
  $DA44,$01 Restore the screen buffer address from the stack.
  $DA45,$02 There are #N$08 pixel rows in a character.
N $DA47 Copy the character to the screen.
@ $DA47 label=Print_BoneyCharacter_Loop
  $DA47,$05 Fetch a row of the character, and make it bold by merging in a copy
. which is one pixel to the right.
  $DA4C,$01 Write it to the screen buffer.
  $DA4D,$02 Move on to the next row.
  $DA4F,$02 Jump to #R$DA47 until all the rows are done.
  $DA51,$06 Open Boney's mouth, by changing his layout (#R$8EF3) to #R$9C8A.
  $DA57,$03 Restore #REGbc, #REGhl and #REGde from the stack.
  $DA5A,$01 Return.

c $DA5B Clear Boney's Speech
@ $DA5B label=Clear_BoneySpeech
D $DA5B Hides the line where Boney's words are printed.
  $DA5B,$05 Point #REGhl at the line (#N$5AC1 (attribute buffer)), which is
. #N$17 characters wide.
N $DA60 Hide each character of the line.
@ $DA60 label=Clear_BoneySpeech_Loop
  $DA60,$05 Write #COLOUR$00 to the attribute buffer, and jump to #R$DA60 until
. the whole line is hidden.
  $DA65,$01 Return.

t $DA66 Messaging: What Next ?
@ $DA66 label=Messaging_WhatNext
D $DA66 Boney can say this when there's no task (#R$D97C).
B $DA66,$01 Start of the message (#CHR$5B).
  $DA67,$0B "#STR(#PC,$04,$0B)".

t $DA72 Messaging: Wait
@ $DA72 label=Messaging_Wait
D $DA72 Boney can say this when there's no task (#R$D97C).
B $DA72,$01 Start of the message (#CHR$5B).
  $DA73,$04 "#STR(#PC,$04,$04)".

t $DA77 Messaging: Preparations ?
@ $DA77 label=Messaging_Preparations
D $DA77 Boney can say this when there's no task (#R$D97C).
B $DA77,$01 Start of the message (#CHR$5B).
  $DA78,$0E "#STR(#PC,$04,$0E)".

t $DA86 Messaging: I Needed A Pick-Me-Up
@ $DA86 label=Messaging_INeededAPickMeUp
D $DA86 Boney can say this when there's no task (#R$D97C).
B $DA86,$01 Start of the message (#CHR$5B).
  $DA87,$15 "#STR(#PC,$04,$15)".

t $DA9C Messaging: Berk, Berk, Go To Work
@ $DA9C label=Messaging_BerkBerkGoToWork
D $DA9C Boney can say this when there's no task (#R$D97C).
B $DA9C,$01 Start of the message (#CHR$5B).
  $DA9D,$16 "#STR(#PC,$04,$16)".

t $DAB3 Messaging: Are You Ready ?
@ $DAB3 label=Messaging_AreYouReady
D $DAB3 Boney can say this when there's no task (#R$D97C).
B $DAB3,$01 Start of the message (#CHR$5B).
  $DAB4,$0F "#STR(#PC,$04,$0F)".

t $DAC3 Messaging: Ghost !
@ $DAC3 label=Messaging_Ghost
D $DAC3 One of Boney's hints for the worms task.
B $DAC3,$01 Start of the message (#CHR$5B).
B $DAC4,$01 How long until this can be said again.
  $DAC5,$07 "#STR(#PC,$04,$07)".
B $DACC,$01 End of the message (#CHR$26). The next one is joined to it.

t $DACD Messaging: Give It A Worm
@ $DACD label=Messaging_GiveItAWorm
D $DACD Another way to give the hint before this one.
B $DACD,$01 How long until this can be said again.
  $DACE,$0E "#STR(#PC,$04,$0E)".

t $DADC Messaging: Fetch A Can
@ $DADC label=Messaging_FetchACan
D $DADC One of Boney's hints for the worms task.
B $DADC,$01 Start of the message (#CHR$5B).
B $DADD,$01 How long until this can be said again.
  $DADE,$0B "#STR(#PC,$04,$0B)".

t $DAE9 Messaging: Catch Worms
@ $DAE9 label=Messaging_CatchWorms
D $DAE9 One of Boney's hints for the worms task.
B $DAE9,$01 Start of the message (#CHR$5B).
B $DAEA,$01 How long until this can be said again.
  $DAEB,$0B "#STR(#PC,$04,$0B)".
B $DAF6,$01 End of the message (#CHR$26). The next one is joined to it.

t $DAF7 Messaging: Under The Trap
@ $DAF7 label=Messaging_UnderTheTrap
D $DAF7 Another way to give the hint before this one.
B $DAF7,$01 How long until this can be said again.
  $DAF8,$0E "#STR(#PC,$04,$0E)".

t $DB06 Messaging: More Worms ?
@ $DB06 label=Messaging_MoreWorms
D $DB06 One of Boney's hints for the worms task.
B $DB06,$01 Start of the message (#CHR$5B).
B $DB07,$01 How long until this can be said again.
  $DB08,$0C "#STR(#PC,$04,$0C)".

t $DB14 Messaging: Send Them Up
@ $DB14 label=Messaging_SendThemUp
D $DB14 One of Boney's hints for the worms task.
B $DB14,$01 Start of the message (#CHR$5B).
B $DB15,$01 How long until this can be said again.
  $DB16,$0C "#STR(#PC,$04,$0C)".

t $DB22 Messaging: Wrong Creature
@ $DB22 label=Messaging_WrongCreature
D $DB22 One of Boney's hints for the eggs task.
B $DB22,$01 Start of the message (#CHR$5B).
B $DB23,$01 How long until this can be said again.
  $DB24,$0E "#STR(#PC,$04,$0E)".

t $DB32 Messaging: You'll Need A Pan
@ $DB32 label=Messaging_YoullNeedAPan
D $DB32 One of Boney's hints for the eggs task.
B $DB32,$01 Start of the message (#CHR$5B).
B $DB33,$01 How long until this can be said again.
  $DB34,$11 "#STR(#PC,$04,$11)".

t $DB45 Messaging: Eggs Needed
@ $DB45 label=Messaging_EggsNeeded
D $DB45 One of Boney's hints for the eggs task.
B $DB45,$01 Start of the message (#CHR$5B).
B $DB46,$01 How long until this can be said again.
  $DB47,$0B "#STR(#PC,$04,$0B)".
B $DB52,$01 End of the message (#CHR$26). The next one is joined to it.

t $DB53 Messaging: Trap ?
@ $DB53 label=Messaging_Trap
D $DB53 Another way to give the hint before this one.
B $DB53,$01 How long until this can be said again.
  $DB54,$06 "#STR(#PC,$04,$06)".

t $DB5A Messaging: Get It To Lay
@ $DB5A label=Messaging_GetItToLay
D $DB5A One of Boney's hints for the eggs task.
B $DB5A,$01 Start of the message (#CHR$5B).
B $DB5B,$01 How long until this can be said again.
  $DB5C,$0D "#STR(#PC,$04,$0D)".
B $DB69,$01 End of the message (#CHR$26). The next one is joined to it.

t $DB6A Messaging: Bullet
@ $DB6A label=Messaging_Bullet
D $DB6A Another way to give the hint before this one.
B $DB6A,$01 How long until this can be said again.
  $DB6B,$06 "#STR(#PC,$04,$06)".
B $DB71,$01 End of the message (#CHR$26). The next one is joined to it.

t $DB72 Messaging: Trap Lid
@ $DB72 label=Messaging_TrapLid
D $DB72 Another way to give the hint before this one.
B $DB72,$01 How long until this can be said again.
  $DB73,$08 "#STR(#PC,$04,$08)".

t $DB7B Messaging: In The Pan
@ $DB7B label=Messaging_InThePan
D $DB7B One of Boney's hints for the eggs task.
B $DB7B,$01 Start of the message (#CHR$5B).
B $DB7C,$01 How long until this can be said again.
  $DB7D,$0A "#STR(#PC,$04,$0A)".

t $DB87 Messaging: More Eggs ?
@ $DB87 label=Messaging_MoreEggs
D $DB87 One of Boney's hints for the eggs task.
B $DB87,$01 Start of the message (#CHR$5B).
B $DB88,$01 How long until this can be said again.
  $DB89,$0B "#STR(#PC,$04,$0B)".

t $DB94 Messaging: Frying Tonight !
@ $DB94 label=Messaging_FryingTonight
D $DB94 One of Boney's hints for the eggs task.
B $DB94,$01 Start of the message (#CHR$5B).
B $DB95,$01 How long until this can be said again.
  $DB96,$10 "#STR(#PC,$04,$10)".

t $DBA6 Messaging: Get Rid Of It
@ $DBA6 label=Messaging_GetRidOfIt
D $DBA6 One of Boney's hints for the slimies task.
B $DBA6,$01 Start of the message (#CHR$5B).
B $DBA7,$01 How long until this can be said again.
  $DBA8,$0D "#STR(#PC,$04,$0D)".

t $DBB5 Messaging: (Empty)
@ $DBB5 label=Messaging_Empty
D $DBB5 This is never used, but it still counts as a hint (#R$D8EF).
B $DBB5,$01 Start of the message (#CHR$5B).

t $DBB6 Messaging: Pot
@ $DBB6 label=Messaging_Pot
D $DBB6 One of Boney's hints for the slimies task.
B $DBB6,$01 Start of the message (#CHR$5B).
B $DBB7,$01 How long until this can be said again.
  $DBB8,$03 "#STR(#PC,$04,$03)".
B $DBBB,$01 End of the message (#CHR$26). The next one is joined to it.

t $DBBC Messaging: Big Pot
@ $DBBC label=Messaging_BigPot
D $DBBC Another way to give the hint before this one.
B $DBBC,$01 How long until this can be said again.
  $DBBD,$07 "#STR(#PC,$04,$07)".

t $DBC4 Messaging: Slimies
@ $DBC4 label=Messaging_Slimies
D $DBC4 One of Boney's hints for the slimies task.
B $DBC4,$01 Start of the message (#CHR$5B).
B $DBC5,$01 How long until this can be said again.
  $DBC6,$07 "#STR(#PC,$04,$07)".

t $DBCD Messaging: Slimy Loose !
@ $DBCD label=Messaging_SlimyLoose
D $DBCD One of Boney's hints for the slimies task.
B $DBCD,$01 Start of the message (#CHR$5B).
B $DBCE,$01 How long until this can be said again.
  $DBCF,$0D "#STR(#PC,$04,$0D)".

t $DBDC Messaging: (Empty Hint)
@ $DBDC label=Messaging_EmptyHint
D $DBDC This is never used, but it still counts as a hint (#R$D90C).
B $DBDC,$01 Start of the message (#CHR$5B).
B $DBDD,$01 How long until this can be said again.

t $DBDE Messaging: Too Soon ?
@ $DBDE label=Messaging_TooSoon
D $DBDE One of Boney's hints for the slimies task.
B $DBDE,$01 Start of the message (#CHR$5B).
B $DBDF,$01 How long until this can be said again.
  $DBE0,$0A "#STR(#PC,$04,$0A)".
B $DBEA,$01 End of the message (#CHR$26). The next one is joined to it.

t $DBEB Messaging: Hot Stuff
@ $DBEB label=Messaging_HotStuff
D $DBEB Another way to give the hint before this one.
B $DBEB,$01 How long until this can be said again.
  $DBEC,$09 "#STR(#PC,$04,$09)".

t $DBF5 Messaging: Got All Slimies ?
@ $DBF5 label=Messaging_GotAllSlimies
D $DBF5 One of Boney's hints for the slimies task.
B $DBF5,$01 Start of the message (#CHR$5B).
B $DBF6,$01 How long until this can be said again.
  $DBF7,$11 "#STR(#PC,$04,$11)".

t $DC08 Messaging: Mobile Heater
@ $DC08 label=Messaging_MobileHeater
D $DC08 One of Boney's hints for the slimies task. He never gets past this one
. (#R$D91A).
B $DC08,$01 Start of the message (#CHR$5B).
B $DC09,$01 How long until this can be said again.
  $DC0A,$0D "#STR(#PC,$04,$0D)".
B $DC17,$01 End of the message (#CHR$26). The next one is joined to it.

t $DC18 Messaging: The Stove's No Help
@ $DC18 label=Messaging_TheStovesNoHelp
D $DC18 Another way to give the hint before this one.
B $DC18,$01 How long until this can be said again.
  $DC19,$13 "#STR(#PC,$04,$13)".

t $DC2C Messaging: Boil'Em Up !
@ $DC2C label=Messaging_BoilEmUp
D $DC2C One of Boney's hints for the slimies task, but he never gives it
. (#R$D91A).
B $DC2C,$01 Start of the message (#CHR$5B).
B $DC2D,$01 How long until this can be said again.
  $DC2E,$0C "#STR(#PC,$04,$0C)".
B $DC3A,$01 End of the message (#CHR$26). The next one is joined to it.

t $DC3B Messaging: Flame ?
@ $DC3B label=Messaging_Flame
D $DC3B Another way to give the hint before this one, which is never given.
B $DC3B,$01 How long until this can be said again.
  $DC3C,$07 "#STR(#PC,$04,$07)".

t $DC43 Messaging: He Likes Them Hot
@ $DC43 label=Messaging_HeLikesThemHot
D $DC43 One of Boney's hints for the slimies task, but he never gives it
. (#R$D91A).
B $DC43,$01 Start of the message (#CHR$5B).
B $DC44,$01 How long until this can be said again.
  $DC45,$11 "#STR(#PC,$04,$11)".

t $DC56 Messaging: Send It Up
@ $DC56 label=Messaging_SendItUp
D $DC56 One of Boney's hints for the eyeballs task.
B $DC56,$01 Start of the message (#CHR$5B).
B $DC57,$01 How long until this can be said again.
  $DC58,$0A "#STR(#PC,$04,$0A)".

t $DC62 Messaging: Sowing Time
@ $DC62 label=Messaging_SowingTime
D $DC62 One of Boney's hints for the eyeballs task.
B $DC62,$01 Start of the message (#CHR$5B).
B $DC63,$01 How long until this can be said again.
  $DC64,$0B "#STR(#PC,$04,$0B)".
B $DC6F,$01 End of the message (#CHR$26). The next one is joined to it.

t $DC70 Messaging: Plantpots ?
@ $DC70 label=Messaging_Plantpots
D $DC70 Another way to give the hint before this one.
B $DC70,$01 How long until this can be said again.
  $DC71,$0B "#STR(#PC,$04,$0B)".
B $DC7C,$01 End of the message (#CHR$26). The next one is joined to it.

t $DC7D Messaging: Snatch Their Eyes Off !
@ $DC7D label=Messaging_SnatchTheirEyesOff
D $DC7D Another way to give the hint before this one.
B $DC7D,$01 How long until this can be said again.
  $DC7E,$17 "#STR(#PC,$04,$17)".

t $DC95 Messaging: Vat
@ $DC95 label=Messaging_Vat
D $DC95 One of Boney's hints for the eyeballs task.
B $DC95,$01 Start of the message (#CHR$5B).
B $DC96,$01 How long until this can be said again.
  $DC97,$03 "#STR(#PC,$04,$03)".
B $DC9A,$01 End of the message (#CHR$26). The next one is joined to it.

t $DC9B Messaging: Ghosts Love Eyes
@ $DC9B label=Messaging_GhostsLoveEyes
D $DC9B Another way to give the hint before this one.
B $DC9B,$01 How long until this can be said again.
  $DC9C,$10 "#STR(#PC,$04,$10)".

t $DCAC Messaging: Crusher Wanted
@ $DCAC label=Messaging_CrusherWanted
D $DCAC One of Boney's hints for the eyeballs task.
B $DCAC,$01 Start of the message (#CHR$5B).
B $DCAD,$01 How long until this can be said again.
  $DCAE,$0E "#STR(#PC,$04,$0E)".

t $DCBC Messaging: Is This A Crusher ?
@ $DCBC label=Messaging_IsThisACrusher
D $DCBC One of Boney's hints for the eyeballs task.
B $DCBC,$01 Start of the message (#CHR$5B).
B $DCBD,$01 How long until this can be said again.
  $DCBE,$13 "#STR(#PC,$04,$13)".

t $DCD1 Messaging: Bottle ?
@ $DCD1 label=Messaging_Bottle
D $DCD1 One of Boney's hints for the eyeballs task.
B $DCD1,$01 Start of the message (#CHR$5B).
B $DCD2,$01 How long until this can be said again.
  $DCD3,$08 "#STR(#PC,$04,$08)".

t $DCDB Messaging: Position Vat
@ $DCDB label=Messaging_PositionVat
D $DCDB One of Boney's hints for the eyeballs task.
B $DCDB,$01 Start of the message (#CHR$5B).
B $DCDC,$01 How long until this can be said again.
  $DCDD,$0C "#STR(#PC,$04,$0C)".

t $DCE9 Messaging: Clear The Lot
@ $DCE9 label=Messaging_ClearTheLot
D $DCE9 One of Boney's hints for the final task.
B $DCE9,$01 Start of the message (#CHR$5B).
B $DCEA,$01 How long until this can be said again.
  $DCEB,$0D "#STR(#PC,$04,$0D)".
B $DCF8,$01 End of the message (#CHR$26). The next one is joined to it.

t $DCF9 Messaging: Down The Hole
@ $DCF9 label=Messaging_DownTheHole
D $DCF9 Another way to give the hint before this one.
B $DCF9,$01 How long until this can be said again.
  $DCFA,$0D "#STR(#PC,$04,$0D)".

t $DD07 Messaging: Your're On Your Own
@ $DD07 label=Messaging_YourreOnYourOwn
D $DD07 One of Boney's hints for the final task.
B $DD07,$01 Start of the message (#CHR$5B).
B $DD08,$01 How long until this can be said again.
  $DD09,$13 "#STR(#PC,$04,$13)".
B $DD1C,$01 Terminator.

; =============================================================================
; Boney's other messages ($DD1D-$DD9E). Each one ends with #CHR$5B. Typos are in
; the original game.
; =============================================================================

t $DD1D Messaging: Hurry Up
@ $DD1D label=Messaging_HurryUp
D $DD1D Boney says this when he has already used up his hints (#R$D9A9).
  $DD1D,$08 "#STR(#PC,$04,$08)".
B $DD25,$01 Terminator.

t $DD26 Messaging: I'm Thinking
@ $DD26 label=Messaging_ImThinking
D $DD26 Boney says this when he has already used up his hints (#R$D9A9).
  $DD26,$0C "#STR(#PC,$04,$0C)".
B $DD32,$01 Terminator.

t $DD33 Messaging: Leave Me Alone
@ $DD33 label=Messaging_LeaveMeAlone
D $DD33 Boney says this when he has already used up his hints (#R$D9A9).
  $DD33,$0E "#STR(#PC,$04,$0E)".
B $DD41,$01 Terminator.

t $DD42 Messaging: 'Im Upstairs Waits
@ $DD42 label=Messaging_ImUpstairsWaits
D $DD42 Boney says this when he has already used up his hints (#R$D9A9).
  $DD42,$12 "#STR(#PC,$04,$12)".
B $DD54,$01 Terminator.

t $DD55 Messaging: (Empty First Message)
@ $DD55 label=Messaging_EmptyFirstMessage
D $DD55 This is never used, but it still counts as a message (#R$D808).
B $DD55,$01 Terminator.

t $DD56 Messaging: Ow !
@ $DD56 label=Messaging_Ow
D $DD56 Boney has been dropped on the floor (#R$B3FA).
  $DD56,$04 "#STR(#PC,$04,$04)".
B $DD5A,$01 Terminator.

t $DD5B Messaging: Get Me Out Of Here !
@ $DD5B label=Messaging_GetMeOutOfHere
D $DD5B Boney has been put in a container (#R$B39F).
  $DD5B,$14 "#STR(#PC,$04,$14)".
B $DD6F,$01 Terminator.

t $DD70 Messaging: (Empty Fourth Message)
@ $DD70 label=Messaging_EmptyFourthMessage
D $DD70 This is never used, but it still counts as a message (#R$D808).
B $DD70,$01 Terminator.

t $DD71 Messaging: No !!
@ $DD71 label=Messaging_No
D $DD71 Boney is on the trap door, but it can't open because something heavy is
. standing on it (#R$EEB5).
  $DD71,$05 "#STR(#PC,$04,$05)".
B $DD76,$01 Terminator.

t $DD77 Messaging: AAHHHHHhhhhhh !!!
@ $DD77 label=Messaging_AAHHHHHhhhhhh
D $DD77 Boney falls through the trap door (#R$B2DF).
  $DD77,$11 "#STR(#PC,$04,$11)".
B $DD88,$01 Terminator.

t $DD89 Messaging: Wheeeeeeee
@ $DD89 label=Messaging_Wheeeeeeee
D $DD89 Boney is thrown into the air by the trap door (#R$EE87).
  $DD89,$0A "#STR(#PC,$04,$0A)".
B $DD93,$01 Terminator.

t $DD94 Messaging: Going Up ?
@ $DD94 label=Messaging_GoingUp
D $DD94 Boney is put on the dumb waiter (#R$B4F0).
  $DD94,$0A "#STR(#PC,$04,$0A)".
B $DD9E,$01 Terminator.

g $DD9F Message Letter Movement
@ $DD9F label=MessageLetterMovement
D $DD9F Which way a big letter is moved by one pixel (#R$E3B0): left (#N($00)),
. right (#N($01)), up (#N($02)) or down (#N($03)). Any other value keeps it
. still.
B $DD9F,$01
N $DDA0 How much thicker to make the big letters. This is #N$06 at most, and
. #N$00 leaves them as they are.
@ $DDA0 label=MessageLetterThickness
B $DDA0,$01
N $DDA1 The control code at the end of the line which was printed last.
@ $DDA1 label=MessageLineEnd
B $DDA1,$01
N $DDA2 How many times the message has been printed. It stops at #N$96.
@ $DDA2 label=MessagePassCounter
B $DDA2,$01

; =============================================================================
; Too late message, and the start of the final rating ($DDB4-$DE18).
; =============================================================================

c $DDA3 Print Too-Late Message
@ $DDA3 label=Print_TooLateMessage
D $DDA3 The timer has run out, so the current task is over.
N $DDA3 This test never passes, as #R$AC84 has already cleared #R$72AE by the
. time that this is called. It makes no difference, as #R$AC8F has cleared the
. active creature too.
  $DDA3,$07 Jump to #R$DDAE unless this is the first task (#R$72AE is #N$01).
  $DDAA,$04 There is no active creature now (#R$72AF).
N $DDAE Print the message.
@ $DDAE label=Print_TooLateMessage_Print
  $DDAE,$06 Jump to #R$E286 to print "TOO LATE I'VE CHANGED MY MIND" (#R$DDB4).

t $DDB4 Messaging: Too Late I've Changed My Mind
@ $DDB4 label=Messaging_TooLateIveChangedMyMind
D $DDB4 The timer ran out before Berk finished the task (#R$DDA3).
B $DDB4,$01 Start of the message (#CHR$5B).
B $DDB5,$01 Message number, which is never used.
B $DDB6,$01 Start of the text (#CHR$60).
  $DDB7,$1D #HTML(#MESSAGE(#PC))
B $DDD4,$01 Terminator.

t $DDD5 Messaging: As A Learner I Think You Are..
@ $DDD5 label=Messaging_AsALearnerIThinkYouAre
D $DDD5 Comes before the rating for Learner Berk (#R$DE24).
B $DDD5,$01 Start of the message (#CHR$5B).
B $DDD6,$01 Message number, which is never used.
B $DDD7,$01 Start of the text (#CHR$60).
  $DDD8,$1E #HTML(#MESSAGE(#PC))
B $DDF6,$01 Terminator.

t $DDF7 Messaging: As A Superberk I Rate You As..
@ $DDF7 label=Messaging_AsASuperberkIRateYouAs
D $DDF7 Comes before the rating for Super Berk (#R$DE1F).
B $DDF7,$01 Start of the message (#CHR$5B).
B $DDF8,$01 Message number, which is never used.
B $DDF9,$01 Start of the text (#CHR$60).
  $DDFA,$1E #HTML(#MESSAGE(#PC))
B $DE18,$01 Terminator.

; =============================================================================
; The tasks, and the final ratings ($DE63-$DFB4).
; =============================================================================

c $DE19 Print Player's Rating
@ $DE19 label=Print_PlayerRating
D $DE19 The game is over, so this tells the player how good they were.
  $DE19,$06 Jump to #R$DE24 if this is Learner Berk (#R$72A9).
  $DE1F,$03 Point #REGhl at "AS A SUPERBERK I RATE YOU AS.." (#R$DDF7).
  $DE22,$02 Jump to #R$DE27.
N $DE24 Learner Berk has a different message.
@ $DE24 label=Print_PlayerRating_Learner
  $DE24,$03 Point #REGhl at "AS A LEARNER I THINK YOU ARE.." (#R$DDD5).
N $DE27 Print the message, and then the rating.
@ $DE27 label=Print_PlayerRating_Print
  $DE27,$03 Call #R$E286 to print the message.
  $DE2A,$03 Point #REGhl at the ratings (#R$DF0D).
  $DE2D,$06 Jump to #R$DE39 if anything has happened in the final task
. (#R$72B4).
N $DE33 The safe hasn't been broken open, so the rating depends on how many
. tasks were completed.
@ $DE33 label=Print_PlayerRating_UseTaskCount
  $DE33,$04 Use one more than the number of completed tasks (#R$72B0).
  $DE37,$02 Jump to #R$DE4A.
N $DE39 See what happened to the safe.
@ $DE39 label=Print_PlayerRating_TestSafe
  $DE39,$03 Fetch #R$72B4.
  $DE3C,$04 Jump to #R$DE44 if the safe wasn't smashed (bit #N$04).
  $DE40,$02 Use rating #N$06.
  $DE42,$02 Jump to #R$DE4A.
N $DE44 If the safe was opened without being smashed, the player gets the best
. rating.
@ $DE44 label=Print_PlayerRating_TestSafeOpened
  $DE44,$04 Jump to #R$DE33 to use the number of completed tasks if the safe
. wasn't opened (bit #N$05).
  $DE48,$02 Use rating #N$07.
N $DE4A Print the rating.
@ $DE4A label=Print_PlayerRating_PrintRating
  $DE4A,$03 Call #R$DE57 to print it.
  $DE4D,$03 Call #R$FC6C to play the menu music and wait for a key.
  $DE50,$01 Return.

c $DE51 Print Task
@ $DE51 label=Print_Task
D $DE51 Prints what the Thing Upstairs wants.
E $DE51 Continue on to #R$DE57.
  $DE51,$03 Fetch the number of the task (#R$72AE).
  $DE54,$03 Point #REGhl at the messages (#R$DE63).

c $DE57 Print Numbered Message
@ $DE57 label=Print_NumberedMessage
D $DE57 Finds a message in a list, and prints it.
R $DE57 A The number of the message, from #N$01
R $DE57 HL Address of the first message
  $DE57,$01 Use the number of the message as a counter.
N $DE58 Skip the messages before the right one.
@ $DE58 label=Print_NumberedMessage_Find
  $DE58,$04 Call #R$E2F9 to find the start of the next message (#CHR$5B), and
. move past it.
  $DE5C,$02 Jump to #R$DE58 until the right one is reached.
  $DE5E,$01 Move back to the start of the message.
  $DE5F,$03 Call #R$E286 to print it.
  $DE62,$01 Return.

t $DE63 Messaging: Berk ! Get Me A Can Of Worms
@ $DE63 label=Messaging_BerkGetMeACanOfWorms
D $DE63 The worms task.
B $DE63,$01 Start of the message (#CHR$5B).
B $DE64,$01 Message number, which is never used.
B $DE65,$01 Start of the text (#CHR$60).
  $DE66,$1C #HTML(#MESSAGE(#PC))
B $DE82,$01 Terminator.

t $DE83 Messaging: Berk ! I Want Some Fried Eggs
@ $DE83 label=Messaging_BerkIWantSomeFriedEggs
D $DE83 The eggs task.
B $DE83,$01 Start of the message (#CHR$5B).
B $DE84,$01 Message number, which is never used.
B $DE85,$01 Start of the text (#CHR$60).
  $DE86,$1D #HTML(#MESSAGE(#PC))
B $DEA3,$01 Terminator.

t $DEA4 Messaging: Berk ! I Want Boiled Slimies
@ $DEA4 label=Messaging_BerkIWantBoiledSlimies
D $DEA4 The slimies task.
B $DEA4,$01 Start of the message (#CHR$5B).
B $DEA5,$01 Message number, which is never used.
B $DEA6,$01 Start of the text (#CHR$60).
  $DEA7,$1C #HTML(#MESSAGE(#PC))
B $DEC3,$01 Terminator.

t $DEC4 Messaging: I Want A Bottle Of Eyeball Crush
@ $DEC4 label=Messaging_IWantABottleOfEyeballCrush
D $DEC4 The eyeballs task.
B $DEC4,$01 Start of the message (#CHR$5B).
B $DEC5,$01 Message number, which is never used.
B $DEC6,$01 Start of the text (#CHR$60).
  $DEC7,$20 #HTML(#MESSAGE(#PC))
B $DEE7,$01 Terminator.

t $DEE8 Messaging: Tidy Up And Then Send The Lift Up
@ $DEE8 label=Messaging_TidyUpAndThenSendTheLiftUp
D $DEE8 The final task.
B $DEE8,$01 Start of the message (#CHR$5B).
B $DEE9,$01 Message number, which is never used.
B $DEEA,$01 Start of the text (#CHR$60).
  $DEEB,$21 #HTML(#MESSAGE(#PC))
B $DF0C,$01 Terminator.

t $DF0D Messaging: A Complete Failure You're Fired !
@ $DF0D label=Messaging_ACompleteFailureYoureFired
D $DF0D The rating for finishing no tasks.
B $DF0D,$01 Start of the message (#CHR$5B).
B $DF0E,$01 Message number, which is never used.
B $DF0F,$01 Start of the text (#CHR$60).
  $DF10,$23 #HTML(#MESSAGE(#PC))
B $DF33,$01 Terminator.

t $DF34 Messaging: Incompetent
@ $DF34 label=Messaging_Incompetent
D $DF34 The rating for finishing one task.
B $DF34,$01 Start of the message (#CHR$5B).
B $DF35,$01 Message number, which is never used.
B $DF36,$01 Start of the text (#CHR$60).
  $DF37,$0D #HTML(#MESSAGE(#PC))
B $DF44,$01 Terminator.

t $DF45 Messaging: Just Employable
@ $DF45 label=Messaging_JustEmployable
D $DF45 The rating for finishing two tasks.
B $DF45,$01 Start of the message (#CHR$5B).
B $DF46,$01 Message number, which is never used.
B $DF47,$01 Start of the text (#CHR$60).
  $DF48,$11 #HTML(#MESSAGE(#PC))
B $DF59,$01 Terminator.

t $DF5A Messaging: Getting There
@ $DF5A label=Messaging_GettingThere
D $DF5A The rating for finishing three tasks.
B $DF5A,$01 Start of the message (#CHR$5B).
B $DF5B,$01 Message number, which is never used.
B $DF5C,$01 Start of the text (#CHR$60).
  $DF5D,$0F #HTML(#MESSAGE(#PC))
B $DF6C,$01 Terminator.

t $DF6D Messaging: A Little Treasure
@ $DF6D label=Messaging_ALittleTreasure
D $DF6D The rating for finishing all four tasks.
B $DF6D,$01 Start of the message (#CHR$5B).
B $DF6E,$01 Message number, which is never used.
B $DF6F,$01 Start of the text (#CHR$60).
  $DF70,$13 #HTML(#MESSAGE(#PC))
B $DF83,$01 Terminator.

t $DF84 Messaging: Good But Underpaid
@ $DF84 label=Messaging_GoodButUnderpaid
D $DF84 The rating for smashing the safe.
B $DF84,$01 Start of the message (#CHR$5B).
B $DF85,$01 Message number, which is never used.
B $DF86,$01 Start of the text (#CHR$60).
  $DF87,$14 #HTML(#MESSAGE(#PC))
B $DF9B,$01 Terminator.

t $DF9C Messaging: Clever And Overpaid
@ $DF9C label=Messaging_CleverAndOverpaid
D $DF9C The rating for opening the safe.
B $DF9C,$01 Start of the message (#CHR$5B).
B $DF9D,$01 Message number, which is never used.
B $DF9E,$01 Start of the text (#CHR$60).
  $DF9F,$15 #HTML(#MESSAGE(#PC))
B $DFB4,$01 Terminator.

; =============================================================================
; Death message ($DFBB-$DFDC).
; =============================================================================

c $DFB5 Print Death Message
@ $DFB5 label=Print_DeathMessage
D $DFB5 Berk has been killed.
  $DFB5,$06 Jump to #R$E286 to print "YOU SILLY SUICIDAL LITTLE BERK" (#R$DFBB).

t $DFBB Messaging: You Silly Suicidal Little Berk
@ $DFBB label=Messaging_YouSillySuicidalLittleBerk
D $DFBB Berk has been killed (#R$DFB5).
B $DFBB,$01 Start of the message (#CHR$5B).
B $DFBC,$01 Message number, which is never used.
B $DFBD,$01 Start of the text (#CHR$60).
  $DFBE,$1E #HTML(#MESSAGE(#PC))
B $DFDC,$01 Terminator.

; =============================================================================
; Not tidy message ($DFE3-$DFF2).
; =============================================================================

c $DFDD Print Not Tidy Message
@ $DFDD label=Print_NotTidyMessage
D $DFDD Berk has sent the dumb waiter up in the final task, but there are still
. things lying around.
  $DFDD,$06 Jump to #R$E286 to print "NOT TIDY YET" (#R$DFE3).

t $DFE3 Messaging: Not Tidy Yet
@ $DFE3 label=Messaging_NotTidyYet
D $DFE3 Berk has more to do in the final task (#R$DFDD).
B $DFE3,$01 Start of the message (#CHR$5B).
B $DFE4,$01 Message number, which is never used.
B $DFE5,$01 Start of the text (#CHR$60).
  $DFE6,$0C #HTML(#MESSAGE(#PC))
B $DFF2,$01 Terminator.

; =============================================================================
; Wages message, and what the Thing Upstairs thinks of each task ($DFF9-$E24D).
; =============================================================================

c $DFF3 Print Wages Message
@ $DFF3 label=Print_WagesMessage
D $DFF3 Berk has finished the final task, so the safe is on its way down.
  $DFF3,$06 Jump to #R$E286 to print "HERE ARE YOUR WAGES" (#R$DFF9).

t $DFF9 Messaging: Here Are Your Wages
@ $DFF9 label=Messaging_HereAreYourWages
D $DFF9 Berk has finished the final task (#R$DFF3).
B $DFF9,$01 Start of the message (#CHR$5B).
B $DFFA,$01 Message number, which is never used.
B $DFFB,$01 Start of the text (#CHR$60).
  $DFFC,$13 #HTML(#MESSAGE(#PC))
B $E00F,$01 Terminator.

t $E010 Messaging: A Can A Tin Can
@ $E010 label=Messaging_ACanATinCan
D $E010 Berk has sent up something other than the worm can.
B $E010,$01 Start of the message (#CHR$5B).
B $E011,$01 Message number.
B $E012,$02 Skip this message if the worm can (type #N$08) was sent up.
B $E014,$01 Start of the text (#CHR$60).
  $E015,$0F #HTML(#MESSAGE(#PC))
B $E024,$01 Terminator.

t $E025 Messaging: Where Are The Worms ? Get Them
@ $E025 label=Messaging_WhereAreTheWormsGetThem
D $E025 The can is empty.
B $E025,$01 Start of the message (#CHR$5B).
B $E026,$01 Message number.
B $E027,$01,b$01 Skip this message if bit #N$07 of #R$72B8 is set.
B $E028,$01 Start of the text (#CHR$60).
  $E029,$1E #HTML(#MESSAGE(#PC))
B $E047,$01 Terminator.

t $E048 Messaging: OK But I Wanted More Worms !
@ $E048 label=Messaging_OKButIWantedMoreWorms
D $E048 There are fewer than #N$03 worms in the can.
B $E048,$01 Start of the message (#CHR$5B).
B $E049,$01 Message number.
B $E04A,$01 Set the number of extra bonuses (#CHR$29).
W $E04B,$02 The number of worms (#R$72BD).
B $E04D,$01,b$01 Skip this message if bit #N$06 of #R$72B8 is set.
B $E04E,$01 Start of the text (#CHR$60).
  $E04F,$1C #HTML(#MESSAGE(#PC))
B $E06B,$01 Terminator.

t $E06C Messaging: Lovely Worms ! Well Done, Berk
@ $E06C label=Messaging_LovelyWormsWellDoneBerk
D $E06C All of the worms are in the can.
B $E06C,$01 Start of the message (#CHR$5B).
B $E06D,$01 Message number.
B $E06E,$01 Start of the text (#CHR$60).
  $E06F,$1E #HTML(#MESSAGE(#PC))
B $E08D,$01 Terminator.

t $E08E Messaging: I Want My Eggs In A Pan
@ $E08E label=Messaging_IWantMyEggsInAPan
D $E08E Berk has sent up something other than the pan.
B $E08E,$01 Start of the message (#CHR$5B).
B $E08F,$01 Message number.
B $E090,$02 Skip this message if the pan (type #N$04) was sent up.
B $E092,$01 Start of the text (#CHR$60).
  $E093,$17 #HTML(#MESSAGE(#PC))
B $E0AA,$02 Carry on with "GET THE JOB DONE !" (#R$E117).

t $E0AC Messaging: No Eggs !
@ $E0AC label=Messaging_NoEggs
D $E0AC The pan is empty.
B $E0AC,$01 Start of the message (#CHR$5B).
B $E0AD,$01 Message number.
B $E0AE,$01,b$01 Skip this message if bit #N$07 of #R$72B5 is set.
B $E0AF,$01 Start of the text (#CHR$60).
  $E0B0,$09 #HTML(#MESSAGE(#PC))
B $E0B9,$02 Carry on with "GET THE JOB DONE !" (#R$E117).

t $E0BB Messaging: Not Cooked !
@ $E0BB label=Messaging_NotCooked
D $E0BB The eggs haven't been cooked.
B $E0BB,$01 Start of the message (#CHR$5B).
B $E0BC,$01 Message number.
B $E0BD,$01,b$01 Skip this message if bit #N$04 of #R$72B5 is set.
B $E0BE,$01 Start of the text (#CHR$60).
  $E0BF,$0C #HTML(#MESSAGE(#PC))
B $E0CB,$02 Carry on with "GET THE JOB DONE !" (#R$E117).

t $E0CD Messaging: Not Hot !
@ $E0CD label=Messaging_NotHot
D $E0CD The eggs have gone cold.
B $E0CD,$01 Start of the message (#CHR$5B).
B $E0CE,$01 Message number.
B $E0CF,$01,b$01 Skip this message if bit #N$05 of #R$72B5 is set.
B $E0D0,$01 Start of the text (#CHR$60).
  $E0D1,$09 #HTML(#MESSAGE(#PC))
B $E0DA,$02 Carry on with "GET THE JOB DONE !" (#R$E117).

t $E0DC Messaging: A Fair Try But Not Enough Eggs !
@ $E0DC label=Messaging_AFairTryButNotEnoughEggs
D $E0DC There are fewer than #N$04 eggs in the pan.
B $E0DC,$01 Start of the message (#CHR$5B).
B $E0DD,$01 Message number.
B $E0DE,$01 Set the number of extra bonuses (#CHR$29).
W $E0DF,$02 The number of eggs (#R$72BF).
B $E0E1,$01,b$01 Skip this message if bit #N$06 of #R$72B5 is set.
B $E0E2,$01 Start of the text (#CHR$60).
  $E0E3,$20 #HTML(#MESSAGE(#PC))
B $E103,$01 Terminator.

t $E104 Messaging: Well Done, Berk
@ $E104 label=Messaging_WellDoneBerk
D $E104 All of the eggs are in the pan, and they are cooked and hot.
B $E104,$01 Start of the message (#CHR$5B).
B $E105,$01 Message number.
B $E106,$01 Start of the text (#CHR$60).
  $E107,$0F #HTML(#MESSAGE(#PC))
B $E116,$01 Terminator.

t $E117 Messaging: Get The Job Done !
@ $E117 label=Messaging_GetTheJobDone
D $E117 Comes after the messages for eggs which are no good.
B $E117,$01 Start of the message (#CHR$5B).
B $E118,$01 Message number.
B $E119,$01 Start of the text (#CHR$60).
  $E11A,$12 #HTML(#MESSAGE(#PC))
B $E12C,$01 Terminator.

t $E12D Messaging: A Big Pot For Slimies
@ $E12D label=Messaging_ABigPotForSlimies
D $E12D Berk has sent up something other than the cauldron.
B $E12D,$01 Start of the message (#CHR$5B).
B $E12E,$01 Message number.
B $E12F,$02 Skip this message if the cauldron (type #N$14) was sent up.
B $E131,$01 Start of the text (#CHR$60).
  $E132,$15 #HTML(#MESSAGE(#PC))
B $E147,$02 Carry on with "DO SOMETHING ABOUT IT !" (#R$E1CB).

t $E149 Messaging: No Slimies !
@ $E149 label=Messaging_NoSlimies
D $E149 The cauldron is empty.
B $E149,$01 Start of the message (#CHR$5B).
B $E14A,$01 Message number.
B $E14B,$01,b$01 Skip this message if bit #N$07 of #R$72B6 is set.
B $E14C,$01 Start of the text (#CHR$60).
  $E14D,$0C #HTML(#MESSAGE(#PC))
B $E159,$02 Carry on with "DO SOMETHING ABOUT IT !" (#R$E1CB).

t $E15B Messaging: They're Raw Ugh!
@ $E15B label=Messaging_TheyreRawUgh
D $E15B The slimies haven't been boiled.
B $E15B,$01 Start of the message (#CHR$5B).
B $E15C,$01 Message number.
B $E15D,$01,b$01 Skip this message if bit #N$04 of #R$72B6 is set.
B $E15E,$01 Start of the text (#CHR$60).
  $E15F,$11 #HTML(#MESSAGE(#PC))
B $E170,$02 Carry on with "DO SOMETHING ABOUT IT !" (#R$E1CB).

t $E172 Messaging: Cold Slimies !
@ $E172 label=Messaging_ColdSlimies
D $E172 The slimies have gone cold.
B $E172,$01 Start of the message (#CHR$5B).
B $E173,$01 Message number.
B $E174,$01,b$01 Skip this message if bit #N$05 of #R$72B6 is set.
B $E175,$01 Start of the text (#CHR$60).
  $E176,$0E #HTML(#MESSAGE(#PC))
B $E184,$02 Carry on with "DO SOMETHING ABOUT IT !" (#R$E1CB).

t $E186 Messaging: Not Bad But Short On Slimies !
@ $E186 label=Messaging_NotBadButShortOnSlimies
D $E186 There are fewer than #N$04 slimies in the cauldron.
B $E186,$01 Start of the message (#CHR$5B).
B $E187,$01 Message number.
B $E188,$01 Set the number of extra bonuses (#CHR$29).
W $E189,$02 The number of slimies (#R$72BE).
B $E18B,$01,b$01 Skip this message if bit #N$06 of #R$72B6 is set.
B $E18C,$01 Start of the text (#CHR$60).
  $E18D,$1E #HTML(#MESSAGE(#PC))
B $E1AB,$01 Terminator.

t $E1AC Messaging: Fantastic, 4 Boiled Slimies
@ $E1AC label=Messaging_Fantastic4BoiledSlimies
D $E1AC All of the slimies are in the cauldron, and they are boiled and hot.
B $E1AC,$01 Start of the message (#CHR$5B).
B $E1AD,$01 Message number.
B $E1AE,$01 Start of the text (#CHR$60).
  $E1AF,$1B #HTML(#MESSAGE(#PC))
B $E1CA,$01 Terminator.

t $E1CB Messaging: Do Something About It !
@ $E1CB label=Messaging_DoSomethingAboutIt
D $E1CB Comes after the messages for slimies which are no good.
B $E1CB,$01 Start of the message (#CHR$5B).
B $E1CC,$01 Message number.
B $E1CD,$01 Start of the text (#CHR$60).
  $E1CE,$17 #HTML(#MESSAGE(#PC))
B $E1E5,$01 Terminator.

t $E1E6 Messaging: In A Bottle
@ $E1E6 label=Messaging_InABottle
D $E1E6 Berk has sent up something other than the bottle.
B $E1E6,$01 Start of the message (#CHR$5B).
B $E1E7,$01 Message number.
B $E1E8,$02 Skip this message if the bottle (type #N$11) was sent up.
B $E1EA,$01 Start of the text (#CHR$60).
  $E1EB,$0B #HTML(#MESSAGE(#PC))
B $E1F6,$02 Carry on with "I WANT MY JUICE" (#R$E23B).

t $E1F8 Messaging: It's Empty !
@ $E1F8 label=Messaging_ItsEmpty
D $E1F8 No eyeballs have been put in the vat.
B $E1F8,$01 Start of the message (#CHR$5B).
B $E1F9,$01 Message number.
B $E1FA,$01,b$01 Skip this message if bit #N$07 of #R$72B9 is set.
B $E1FB,$01 Start of the text (#CHR$60).
  $E1FC,$0C #HTML(#MESSAGE(#PC))
B $E208,$02 Carry on with "I WANT MY JUICE" (#R$E23B).

t $E20A Messaging: A Good Try Did You Drink Some ?
@ $E20A label=Messaging_AGoodTryDidYouDrinkSome
D $E20A Fewer than #N$03 eyeballs have been put in the vat.
B $E20A,$01 Start of the message (#CHR$5B).
B $E20B,$01 Message number.
B $E20C,$01 Set the number of extra bonuses (#CHR$29).
W $E20D,$02 The number of crushed eyeballs (#R$72C1).
B $E20F,$01,b$01 Skip this message if bit #N$06 of #R$72B9 is set.
B $E210,$01 Start of the text (#CHR$60).
  $E211,$1F #HTML(#MESSAGE(#PC))
B $E230,$01 Terminator.

t $E231 Messaging: Cheers
@ $E231 label=Messaging_Cheers
D $E231 All of the eyeballs have been put in the vat.
B $E231,$01 Start of the message (#CHR$5B).
B $E232,$01 Message number.
B $E233,$01 Start of the text (#CHR$60).
  $E234,$06 #HTML(#MESSAGE(#PC))
B $E23A,$01 Terminator.

t $E23B Messaging: I Want My Juice
@ $E23B label=Messaging_IWantMyJuice
D $E23B Comes after the messages for a bottle which is no good.
B $E23B,$01 Start of the message (#CHR$5B).
B $E23C,$01 Message number.
B $E23D,$01 Start of the text (#CHR$60).
  $E23E,$0F #HTML(#MESSAGE(#PC))
B $E24D,$01 Terminator.

w $E24E Table: Task Messages
@ $E24E label=Table_TaskMessages
D $E24E The flags and the first message for each task. Used by #R$E25E.
  $E24E,$02 Worms flags: #R$72B8.
  $E250,$02 Worms messages: #R$E010.
  $E252,$02 Eggs flags: #R$72B5.
  $E254,$02 Eggs messages: #R$E08E.
  $E256,$02 Slimies flags: #R$72B6.
  $E258,$02 Slimies messages: #R$E12D.
  $E25A,$02 Eyeballs flags: #R$72B9.
  $E25C,$02 Eyeballs messages: #R$E1E6.

c $E25E Print Dumb Waiter Message
@ $E25E label=Print_DumbWaiterMessage
D $E25E Berk has sent the dumb waiter up, so this prints what the Thing Upstairs
. thinks of it.
E $E25E Continue on to #R$E286.
  $E25E,$07 Jump to #R$E270 unless this is the final task (#R$72AE is #N$05).
  $E265,$08 Jump to #R$DFDD unless everything has been tidied up (bit #N$07 of
. #R$72B4).
  $E26D,$03 Jump to #R$DFF3.
N $E270 The other tasks have a list of messages to choose from.
@ $E270 label=Print_DumbWaiterMessage_FindTask
  $E270,$0A Point #REGhl at this task's entry in the table at #R$E24E, where
. each one is #N$04 bytes long.
  $E27A,$08 Copy the task's flags to #R$72EB.
  $E282,$04 Point #REGhl at the first message for the task.

c $E286 Print Message
@ $E286 label=Print_Message
D $E286 Prints a message in big letters across the middle of the screen, with a
. sound to go with it. If there is a list of messages, this uses the first one
. which passes all of its tests.
R $E286 HL Address of the message
N $E286 These are the control codes in a message.
. #TABLE(default,centre,centre)
. { =h Code | =h Meaning }
. { #CHR$5B | Start of a message, followed by its number }
. { #CHR$21 | Skip this message if the type in the next byte was sent up }
. { #CHR$29 | The next word is the address of the number of extra bonuses }
. { #CHR$60 | Start of the text }
. { #CHR$2B | Start a new line }
. { #CHR$24 | Carry on with the message whose number is in the next byte }
. { #CHR$5D | End of the message }
. TABLE#
. Any other byte before the text is a test of the task's flags, which skips the
. message if any of those bits are set.
  $E286,$01 Stash the address of the message on the stack.
  $E287,$02 There are #N$0A notes.
N $E289 Play the notes, each with a random length.
@ $E289 label=Print_Message_PlayNote
  $E289,$01 Stash the note counter on the stack.
  $E28A,$0A Call #R$EAE5 to pick the number of pulses, from #N$14 to #N($23),
. and write it into the sound data at #R$F90F(#N$F958).
N $E294 #HTML(#AUDIO0(message-flash.wav)(#INCLUDE(MessageFlash)))
  $E294,$05 Call #R$F8F9 to choose sound #N$0A.
  $E299,$03 Call #R$F9AF to play it.
  $E29C,$01 Restore the note counter from the stack.
  $E29D,$02 Jump to #R$E289 until all the notes have been played.
  $E29F,$01 Restore the address of the message from the stack.
N $E2A0 The text is copied to the display buffer first, as nothing else is being
. drawn.
  $E2A0,$04 Point #REGix at the display buffer (#R$63A0).
  $E2A4,$04 Start with no extra bonuses (#R$72F1).
N $E2A8 #REGhl points at the start of a message.
@ $E2A8 label=Print_Message_Start
  $E2A8,$01 Move on to the message number, which gets skipped.
N $E2A9 See what the message needs.
@ $E2A9 label=Print_Message_NextTest
  $E2A9,$02 Fetch the next byte.
  $E2AB,$04 Jump to #R$E2B2 if it isn't the start of the text (#CHR$60).
  $E2AF,$01 Move on to the text.
  $E2B0,$02 Jump to #R$E2DB to copy it.
N $E2B2 A message can be for when Berk has sent up the wrong thing.
@ $E2B2 label=Print_Message_TestType
  $E2B2,$04 Jump to #R$E2C2 if it isn't a test of what was sent up (#CHR$21).
  $E2B6,$07 Jump to #R$E2A9 to carry on with this message if this isn't what was
. sent up (#R$72C5).
  $E2BD,$03 Call #R$E2F9 to find the next message.
  $E2C0,$02 Jump to #R$E2A8 to try it.
N $E2C2 The task is complete if there is at least one extra bonus. It stays set
. if this message gets skipped.
@ $E2C2 label=Print_Message_TestBonus
  $E2C2,$04 Jump to #R$E2D0 if it isn't the number of extra bonuses (#CHR$29).
  $E2C6,$04 Fetch the address of the number.
  $E2CA,$04 Copy the number to #R$72F1.
  $E2CE,$02 Jump to #R$E2A9 to carry on with this message.
N $E2D0 This must be a test of the task's flags.
@ $E2D0 label=Print_Message_TestFlags
  $E2D0,$06 Jump to #R$E2A9 to carry on with this message if none of these bits
. are set in the task's flags (#R$72EB).
  $E2D6,$03 Call #R$E2F9 to find the next message.
  $E2D9,$02 Jump to #R$E2A8 to try it.
N $E2DB This is the right message.
@ $E2DB label=Print_Message_CopyText
  $E2DB,$04 Copy a character to the display buffer.
  $E2DF,$03 Move on to the next one.
  $E2E2,$04 Jump to #R$E2EC if another message comes after this one (#CHR$24).
  $E2E6,$04 Jump to #R$E300 to show it if that was the end of the message
. (#CHR$5D).
  $E2EA,$02 Jump to #R$E2DB to copy the next character.
N $E2EC Find the other message.
@ $E2EC label=Print_Message_Join
  $E2EC,$02 Fetch the number of the other message.
N $E2EE Look for the start of the message with that number.
@ $E2EE label=Print_Message_FindJoined
  $E2EE,$03 Call #R$E2F9 to find the next message.
  $E2F1,$05 Jump to #R$E2EE if this isn't the right number.
  $E2F6,$03 Jump to #R$E2A9 to add it to the text.

c $E2F9 Find Next Message
@ $E2F9 label=Find_NextMessage
D $E2F9 Looks for the start of a message.
R $E2F9 HL Address to start looking from
R $E2F9 O:HL Address of the start of the message (#CHR$5B)
  $E2F9,$04 Return if this is the start of a message (#CHR$5B).
  $E2FD,$03 Move on to the next byte, and jump to #R$E2F9.

c $E300 Show Message
@ $E300 label=Show_Message
D $E300 Prints the text in the display buffer over and over again, with letters
. which shake about. They start off blue and very thick, and get thinner as the
. colour gets brighter.
  $E300,$04 Start counting the passes (#R$DDA2).
  $E304,$06 Use the font for messages (#R$E42A(#N$E42B)) for the text (#R$72F9).
N $E30A Start another pass.
@ $E30A label=Show_Message_Pass
  $E30A,$03 Point #REGhl at the first line (#N$58C0 (attribute buffer)).
  $E30D,$04 Point #REGix at the text (#R$63A0).
  $E311,$07 Jump to #R$E31C if there haven't been #N$96 passes yet (#R$DDA2).
  $E318,$03 Call #R$EA3C to clear the display buffers, as they have been used
. for the text.
  $E31B,$01 Return.
N $E31C The colour changes every #N$08 passes.
@ $E31C label=Show_Message_PickColour
  $E31C,$04 Count this pass.
  $E320,$06 Divide the number of passes by #N$08.
  $E326,$03 Jump to #R$E32A if this isn't #N$00.
  $E329,$01 Use #INK$01.
N $E32A It stops at white.
@ $E32A label=Show_Message_LimitColour
  $E32A,$04 Jump to #R$E330 if this is a colour.
  $E32E,$02 Use #INK$07.
N $E330 The brighter colours have thinner letters.
@ $E330 label=Show_Message_SetColour
  $E330,$04 Set the colour (#R$7307).
  $E334,$06 Set the thickness (#R$DDA0) to #N$07 less the colour.
N $E33A Print a line at a time.
@ $E33A label=Show_Message_Line
  $E33A,$03 Call #R$E34A to print a line.
  $E33D,$07 Jump to #R$E30A if that was the end of the message (#R$DDA1 is
. #CHR$5D).
  $E344,$04 Move down #N$03 rows.
  $E348,$02 Jump to #R$E33A to print the next line.

c $E34A Print Message Line
@ $E34A label=Print_MessageLine
D $E34A Prints one line of a message, in the middle of the row.
R $E34A HL Attribute buffer address of the start of the row
R $E34A IX Address of the text
R $E34A O:IX Address of the next line
  $E34A,$03 Stash the address of the row and the address of the text on the
. stack.
  $E34D,$02 Start counting the characters.
N $E34F Find the end of the line.
@ $E34F label=Print_MessageLine_Count
  $E34F,$01 Count this character.
  $E350,$07 Jump to #R$E363 if this is the end of the line (#CHR$24).
  $E357,$04 Jump to #R$E363 if it's a new line (#CHR$2B).
  $E35B,$04 Jump to #R$E363 if it's the end of the message (#CHR$5D).
  $E35F,$04 Move on to the next character, and jump to #R$E34F.
N $E363 Now it's known how long the line is.
@ $E363 label=Print_MessageLine_Centre
  $E363,$02 Restore the address of the text from the stack.
  $E365,$03 Store how the line ended at #R$DDA1.
  $E368,$05 The space on the left is half of what's left over from #N$20
. columns.
  $E36D,$04 Add this to the address of the row.
  $E371,$03 Call #R$E376 to print the text.
  $E374,$01 Restore the address of the row from the stack.
  $E375,$01 Return.

c $E376 Print Message Text
@ $E376 label=Print_MessageText
D $E376 Prints characters which are two rows high, until the end of the line.
R $E376 HL Attribute buffer address to print at
R $E376 IX Address of the text
R $E376 O:IX Address of the next line
  $E376,$05 Fetch a character, and move on to the next one.
  $E37B,$03 Return if this is the end of the line (#CHR$24).
  $E37E,$03 Return if it's a new line (#CHR$2B).
  $E381,$03 Return if it's the end of the message (#CHR$5D).
  $E384,$01 Stash the position on the stack.
N $E385 The font starts at "0". Each character uses two entries, for its top
. half and its bottom half. The punctuation comes after "9".
  $E385,$04 Jump to #R$E39F if it's a full stop.
  $E389,$04 Jump to #R$E3A3 if it's a comma.
  $E38D,$04 Jump to #R$E3A7 if it's an exclamation mark.
  $E391,$04 Jump to #R$E3AB if it's an apostrophe.
  $E395,$04 Jump to #R$E3AD if it's a space, as #N$20 is already a blank entry.
  $E399,$04 Work out the entry for any other character.
  $E39D,$02 Jump to #R$E3AD.
N $E39F Print a full stop.
@ $E39F label=Print_MessageText_FullStop
  $E39F,$02 Use entry #N$14.
  $E3A1,$02 Jump to #R$E3AD.
N $E3A3 Print a comma.
@ $E3A3 label=Print_MessageText_Comma
  $E3A3,$02 Use entry #N$16.
  $E3A5,$02 Jump to #R$E3AD.
N $E3A7 Print an exclamation mark.
@ $E3A7 label=Print_MessageText_ExclamationMark
  $E3A7,$02 Use entry #N$1A.
  $E3A9,$02 Jump to #R$E3AD.
N $E3AB Print an apostrophe.
@ $E3AB label=Print_MessageText_Apostrophe
  $E3AB,$02 Use entry #N$18.
N $E3AD About half of the letters are moved by one pixel on each pass, which
. makes them shake.
@ $E3AD label=Print_MessageText_Print
  $E3AD,$03 Copy the entry to #REGde.
  $E3B0,$08 Call #R$EAE5 to pick which way to move it (#R$DD9F).
  $E3B8,$03 Call #R$E3C7 to print the top half.
  $E3BB,$04 Move down a row.
  $E3BF,$04 Call #R$E3C7 to print the bottom half.
  $E3C3,$01 Restore the position from the stack.
  $E3C4,$01 Move right one column.
  $E3C5,$02 Jump to #R$E376 to print the next character.

c $E3C7 Print Half Character
@ $E3C7 label=Print_HalfCharacter
D $E3C7 Prints the top or bottom half of a big letter.
R $E3C7 DE Entry in the font
R $E3C7 HL Attribute buffer address to print at
  $E3C7,$03 Stash #REGde, #REGhl and #REGbc on the stack.
M $E3CA,$06 Write the colour (#R$7307) to the attribute buffer, with BRIGHT on.
  $E3CA,$03 Fetch the colour.
  $E3CD,$02,b$01 Set BRIGHT on.
  $E3CF,$01 Write it to the attribute buffer.
M $E3D0,$07 Change the high byte of the attribute buffer address into the one
. for the same place in the screen buffer.
  $E3D0,$04 Multiply the high byte by #N$08.
  $E3D4,$02,b$01 Keep only the bits which are needed.
  $E3D6,$01 Write it back.
  $E3D7,$01 Stash the screen buffer address on the stack.
  $E3D8,$09 Point #REGhl at the entry in the font (#R$72F9).
  $E3E1,$01 Restore the screen buffer address from the stack.
N $E3E2 To move it up or down, start from a different pixel row in the font.
  $E3E2,$07 Jump to #R$E3EC unless it moves up (#R$DD9F is #N$02).
  $E3E9,$01 Start one pixel row lower in the font.
  $E3EA,$02 Jump to #R$E3F1.
N $E3EC It could be moving down instead.
@ $E3EC label=Print_HalfCharacter_TestDown
  $E3EC,$04 Jump to #R$E3F1 unless it moves down (#N$03).
  $E3F0,$01 Start one pixel row higher in the font.
N $E3F1 Copy the character to the screen.
@ $E3F1 label=Print_HalfCharacter_Start
  $E3F1,$02 There are #N$08 pixel rows.
N $E3F3 Copy each pixel row in turn.
@ $E3F3 label=Print_HalfCharacter_Row
  $E3F3,$01 Stash the row counter on the stack.
  $E3F4,$06 Jump to #R$E3FD if it has to be made thicker (#R$DDA0).
  $E3FA,$01 Fetch the pixel row.
  $E3FB,$02 Jump to #R$E40E.
N $E3FD Make the row thicker, by merging in copies of it which are moved further
. and further to the left and right.
@ $E3FD label=Print_HalfCharacter_Thicken
  $E3FD,$01 Use the thickness as a counter.
  $E3FE,$01 Stash the font address on the stack.
  $E3FF,$03 Fetch the pixel row, and make two copies of it.
N $E402 Each pass makes the character one pixel thicker.
@ $E402 label=Print_HalfCharacter_ThickenLoop
  $E402,$03 Move the first copy left one pixel, and merge it in.
  $E405,$03 Jump to #R$E40D if that is thick enough.
  $E408,$03 Move the second copy right one pixel, and merge it in.
  $E40B,$02 Jump to #R$E402 until it's thick enough.
N $E40D The pixel row is thick enough now.
@ $E40D label=Print_HalfCharacter_ThickenDone
  $E40D,$01 Restore the font address from the stack.
N $E40E Now move it left or right.
@ $E40E label=Print_HalfCharacter_Move
  $E40E,$01 Keep the pixel row in #REGc.
  $E40F,$06 Jump to #R$E419 unless it moves left (#R$DD9F is #N$00).
  $E415,$02 Move it left one pixel.
  $E417,$02 Jump to #R$E41F.
N $E419 It could be moving right instead.
@ $E419 label=Print_HalfCharacter_TestRight
  $E419,$04 Jump to #R$E41F unless it moves right (#N$01).
  $E41D,$02 Move it right one pixel.
N $E41F The pixel row is ready.
@ $E41F label=Print_HalfCharacter_WriteRow
  $E41F,$02 Write it to the screen buffer.
  $E421,$02 Move on to the next row.
  $E423,$01 Restore the row counter from the stack.
  $E424,$02 Jump to #R$E3F3 until all the rows are done.
  $E426,$03 Restore #REGbc, #REGhl and #REGde from the stack.
  $E429,$01 Return.

b $E42A Font
@ $E42A label=Font
D $E42A The font for messages (#R$E300). Each character is two rows high, with
. #N$08 bytes for the top half followed by #N$08 bytes for the bottom half. It
. starts at "0", and the punctuation comes after "9" (#R$E385).
  $E42A,$10 Character #N((#PC-$E42A)/$10)
. (#MAP((#PC-$E42A)/$10)(#CHR($30+(#PC-$E42A)/$10),$0A:#CHR$2E,$0B:#CHR($2C),
. $0C:#CHR$27,$0D:#CHR$21,$10:#CHR$20)):
. #UDGTABLE { #UDGARRAY$01,attr=$07,scale=$04,step=$01((#PC)-(#PC+$08)-$08)(
. message-font-#N((#PC-$E42A)/$10)) } UDGTABLE#
L $E42A,$10,$2B
  $E6DA,$01 The last pixel row, as the font is used from one byte further on
. (#R$E304).

c $E6DB Draw Entities
@ $E6DB label=Draw_Entities
D $E6DB Draws everything the camera can see into the display buffer. It starts
. with those at the back (depth #N$00) and works towards the front (depth
. #N($05)), so that the closer ones cover them.
E $E6DB View the equivalent code in;
. #LIST
. { #FLUNKY$9836 }
. LIST#
  $E6DB,$02 Start at the back.
N $E6DD Draw everything at this depth.
@ $E6DD label=Draw_Entities_Depth
  $E6DD,$07 Point #REGix at the first entity (#R$8B69). Each one is
. #N($000E,$04,$04) bytes long.
N $E6E4 Skip this entity if it can't be seen.
@ $E6E4 label=Draw_Entities_Loop
  $E6E4,$07 Jump to #R$E716 if this is the end of the entities (#N$FF).
  $E6EB,$03 Jump to #R$E712 if it's an empty slot.
  $E6EE,$04 Jump to #R$E712 if it's hidden (bit #N$07 of its type).
  $E6F2,$06 Jump to #R$E712 if it's at a different depth.
  $E6F8,$09 Jump to #R$E712 if its left edge is past the right of the camera
. (#R$72FC).
  $E701,$06 Jump to #R$E712 if its right edge is before the left of the camera
. (#R$72FB).
  $E707,$04 Stash #REGde, the depth and the entity's address on the stack.
  $E70B,$03 Call #R$E71D to draw it.
  $E70E,$04 Restore the entity's address, the depth and #REGde from the stack.
N $E712 This entity is finished, whether or not it was drawn.
@ $E712 label=Draw_Entities_Next
  $E712,$04 Move on to the next one, and jump to #R$E6E4.
N $E716 Everything at this depth has been drawn.
@ $E716 label=Draw_Entities_NextDepth
  $E716,$02 The front is depth #N$05.
  $E718,$03 Move forward one, and return if that was the front.
  $E71B,$02 Jump to #R$E6DD.

c $E71D Draw Entity
@ $E71D label=Draw_Entity
D $E71D Draws one entity into the display buffer.
R $E71D IX Address of entity state data
E $E71D View the equivalent code in;
. #LIST
. { #FLUNKY$9878 }
. LIST#
  $E71D,$06 Fetch the address of its layout.
  $E723,$06 Work out the row, as the top of the screen is at #N$14.
  $E729,$0A Work out the column, by taking the left of the camera (#R$72FB) from
. the entity's left edge.
  $E733,$03 Store this as the base position (#R$72F7).
  $E736,$03 Copy the layout address to #REGix (using the stack).
  $E739,$02 Jump to #R$E73F to draw the layout.

c $E73B Skip Layout Bytes
@ $E73B label=Skip_LayoutBytes
D $E73B Moves past two bytes of a layout, and carries on drawing it. #R$E73D
. moves past one.
E $E73B Continue on to #R$E73F.
E $E73B View the equivalent code in;
. #LIST
. { #FLUNKY$989A }
. LIST#
  $E73B,$02 Move past one byte.
N $E73D This entry point moves past a single byte.
@ $E73D label=Skip_LayoutBytes_One
  $E73D,$02 Move past one byte.

c $E73F Process Layout
@ $E73F label=Process_Layout
D $E73F Works through the layout for an entity. Each entry is either an
. instruction, or a tile with its colours and the way to the next one.
R $E73F H Column
R $E73F IX Address of the layout
R $E73F L Row
E $E73F View the equivalent code in;
. #LIST
. { #FLUNKY$989A }
. LIST#
  $E73F,$08 Jump to #R$E7BB if this is an instruction (#N$EE or higher).
N $E747 Only draw the tile if it's on the screen.
  $E747,$06 Jump to #R$E7B1 if the column is off the screen (#N$20 or higher).
  $E74D,$06 Jump to #R$E7B1 if the row is off the screen (#N$14 or higher).
  $E753,$01 Stash the position on the stack.
  $E754,$04 Multiply the column by three, as each cell in the buffer has three
. bytes.
  $E758,$0D Find the row in the table at #R$E967.
  $E765,$06 Point #REGde at the cell in the current display buffer (#R$72F5).
  $E76B,$05 Write the current graphic set (#R$7306) to the cell.
  $E770,$05 Write the tile to the cell.
  $E775,$06 Jump to #R$E780 if there's a current attribute (#R$7308).
  $E77B,$05 Fetch the tile's own attribute from the layout.
N $E780 Black PAPER lets whatever is behind the tile show through, unless the
. layout asks for black.
@ $E780 label=Process_Layout_Attribute
  $E780,$01 Keep the attribute in #REGl.
  $E781,$02,b$01 Keep only bits 6-7.
  $E783,$02 Store these in #REGb, and fetch the attribute again.
  $E785,$02,b$01 Keep only the INK and PAPER.
  $E787,$01 Store these in #REGc.
  $E788,$02,b$01 Keep only the PAPER.
  $E78A,$02 Jump to #R$E79C if it has its own PAPER.
  $E78C,$06 Jump to #R$E79C if it has to stay black (bit #N$07 of the movement).
  $E792,$05 Jump to #R$E79A if the tile which is already there isn't solid INK
. (bit #N$06 of its attribute).
  $E797,$03 Use its INK instead of its PAPER.
N $E79A Use the PAPER of the tile which is already there.
@ $E79A label=Process_Layout_Paper
  $E79A,$02,b$01 Keep only the PAPER.
N $E79C The attribute is ready.
@ $E79C label=Process_Layout_WriteAttribute
  $E79C,$02 Put the three parts of the attribute together.
  $E79E,$01 Write it to the cell.
  $E79F,$01 Restore the position from the stack.
N $E7A0 The last byte holds the movement to the next tile. A movement of #N$20
. or less also goes down to the next row.
@ $E7A0 label=Process_Layout_Move
  $E7A0,$03 Fetch the movement.
  $E7A3,$02,b$01 Ignore bit 7, which was for the PAPER.
  $E7A5,$02 Work out how many columns to move.
  $E7A7,$04 Jump to #R$E7AC if the next tile is on the same row.
N $E7AB The next tile is on the row below.
@ $E7AB label=Process_Layout_MoveDown
  $E7AB,$01 Move down a row.
N $E7AC Move left or right.
@ $E7AC label=Process_Layout_MoveColumn
  $E7AC,$02 Add the movement to the column.
  $E7AE,$03 Jump to #R$E73B to carry on with the next entry.
N $E7B1 This tile isn't drawn, but its movement still counts.
@ $E7B1 label=Process_Layout_SkipTile
  $E7B1,$06 Jump to #R$E7A0 if there's a current attribute (#R$7308).
  $E7B7,$02 Move past the tile's own attribute.
  $E7B9,$02 Jump to #R$E7A0.

c $E7BB Jump Graphic Layout Routine
@ $E7BB label=Jump_GraphicLayoutRoutine
D $E7BB Runs an instruction from a layout, using the table at #R$E7D5.
R $E7BB A Layout instruction
R $E7BB IX Address of the instruction
E $E7BB View the equivalent code in;
. #LIST
. { #FLUNKY$9945 }
. LIST#
  $E7BB,$02 Move on to the first parameter.
  $E7BD,$02 Instructions are numbered from #N$EE.
  $E7BF,$04 Double the number, as each address uses two bytes.
  $E7C3,$01 Stash the position on the stack.
  $E7C4,$04 Point #REGhl at the instruction's entry in the table at #R$E7D5.
  $E7C8,$09 Copy the address of the routine into the jump at #R$E7D2.
  $E7D1,$01 Restore the position from the stack.
N $E7D2 The address here is changed every time by the code above.
@ $E7D2 label=Jump_GraphicLayoutRoutine_Jump
  $E7D2,$03 Jump to the routine for this instruction.

w $E7D5 Table: Graphic Layout Routines
@ $E7D5 label=Table_GraphicLayoutRoutines
D $E7D5 One word per graphic layout opcode from #N$EE to #N$FF.
. #TABLE(default,centre,centre)
. { =h Opcode | =h Handler }
. #FOR$00,$11(n,{ #N($EE+n) |
. #LET(addr=$E7D5+n*$02)#R(#PEEK({addr})+#PEEK({addr}+$01)*$0100) })
. TABLE#
E $E7D5 View the equivalent data in;
. #LIST
. { #FLUNKY$995F }
. LIST#
  $E7D5,$02 Address of the handler for graphic-layout opcode
. #N(#EVAL($EE+(#PC-$E7D5)/$02)).
L $E7D5,$02,$12

c $E7F9 Graphic Layout Routine: (#N$EE) Start Loop
@ $E7F9 label=Layout_StartLoop
D $E7F9 Repeats part of the layout, up to instruction #N$EF. The next byte is
. the number of times.
E $E7F9 View the equivalent code in;
. #LIST
. { #FLUNKY$9BA5 }
. { #FLUNKY$9BC9 }
. LIST#
  $E7F9,$06 Set the loop counter (#R$7302).
  $E7FF,$06 Store the address of the start of the loop at #R$72FF.
  $E805,$03 Jump to #R$E73F to carry on with the layout.

c $E808 Graphic Layout Routine: (#N$EF) End Loop
@ $E808 label=Layout_EndLoop
D $E808 Goes back to the start of the loop, until it has been repeated enough
. times.
E $E808 View the equivalent code in;
. #LIST
. { #FLUNKY$9BB6 }
. { #FLUNKY$9BDA }
. LIST#
  $E808,$07 Take one off the loop counter (#R$7302).
  $E80F,$03 Jump to #R$E73F to carry on with the layout if the loop is finished.
  $E812,$07 Go back to the start of the loop (#R$72FF), and jump to #R$E73F.

c $E819 Graphic Layout Routine: (#N$F1) Skip Random Entries
@ $E819 label=Layout_SkipRandomEntries
D $E819 Carries on from a random place in the list which follows. The next byte
. is the number of entries in the list, which are three bytes long.
E $E819 View the equivalent code in;
. #LIST
. { #FLUNKY$9A5A }
. LIST#
  $E819,$05 Fetch the number of entries, and move on to the first one.
  $E81E,$03 Call #R$EAE5 to pick how many to skip.
  $E821,$08 Move past them.
  $E829,$03 Jump to #R$E73F to carry on with the layout.

c $E82C Graphic Layout Routine: (#N$F0) Set Sound
@ $E82C label=Layout_SetSound
D $E82C Plays the sound in the next byte.
E $E82C View the equivalent code in;
. #LIST
. { #FLUNKY$9A6A }
. LIST#
  $E82C,$06 Call #R$F8F9 to choose the sound.
  $E832,$03 Jump to #R$E73D to carry on with the layout.

c $E835 Graphic Layout Routine: (#N$F2) Set Current Attribute
@ $E835 label=Layout_SetCurrentAttribute
D $E835 Uses the attribute in the next byte for every tile from here on. If it's
. #N($00), each tile has its own attribute.
E $E835 View the equivalent code in;
. #LIST
. { #FLUNKY$9A75 }
. LIST#
  $E835,$06 Set the current attribute (#R$7308).
  $E83B,$03 Jump to #R$E73D to carry on with the layout.

c $E83E Graphic Layout Routine: (#N$F4) Set Graphic Set
@ $E83E label=Layout_SetGraphicSet
D $E83E Uses the graphic set in the next byte from here on. The sets are in the
. table at #R$730B.
E $E83E View the equivalent code in;
. #LIST
. { #FLUNKY$9A80 }
. LIST#
  $E83E,$06 Set the current graphic set (#R$7306).
  $E844,$03 Jump to #R$E73D to carry on with the layout.

c $E847 Graphic Layout Routine: (#N$F5) Set Random Tile
@ $E847 label=Layout_SetRandomTile
D $E847 Picks a tile at random from the list which follows, and writes it over
. the tile in the next entry of the layout. The next byte is the length of the
. list.
E $E847 View the equivalent code in;
. #LIST
. { #FLUNKY$9A8B }
. LIST#
  $E847,$02 Stash the layout address on the stack.
  $E849,$09 Call #R$EAE5 to pick a position in the list.
  $E852,$06 Fetch the tile at that position.
  $E858,$02 Restore the layout address from the stack.
  $E85A,$06 Move past the list to the next entry.
  $E860,$03 Write the tile over the one there.
  $E863,$03 Jump to #R$E73F to carry on with the layout.

c $E866 Graphic Layout Routine: (#N$FF) End Layout
@ $E866 label=Layout_EndLayout
D $E866 This is the end of the layout. If it was used by another layout
. (#R$E88B), that one carries on.
E $E866 View the equivalent code in;
. #LIST
. { #FLUNKY$9AF0 }
. LIST#
  $E866,$04 There is no current attribute now (#R$7308).
  $E86A,$03 Go back to the base position (#R$72F7).
  $E86D,$01 Return.

c $E86E Graphic Layout Routine: (#N$FA) Move Position
@ $E86E label=Layout_MovePosition
D $E86E Adds the next byte to the row, and the one after it to the column.
E $E86E View the equivalent code in;
. #LIST
. { #FLUNKY$9AF9 }
. LIST#
  $E86E,$05 Move down or up.
  $E873,$05 Move right or left.
  $E878,$03 Jump to #R$E73B to carry on with the layout.

c $E87B Graphic Layout Routine: (#N$FE) Move Base Position
@ $E87B label=Layout_MoveBasePosition
D $E87B Adds the next byte to the row, and the one after it to the column. This
. also becomes the base position.
E $E87B View the equivalent code in;
. #LIST
. { #FLUNKY$9B08 }
. LIST#
  $E87B,$05 Move down or up.
  $E880,$05 Move right or left.
  $E885,$03 Set the base position (#R$72F7).
  $E888,$03 Jump to #R$E73B to carry on with the layout.

c $E88B Graphic Layout Routine: (#N$FB) Call Layout
@ $E88B label=Layout_CallLayout
D $E88B Draws the layout at the address in the next word, and then carries on
. with this one.
E $E88B View the equivalent code in;
. #LIST
. { #FLUNKY$9B1A }
. LIST#
  $E88B,$06 Fetch the address of the other layout.
  $E891,$02 Stash the address of this layout on the stack.
  $E893,$03 Copy the address of the other layout to #REGix (using the stack).
  $E896,$03 Call #R$E73F to draw it.
  $E899,$02 Restore the address of this layout from the stack.
  $E89B,$03 Jump to #R$E73B to carry on with it.

c $E89E Graphic Layout Routine: (#N$F8) Jump To Layout
@ $E89E label=Layout_JumpToLayout
D $E89E Carries on from the address in the next word.
E $E89E View the equivalent code in;
. #LIST
. { #FLUNKY$9B2F }
. LIST#
  $E89E,$09 Point #REGix at this address.
  $E8A7,$03 Jump to #R$E73F to carry on from there.

c $E8AA Graphic Layout Routine: (#N$F9) Jump To Random Layout After Delay
@ $E8AA label=Layout_JumpToRandomLayoutAfterDelay
D $E8AA Draws one layout from a list for a while, and then picks another one at
. random. The next two bytes are the length of the list and the current choice.
. Each entry has a timer, the longest time for it, and the address of its
. layout.
E $E8AA View the equivalent code in;
. #LIST
. { #FLUNKY$9B3D }
. LIST#
  $E8AA,$02 Stash the layout address on the stack.
  $E8AC,$0C Point #REGix at the current choice.
  $E8B8,$05 Take one off its timer. If there is any time left, jump to #R$E8DB.
  $E8BD,$02 Restore the layout address from the stack.
  $E8BF,$09 Call #R$EAE5 to pick the new choice.
  $E8C8,$07 Point #REGix at this entry.
  $E8CF,$0A Call #R$EAE5 to set its timer, from #N$01 to the longest time for
. it.
  $E8D9,$02 Jump to #R$E8DC.
N $E8DB Keep the same layout.
@ $E8DB label=Layout_JumpToRandomLayoutAfterDelay_Same
  $E8DB,$01 Discard the layout address from the stack.
N $E8DC Carry on with the layout for this entry.
@ $E8DC label=Layout_JumpToRandomLayoutAfterDelay_Jump
  $E8DC,$09 Point #REGix at its layout.
  $E8E5,$03 Jump to #R$E73F to carry on from there.

c $E8E8 Graphic Layout Routine: (#N$F3) Jump To Next Layout
@ $E8E8 label=Layout_JumpToNextLayout
D $E8E8 Carries on from the next address in a list, going back to the first one
. at the end. The next two bytes are the current choice and the length of the
. list.
E $E8E8 View the equivalent code in;
. #LIST
. { #FLUNKY$9B7D }
. LIST#
  $E8E8,$04 Move on to the next choice.
  $E8EC,$05 Jump to #R$E8F2 if this isn't past the end of the list.
  $E8F1,$01 Go back to the first one.
N $E8F2 Use this choice.
@ $E8F2 label=Layout_JumpToNextLayout_Jump
  $E8F2,$03 Store the choice.
  $E8F5,$08 Point #REGix at its entry in the list.
  $E8FD,$09 Point #REGix at the address there.
  $E906,$03 Jump to #R$E73F to carry on from there.

c $E909 Graphic Layout Routine: (#N$F7) Change Tile After Delay
@ $E909 label=Layout_ChangeTileAfterDelay
D $E909 As #R$E847, but the tile only changes after a delay. The next three
. bytes are a counter, how high it goes, and the length of the list.
E $E909 View the equivalent code in;
. #LIST
. { #FLUNKY$9AA9 }
. LIST#
  $E909,$02 Clear the high byte of #REGbc.
  $E90B,$0A Add one to the counter, and compare it with how high it goes.
  $E915,$07 Move on to the length of the list, and fetch it.
  $E91C,$02 Jump to #R$E925 if it's time to change the tile.
  $E91E,$04 Move past the list to the next entry.
  $E922,$03 Jump to #R$E73F to carry on with the layout.
N $E925 Pick another tile.
@ $E925 label=Layout_ChangeTileAfterDelay_Pick
  $E925,$04 Reset the counter.
  $E929,$02 Stash the layout address on the stack.
  $E92B,$05 Call #R$EAE5 to pick a position in the list.
  $E930,$05 Fetch the tile at that position.
  $E935,$02 Restore the layout address from the stack.
  $E937,$06 Move past the list to the next entry.
  $E93D,$03 Write the tile over the one there.
  $E940,$03 Jump to #R$E73F to carry on with the layout.

c $E943 Graphic Layout Routine: (#N$F6) Jump To Random Layout
@ $E943 label=Layout_JumpToRandomLayout
D $E943 Carries on from an address picked at random from a list. The next byte
. is the length of the list.
E $E943 View the equivalent code in;
. #LIST
. { #FLUNKY$9B8F }
. LIST#
  $E943,$05 Fetch the length of the list, and move on to the first address.
  $E948,$03 Call #R$EAE5 to pick one.
N $E94B #R$E957 also comes here, with a choice which has already been made.
@ $E94B label=Layout_JumpToChosenLayout
  $E94B,$06 Point #REGix at this address.
  $E951,$03 Jump to #R$E89E to carry on from there.

c $E954 Graphic Layout Routine: (#N$FD) Jump By Width Of Held Entity
@ $E954 label=Layout_JumpByWidthOfHeldEntity
D $E954 Carries on from an address in a list, chosen by the width of the last
. entity which Berk picked up.
E $E954 View the equivalent code in;
. #LIST
. { #FLUNKY$9BA0 }
. LIST#
  $E954,$05 Fetch the width (#R$72ED), and jump to #R$E94B.

c $E959 Graphic Layout Routine: (#N$FC) Jump If Berk Carrying
@ $E959 label=Layout_JumpIfBerkCarrying
D $E959 Carries on from the address in the next word if Berk is carrying
. something. #R$94C1 uses this to keep his arm still.
E $E959 View the equivalent code in;
. #LIST
. { #FLUNKY$9A4A }
. LIST#
N $E959 This tests bit #N$04 of the wrong byte (#R$909B(#N$909D)), as the one
. for carrying is in the byte after it. Only #R$B952 sets bit #N$04 here, and
. that is for an entity which Berk is pushing, so this never makes the jump.
  $E959,$0B Jump to #R$E89E if Berk is carrying something.
  $E964,$03 Jump to #R$E73B to move past the address, and carry on with the
. layout.

w $E967 Table: Display Buffer Rows
@ $E967 label=Table_DisplayBufferRows
D $E967 Offset of each row in a display buffer, where a row uses #N$60 bytes.
E $E967 View the equivalent data in;
. #LIST
. { #FLUNKY$9475 }
. LIST#
  $E967,$2A,$02

c $E991 Draw Display Buffer
@ $E991 label=Draw_DisplayBuffer
D $E991 Copies the current display buffer to the screen. Each cell has three
. bytes, for the graphic set, the tile and the attribute. Cells which are the
. same as they were last time are skipped, by comparing them with the other
. buffer.
E $E991 View the equivalent code in;
. #LIST
. { #FLUNKY$94A5 }
. LIST#
  $E991,$04 Point #REGix at #N$5800 (attribute buffer).
  $E995,$06 Point #REGhl at the first buffer (#R$63A0), and #REGde at the second
. one (#R$6B20).
  $E99B,$06 Jump to #R$E9A2 if the first buffer is the current one (#R$72EA).
  $E9A1,$01 Swap them over.
N $E9A2 From here, #REGhl is the current buffer and #REGiy is the previous one.
@ $E9A2 label=Draw_DisplayBuffer_Start
  $E9A2,$03 Copy the address of the previous buffer to #REGiy (using the stack).
  $E9A5,$02 There are #N$14 rows.
N $E9A7 Draw each row in turn.
@ $E9A7 label=Draw_DisplayBuffer_Row
  $E9A7,$01 Stash the row counter on the stack.
  $E9A8,$02 There are #N$20 columns.
N $E9AA Compare the cell with the one which was drawn last time.
@ $E9AA label=Draw_DisplayBuffer_Cell
  $E9AA,$01 Stash the column counter on the stack.
  $E9AB,$02 Fetch the graphic set, and move on to the tile.
  $E9AD,$04 Jump to #R$E9E6 if the cell is empty.
  $E9B1,$01 Store the graphic set in #REGc.
  $E9B2,$02 Start counting the bytes which haven't changed.
  $E9B4,$05 Jump to #R$E9BA if the graphic set isn't the same.
  $E9B9,$01 Count it.
N $E9BA The tile comes next.
@ $E9BA label=Draw_DisplayBuffer_Tile
  $E9BA,$04 Fetch the tile. If it's #N($00), jump to #R$E9E6.
  $E9BE,$01 Store the tile in #REGb.
  $E9BF,$05 Jump to #R$E9C5 if the tile isn't the same.
  $E9C4,$01 Count it.
N $E9C5 The attribute comes last.
@ $E9C5 label=Draw_DisplayBuffer_Attribute
  $E9C5,$02 Fetch the attribute.
  $E9C7,$05 Jump to #R$E9D0 if the attribute isn't the same.
  $E9CC,$04 Jump to #R$E9D5 if the other two were the same as well.
N $E9D0 Something has changed, so draw the cell again.
@ $E9D0 label=Draw_DisplayBuffer_DrawTile
  $E9D0,$01 Stash the buffer address on the stack.
  $E9D1,$03 Call #R$E9EF to draw the tile.
  $E9D4,$01 Restore the buffer address from the stack.
N $E9D5 This cell is finished, whether it was drawn or left alone.
@ $E9D5 label=Draw_DisplayBuffer_Next
  $E9D5,$08 Move on to the next cell on the screen and in both buffers.
  $E9DD,$03 Restore the column counter from the stack, and jump to #R$E9AA until
. the row is finished.
  $E9E0,$05 Restore the row counter from the stack, and jump to #R$E9A7 until
. all the rows are done.
  $E9E5,$01 Return.
N $E9E6 An empty cell only needs its attribute.
@ $E9E6 label=Draw_DisplayBuffer_Empty
  $E9E6,$07 Write its attribute to the attribute buffer, with BRIGHT on.
  $E9ED,$02 Jump to #R$E9D5.

c $E9EF Draw Tile
@ $E9EF label=Draw_Tile
D $E9EF Draws one tile on the screen. Bit #N$07 of the attribute is set if the
. tile has to be mirrored.
R $E9EF A Attribute
R $E9EF B Tile
R $E9EF C Graphic set
R $E9EF IX Attribute buffer address of the cell
E $E9EF View the equivalent code in;
. #LIST
. { #FLUNKY$950C }
. LIST#
  $E9EF,$05 Write the attribute to the attribute buffer, with BRIGHT on.
  $E9F4,$04 Copy the tile to #REGhl.
  $E9F8,$03 Double the graphic set, as each address uses two bytes.
  $E9FB,$01 Stash the tile on the stack.
  $E9FC,$07 Fetch the address of the graphic set from the table at #R$730B.
  $EA03,$01 Restore the tile from the stack.
  $EA04,$05 Point #REGde at the tile in the graphic set. Each one is #N$08 bytes
. long.
  $EA09,$03 Copy the attribute buffer address to #REGhl (using the stack).
M $EA0C,$07 Change its high byte into the one for the same place in the screen
. buffer.
  $EA0C,$04 Multiply the high byte by #N$08.
  $EA10,$02,b$01 Keep only the bits which are needed.
  $EA12,$01 Write it back.
  $EA13,$01 Swap the addresses, so that #REGde is the screen and #REGhl is the
. tile.
  $EA14,$06 Jump to #R$EA23 if the tile has to be mirrored.
  $EA1A,$02 There are #N$08 pixel rows in a tile.
N $EA1C Copy the tile as it is.
@ $EA1C label=Draw_Tile_Loop
  $EA1C,$02 Copy a pixel row to the screen buffer.
  $EA1E,$02 Move on to the next row.
  $EA20,$02 Jump to #R$EA1C until all the rows are done.
  $EA22,$01 Return.
N $EA23 Bit #N$07 would make the cell flash, so it has to be removed.
@ $EA23 label=Draw_Tile_Mirrored
  $EA23,$04 Set FLASH off.
  $EA27,$02 There are #N$08 pixel rows in a tile.
N $EA29 Mirror each row of the tile.
@ $EA29 label=Draw_Tile_Mirrored_Loop
  $EA29,$01 Stash the row counter on the stack.
  $EA2A,$01 Fetch a pixel row.
  $EA2B,$01 Stash the tile address on the stack.
  $EA2C,$08 Fetch the mirror image of the row from the table at #R$7319.
  $EA34,$01 Restore the tile address from the stack.
  $EA35,$01 Write the row to the screen buffer.
  $EA36,$02 Move on to the next row.
  $EA38,$01 Restore the row counter from the stack.
  $EA39,$02 Jump to #R$EA29 until all the rows are done.
  $EA3B,$01 Return.

c $EA3C Clear Display Buffers
@ $EA3C label=Clear_DisplayBuffers
D $EA3C Clears both of the display buffers.
E $EA3C View the equivalent code in;
. #LIST
. { #FLUNKY$9366 }
. LIST#
N $EA3C This clears one byte more than it needs to, which is the first byte of
. #R$72A0. That routine isn't used again once the game has started.
  $EA3C,$08 Clear #N$0F01 bytes from #R$63A0 onwards, and jump to #R$EA4A.

c $EA44 Clear Display Buffer
@ $EA44 label=Clear_DisplayBuffer
D $EA44 Clears the current display buffer, ready for the next frame.
E $EA44 View the equivalent code in;
. #LIST
. { #FLUNKY$9374 }
. LIST#
  $EA44,$06 Clear #N$0780 bytes from the start of the current buffer (#R$72F5).
N $EA4A #R$EA42 also comes here, to clear both buffers.
@ $EA4A label=Clear_DisplayBuffer_Clear
  $EA4A,$07 Write #N$00 to the first byte, and then copy it over the rest.
  $EA51,$01 Return.

c $EA52 Flash Screen
@ $EA52 label=Flash_Screen
D $EA52 Fills the play area with one colour, and makes a noise. The colour stays
. until the next frame is drawn.
R $EA52 A Attribute to fill it with
  $EA52,$01 Switch to the shadow registers.
  $EA53,$0C Fill the #N$14 rows from #N$5800 (attribute buffer) onwards.
  $EA5F,$03 Call #R$EA3C to clear the display buffers, so that everything gets
. drawn again.
N $EA62 #HTML(#AUDIO0(clear-attributes.wav)(#INCLUDE(ClearAttributes)))
  $EA62,$05 Call #R$F8F9 to choose sound #N($09), whatever else is waiting.
  $EA67,$03 Call #R$F9AF to play it.
  $EA6A,$01 Switch back to the normal registers.
  $EA6B,$01 Return.

g $EA6C Border Colour
@ $EA6C label=BorderColour
D $EA6C The last value which was sent to the border by #R$EA6D. #R$F9AF uses it
. to keep the border the same colour while it plays a sound.
B $EA6C,$01

c $EA6D Set Border
@ $EA6D label=Set_Border
D $EA6D Changes the colour of the border.
R $EA6D A Border colour
  $EA6D,$02 Set the border colour.
  $EA6F,$03 Store it at #R$EA6C.
  $EA72,$01 Return.

c $EA73 Fling Berk
@ $EA73 label=Fling_Berk
D $EA73 Flashes the screen, and throws Berk into a different room.
  $EA73,$05 Hold the camera still for #N$04 frames (#R$730A).
  $EA78,$05 Call #R$EA52 to flash the screen #COLOUR$7F.
  $EA7D,$01 Switch to the shadow registers.
  $EA7E,$02 Stash #REGix on the stack.
  $EA80,$04 Point #REGix at Berk (#R$909B).
N $EA84 Each room is #N$20 characters wide.
  $EA84,$03 Fetch Berk's left edge.
  $EA87,$02 It has to be halved #N$05 times.
N $EA89 Berk can't land in the room that he's already in.
@ $EA89 label=Fling_Berk_FindRoom
  $EA89,$05 Divide it by #N$20 to get his room, and keep this in #REGc.
N $EA8E There are #N$05 rooms he can land in.
@ $EA8E label=Fling_Berk_PickRoom
  $EA8E,$06 Call #R$EAE5 to pick a room, from #N$01 to #N$05.
  $EA94,$03 Jump to #R$EA8E to pick again if this is the room he's in already.
  $EA97,$01 Stash the room on the stack.
  $EA98,$02 The room has to be doubled #N$05 times.
N $EA9A Work out where the new room starts.
@ $EA9A label=Fling_Berk_RoomEdge
  $EA9A,$04 Multiply it by #N$20 to get the left edge of the room, and keep this
. in #REGb.
  $EA9E,$0B Call #R$EAE5 to pick Berk's left edge, from #N$02 to #N$15
. characters into the room.
  $EAA9,$05 His right edge is #N$05 characters further along.
N $EAAE Pick his depth, where #N$00 is the back and #N$05 is the front.
  $EAAE,$01 Restore the room from the stack.
  $EAAF,$04 Jump to #R$EAB9 to use depth #N$04 if this is the trap door's room
. (#N$03).
  $EAB3,$06 Call #R$EAE5 to pick a depth of #N($02), #N$03 or #N$04.
N $EAB9 The depth has been chosen.
@ $EAB9 label=Fling_Berk_SetDepth
  $EAB9,$04 Set his depth.
  $EABD,$05 His top edge is #N$1D characters more than his depth.
  $EAC2,$05 His bottom edge is #N$06 characters further down.
  $EAC7,$04 He isn't moving.
  $EACB,$04 Ignore the controls until his script has finished (bit #N$00 of
. flags byte 3).
  $EACF,$03 Use the script at #R$BBBD, which starts by moving what he's holding
. in front of him.
  $EAD2,$06 Jump to #R$EADA if he's carrying something (bit #N$04 of flags byte
. 3).
  $EAD8,$02 Skip that part of the script.
N $EADA Start the script.
@ $EADA label=Fling_Berk_SetScript
  $EADA,$04 Set Berk's script (#R$72B1).
  $EADE,$02 Restore #REGix from the stack.
  $EAE0,$01 Switch back to the normal registers.
  $EAE1,$01 Return.

g $EAE2 Random Number Seed
@ $EAE2 label=RandomNumberSeed
D $EAE2 The last random number from #R$EAE5, which the next one is made from.
W $EAE2,$02
N $EAE4 How many values #R$EAE5 has to choose from.
@ $EAE4 label=RandomNumberRange
B $EAE4,$01

c $EAE5 Get Random Number
@ $EAE5 label=Get_RandomNumber
D $EAE5 Picks a random number.
R $EAE5 A Number of possible values, where anything less than #N$02 counts as #N$02
R $EAE5 O:A Random number, from #N$00 up to one less than the number of values
E $EAE5 View the equivalent code in;
. #LIST
. { #FLUNKY$955A }
. LIST#
  $EAE5,$04 Jump to #R$EAEB if there are at least #N$02 possible values.
  $EAE9,$02 Use #N$02 instead.
N $EAEB Make the next random number from the last one.
@ $EAEB label=Get_RandomNumber_Start
  $EAEB,$03 Store the number of values at #R$EAE4.
  $EAEE,$03 Stash #REGhl, #REGde and #REGbc on the stack.
  $EAF1,$04 Fetch the last random number (#R$EAE2).
  $EAF5,$04 Set #REGa and #REGhl to #N$0100 times the number, plus #N$FD.
  $EAF9,$09 Subtract the number twice.
  $EB02,$05 Subtract the top byte of the result from the rest of it.
  $EB07,$02 Jump to #R$EB0A if the result isn't negative.
  $EB09,$01 Add one to correct it.
N $EB0A Scale the number to the range, by counting how often it overflows when
. it's added to itself.
@ $EB0A label=Get_RandomNumber_Save
  $EB0A,$03 Store the new random number (#R$EAE2).
  $EB0D,$02 Copy it to #REGde (using the stack).
  $EB0F,$05 Set a counter to one less than the number of values.
  $EB14,$01 Start from #N$00.
N $EB15 Multiply the random number by the number of values, by adding it up.
. The answer is how many times the total overflows.
@ $EB15 label=Get_RandomNumber_Loop
  $EB15,$03 Add the number to the total. If it doesn't overflow, jump to
. #R$EB19.
  $EB18,$01 Count the overflow.
N $EB19 Go on to the next addition.
@ $EB19 label=Get_RandomNumber_Next
  $EB19,$02 Jump to #R$EB15 until the counter reaches #N$00.
  $EB1B,$03 Restore #REGbc, #REGde and #REGhl from the stack.
  $EB1E,$01 Return.

g $EB1F Leading Zeros Flag
@ $EB1F label=LeadingZerosFlag
D $EB1F This is #N$00 until the first digit which isn't zero has been written,
. so that #R$EB41 uses spaces instead of zeros before it.
B $EB1F,$01

c $EB20 Convert Number To Digits
@ $EB20 label=Convert_NumberToDigits
D $EB20 Writes a number as four characters, with spaces instead of any zeros at
. the start.
R $EB20 HL Number to convert, up to #N$270F
R $EB20 IX Where to write the characters
E $EB20 View the equivalent code in;
. #LIST
. { #FLUNKY$92CE }
. LIST#
  $EB20,$03 Use spaces for leading zeros, and jump to #R$EB25.
N $EB23 Unused code. Nothing jumps here, and the jump above skips it.
  $EB23,$02 Print the leading zeros instead.
N $EB25 Write each digit in turn.
@ $EB25 label=Convert_NumberToDigits_Start
  $EB25,$03 Set the leading zeros flag (#R$EB1F).
  $EB28,$06 Call #R$EB41 to write the thousands.
  $EB2E,$06 Call #R$EB41 to write the hundreds.
  $EB34,$06 Call #R$EB41 to write the tens.
  $EB3A,$04 Set the leading zeros flag, as the last digit is always written.
  $EB3E,$03 Jump to #R$EB4B to write the units.

c $EB41 Convert Digit
@ $EB41 label=Convert_Digit
D $EB41 Writes one digit of a number.
R $EB41 DE What the digit is worth
R $EB41 HL Number to convert
R $EB41 IX Where to write the character
R $EB41 O:HL What is left of the number
R $EB41 O:IX Where the next character goes
E $EB41 View the equivalent code in;
. #LIST
. { #FLUNKY$92CE }
. LIST#
  $EB41,$01 Clear the carry flag for the subtraction.
  $EB42,$02 Start counting from one less than #N$00.
N $EB44 Count how many times the digit's worth can be taken from the number.
@ $EB44 label=Convert_Digit_Loop
  $EB44,$05 Take it off again, and jump to #R$EB44 until there isn't enough
. left.
  $EB49,$01 Undo the last subtraction.
  $EB4A,$01 Fetch the digit.
N $EB4B #R$EB3F also comes here, to write the units.
@ $EB4B label=Convert_Digit_Character
  $EB4B,$03 Jump to #R$EB5C if the digit isn't zero.
  $EB4E,$06 Jump to #R$EB58 if there has been another digit already (#R$EB1F).
  $EB54,$02 Use a space.
  $EB56,$02 Jump to #R$EB61.
N $EB58 This zero is part of the number.
@ $EB58 label=Convert_Digit_Zero
  $EB58,$02 Use "0".
  $EB5A,$02 Jump to #R$EB61.
N $EB5C Any zeros after this digit have to be written.
@ $EB5C label=Convert_Digit_NotZero
  $EB5C,$02 Turn the digit into a character.
  $EB5E,$03 Set the leading zeros flag (#R$EB1F).
N $EB61 The character is ready.
@ $EB61 label=Convert_Digit_Write
  $EB61,$05 Write it, and move on to the next position.
  $EB66,$01 Return.

c $EB67 Print Character
@ $EB67 label=Print_Character
D $EB67 Prints a character in the current font (#R$72F9) and colour (#R$7307).
R $EB67 DE Character to print
R $EB67 HL Attribute buffer address to print it at
  $EB67,$03 Stash #REGde, #REGhl and #REGbc on the stack.
  $EB6A,$04 Write the colour to the attribute buffer.
M $EB6E,$07 Change the high byte of the attribute buffer address into the one
. for the same place in the screen buffer.
  $EB6E,$04 Multiply the high byte by #N$08.
  $EB72,$02,b$01 Keep only the bits which are needed.
  $EB74,$01 Write it back.
  $EB75,$01 Stash the screen buffer address on the stack.
  $EB76,$09 Point #REGhl at the character in the font.
  $EB7F,$01 Restore the screen buffer address from the stack.
  $EB80,$02 There are #N$08 pixel rows in a character.
N $EB82 Copy each pixel row in turn.
@ $EB82 label=Print_Character_Loop
  $EB82,$02 Copy a pixel row to the screen buffer.
  $EB84,$02 Move on to the next row.
  $EB86,$02 Jump to #R$EB82 until all the rows are done.
  $EB88,$03 Restore #REGbc, #REGhl and #REGde from the stack.
  $EB8B,$01 Return.

w $EB8C Table: Script Instructions
@ $EB8C label=Table_ScriptInstructions
D $EB8C The address of the routine for each script instruction (#R$EC2E).
. #TABLE(default,centre,centre,centre)
. { =h Opcode | =h Routine | =h Meaning }
. { #N$00 | Unused | Unused }
. { #N$01 | #R$EF82 | Jump }
. { #N$02 | #R$EF8C | Move left }
. { #N$03 | #R$EFB1 | Move right }
. { #N$04 | #R$F014 | Move away }
. { #N$05 | #R$F069 | Move closer }
. { #N$06 | #R$F0C7 | Set facing away }
. { #N$07 | #R$F0CE | Clear facing away }
. { #N$08 | #R$F0DC | Set script lock }
. { #N$09 | #R$F0D5 | Clear script lock }
. { #N$0A | #R$EF54 | Set direction none }
. { #N$0B | #R$EF5B | Set direction left }
. { #N$0C | #R$EF62 | Set direction right }
. { #N$0D | #R$EF69 | Set direction away }
. { #N$0E | #R$EF70 | Set direction closer }
. { #N$0F | #R$F0E3 | Pick up entity }
. { #N$10 | #R$F166 | Hold entity in front }
. { #N$11 | #R$F173 | Hold entity behind }
. { #N$12 | #R$F1A1 | Hold entity on the left }
. { #N$13 | #R$F1B7 | Hold entity on the right }
. { #N$14 | #R$F13E | Put down held entity }
. { #N$15 | #R$EF77 | Jump if carrying }
. { #N$16 | #R$F1DF | Start dumb waiter }
. { #N$17 | #R$EF12 | Move held entity closer }
. { #N$18 | #R$EF32 | Let go of held entity }
. { #N$19 | #R$F24F | Do nothing }
. { #N$1A | #R$EDD5 | Open trap door }
. { #N$1B | #R$AFDC | Raise weight }
. { #N$1C | #R$EDCF | Close trap door }
. { #N$1D | #R$EF28 | Fall through trap door }
. { #N$1E | #R$EC72 | Tilt held container }
. { #N$1F | #R$ECDB | Empty held container }
. { #N$20 | #R$ECB0 | Turn held container upright }
. { #N$21 | #R$EC53 | Start loop }
. { #N$22 | #R$EC61 | End loop }
. { #N$23 | Unused | Unused }
. { #N$24 | #R$BF8F | Move the bird up }
. { #N$25 | #R$BFEA | Move the bird right }
. { #N$26 | #R$C000 | Move the bird left }
. { #N$27 | #R$C027 | Lay an egg }
. { #N$28 | #R$BF77 | The bird comes out }
. { #N$29 | #R$BFBF | Move the bird down }
. { #N$2A | #R$C602 | The mobile flamer comes out }
. { #N$2B | #R$C3DF | Move the mobile flamer }
. { #N$2C | #R$C5F6 | Raise the mobile flamer }
. { #N$2D | #R$C443 | The mobile flamer leaves the trap door }
. { #N$2E | #R$C582 | Flame to the left }
. { #N$2F | #R$C568 | Flame to the right }
. { #N$30 | #R$C3D7 | Play the flame sound }
. { #N$31 | #R$BC36 | Raise the ghost }
. { #N$32 | #R$BC45 | The ghost leaves the trap door }
. { #N$33 | #R$BC64 | Remove the ghost }
. { #N$34 | #R$BC81 | Move the ghost }
. { #N$35 | #R$BC54 | The ghost flings Berk }
. { #N$36 | #R$D59E | The worm looks for Drutt }
. { #N$37 | #R$D56A | Pick the worm's direction }
. { #N$38 | #R$D601 | Move the worm right }
. { #N$39 | #R$D61D | Move the worm left }
. { #N$3A | #R$D639 | Move the worm away }
. { #N$3B | #R$D65B | Move the worm closer }
. { #N$3C | #R$D5F4 | The worm climbs over the front edge }
. { #N$3D | #R$D5ED | The worm is out }
. { #N$3E | #R$D074 | Pick Drutt's next move }
. { #N$3F | #R$D1BD | Move Drutt up and left }
. { #N$40 | #R$D1AC | Move Drutt up and right }
. { #N$41 | #R$D1E6 | Move Drutt down and left }
. { #N$42 | #R$D1D5 | Move Drutt down and right }
. { #N$43 | #R$D153 | Drutt changes depth }
. { #N$44 | #R$D1F5 | Move Drutt down }
. { #N$45 | #R$D1CC | Move Drutt up }
. { #N$46 | #R$D1FE | Drutt eats the worm }
. { #N$47 | #R$D06C | Play Drutt's eating sound }
. { #N$48 | #R$CAFE | Test the vat }
. { #N$49 | #R$CC53 | Raise the crusher }
. { #N$4A | #R$CC78 | Lower the crusher }
. { #N$4B | #R$CB44 | The crusher jumps }
. { #N$4C | #R$CC8B | The crusher lands }
. { #N$4D | #R$CBCE | Crush an eyeball }
. { #N$4E | #R$CBC3 | The crusher comes out }
. { #N$4F | #R$CB1E | The crusher leaves the trap door }
. { #N$50 | #R$CAF0 | The crusher has gone }
. TABLE#
E $EB8C View the equivalent data in;
. #LIST
. { #FLUNKY$9C2C }
. LIST#
  $EB8C,$02 Script opcode #N((#PC-$EB8C)/$02).
L $EB8C,$02,$51

c $EC2E Run Script
@ $EC2E label=Run_Script
D $EC2E Moves on to the next word of a script, and processes it. Words of
. #N($0100,$04,$04) or more are the address of a layout, which is shown until
. the script is next run. Anything lower is an instruction from the table at
. #R$EB8C.
R $EC2E HL Address of the current script instruction
R $EC2E IX Address of the entity's state data
E $EC2E View the equivalent code in;
. #LIST
. { #FLUNKY$9CCE }
. LIST#
  $EC2E,$02 Move past the current word.
N $EC30 This entry point processes the word at #REGhl instead of the one after
. it.
@ $EC30 label=Run_Script_ProcessWord
  $EC30,$03 Fetch the high byte of the word.
  $EC33,$03 Jump to #R$EC43 if this is an instruction (a high byte of #N$00).
  $EC36,$03 Remember this place in the script (#R$72CF).
  $EC39,$09 Set the entity's layout to the address in the script.
  $EC42,$01 Return.
N $EC43 The routine for an instruction jumps back into this one when it has
. finished.
@ $EC43 label=Run_Script_Instruction
  $EC43,$01 Fetch the instruction.
  $EC44,$01 Stash the script address on the stack.
  $EC45,$0B Fetch the address of the routine for this instruction from the table
. at #R$EB8C.
  $EC50,$01 Restore the script address from the stack.
  $EC51,$02 Jump to the routine (using the stack).

c $EC53 Script Routine: (#N$21) Start Loop
@ $EC53 label=Script_StartLoop
D $EC53 Starts a loop, with the number of times to run it in the next word.
. Loops can't be nested, as there is only one counter.
R $EC53 HL Address of this script instruction
E $EC53 View the equivalent code in;
. #LIST
. { #FLUNKY$9E61 }
. { #FLUNKY$9E7E }
. { #FLUNKY$9E9B }
. LIST#
  $EC53,$02 Move on to the number of times to run the loop.
  $EC55,$04 Set the loop counter (#R$7301).
  $EC59,$05 Remember where the loop starts (#R$72FD).
  $EC5E,$03 Jump to #R$EC30 to run the first instruction in the loop.

c $EC61 Script Routine: (#N$22) End Loop
@ $EC61 label=Script_EndLoop
D $EC61 Goes back to the start of the loop, until it has been run enough times.
R $EC61 HL Address of this script instruction
E $EC61 View the equivalent code in;
. #LIST
. { #FLUNKY$9E6D }
. { #FLUNKY$9E8A }
. { #FLUNKY$9EA7 }
. LIST#
  $EC61,$07 Take one off the loop counter (#R$7301).
  $EC68,$04 Jump to #R$EC2E to run the next script instruction if the loop has
. finished.
  $EC6C,$06 Jump to #R$EC30 to run the loop again from the start (#R$72FD).

c $EC72 Script Routine: (#N$1E) Tilt Held Container
@ $EC72 label=Script_TiltHeldContainer
D $EC72 Shows the container that Berk is holding tilted over, with its rim
. facing out of the screen. Does nothing if he is holding anything else.
  $EC72,$05 Fetch the type of the held entity (#R$72AC).
  $EC77,$04 Jump to #R$EC92 if it's the yellow cup (type #N$05).
  $EC7B,$04 Jump to #R$EC9C if it's the worm can (type #N$08).
  $EC7F,$04 Jump to #R$ECA6 if it's the seed box (type #N$10).
  $EC83,$05 Jump to #R$EC2E to run the next script instruction if it isn't the
. basket (type #N$03).
  $EC88,$03 Use the tilted basket layout (#R$9D2D).
N $EC8B #R$ECB0 also uses this, to put the basket upright.
@ $EC8B label=Script_TiltHeldContainer_SetBasket
  $EC8B,$04 Set the basket's layout (#R$9047(#N$9051)).
  $EC8F,$03 Jump to #R$EC2E to run the next script instruction.
N $EC92 Berk is holding the yellow cup.
@ $EC92 label=Script_TiltHeldContainer_YellowCup
  $EC92,$03 Use the tilted yellow cup layout (#R$9D7E).
N $EC95 #R$ECB0 also uses this, to put the yellow cup upright.
@ $EC95 label=Script_TiltHeldContainer_SetYellowCup
  $EC95,$04 Set the yellow cup's layout (#R$9039(#N$9043)).
  $EC99,$03 Jump to #R$EC2E to run the next script instruction.
N $EC9C Berk is holding the worm can, which looks the same as the yellow cup
. when it's tilted.
@ $EC9C label=Script_TiltHeldContainer_WormCan
  $EC9C,$03 Use the tilted yellow cup layout (#R$9D7E).
N $EC9F #R$ECB0 also uses this, to put the worm can upright.
@ $EC9F label=Script_TiltHeldContainer_SetWormCan
  $EC9F,$04 Set the worm can's layout (#R$902B(#N$9035)).
  $ECA3,$03 Jump to #R$EC2E to run the next script instruction.
N $ECA6 Berk is holding the seed box.
@ $ECA6 label=Script_TiltHeldContainer_SeedBox
  $ECA6,$03 Use the tilted seed box layout (#R$A14E).
N $ECA9 #R$ECB0 also uses this, to put the seed box upright.
@ $ECA9 label=Script_TiltHeldContainer_SetSeedBox
  $ECA9,$04 Set the seed box's layout (#R$901D(#N$9027)).
  $ECAD,$03 Jump to #R$EC2E to run the next script instruction.

c $ECB0 Script Routine: (#N$20) Turn Held Container Upright
@ $ECB0 label=Script_TurnHeldContainerUpright
D $ECB0 Shows the container that Berk is holding the right way up again.
  $ECB0,$04 Point #REGiy at the held entity (#R$72AC).
  $ECB4,$04 It's no longer being tipped, so things can go in it again (bit #N$01
. of flags byte 2).
  $ECB8,$03 Fetch its type.
  $ECBB,$04 Jump to #R$ECCC if it's the yellow cup (type #N$05).
  $ECBF,$04 Jump to #R$ECD1 if it's the basket (type #N$03).
  $ECC3,$04 Jump to #R$ECD6 if it's the seed box (type #N$10).
  $ECC7,$05 It has to be the worm can, so jump to #R$EC9F to use its upright
. layout (#R$9DA2).
N $ECCC Berk is holding the yellow cup.
@ $ECCC label=Script_TurnHeldContainerUpright_YellowCup
  $ECCC,$05 Jump to #R$EC95 to use its upright layout (#R$9D69).
N $ECD1 Berk is holding the basket.
@ $ECD1 label=Script_TurnHeldContainerUpright_Basket
  $ECD1,$05 Jump to #R$EC8B to use its upright layout (#R$9D0F).
N $ECD6 Berk is holding the seed box.
@ $ECD6 label=Script_TurnHeldContainerUpright_SeedBox
  $ECD6,$05 Jump to #R$ECA9 to use its upright layout (#R$A13F).

c $ECDB Script Routine: (#N$1F) Empty Held Container
@ $ECDB label=Script_EmptyHeldContainer
D $ECDB Turns the container that Berk is holding upside down, and lets its
. contents fall out one at a time. The script keeps coming back here until there
. is nothing left inside.
R $ECDB HL Address of this script instruction
R $ECDB IX Address of Berk's state data
  $ECDB,$07 Fetch the type of the held entity (#R$72AC).
  $ECE2,$04 Jump to #R$ECFC if it's the yellow cup (type #N$05).
  $ECE6,$04 Jump to #R$ED05 if it's the worm can (type #N$08).
  $ECEA,$04 Jump to #R$ED0E if it's the seed box (type #N$10).
  $ECEE,$05 Jump to #R$EC2E to run the next script instruction if it isn't the
. basket (type #N$03).
  $ECF3,$07 Set the basket's layout (#R$9047(#N$9051)) to upside down (#R$9D4B).
  $ECFA,$02 Jump to #R$ED15.
N $ECFC Berk is holding the yellow cup.
@ $ECFC label=Script_EmptyHeldContainer_YellowCup
  $ECFC,$07 Set the yellow cup's layout (#R$9039(#N$9043)) to upside down
. (#R$9D8D).
  $ED03,$02 Jump to #R$ED15.
N $ED05 Berk is holding the worm can. It looks the same upside down, so this is
. its upright layout.
@ $ED05 label=Script_EmptyHeldContainer_WormCan
  $ED05,$07 Set the worm can's layout (#R$902B(#N$9035)) to #R$9DA2.
  $ED0C,$02 Jump to #R$ED15.
N $ED0E Berk is holding the seed box.
@ $ED0E label=Script_EmptyHeldContainer_SeedBox
  $ED0E,$07 Set the seed box's layout (#R$901D(#N$9027)) to upside down
. (#R$A15B).
N $ED15 There is a short wait after each thing falls out.
@ $ED15 label=Script_EmptyHeldContainer_TestDelay
  $ED15,$04 Mark the container as being tipped (bit #N$06 of flags byte 2). This
. also stops things from going in it.
  $ED19,$06 Jump to #R$ED26 if the delay has finished (#R$72EC).
  $ED1F,$04 Take one off the delay.
  $ED23,$03 Jump to #R$EDBD to try again next time.
N $ED26 Look for something inside the container.
@ $ED26 label=Script_EmptyHeldContainer_FindContents
  $ED26,$03 Stash #REGhl and #REGix on the stack.
  $ED29,$04 Point #REGix at the container (#R$72AC).
  $ED2D,$06 Fetch its left edge and top edge.
  $ED33,$06 Copy its depth to #R$72E8.
  $ED39,$03 Fetch the address of the container, which is how its contents are
. found.
  $ED3C,$07 Start from the first complex entity (#R$8EE9). Each record is
. #N($000E,$04,$04) bytes long.
N $ED43 Check each entity in turn.
@ $ED43 label=Script_EmptyHeldContainer_Loop
  $ED43,$07 Jump to #R$ED50 if this isn't the end of the complex entities (type
. #N$32).
  $ED4A,$03 The container is empty, so restore #REGix and #REGhl from the stack.
  $ED4D,$03 Jump to #R$EC2E to run the next script instruction.
N $ED50 Anything in a container has bit #N$07 of its type set.
@ $ED50 label=Script_EmptyHeldContainer_TestInside
  $ED50,$04 Jump to #R$ED58 if this entity is in a container.
N $ED54 It isn't in this container.
@ $ED54 label=Script_EmptyHeldContainer_Next
  $ED54,$04 Move on to the next entity and jump to #R$ED43.
N $ED58 See if it's in the container that Berk is holding.
@ $ED58 label=Script_EmptyHeldContainer_TestContents
  $ED58,$0C Jump to #R$ED54 if the container's address isn't the one in its
. extra state.
  $ED64,$04 It's no longer in a container (bit #N$07 of its type).
  $ED68,$04 Stop ignoring it (bit #N$05 of flags byte 1).
  $ED6C,$04 Mark it as falling (bit #N$07 of flags byte 1).
  $ED70,$0D Move it to the container's left edge, keeping its width the same.
  $ED7D,$0D Move it to the container's top edge, keeping its height the same.
  $ED8A,$03 Fetch the container's depth.
  $ED8D,$04 Jump to #R$ED92 if it isn't #N$01.
  $ED91,$01 Use depth #N$02 instead.
N $ED92 The entity can now fall out.
@ $ED92 label=Script_EmptyHeldContainer_SetDepth
  $ED92,$03 Set the entity's depth.
  $ED95,$09 Call #R$EAE5 to pick a random delay of #N$01 or #N$02 (#R$72EC)
. before anything else falls out.
  $ED9E,$05 Tell #R$B258 that there is something to drop (bit #N$00 of #R$72B3).
  $EDA3,$07 Jump to #R$EDBA if it isn't a worm (type #N$0B).
  $EDAA,$07 Jump to #R$EDBA if it didn't come out of the worm can (type #N$08).
  $EDB1,$04 Take one off the number of worms in the can (#R$72BD).
  $EDB5,$05 Not all of the worms are in the can now (bit #N$06 of #R$72B8).
N $EDBA One thing has fallen out.
@ $EDBA label=Script_EmptyHeldContainer_Restore
  $EDBA,$03 Restore #REGix and #REGhl from the stack.
N $EDBD Go back to the layout before this instruction, so that it runs again
. next time.
@ $EDBD label=Script_EmptyHeldContainer_Repeat
  $EDBD,$06 Jump to #R$EC30 to run Berk's script from #R$BBA9.

b $EDC3 Data: Trap Door Types
@ $EDC3 label=Data_TrapDoorOpenTypes
D $EDC3 The types for the #N$06 parts of the trap door (#R$8E87), which are set
. by #R$EE19. Any with bit #N$07 set are hidden.
N $EDC3 The trap door opening and closing.
N $EDC3 #UDGTABLE {
. #PUSHS #POKES$4000,$00,$1B00;$72F5,$A0;$72F6,$63;$72EA,$00;$72FB,$60;$72FC,$80
. #POKES$5BFC,$00;$5BFD,$00
. #SIM(start=$EDED,stop=$EE2B)
. #SIM(start=$EA3C,stop=$00,sp=$5BFC)
. #SIM(start=$E6DB,stop=$00,sp=$5BFC)
. #SIM(start=$E991,stop=$00,sp=$5BFC)
. #SCR$02,$00,$00,$20,$14(*trap-door-closed) #POPS
. #PUSHS #POKES$4000,$00,$1B00;$72F5,$A0;$72F6,$63;$72EA,$00;$72FB,$60;$72FC,$80
. #POKES$5BFC,$00;$5BFD,$00
. #SIM(start=$EE10,stop=$EE2B)
. #SIM(start=$EA3C,stop=$00,sp=$5BFC)
. #SIM(start=$E6DB,stop=$00,sp=$5BFC)
. #SIM(start=$E991,stop=$00,sp=$5BFC)
. #SCR$02,$00,$00,$20,$14(*trap-door-open) #POPS
. #FRAMES(trap-door-closed,64;trap-door-open)({ScreenshotImagePath}/trap-door)
. } UDGTABLE#
N $EDC3 When the trap door is open.
  $EDC3,$06
N $EDC9 When the trap door is closed. Only the hatch is shown.
@ $EDC9 label=Data_TrapDoorClosedTypes
  $EDC9,$06

c $EDCF Script Routine: (#N$1C) Close Trap Door
@ $EDCF label=Script_CloseTrapDoor
D $EDCF Closes the trap door when Berk pulls the lever.
  $EDCF,$03 Call #R$EDDB to close the trap door.
  $EDD2,$03 Jump to #R$EC2E to run the next script instruction.

c $EDD5 Script Routine: (#N$1A) Open Trap Door
@ $EDD5 label=Script_OpenTrapDoor
D $EDD5 Opens the trap door when Berk pulls the lever.
  $EDD5,$03 Call #R$EDF8 to open the trap door.
  $EDD8,$03 Jump to #R$EC2E to run the next script instruction.

c $EDDB Close Trap Door
@ $EDDB label=Close_TrapDoor
D $EDDB Closes the trap door, unless something is coming through it.
  $EDDB,$04 Stash #REGix, #REGhl and #REGde on the stack.
  $EDDF,$07 Jump to #R$EE2B if the trap door is locked (bit #N$04 of #R$72B3).
  $EDE6,$02 Note that the trap door is closed (bit #N$01 of #R$72B3).
N $EDE8 #HTML(#AUDIO0(trap-door-close.wav)(#INCLUDE(TrapDoorClose)))
  $EDE8,$05 Call #R$F8F9 to choose sound #N$06.
  $EDED,$06 Set the lever's layout (#R$9177) to closed (#R$A809).
  $EDF3,$05 Jump to #R$EE19 to use the closed types (#R$EDC9).

c $EDF8 Open Trap Door
@ $EDF8 label=Open_TrapDoor
D $EDF8 Opens the trap door, and throws anything which is on it into the air. It
. won't open if something heavy is on it.
  $EDF8,$04 Stash #REGix, #REGhl and #REGde on the stack.
  $EDFC,$06 Call #R$EE30 to see to whatever is on the trap door. If it can't
. open, jump to #R$EE2B.
  $EE02,$07 Jump to #R$EE2B if the trap door is locked (bit #N$04 of #R$72B3).
  $EE09,$02 Note that the trap door is open (bit #N$01 of #R$72B3).
N $EE0B #HTML(#AUDIO0(trap-door-open.wav)(#INCLUDE(TrapDoorOpen)))
  $EE0B,$05 Call #R$F8F9 to choose sound #N$05.
  $EE10,$06 Set the lever's layout (#R$9177) to open (#R$A7FA).
  $EE16,$03 Use the open types (#R$EDC3).
N $EE19 #R$EDDB also uses this, to close the trap door.
@ $EE19 label=Open_TrapDoor_SetTypes
  $EE19,$07 Point #REGix at the first part of the trap door (#R$8E87). Each
. record is #N($000E,$04,$04) bytes long.
  $EE20,$02 There are #N$06 parts.
N $EE22 Change what each part looks like, and what it does when something
. touches it.
@ $EE22 label=Open_TrapDoor_SetTypes_Loop
  $EE22,$05 Set the type of this part from the list, and move on to the next
. type.
  $EE27,$04 Move on to the next part and jump to #R$EE22 until they are all
. done.
N $EE2B The trap door has been dealt with, or it can't move.
@ $EE2B label=Open_TrapDoor_Finish
  $EE2B,$04 Restore #REGde, #REGhl and #REGix from the stack.
  $EE2F,$01 Return.

c $EE30 Throw Entities On Trap Door
@ $EE30 label=Throw_EntitiesOnTrapDoor
D $EE30 Checks whether the trap door can open, and gets anything on it ready to
. be thrown into the air by #R$B1A9. Anything which only overlaps its right edge
. is moved out of the way instead.
R $EE30 O:F Carry flag set if the trap door can open
  $EE30,$07 Start from the first complex entity (#R$8EE9). Each record is
. #N($000E,$04,$04) bytes long.
  $EE37,$03 Point #REGhl at the game event flags (#R$72B3).
N $EE3A Rule out anything which isn't on the trap door.
@ $EE3A label=Throw_EntitiesOnTrapDoor_Loop
  $EE3A,$08 Jump to #R$EEBF if this is the end of the complex entities (type
. #N$32).
  $EE42,$03 Jump to #R$EE8E if this record is unused.
  $EE45,$04 Jump to #R$EE8E if it's a creature or a fixture, or it's in a
. container (type #N$21 or higher).
  $EE49,$07 Jump to #R$EE8E if it's in front of the trap door (depth #N$05).
  $EE50,$04 Jump to #R$EE8E if it's behind the trap door (depth #N$00 or #N$01).
  $EE54,$06 Jump to #R$EE8E if it's falling (bit #N$07 of flags byte 1).
  $EE5A,$07 Jump to #R$EE8E if its right edge is to the left of the trap door
. (#N$6C).
  $EE61,$07 Jump to #R$EE8E if its left edge is to the right of the trap door
. (#N$74 or higher).
N $EE68 Something which only overlaps the last two characters doesn't get
. thrown.
  $EE68,$04 Jump to #R$EE7A if its left edge is further left than that (less
. than #N$72).
  $EE6C,$02 Jump to #R$EE74 if it's only on the last character.
  $EE6E,$04 It has to move right by two characters (bit #N$06 of flags byte 3).
  $EE72,$02 Jump to #R$EE8A.
N $EE74 It's only on the last character.
@ $EE74 label=Throw_EntitiesOnTrapDoor_LastCharacter
  $EE74,$04 It has to move right by one character (bit #N$07 of flags byte 3).
  $EE78,$02 Jump to #R$EE8A.
N $EE7A The trap door can't open if something heavy is standing on it, and that
. includes Berk. Otherwise, Boney calls out if he's about to be thrown into the
. air.
@ $EE7A label=Throw_EntitiesOnTrapDoor_TestHeavy
  $EE7A,$07 Jump to #R$EE92 if it's something heavy (type #N$14 or higher).
  $EE81,$04 Jump to #R$EE8A if it isn't Boney (type #N$01).
  $EE85,$05 Set Boney's state (#R$72C7) to #N$07.
N $EE8A This entity is affected by the trap door opening.
@ $EE8A label=Throw_EntitiesOnTrapDoor_Mark
  $EE8A,$04 Mark it as being thrown (bit #N$00 of flags byte 2).
N $EE8E This entity is done.
@ $EE8E label=Throw_EntitiesOnTrapDoor_Next
  $EE8E,$04 Move on to the next entity and jump to #R$EE3A.
N $EE92 The trap door can't open, so undo everything above.
@ $EE92 label=Throw_EntitiesOnTrapDoor_Cancel
  $EE92,$04 Start again from the first complex entity (#R$8EE9).
N $EE96 Look for each entity which was marked.
@ $EE96 label=Throw_EntitiesOnTrapDoor_CancelLoop
  $EE96,$07 Jump to #R$EEBC if this is the end of the complex entities (type
. #N$32).
  $EE9D,$06 Jump to #R$EEB8 if this one wasn't marked (bit #N$00 of flags byte
. 2).
  $EEA3,$0C Remove the mark, along with both of the flags for moving right.
  $EEAF,$04 Jump to #R$EEB8 if it isn't Boney (type #N$01).
  $EEB3,$05 Set Boney's state (#R$72C7) to #N$05.
N $EEB8 This entity is done.
@ $EEB8 label=Throw_EntitiesOnTrapDoor_CancelNext
  $EEB8,$04 Move on to the next entity and jump to #R$EE96.
N $EEBC The carry flag is always reset by now.
@ $EEBC label=Throw_EntitiesOnTrapDoor_CannotOpen
  $EEBC,$02 Nothing is being thrown (bit #N$02 of #R$72B3).
  $EEBE,$01 Return.
N $EEBF There is nothing heavy on the trap door, so it can open.
@ $EEBF label=Throw_EntitiesOnTrapDoor_CanOpen
  $EEBF,$04 Start again from the first complex entity (#R$8EE9).
N $EEC3 Give each entity which was marked its first push.
@ $EEC3 label=Throw_EntitiesOnTrapDoor_ThrowLoop
  $EEC3,$07 Jump to #R$EF0E if this is the end of the complex entities (type
. #N$32).
  $EECA,$06 Jump to #R$EF0A if this one wasn't marked (bit #N$00 of flags byte
. 2).
  $EED0,$04 Fetch flags byte 3, and keep a copy in #REGc.
  $EED4,$02,b$01 Remove both of the flags for moving right.
  $EED6,$03 Update flags byte 3.
  $EED9,$01 Fetch the copy again.
  $EEDA,$02,b$01 Keep only the flags for moving right.
  $EEDC,$02 Jump to #R$EEF4 if it's being thrown instead.
  $EEDE,$04 It isn't being thrown, so remove the mark.
  $EEE2,$04 Jump to #R$EEEC if it only has to move by one character.
  $EEE6,$06 Move it right one character.
N $EEEC Both kinds move by this one.
@ $EEEC label=Throw_EntitiesOnTrapDoor_MoveRight
  $EEEC,$06 Move it right one character.
  $EEF2,$02 Jump to #R$EF0A.
N $EEF4 Throw the entity into the air. #R$B1A9 carries on from here.
@ $EEF4 label=Throw_EntitiesOnTrapDoor_Throw
  $EEF4,$08 Call #R$EAE5 to pick a height, from #N$04 to #N$07 characters.
  $EEFC,$0E Move it up by that much.
N $EF0A This entity is done.
@ $EF0A label=Throw_EntitiesOnTrapDoor_ThrowNext
  $EF0A,$04 Move on to the next entity and jump to #R$EEC3.
N $EF0E Everything on the trap door has been dealt with.
@ $EF0E label=Throw_EntitiesOnTrapDoor_Finish
  $EF0E,$02 Tell #R$B1A9 that something is being thrown (bit #N$02 of #R$72B3).
  $EF10,$01 Set the carry flag, as the trap door can open.
  $EF11,$01 Return.

c $EF12 Script Routine: (#N$17) Move Held Entity Closer
@ $EF12 label=Script_MoveHeldEntityCloser
D $EF12 Moves the held entity one step closer, and two characters further up.
  $EF12,$04 Point #REGiy at the held entity (#R$72AC).
  $EF16,$0C Move it up two characters.
  $EF22,$03 Move it one step closer.
  $EF25,$03 Jump to #R$EC2E to run the next script instruction.

c $EF28 Script Routine: (#N$1D) Fall Through Trap Door
@ $EF28 label=Script_FallThroughTrapDoor
D $EF28 Makes the entity start to fall through the open trap door, letting go of
. anything that it's holding.
R $EF28 HL Address of this script instruction
R $EF28 IX Address of the entity's state data
E $EF28 Continue on to #R$EF32.
  $EF28,$04 Mark it as falling through the trap door (bit #N$05 of flags byte
. 2).
  $EF2C,$06 Jump to #R$EF49 if it isn't carrying anything (bit #N$04 of flags
. byte 3).

c $EF32 Script Routine: (#N$18) Let Go Of Held Entity
@ $EF32 label=Script_LetGoOfHeldEntity
D $EF32 Lets go of the held entity, and leaves it to fall.
R $EF32 HL Address of this script instruction
R $EF32 IX Address of the entity's state data
  $EF32,$04 It's no longer carrying anything (bit #N$04 of flags byte 3).
  $EF36,$04 Point #REGiy at the held entity (#R$72AC).
  $EF3A,$04 Stop ignoring it (bit #N$05 of flags byte 1).
  $EF3E,$07 Jump to #R$EC2E to run the next script instruction if it has been
. removed (type #N$00).
  $EF45,$04 Mark it as falling (bit #N$07 of flags byte 1).
N $EF49 There is always something to drop by this point.
@ $EF49 label=Script_LetGoOfHeldEntity_SetFalling
  $EF49,$08 Tell #R$B258 that something is falling (bit #N$00 of #R$72B3).
  $EF51,$03 Jump to #R$EC2E to run the next script instruction.

c $EF54 Script Routine: (#N$0A) Set Direction None
@ $EF54 label=Script_SetDirectionNone
D $EF54 Notes that the entity isn't moving in any direction.
R $EF54 HL Address of this script instruction
R $EF54 IX Address of the entity's state data
E $EF54 View the equivalent code in;
. #LIST
. { #FLUNKY$9DFD }
. LIST#
  $EF54,$04 Clear the entity's direction.
  $EF58,$03 Jump to #R$EC2E to run the next script instruction.

c $EF5B Script Routine: (#N$0B) Set Direction Left
@ $EF5B label=Script_SetDirectionLeft
D $EF5B Notes that the entity is moving left.
R $EF5B HL Address of this script instruction
R $EF5B IX Address of the entity's state data
E $EF5B View the equivalent code in;
. #LIST
. { #FLUNKY$9E05 }
. LIST#
  $EF5B,$04 Set the entity's direction to left (bit #N$01).
  $EF5F,$03 Jump to #R$EC2E to run the next script instruction.

c $EF62 Script Routine: (#N$0C) Set Direction Right
@ $EF62 label=Script_SetDirectionRight
D $EF62 Notes that the entity is moving right.
R $EF62 HL Address of this script instruction
R $EF62 IX Address of the entity's state data
E $EF62 View the equivalent code in;
. #LIST
. { #FLUNKY$9E01 }
. LIST#
  $EF62,$04 Set the entity's direction to right (bit #N$00).
  $EF66,$03 Jump to #R$EC2E to run the next script instruction.

c $EF69 Script Routine: (#N$0D) Set Direction Away
@ $EF69 label=Script_SetDirectionAway
D $EF69 Notes that the entity is moving away, into the screen.
R $EF69 HL Address of this script instruction
R $EF69 IX Address of the entity's state data
E $EF69 View the equivalent code in;
. #LIST
. { #FLUNKY$9E0D }
. LIST#
  $EF69,$04 Set the entity's direction to away (bit #N$03).
  $EF6D,$03 Jump to #R$EC2E to run the next script instruction.

c $EF70 Script Routine: (#N$0E) Set Direction Closer
@ $EF70 label=Script_SetDirectionCloser
D $EF70 Notes that the entity is moving closer, out of the screen.
R $EF70 HL Address of this script instruction
R $EF70 IX Address of the entity's state data
E $EF70 View the equivalent code in;
. #LIST
. { #FLUNKY$9E09 }
. LIST#
  $EF70,$04 Set the entity's direction to closer (bit #N$02).
  $EF74,$03 Jump to #R$EC2E to run the next script instruction.

c $EF77 Script Routine: (#N$15) Jump If Carrying
@ $EF77 label=Script_JumpIfCarrying
D $EF77 Carries on from the address in the next word if the entity is carrying
. something.
R $EF77 HL Address of this script instruction
R $EF77 IX Address of the entity's state data
  $EF77,$02 Move on to the address.
  $EF79,$06 Jump to #R$EF84 if it's carrying something (bit #N$04 of flags byte
. 3).
  $EF7F,$03 Jump to #R$EC2E to move past the address, and run the next script
. instruction.

c $EF82 Script Routine: (#N$01) Jump
@ $EF82 label=Script_Jump
D $EF82 Carries on from the address in the next word.
R $EF82 HL Address of this script instruction
R $EF82 IX Address of the entity's state data
E $EF82 View the equivalent code in;
. #LIST
. { #FLUNKY$9E51 }
. LIST#
  $EF82,$02 Move on to the address.
N $EF84 #R$EF77 also uses this, when it makes the jump.
@ $EF84 label=Script_Jump_FetchAddress
  $EF84,$05 Fetch the address (using the stack).
  $EF89,$03 Jump to #R$EC30 to run the script from there.

c $EF8C Script Routine: (#N$02) Move Left
@ $EF8C label=Script_MoveLeft
D $EF8C Moves the entity left one character, along with anything that it's
. carrying or pushing.
R $EF8C HL Address of this script instruction
R $EF8C IX Address of the entity's state data
E $EF8C View the equivalent code in;
. #LIST
. { #FLUNKY$9EB8 }
. LIST#
  $EF8C,$06 Move this entity left one character.
  $EF92,$06 Jump to #R$EFA5 if it isn't carrying anything (bit #N$04 of flags
. byte 3).
  $EF98,$04 Point #REGiy at the held entity (#R$72AC).
  $EF9C,$06 Move it left one character too.
  $EFA2,$03 Jump to #R$EC2E to run the next script instruction.
N $EFA5 The entity isn't carrying anything, but it could be pushing something.
@ $EFA5 label=Script_MoveLeft_TestPushing
  $EFA5,$07 Jump to #R$EC2E to run the next script instruction if it isn't
. pushing (bit #N$03 of flags byte 3).
  $EFAC,$04 Jump to #R$EFD3 to move everything which is being pushed left
. (#N$82).

g $EFB0 Push Direction
@ $EFB0 label=PushDirection
D $EFB0 Which way things are being pushed (#R$EFD3): #N$81 for right, or #N$82
. for left.
B $EFB0,$01

c $EFB1 Script Routine: (#N$03) Move Right
@ $EFB1 label=Script_MoveRight
D $EFB1 Moves the entity right one character, along with anything that it's
. carrying or pushing.
R $EFB1 HL Address of this script instruction
R $EFB1 IX Address of the entity's state data
E $EFB1 View the equivalent code in;
. #LIST
. { #FLUNKY$9ED2 }
. LIST#
  $EFB1,$06 Move this entity right one character.
  $EFB7,$06 Jump to #R$EFCA if it isn't carrying anything (bit #N$04 of flags
. byte 3).
  $EFBD,$04 Point #REGiy at the held entity (#R$72AC).
  $EFC1,$06 Move it right one character too.
  $EFC7,$03 Jump to #R$EC2E to run the next script instruction.
N $EFCA The entity isn't carrying anything, but it could be pushing something.
@ $EFCA label=Script_MoveRight_TestPushing
  $EFCA,$07 Jump to #R$EC2E to run the next script instruction if it isn't
. pushing (bit #N$03 of flags byte 3).
  $EFD1,$02 Everything which is being pushed has to move right (#N$81).
N $EFD3 Berk can push several things at once. They were all marked with the
. direction by #R$B87C or #R$B92C.
@ $EFD3 label=Script_MoveRight_PushEntities
  $EFD3,$03 Set the push direction (#R$EFB0).
  $EFD6,$03 Stash #REGix and #REGde on the stack.
  $EFD9,$07 Start from the first complex entity (#R$8EE9). Each record is
. #N($000E,$04,$04) bytes long.
N $EFE0 Check each entity in turn.
@ $EFE0 label=Script_MoveRight_PushEntities_Loop
  $EFE0,$07 Jump to #R$EFED if this isn't the end of the complex entities (type
. #N$32).
  $EFE7,$03 Restore #REGde and #REGix from the stack.
  $EFEA,$03 Jump to #R$EC2E to run the next script instruction.
N $EFED See if this one is being pushed.
@ $EFED label=Script_MoveRight_PushEntities_TestMark
  $EFED,$08 Jump to #R$F010 if it isn't marked with the push direction
. (#R$EFB0).
  $EFF5,$04 Remove the mark.
  $EFF9,$04 Jump to #R$F005 if it's being pushed left (#N$82).
  $EFFD,$06 Move it right one character.
  $F003,$02 Jump to #R$F00B.
N $F005 It's being pushed left.
@ $F005 label=Script_MoveRight_PushEntities_Left
  $F005,$06 Move it left one character.
N $F00B #HTML(#AUDIO0(movement.wav)(#INCLUDE(Movement)))
@ $F00B label=Script_MoveRight_PushEntities_Sound
  $F00B,$05 Call #R$F8F9 to choose sound #N$10.
N $F010 This entity is done.
@ $F010 label=Script_MoveRight_PushEntities_Next
  $F010,$04 Move on to the next entity and jump to #R$EFE0.

c $F014 Script Routine: (#N$04) Move Away
@ $F014 label=Script_MoveAway
D $F014 Moves the entity one step further away, along with anything that it's
. carrying or pushing. This also moves them up one character.
R $F014 HL Address of this script instruction
R $F014 IX Address of the entity's state data
E $F014 View the equivalent code in;
. #LIST
. { #FLUNKY$9F1D }
. LIST#
  $F014,$07 Jump to #R$F021 if it hasn't gone as far up as it can yet (y-extent
. #N$1B).
  $F01B,$06 Jump to #R$EC30 to run Berk's facing-away idle script
. (#R$B9CD).
N $F021 At the very back, only the height changes.
@ $F021 label=Script_MoveAway_TestDepth
  $F021,$07 Jump to #R$F02B if it's already as far back as it can go (depth
. #N$00).
  $F028,$03 Move this entity one step further away.
N $F02B From here on, #REGa holds the depth that the entity started at.
@ $F02B label=Script_MoveAway_MoveUp
  $F02B,$06 Move this entity up one character.
  $F031,$06 Jump to #R$F04B if it isn't carrying anything (bit #N$04 of flags
. byte 3).
  $F037,$04 Point #REGiy at the held entity (#R$72AC).
  $F03B,$04 Jump to #R$F042 if the entity started at the very back.
  $F03F,$03 Move the held entity one step further away too.
N $F042 The held entity stays level with whoever is holding it.
@ $F042 label=Script_MoveAway_MoveHeldUp
  $F042,$06 Move the held entity up one character.
  $F048,$03 Jump to #R$EC2E to run the next script instruction.
N $F04B The entity isn't carrying anything, but it could be pushing something.
@ $F04B label=Script_MoveAway_TestPushing
  $F04B,$07 Jump to #R$EC2E to run the next script instruction if it isn't
. pushing (bit #N$03 of flags byte 3).
  $F052,$04 This is the end of the push, so reset that.
  $F056,$04 Point #REGiy at the entity being pushed, from Berk's extra state
. (#R$909B(#N$90A7)).
  $F05A,$04 Jump to #R$F061 if Berk started at the very back.
  $F05E,$03 Move the entity being pushed one step further away too.
N $F061 It moves up in the same way.
@ $F061 label=Script_MoveAway_MovePushedUp
  $F061,$06 Move the entity being pushed up one character.
  $F067,$02 Jump to #R$F0B8 to finish pushing it.

c $F069 Script Routine: (#N$05) Move Closer
@ $F069 label=Script_MoveCloser
D $F069 Moves the entity one step closer, along with anything that it's carrying
. or pushing. This also moves them down one character.
R $F069 HL Address of this script instruction
R $F069 IX Address of the entity's state data
E $F069 View the equivalent code in;
. #LIST
. { #FLUNKY$9EEC }
. LIST#
  $F069,$07 Jump to #R$F076 if it isn't as close as it can go yet (depth #N$04).
  $F070,$06 Jump to #R$EC30 to run Berk's facing-forwards idle script
. (#R$B9AD).
N $F076 If the entity is higher than the floor at depth #N($00), only its height
. changes.
@ $F076 label=Script_MoveCloser_TestHeight
  $F076,$07 Jump to #R$F080 if it's that high (y-extent less than #N$23).
  $F07D,$03 Move this entity one step closer.
N $F080 From here on, #REGa holds the y-extent that the entity started with.
@ $F080 label=Script_MoveCloser_MoveDown
  $F080,$06 Move this entity down one character.
  $F086,$06 Jump to #R$F0A0 if it isn't carrying anything (bit #N$04 of flags
. byte 3).
  $F08C,$04 Point #REGiy at the held entity (#R$72AC).
  $F090,$04 Jump to #R$F097 if only the height changed (#N$23).
  $F094,$03 Move the held entity one step closer too.
N $F097 The held entity stays level with whoever is holding it.
@ $F097 label=Script_MoveCloser_MoveHeldDown
  $F097,$06 Move the held entity down one character.
  $F09D,$03 Jump to #R$EC2E to run the next script instruction.
N $F0A0 The entity isn't carrying anything, but it could be pushing something.
@ $F0A0 label=Script_MoveCloser_TestPushing
  $F0A0,$07 Jump to #R$EC2E to run the next script instruction if it isn't
. pushing (bit #N$03 of flags byte 3).
  $F0A7,$04 This is the end of the push, so reset that.
  $F0AB,$04 Point #REGiy at the entity being pushed, from Berk's extra state
. (#R$909B(#N$90A7)).
  $F0AF,$09 Move it down one character, and one step closer.
N $F0B8 #R$F014 also uses this, to finish pushing something away.
@ $F0B8 label=Script_MoveCloser_FinishPushing
  $F0B8,$07 Berk isn't pushing anything now, so clear his extra state
. (#R$909B(#N$90A7)).
N $F0BF #HTML(#AUDIO0(movement.wav)(#INCLUDE(Movement)))
  $F0BF,$05 Call #R$F8F9 to choose sound #N$10.
  $F0C4,$03 Jump to #R$EC2E to run the next script instruction.

c $F0C7 Script Routine: (#N$06) Set Facing Away
@ $F0C7 label=Script_SetFacingAway
D $F0C7 Notes that the entity is facing away, into the screen.
R $F0C7 HL Address of this script instruction
R $F0C7 IX Address of the entity's state data
E $F0C7 View the equivalent code in;
. #LIST
. { #FLUNKY$9E2A }
. LIST#
  $F0C7,$04 Set the facing-away flag (bit #N$01 of flags byte 3).
  $F0CB,$03 Jump to #R$EC2E to run the next script instruction.

c $F0CE Script Routine: (#N$07) Clear Facing Away
@ $F0CE label=Script_ClearFacingAway
D $F0CE Notes that the entity is no longer facing away.
R $F0CE HL Address of this script instruction
R $F0CE IX Address of the entity's state data
E $F0CE View the equivalent code in;
. #LIST
. { #FLUNKY$9E31 }
. LIST#
  $F0CE,$04 Reset the facing-away flag (bit #N$01 of flags byte 3).
  $F0D2,$03 Jump to #R$EC2E to run the next script instruction.

c $F0D5 Script Routine: (#N$09) Clear Script Lock
@ $F0D5 label=Script_ClearScriptLock
D $F0D5 Lets the entity make decisions again. For Berk, this means that the
. controls work.
R $F0D5 HL Address of this script instruction
R $F0D5 IX Address of the entity's state data
E $F0D5 View the equivalent code in;
. #LIST
. { #FLUNKY$9E38 }
. LIST#
  $F0D5,$04 Reset the script lock (bit #N$00 of flags byte 3).
  $F0D9,$03 Jump to #R$EC2E to run the next script instruction.

c $F0DC Script Routine: (#N$08) Set Script Lock
@ $F0DC label=Script_SetScriptLock
D $F0DC Locks the entity to its script, so that it carries on without making any
. new decisions. For Berk, this means that the controls are ignored.
R $F0DC HL Address of this script instruction
R $F0DC IX Address of the entity's state data
E $F0DC View the equivalent code in;
. #LIST
. { #FLUNKY$9E4A }
. LIST#
  $F0DC,$04 Set the script lock (bit #N$00 of flags byte 3).
  $F0E0,$03 Jump to #R$EC2E to run the next script instruction.

c $F0E3 Script Routine: (#N$0F) Pick Up Entity
@ $F0E3 label=Script_PickUpEntity
D $F0E3 Picks up the entity at #R$72AC.
R $F0E3 HL Address of this script instruction
R $F0E3 IX Address of the state data for the entity which picks it up
E $F0E3 View the equivalent code in;
. #LIST
. { #FLUNKY$9D30 }
. { #FLUNKY$A11D }
. LIST#
  $F0E3,$03 Call #R$F0F2 to take hold of the entity.
  $F0E6,$03 Jump to #R$EC2E to run the next script instruction.
N $F0E9 This entry point only sets the height, for an entity which is already
. being held.
@ $F0E9 label=Script_PickUpEntity_SetHeight
  $F0E9,$03 Fetch the top edge of the one holding it.
  $F0EC,$04 Point #REGiy at the held entity (#R$72AC).
  $F0F0,$02 Jump to #R$F11C.
N $F0F2 Take hold of the entity.
@ $F0F2 label=Script_PickUpEntity_TakeHold
  $F0F2,$04 Set the carrying flag (bit #N$04 of flags byte 3).
  $F0F6,$03 Fetch the top edge of the one picking it up.
  $F0F9,$04 Point #REGiy at the entity to pick up (#R$72AC).
  $F0FD,$07 Jump to #R$F108 if it isn't Boney (type #N$01).
  $F104,$04 Set Boney's state (#R$72C7) to #N($00), so that he gives a hint.
N $F108 Only a slimy needs anything else.
@ $F108 label=Script_PickUpEntity_TestSlimy
  $F108,$04 Make sure that the entity can be seen (bit #N$07 of its type).
  $F10C,$04 Jump to #R$F118 if it isn't a slimy (type #N$09).
  $F110,$08 Note that Berk has picked up a slimy (bit #N$01 of #R$72B6).
N $F118 The entity is now being held.
@ $F118 label=Script_PickUpEntity_Ignore
  $F118,$04 Make everything else ignore it (bit #N$05 of flags byte 1).
N $F11C Hold the entity with its middle two characters below the top of whoever
. is holding it.
@ $F11C label=Script_PickUpEntity_SetPosition
  $F11C,$09 Store its width at #R$72ED.
  $F125,$0A Store its height at #R$72EE, and keep a copy in #REGb.
  $F12F,$0A Set its top edge, by taking away half of its height.
  $F139,$04 Set its bottom edge, by adding its height.
  $F13D,$01 Return.

c $F13E Script Routine: (#N$14) Put Down Held Entity
@ $F13E label=Script_PutDownHeldEntity
D $F13E Puts down the held entity, either on the floor or on top of something.
R $F13E HL Address of this script instruction
R $F13E IX Address of the state data for the entity which is holding it
E $F13E View the equivalent code in;
. #LIST
. { #FLUNKY$9DB2 }
. { #FLUNKY$9DBA }
. LIST#
  $F13E,$04 Reset the carrying flag (bit #N$04 of flags byte 3).
  $F142,$04 Fetch the height of the held entity (#R$72EE).
  $F146,$06 Jump to #R$F150 if it's going on top of something (#R$72E9).
  $F14C,$04 It's going on the floor, one character above the feet of whoever is
. holding it.
N $F150 The bottom edge is now known.
@ $F150 label=Script_PutDownHeldEntity_SetPosition
  $F150,$04 Point #REGiy at the held entity (#R$72AC).
  $F154,$04 Stop ignoring it (bit #N$05 of flags byte 1).
  $F158,$03 Set its bottom edge.
  $F15B,$04 Set its top edge, by taking away its height.
  $F15F,$04 Clear #R$72E9 for next time.
  $F163,$03 Jump to #R$EC2E to run the next script instruction.

c $F166 Script Routine: (#N$10) Hold Entity In Front
@ $F166 label=Script_HoldEntityInFront
D $F166 Holds the entity in front of the one carrying it.
R $F166 HL Address of this script instruction
R $F166 IX Address of the state data for the entity which is holding it
E $F166 View the equivalent code in;
. #LIST
. { #FLUNKY$A051 }
. LIST#
  $F166,$07 Jump to #R$EC2E to run the next script instruction if it isn't
. carrying anything (bit #N$04 of flags byte 3).
  $F16D,$03 Call #R$F183 to set the held entity's left and right edges.
  $F170,$03 Use a depth which is one step closer, and jump to #R$F17D.

c $F173 Script Routine: (#N$11) Hold Entity Behind
@ $F173 label=Script_HoldEntityBehind
D $F173 Holds the entity at the same depth as the one carrying it, for when that
. is facing away. The one carrying it is drawn over the top.
R $F173 HL Address of this script instruction
R $F173 IX Address of the state data for the entity which is holding it
E $F173 View the equivalent code in;
. #LIST
. { #FLUNKY$A04B }
. LIST#
  $F173,$07 Jump to #R$EC2E to run the next script instruction if it isn't
. carrying anything (bit #N$04 of flags byte 3).
  $F17A,$03 Call #R$F183 to set the held entity's left and right edges.
N $F17D #R$F166 also uses this, with a closer depth.
@ $F17D label=Script_HoldEntityBehind_SetDepth
  $F17D,$03 Set the held entity's depth.
  $F180,$03 Jump to #R$EC2E to run the next script instruction.
N $F183 Berk is wider than anything he carries, so it starts a little way in
. from his left edge. The narrowest things start one character further in.
@ $F183 label=Script_HoldEntityBehind_SetEdges
  $F183,$04 Point #REGiy at the held entity (#R$72AC).
  $F187,$06 Fetch its width (#R$72ED), and start one character in from Berk's
. left edge.
  $F18D,$04 Jump to #R$F192 if its width is #N$02 or more.
  $F191,$01 Start two characters in instead.
N $F192 The distance from Berk's left edge is now known.
@ $F192 label=Script_HoldEntityBehind_WriteEdges
  $F192,$07 Set the held entity's left edge, using Berk's (#R$7303).
  $F199,$04 Set its right edge, by adding its width.
  $F19D,$03 Fetch the depth of the one carrying it.
  $F1A0,$01 Return.

c $F1A1 Script Routine: (#N$12) Hold Entity On Left
@ $F1A1 label=Script_HoldEntityOnLeft
D $F1A1 Holds the entity on the left-hand side of the one carrying it.
R $F1A1 HL Address of this script instruction
R $F1A1 IX Address of the state data for the entity which is holding it
E $F1A1 View the equivalent code in;
. #LIST
. { #FLUNKY$A057 }
. LIST#
  $F1A1,$07 Jump to #R$EC2E to run the next script instruction if it isn't
. carrying anything (bit #N$04 of flags byte 3).
  $F1A8,$04 Fetch the width of the held entity (#R$72ED).
  $F1AC,$09 Its middle goes at the left edge of the one carrying it, so take
. away half of its width.
  $F1B5,$02 Jump to #R$F1CB to move it there.

c $F1B7 Script Routine: (#N$13) Hold Entity On Right
@ $F1B7 label=Script_HoldEntityOnRight
D $F1B7 Holds the entity on the right-hand side of the one carrying it.
R $F1B7 HL Address of this script instruction
R $F1B7 IX Address of the state data for the entity which is holding it
E $F1B7 View the equivalent code in;
. #LIST
. { #FLUNKY$A05D }
. LIST#
  $F1B7,$07 Jump to #R$EC2E to run the next script instruction if it isn't
. carrying anything (bit #N$04 of flags byte 3).
  $F1BE,$04 Fetch the width of the held entity (#R$72ED).
  $F1C2,$09 Its middle goes #N$04 characters from the left edge of the one
. carrying it, so take away half of its width.
N $F1CB #R$F1A1 also uses this, to hold something on the left.
@ $F1CB label=Script_HoldEntityOnRight_SetPosition
  $F1CB,$07 Set the left edge of the held entity (#R$72AC).
  $F1D2,$04 Set its right edge, by adding its width.
  $F1D6,$06 Put it at the same depth as the one carrying it.
  $F1DC,$03 Jump to #R$EC2E to run the next script instruction.

c $F1DF Script Routine: (#N$16) Start Dumb Waiter
@ $F1DF label=Script_StartDumbWaiter
D $F1DF Starts the dumb waiter moving (#R$ADA1) when Berk pulls its lever.
R $F1DF HL Address of this script instruction
  $F1DF,$0C Set the layout of the dumb waiter's lever (#R$8D8B) to open
. (#R$A818).
  $F1EB,$05 Set the dumb waiter's step (#R$72CE) to #N$01.
  $F1F0,$03 Jump to #R$EC2E to run the next script instruction.

c $F1F3 Move Camera
@ $F1F3 label=Move_Camera
D $F1F3 Moves the camera to the room that Berk is in. If he walks off either end
. of the cave, he comes back in at the other end.
  $F1F3,$06 Jump to #R$F1FE unless the camera has to stay where it is (#R$730A).
  $F1F9,$04 Take one off the delay.
  $F1FD,$01 Return.
N $F1FE The camera is free to move.
@ $F1FE label=Move_Camera_FollowBerk
  $F1FE,$04 Point #REGix at Berk (#R$909B).
  $F202,$04 Fetch the edges of the camera (#R$72FB).
  $F206,$02 Each room is #N$20 characters wide.
N $F208 The camera changes room when Berk is halfway through the edge of the
. screen.
@ $F208 label=Move_Camera_Loop
  $F208,$05 Work out where Berk's middle is.
  $F20D,$03 Jump to #R$F230 if it's to the left of what the camera can see.
  $F210,$05 Jump to #R$F216 if it's to the right of what the camera can see.
  $F215,$01 Return.
N $F216 Berk has gone off the right of the screen.
@ $F216 label=Move_Camera_Right
  $F216,$05 Jump to #R$F226 if this is the last room (left edge #N$A0).
  $F21B,$09 Move the camera right by one room (#R$72FB).
  $F224,$02 Jump to #R$F208 to check again.
N $F226 There are no more rooms to the right, so Berk goes back to the first
. one.
@ $F226 label=Move_Camera_WrapToFirstRoom
  $F226,$08 Take #N$05 rooms (#N$A0 characters) off Berk's left edge.
  $F22E,$02 Jump to #R$F248.
N $F230 Berk has gone off the left of the screen.
@ $F230 label=Move_Camera_Left
  $F230,$05 Jump to #R$F240 if this is the first room (left edge #N$20).
  $F235,$09 Move the camera left by one room (#R$72FB).
  $F23E,$02 Jump to #R$F208 to check again.
N $F240 There are no more rooms to the left, so Berk goes to the last one.
@ $F240 label=Move_Camera_WrapToLastRoom
  $F240,$08 Add #N$05 rooms (#N$A0 characters) to Berk's left edge.
N $F248 The camera then catches up with him, one room at a time.
@ $F248 label=Move_Camera_SetRightEdge
  $F248,$05 Set Berk's right edge, which is #N$05 characters from his left.
  $F24D,$02 Jump to #R$F208 to check again.

c $F24F Script Routine: (#N$19) Do Nothing
@ $F24F label=Script_DoNothing
D $F24F Carries straight on with the script. No script uses this.
R $F24F HL Address of this script instruction
  $F24F,$03 Jump to #R$EC2E to run the next script instruction.

c $F252 Find Entity Or Berk Behind
@ $F252 label=Find_EntityOrBerkBehind
D $F252 Looks for an entity which overlaps the one at #REGix, and can be used
. from in front. Unlike #R$F25F, this includes Berk and the mobile flamer.
R $F252 IX Address of the entity's state data
R $F252 O:A Type of the entity which was found
R $F252 O:F Carry flag set if nothing was found
  $F252,$02 Look at the same depth.
  $F254,$02 Stash #REGhl and #REGde on the stack.
  $F256,$05 Start from the mobile flamer (#R$90A9), and jump to #R$F266.

c $F25B Find Entity Further Back
@ $F25B label=Find_EntityFurtherBack
D $F25B Looks for an entity like #R$F25F does, but one step further back.
R $F25B IX Address of the entity's state data
R $F25B O:A Type of the entity which was found
R $F25B O:F Carry flag set if nothing was found
E $F25B View the equivalent code in;
. #LIST
. { #FLUNKY$96F2 }
. LIST#
  $F25B,$04 Look one step further back, and jump to #R$F261.

c $F25F Find Entity Behind
@ $F25F label=Find_EntityBehind
D $F25F Looks for an entity which overlaps the one at #REGix, and can be used
. from in front. It works backwards through the entities, starting just before
. Berk.
R $F25F IX Address of the entity's state data
R $F25F O:A Type of the entity which was found
R $F25F O:F Carry flag set if nothing was found
E $F25F View the equivalent code in;
. #LIST
. { #FLUNKY$96F2 }
. LIST#
  $F25F,$02 Look at the same depth.
N $F261 #R$F25B also uses this, to look one step further back.
@ $F261 label=Find_EntityBehind_Start
  $F261,$02 Stash #REGhl and #REGde on the stack.
  $F263,$03 Start from the weight (#R$908D).
N $F266 The entities are searched in reverse order.
@ $F266 label=Find_EntityBehind_SetStep
  $F266,$03 Each record is #N($000E,$04,$04) bytes before the last one.
N $F269 There is no end marker before the first entity (#R$8B69), so this
. carries on into the graphics until it finds one by chance at #R$8989(#N$8ADD).
. On the way, #R$8989(#N$8B5B) looks like an entity at depth #N($03), near the
. top of the Patio.
@ $F269 label=Find_EntityBehind_Loop
  $F269,$05 Jump to #R$F272 if this isn't an end marker (#N$FF).
  $F26E,$02 Restore #REGde and #REGhl from the stack.
  $F270,$01 Set the carry flag, as nothing was found.
  $F271,$01 Return.
N $F272 Rule out anything which can't be used.
@ $F272 label=Find_EntityBehind_TestType
  $F272,$04 Jump to #R$F2BA if this record is unused.
  $F276,$04 Jump to #R$F2BA if it's hidden, or in a container (bit #N$07 of its
. type).
  $F27A,$05 Jump to #R$F2BA if it's the same type as the entity which is
. looking.
  $F27F,$01 Stash the address of its record on the stack.
  $F280,$02 Fetch flags byte 1.
  $F282,$02,b$01 Keep only bit #N$01 (it can be used from in front).
  $F284,$02 Jump to #R$F2B9 if that is reset.
  $F286,$04 Jump to #R$F2B9 if it's being ignored (bit #N$05).
  $F28A,$0A Jump to #R$F2B9 if it isn't at the right depth.
N $F294 See if the two entities overlap.
  $F294,$07 Jump to #R$F2B9 if its top edge is below the bottom of the one which
. is looking.
  $F29B,$07 Jump to #R$F2B9 if its bottom edge is above the top of the one which
. is looking.
  $F2A2,$07 Jump to #R$F2B9 if its left edge is past the right of the one which
. is looking.
  $F2A9,$07 Jump to #R$F2B9 if its right edge is before the left of the one
. which is looking.
N $F2B0 This is the one.
  $F2B0,$01 Restore the address of its record from the stack.
  $F2B1,$01 Reset the carry flag, as something was found.
  $F2B2,$03 Store the address at #R$72AA.
  $F2B5,$01 Fetch its type for the return value.
  $F2B6,$02 Restore #REGde and #REGhl from the stack.
  $F2B8,$01 Return.
N $F2B9 It isn't this one.
@ $F2B9 label=Find_EntityBehind_Restore
  $F2B9,$01 Restore the address of its record from the stack.
N $F2BA Try the one before it.
@ $F2BA label=Find_EntityBehind_Next
  $F2BA,$03 Move back to the previous entity and jump to #R$F269.

c $F2BD Find Entity In Front Including Ignored
@ $F2BD label=Find_EntityInFrontIncludingIgnored
D $F2BD Looks for an entity like #R$F2C2 does, but includes any which are
. normally ignored because they are being held. This lets things fall into a
. container that Berk is holding.
R $F2BD IX Address of the entity's state data
R $F2BD O:A Type of the entity which was found
R $F2BD O:F Carry flag set if nothing was found
  $F2BD,$05 Look at the same depth and include ignored entities (bit #N$00 of
. #REGb), and jump to #R$F2CA.

c $F2C2 Find Entity In Front
@ $F2C2 label=Find_EntityInFront
D $F2C2 Looks for an entity which overlaps the one at #REGix, and would be hit
. by it.
R $F2C2 IX Address of the entity's state data
R $F2C2 O:A Type of the entity which was found
R $F2C2 O:F Carry flag set if nothing was found
E $F2C2 View the equivalent code in;
. #LIST
. { #FLUNKY$968A }
. LIST#
  $F2C2,$05 Look at the same depth, and jump to #R$F2CA.

c $F2C7 Find Entity Closer
@ $F2C7 label=Find_EntityCloser
D $F2C7 Looks for an entity like #R$F2C2 does, but one step closer.
R $F2C7 IX Address of the entity's state data
R $F2C7 O:A Type of the entity which was found
R $F2C7 O:F Carry flag set if nothing was found
  $F2C7,$03 Look one step closer.
N $F2CA #R$F2BD and #R$F2C2 also use this. The depth is in #REGc, as the number
. of steps closer.
@ $F2CA label=Find_EntityCloser_Start
  $F2CA,$02 Stash #REGhl and #REGde on the stack.
  $F2CC,$06 Start from the first entity (#R$8B69). Each record is
. #N($000E,$04,$04) bytes long.
N $F2D2 Check each entity in turn.
@ $F2D2 label=Find_EntityCloser_Loop
  $F2D2,$05 Jump to #R$F2DB if this isn't the end of the entities (#N$FF).
  $F2D7,$02 Restore #REGde and #REGhl from the stack.
  $F2D9,$01 Set the carry flag, as nothing was found.
  $F2DA,$01 Return.
N $F2DB Rule out anything which can't be hit.
@ $F2DB label=Find_EntityCloser_TestType
  $F2DB,$04 Jump to #R$F327 if this record is unused.
  $F2DF,$04 Jump to #R$F327 if it's hidden, or in a container (bit #N$07 of its
. type).
  $F2E3,$05 Jump to #R$F327 if it's the same type as the entity which is
. looking.
  $F2E8,$01 Stash the address of its record on the stack.
  $F2E9,$02 Fetch flags byte 1.
  $F2EB,$02,b$01 Keep only bit #N$00 (it can be hit).
  $F2ED,$02 Jump to #R$F326 if that is reset.
  $F2EF,$04 Jump to #R$F2F7 if ignored entities are included.
  $F2F3,$04 Jump to #R$F326 if it's being ignored (bit #N$05).
N $F2F7 See if the two entities overlap.
@ $F2F7 label=Find_EntityCloser_TestOverlap
  $F2F7,$0A Jump to #R$F326 if it isn't at the right depth.
  $F301,$07 Jump to #R$F326 if its top edge is below the bottom of the one which
. is looking.
  $F308,$07 Jump to #R$F326 if its bottom edge is above the top of the one which
. is looking.
  $F30F,$07 Jump to #R$F326 if its left edge is past the right of the one which
. is looking.
  $F316,$07 Jump to #R$F326 if its right edge is before the left of the one
. which is looking.
N $F31D This is the one.
  $F31D,$01 Restore the address of its record from the stack.
  $F31E,$01 Reset the carry flag, as something was found.
  $F31F,$03 Store the address at #R$72AA.
  $F322,$01 Fetch its type for the return value.
  $F323,$02 Restore #REGde and #REGhl from the stack.
  $F325,$01 Return.
N $F326 It isn't this one.
@ $F326 label=Find_EntityCloser_Restore
  $F326,$01 Restore the address of its record from the stack.
N $F327 Try the one after it.
@ $F327 label=Find_EntityCloser_Next
  $F327,$03 Move on to the next entity and jump to #R$F2D2.

c $F32A Find Obstacle On Left
@ $F32A label=Find_ObstacleOnLeft
D $F32A Looks for an entity which stops the one at #REGix from moving left.
R $F32A IX Address of the entity's state data
R $F32A O:A Type of the entity which was found
R $F32A O:F Carry flag set if nothing was found
E $F32A View the equivalent code in;
. #LIST
. { #FLUNKY$9610 }
. LIST#
  $F32A,$04 Look at the same depth, and jump to #R$F330.

c $F32E Find Obstacle On Left Closer
@ $F32E label=Find_ObstacleOnLeftCloser
D $F32E Looks for an obstacle like #R$F32A does, but one step closer.
R $F32E IX Address of the entity's state data
R $F32E O:A Type of the entity which was found
R $F32E O:F Carry flag set if nothing was found
  $F32E,$02 Look one step closer.
N $F330 #R$F32A also uses this, to look at the same depth.
@ $F330 label=Find_ObstacleOnLeftCloser_Start
  $F330,$02 Stash #REGhl and #REGde on the stack.
  $F332,$06 Start from the first entity (#R$8B69). Each record is
. #N($000E,$04,$04) bytes long.
N $F338 Check each entity in turn.
@ $F338 label=Find_ObstacleOnLeftCloser_Loop
  $F338,$05 Jump to #R$F341 if this isn't the end of the entities (#N$FF).
  $F33D,$02 Restore #REGde and #REGhl from the stack.
  $F33F,$01 Set the carry flag, as nothing is in the way.
  $F340,$01 Return.
N $F341 Rule out anything which can't be in the way.
@ $F341 label=Find_ObstacleOnLeftCloser_TestType
  $F341,$04 Jump to #R$F38A if this record is unused.
  $F345,$04 Jump to #R$F38A if it's hidden, or in a container (bit #N$07 of its
. type).
  $F349,$05 Jump to #R$F38A if it's the same type as the entity which is
. looking.
  $F34E,$01 Keep its type in #REGb.
  $F34F,$01 Stash the address of its record on the stack.
  $F350,$02 Fetch flags byte 1.
  $F352,$02,b$01 Keep only bit #N$02 (it blocks the way).
  $F354,$02 Jump to #R$F389 if that is reset.
  $F356,$04 Jump to #R$F389 if it's being ignored (bit #N$05).
N $F35A Most of the white pillars, and the edges of the Swamp, block the way at
. any depth.
  $F35A,$08 Jump to #R$F369 if it's type #N$33.
  $F362,$07 Jump to #R$F389 if it isn't at the right depth.
N $F369 See if the two entities are side by side.
@ $F369 label=Find_ObstacleOnLeftCloser_TestEdges
  $F369,$07 Jump to #R$F389 if its top edge is below the bottom of the one which
. is looking.
  $F370,$07 Jump to #R$F389 if its bottom edge is above the top of the one which
. is looking.
  $F377,$09 Jump to #R$F389 if its right edge isn't directly to the left of the
. one which is looking.
N $F380 This is the one.
  $F380,$01 Restore the address of its record from the stack.
  $F381,$03 Store the address at #R$72AA.
  $F384,$01 Reset the carry flag, as something is in the way.
  $F385,$01 Fetch its type for the return value.
  $F386,$02 Restore #REGde and #REGhl from the stack.
  $F388,$01 Return.
N $F389 It isn't this one.
@ $F389 label=Find_ObstacleOnLeftCloser_Restore
  $F389,$01 Restore the address of its record from the stack.
N $F38A Try the one after it.
@ $F38A label=Find_ObstacleOnLeftCloser_Next
  $F38A,$03 Move on to the next entity and jump to #R$F338.

c $F38D Find Obstacle On Right
@ $F38D label=Find_ObstacleOnRight
D $F38D Looks for an entity which stops the one at #REGix from moving right.
R $F38D IX Address of the entity's state data
R $F38D O:A Type of the entity which was found
R $F38D O:F Carry flag set if nothing was found
E $F38D View the equivalent code in;
. #LIST
. { #FLUNKY$9597 }
. LIST#
  $F38D,$04 Look at the same depth, and jump to #R$F393.

c $F391 Find Obstacle On Right Closer
@ $F391 label=Find_ObstacleOnRightCloser
D $F391 Looks for an obstacle like #R$F38D does, but one step closer.
R $F391 IX Address of the entity's state data
R $F391 O:A Type of the entity which was found
R $F391 O:F Carry flag set if nothing was found
  $F391,$02 Look one step closer.
N $F393 #R$F38D also uses this, to look at the same depth.
@ $F393 label=Find_ObstacleOnRightCloser_Start
  $F393,$02 Stash #REGhl and #REGde on the stack.
  $F395,$06 Start from the first entity (#R$8B69). Each record is
. #N($000E,$04,$04) bytes long.
N $F39B Check each entity in turn.
@ $F39B label=Find_ObstacleOnRightCloser_Loop
  $F39B,$05 Jump to #R$F3A4 if this isn't the end of the entities (#N$FF).
  $F3A0,$02 Restore #REGde and #REGhl from the stack.
  $F3A2,$01 Set the carry flag, as nothing is in the way.
  $F3A3,$01 Return.
N $F3A4 Rule out anything which can't be in the way.
@ $F3A4 label=Find_ObstacleOnRightCloser_TestType
  $F3A4,$04 Jump to #R$F3EC if this record is unused.
  $F3A8,$04 Jump to #R$F3EC if it's hidden, or in a container (bit #N$07 of its
. type).
  $F3AC,$05 Jump to #R$F3EC if it's the same type as the entity which is
. looking.
  $F3B1,$01 Keep its type in #REGb.
  $F3B2,$01 Stash the address of its record on the stack.
  $F3B3,$02 Fetch flags byte 1.
  $F3B5,$02,b$01 Keep only bit #N$02 (it blocks the way).
  $F3B7,$02 Jump to #R$F3EB if that is reset.
  $F3B9,$04 Jump to #R$F3EB if it's being ignored (bit #N$05).
N $F3BD Most of the white pillars, and the edges of the Swamp, block the way at
. any depth.
  $F3BD,$08 Jump to #R$F3CC if it's type #N$33.
  $F3C5,$07 Jump to #R$F3EB if it isn't at the right depth.
N $F3CC See if the two entities are side by side.
@ $F3CC label=Find_ObstacleOnRightCloser_TestEdges
  $F3CC,$07 Jump to #R$F3EB if its top edge is below the bottom of the one which
. is looking.
  $F3D3,$07 Jump to #R$F3EB if its bottom edge is above the top of the one which
. is looking.
  $F3DA,$08 Jump to #R$F3EB if its left edge isn't directly to the right of the
. one which is looking.
N $F3E2 This is the one.
  $F3E2,$01 Restore the address of its record from the stack.
  $F3E3,$03 Store the address at #R$72AA.
  $F3E6,$01 Reset the carry flag, as something is in the way.
  $F3E7,$01 Fetch its type for the return value.
  $F3E8,$02 Restore #REGde and #REGhl from the stack.
  $F3EA,$01 Return.
N $F3EB It isn't this one.
@ $F3EB label=Find_ObstacleOnRightCloser_Restore
  $F3EB,$01 Restore the address of its record from the stack.
N $F3EC Try the one after it.
@ $F3EC label=Find_ObstacleOnRightCloser_Next
  $F3EC,$03 Move on to the next entity and jump to #R$F39B.

c $F3EF Main Menu
@ $F3EF label=MainMenu
D $F3EF Shows the controls menu, and then lets the player choose between Learner
. Berk and Super Berk.
E $F3EF Continue on to #R$F43D.
N $F3EF #PUSHS #POKES$4000,$00,$1B00 #SIM(start=$F454,stop=$F46A)
. #SIM(start=$F6D6,stop=$F73F) #SIM(start=$F46B,stop=$F51D)
. #UDGTABLE { #SCR$02,$00,$00,$20,$18(main-menu) } UDGTABLE# #POPS
  $F3EF,$03 Call #R$F454 to clear the middle of the screen.
  $F3F2,$03 Call #R$F6D6 to draw the logos on both sides.
  $F3F5,$03 Call #R$F46B to show the controls menu. This returns when the player
. chooses to continue.
N $F3F8 The logos stay where they are, but the controls are replaced by the
. choice of Berk.
@ $F3F8 label=MainMenu_ChooseBerk
  $F3F8,$03 Call #R$F454 to clear the middle of the screen.
  $F3FB,$03 Call #R$F70A to change the colours of the logos.
  $F3FE,$06 Use #SKOOLKID$3D00(CHARSET)-#N$0100 as the character set (#R$72F9).
  $F404,$03 Call #R$AD6F to print the text at #R$F407. This carries on from the
. end of the text, at #R$F43D.

t $F407 Messaging: Main Menu
@ $F407 label=Messaging_MainMenu
D $F407 The choice of Berk, which is printed by #R$AD6F. Each piece of text
. starts with its position and colour.
B $F407,$01 Attribute-file address low byte (#N$AA).
B $F408,$01 Attribute-file address high byte (#N$58).
B $F409,$01 Text attribute (#COLOUR(#PEEK(#PC))).
  $F40A,$0C "#STR(#PC,$04,$0C)".
B $F416,$01 Join marker (#CHR$26).
B $F417,$01 Attribute-file address low byte (#N$4A).
B $F418,$01 Attribute-file address high byte (#N$59).
B $F419,$01 Text attribute (#COLOUR(#PEEK(#PC))).
  $F41A,$01 "#STR(#PC,$04,$01)".
B $F41B,$01 Join marker (#CHR$26).
B $F41C,$01 Attribute-file address low byte (#N$4B).
B $F41D,$01 Attribute-file address high byte (#N$59).
B $F41E,$01 Text attribute (#COLOUR(#PEEK(#PC))).
  $F41F,$0B "#STR(#PC,$04,$0B)".
B $F42A,$01 Join marker (#CHR$26).
B $F42B,$01 Attribute-file address low byte (#N$AB).
B $F42C,$01 Attribute-file address high byte (#N$59).
B $F42D,$01 Text attribute (#COLOUR(#PEEK(#PC))).
  $F42E,$01 "#STR(#PC,$04,$01)".
B $F42F,$01 Join marker (#CHR$26).
B $F430,$01 Attribute-file address low byte (#N$AC).
B $F431,$01 Attribute-file address high byte (#N$59).
B $F432,$01 Text attribute (#COLOUR(#PEEK(#PC))).
  $F433,$09 "#STR(#PC,$04,$09)".
B $F43C,$01 Terminator.

; =============================================================================
; Choosing the Berk and the controls ($F43D-$F6C5).
; =============================================================================

c $F43D Choose Learner Or Super Berk
@ $F43D label=Choose_LearnerOrSuperBerk
D $F43D Waits for the player to press "S" for Super Berk or "L" for Learner
. Berk.
  $F43D,$04 Start with Super Berk (#R$72A9).
N $F441 Any other key is ignored.
@ $F441 label=Choose_LearnerOrSuperBerk_Loop
  $F441,$03 Call #R$FC78 to play the music until a key is pressed.
  $F444,$03 Call #R$F640 to see which key it is.
  $F447,$03 Return if it's "S", as Super Berk is already set.
  $F44A,$04 Jump to #R$F441 if it isn't "L".
  $F44E,$05 Change to Learner Berk (#R$72A9).
  $F453,$01 Return.

c $F454 Clear Menu
@ $F454 label=Clear_Menu
D $F454 Blacks out the middle of the screen, between the logos. Only the colours
. change, so whatever was there is still in the screen buffer.
  $F454,$04 Call #R$EA6D to set the border colour to #INK$00.
  $F458,$03 Point #REGhl at the top left of the menu, #N$5809 (attribute
. buffer).
  $F45B,$03 It's #N($0012,$04,$04) characters from the end of one row to the
. start of the next.
  $F45E,$02 There are #N$18 rows.
N $F460 Clear a row of the menu.
@ $F460 label=Clear_Menu_Row
  $F460,$02 Each row is #N$0E characters wide.
N $F462 Clear each character.
@ $F462 label=Clear_Menu_Character
  $F462,$04 Write #COLOUR$00 to each character in the row.
  $F466,$04 Move down to the next row and jump to #R$F460 until they are all
. done.
  $F46A,$01 Return.

c $F46B Controls Menu
@ $F46B label=ControlsMenu
D $F46B Prints the controls menu and the scores, then lets the player choose the
. controls.
E $F46B Continue on to #R$F51D.
  $F46B,$06 Use #SKOOLKID$3D00(CHARSET)-#N$0100 as the character set (#R$72F9).
  $F471,$03 Call #R$AD6F to print the text at #R$F474. This carries on from the
. end of the text, at #R$F51D.

t $F474 Messaging: Controls Menu
@ $F474 label=Messaging_ControlsMenu
D $F474 The options on the controls menu, which are printed by #R$AD6F. Each
. piece of text starts with its position and colour. There is a space for each
. key before its description, which is filled in by #R$F5CA.
B $F474,$01 Attribute-file address low byte (#N$0B).
B $F475,$01 Attribute-file address high byte (#N$58).
B $F476,$01 Text attribute (#COLOUR(#PEEK(#PC))).
  $F477,$0A "#STR(#PC,$04,$0A)".
B $F481,$01 Join marker (#CHR$26).
B $F482,$01 Attribute-file address low byte (#N$4B).
B $F483,$01 Attribute-file address high byte (#N$58).
B $F484,$01 Text attribute (#COLOUR(#PEEK(#PC))).
  $F485,$0A "#STR(#PC,$04,$0A)".
B $F48F,$01 Join marker (#CHR$26).
B $F490,$01 Attribute-file address low byte (#N$8B).
B $F491,$01 Attribute-file address high byte (#N$58).
B $F492,$01 Text attribute (#COLOUR(#PEEK(#PC))).
  $F493,$0A "#STR(#PC,$04,$0A)".
B $F49D,$01 Join marker (#CHR$26).
B $F49E,$01 Attribute-file address low byte (#N$CB).
B $F49F,$01 Attribute-file address high byte (#N$58).
B $F4A0,$01 Text attribute (#COLOUR(#PEEK(#PC))).
  $F4A1,$0A "#STR(#PC,$04,$0A)".
B $F4AB,$01 Join marker (#CHR$26).
B $F4AC,$01 Attribute-file address low byte (#N$0D).
B $F4AD,$01 Attribute-file address high byte (#N$59).
B $F4AE,$01 Text attribute (#COLOUR(#PEEK(#PC))).
  $F4AF,$07 "#STR(#PC,$04,$07)".
B $F4B6,$01 Join marker (#CHR$26).
B $F4B7,$01 Attribute-file address low byte (#N$4D).
B $F4B8,$01 Attribute-file address high byte (#N$59).
B $F4B9,$01 Text attribute (#COLOUR(#PEEK(#PC))).
  $F4BA,$07 "#STR(#PC,$04,$07)".
B $F4C1,$01 Join marker (#CHR$26).
B $F4C2,$01 Attribute-file address low byte (#N$8D).
B $F4C3,$01 Attribute-file address high byte (#N$59).
B $F4C4,$01 Text attribute (#COLOUR(#PEEK(#PC))).
  $F4C5,$07 "#STR(#PC,$04,$07)".
B $F4CC,$01 Join marker (#CHR$26).
B $F4CD,$01 Attribute-file address low byte (#N$CD).
B $F4CE,$01 Attribute-file address high byte (#N$59).
B $F4CF,$01 Text attribute (#COLOUR(#PEEK(#PC))).
  $F4D0,$07 "#STR(#PC,$04,$07)".
B $F4D7,$01 Join marker (#CHR$26).
B $F4D8,$01 Attribute-file address low byte (#N$0D).
B $F4D9,$01 Attribute-file address high byte (#N$5A).
B $F4DA,$01 Text attribute (#COLOUR(#PEEK(#PC))).
  $F4DB,$07 "#STR(#PC,$04,$07)".
B $F4E2,$01 Join marker (#CHR$26).
B $F4E3,$01 Attribute-file address low byte (#N$4D).
B $F4E4,$01 Attribute-file address high byte (#N$5A).
B $F4E5,$01 Text attribute (#COLOUR(#PEEK(#PC))).
  $F4E6,$07 "#STR(#PC,$04,$07)".
B $F4ED,$01 Join marker (#CHR$26).
B $F4EE,$01 Attribute-file address low byte (#N$8D).
B $F4EF,$01 Attribute-file address high byte (#N$5A).
B $F4F0,$01 Text attribute (#COLOUR(#PEEK(#PC))).
  $F4F1,$07 "#STR(#PC,$04,$07)".

t $F4F8 Messaging: Score / HiScore
@ $F4F8 label=Messaging_ScoreHiScore
D $F4F8 The scores at the bottom of the controls menu, which carry on from the
. text above. #R$F6A6 writes the first four digits of each one, and the last two
. zeros never change.
B $F4F8,$01 Join marker (#CHR$26).
B $F4F9,$01 Attribute-file address low byte (#N$C9).
B $F4FA,$01 Attribute-file address high byte (#N$5A).
B $F4FB,$01 Text attribute (#COLOUR(#PEEK(#PC))).
  $F4FC,$0E "#STR(#PC,$04,$0E)".
B $F50A,$01 Join marker (#CHR$26).
B $F50B,$01 Attribute-file address low byte (#N$E9).
B $F50C,$01 Attribute-file address high byte (#N$5A).
B $F50D,$01 Text attribute (#COLOUR(#PEEK(#PC))).
  $F50E,$0E "#STR(#PC,$04,$0E)".
B $F51C,$01 Terminator.

c $F51D Choose Controls
@ $F51D label=Choose_Controls
D $F51D Deals with the options on the controls menu, until the player presses
. "C" to continue.
  $F51D,$06 Jump to #R$F52B if the joystick is already chosen (#R$F602), as the
. keys aren't shown.
  $F523,$05 Call #R$F5CA to show the keys in #COLOUR$68.
  $F528,$03 Call #R$F5EA to wait for the player to let go of any keys.
N $F52B Wait for the player to choose an option.
@ $F52B label=Choose_Controls_Loop
  $F52B,$03 Call #R$FC78 to play the music until a key is pressed.
  $F52E,$03 Call #R$F640 to see which key it is.
  $F531,$04 Jump to #R$F542 if it's "K" for the keyboard.
  $F535,$04 Jump to #R$F548 if it's "J" for the joystick.
  $F539,$04 Jump to #R$F553 if it's "R" to redefine the keys.
  $F53D,$03 Return if it's "C" to continue.
  $F540,$02 It's something else, so jump to #R$F52B.
N $F542 The player has chosen the keyboard.
@ $F542 label=Choose_Controls_Keyboard
  $F542,$04 Turn the joystick off (#R$F602).
  $F546,$02 Jump to #R$F5B5 to show the keys.
N $F548 The player has chosen the joystick.
@ $F548 label=Choose_Controls_Joystick
  $F548,$05 Turn the joystick on (#R$F602).
  $F54D,$04 Call #R$F5C5 to hide the keys that the joystick replaces, using
. #COLOUR$00.
  $F551,$02 Jump to #R$F52B.
N $F553 The player wants to redefine the keys. This also goes back to the
. keyboard.
@ $F553 label=Choose_Controls_Redefine
  $F553,$04 Turn the joystick off (#R$F602).
  $F557,$07 There are #N$07 keys at #R$F5FB, which are all set to #CHR$3F.
N $F55E Forget the old keys.
@ $F55E label=Choose_Controls_ClearKeys
  $F55E,$04 Clear each key in turn.
  $F562,$05 Call #R$F5CA to show them in #COLOUR$C7.
  $F567,$03 Call #R$F5EA to wait for the player to let go of "R".
  $F56A,$05 Use #COLOUR$4F for the new keys (#R$7307).
  $F56F,$04 Point #REGix at the first key (#R$F5FB).
  $F573,$06 Start printing at #N$590C (attribute buffer), and keep this at
. #R$F5F9.
  $F579,$02 There are #N$07 keys to choose.
N $F57B Choose each key in turn.
@ $F57B label=Choose_Controls_RedefineKey
  $F57B,$01 Stash the number of keys left on the stack.
N $F57C Wait for a key which isn't being used yet.
@ $F57C label=Choose_Controls_WaitForKey
  $F57C,$02 Stash #REGix on the stack.
  $F57E,$03 Call #R$FC78 to play the music until a key is pressed.
  $F581,$02 Restore #REGix from the stack.
  $F583,$03 Call #R$F640 to see which key it is.
  $F586,$03 Jump to #R$F57C if it wasn't one that can be used.
  $F589,$05 Compare it with all #N$07 of the keys at #R$F5FB.
N $F58E The same key can't be used twice.
@ $F58E label=Choose_Controls_TestKeyUsed
  $F58E,$03 Jump to #R$F57C if it's already being used.
  $F591,$03 Move on to the next one and jump to #R$F58E until they have all been
. compared.
  $F594,$05 Store the new key, and move on to the next one.
  $F599,$03 Stash #REGix and the key on the stack.
  $F59C,$03 Call #R$F70A to change the colours of the logos.
  $F59F,$03 Restore the key and #REGix from the stack.
  $F5A2,$09 Call #R$EB67 to print the key at the position in #R$F5F9.
  $F5AB,$07 Move the position down two rows, ready for the next key.
  $F5B2,$01 Restore the number of keys left from the stack.
  $F5B3,$02 Jump to #R$F57B until they have all been chosen.
N $F5B5 Show which keys are being used.
@ $F5B5 label=Choose_Controls_ShowKeys
  $F5B5,$05 Call #R$F5CA to show the keys in #COLOUR$C7.
  $F5BA,$05 Call #R$F5CA again to show them in #COLOUR$68.
  $F5BF,$03 Call #R$F5EA to wait for the player to let go of any keys.
  $F5C2,$03 Jump to #R$F52B for the next option.

c $F5C5 Hide Keys
@ $F5C5 label=Hide_Keys
D $F5C5 Hides the keys for the four directions and drop, as the joystick
. replaces them. The ones for tip and hold are still needed.
  $F5C5,$05 Print the first #N$05 keys in #COLOUR($00), and jump to #R$F5CC.

c $F5CA Print Keys
@ $F5CA label=Print_Keys
D $F5CA Prints the keys which are being used, next to what they do.
R $F5CA A Colour to print them in
  $F5CA,$02 There are #N$07 keys.
N $F5CC #R$F5C5 also uses this, for fewer keys.
@ $F5CC label=Print_Keys_Start
  $F5CC,$03 Set the colour (#R$7307).
  $F5CF,$03 Start at #N$590C (attribute buffer).
  $F5D2,$04 Point #REGix at the first key (#R$F5FB).
N $F5D6 Print each key in turn.
@ $F5D6 label=Print_Keys_Loop
  $F5D6,$08 Call #R$EB67 to print this key.
  $F5DE,$02 Move on to the next key.
  $F5E0,$04 Move down two rows.
  $F5E4,$02 Jump to #R$F5D6 until they are all done.
  $F5E6,$03 Call #R$F70A to change the colours of the logos.
  $F5E9,$01 Return.

c $F5EA Wait For Key Release
@ $F5EA label=Wait_KeyRelease
D $F5EA Plays the menu music until no keys are being pressed. This changes
. #R$FC78 for a moment, so that it waits for the opposite of what it normally
. does.
  $F5EA,$05 #HTML(Change the instruction at #R$FC80 to <code>JR NZ</code>.)
  $F5EF,$03 Call #R$FC78 to play the music until the keys have been released.
  $F5F2,$05 #HTML(Change the instruction back to <code>JR Z</code>.)
  $F5F7,$01 Return.

g $F5F8 Controls
@ $F5F8 label=Controls
D $F5F8 Which controls are being pressed (#R$F603).
. #TABLE(default,centre,centre)
. { =h Bit | =h Meaning }
. { #N$00 | Right }
. { #N$01 | Left }
. { #N$02 | Down, or closer }
. { #N$03 | Up, or further away }
. { #N$04 | Drop, which also picks things up }
. { #N$05 | Tip }
. { #N$06 | Hold, which pauses the game and is never stored here }
. TABLE#
B $F5F8,$01

g $F5F9 Key Position
@ $F5F9 label=KeyPosition
D $F5F9 Where to print the next key while the player is redefining them
. (#R$F553).
W $F5F9,$02

g $F5FB Key Definitions
@ $F5FB label=KeyDefinitions
D $F5FB The key for each control, in the same order as the bits at #R$F5F8.
E $F5FB View the equivalent data in;
. #LIST
. { #FLUNKY$D9B6 }
. LIST#
B $F5FB,$01 Right: "#CHR(#PEEK(#PC))".
B $F5FC,$01 Left: "#CHR(#PEEK(#PC))".
B $F5FD,$01 Down: "#CHR(#PEEK(#PC))".
B $F5FE,$01 Up: "#CHR(#PEEK(#PC))".
B $F5FF,$01 Drop: "#CHR(#PEEK(#PC))".
B $F600,$01 Tip: "#CHR(#PEEK(#PC))".
B $F601,$01 Hold: "#CHR(#PEEK(#PC))".

g $F602 Joystick Flag
@ $F602 label=JoystickFlag
D $F602 Whether the player has chosen a Kempston joystick (#N$01) or the
. keyboard (#N$00).
B $F602,$01

c $F603 Read Controls
@ $F603 label=Read_Controls
D $F603 Works out which controls are being pressed, and pauses the game if one
. of them is hold. The keys still work when the joystick isn't being used.
E $F603 View the equivalent code in;
. #LIST
. { #FLUNKY$DA24 }
. LIST#
  $F603,$04 Start with nothing being pressed (#R$F5F8).
  $F607,$06 Jump to #R$F613 if the player hasn't chosen the joystick (#R$F602).
  $F60D,$02 Read the Kempston joystick.
  $F60F,$02,b$01 Keep only the four directions and fire (bits 0-4), which are
. already in the right order.
  $F611,$02 Jump to #R$F62F if the joystick is being used.
N $F613 Only one key counts at a time.
@ $F613 label=Read_Controls_Keyboard
  $F613,$03 Call #R$F640 to see which key is being pressed.
  $F616,$02 Return if there isn't one.
  $F618,$02 Start with the bit for right.
  $F61A,$05 There are #N$07 keys to compare it with (#R$F5FB).
N $F61F See what the key does.
@ $F61F label=Read_Controls_Loop
  $F61F,$03 Jump to #R$F62A if it's this one.
  $F622,$05 Move on to the next key and its bit, and jump to #R$F61F until they
. have all been compared.
  $F627,$03 The key doesn't do anything, so jump to #R$F62F with nothing being
. pressed.
N $F62A The key is one of the controls.
@ $F62A label=Read_Controls_Found
  $F62A,$05 Jump to #R$F633 if it's hold (bit #N$06).
N $F62F Either the joystick or the keyboard has been read.
@ $F62F label=Read_Controls_Store
  $F62F,$03 Set which controls are being pressed (#R$F5F8).
  $F632,$01 Return.
N $F633 The game is paused. First, wait for the player to let go of the key.
@ $F633 label=Read_Controls_WaitForRelease
  $F633,$06 Call #R$F640, and jump to #R$F633 if a key is still being pressed.
N $F639 Any key starts the game again.
@ $F639 label=Read_Controls_WaitForKey
  $F639,$06 Call #R$F640, and jump to #R$F639 if no keys are being pressed.
  $F63F,$01 Return.

c $F640 Read Keyboard
@ $F640 label=Read_Keyboard
D $F640 Finds the first key which is being pressed, ignoring CAPS SHIFT and
. SYMBOL SHIFT.
R $F640 O:A Character for the key, or #N$00 if there isn't one
E $F640 View the equivalent code in;
. #LIST
. { #FLUNKY$D9BB }
. LIST#
  $F640,$03 Start with the row of keys from CAPS SHIFT to "V".
  $F643,$03 Point #REGhl at the characters for each key (#R$F67E).
  $F646,$02 Read the keys.
  $F648,$02 Ignore CAPS SHIFT (bit #N$00).
  $F64A,$02,b$01 Keep only the keys (bits 0-4).
  $F64C,$02,b$01 Flip them, so that any being pressed are set.
  $F64E,$02 Jump to #R$F675 if one is being pressed.
  $F650,$04 Move on to the characters for the next row.
  $F654,$02 There are #N$06 rows before the last one.
N $F656 Try each of these rows in turn.
@ $F656 label=Read_Keyboard_Loop
  $F656,$04 Read the next row of keys.
  $F65A,$02,b$01 Keep only the keys (bits 0-4).
  $F65C,$02,b$01 Flip them, so that any being pressed are set.
  $F65E,$02 Jump to #R$F675 if one is being pressed.
  $F660,$05 Move on to the characters for the next row.
  $F665,$03 Jump to #R$F656 until only the last row is left.
N $F668 The last row is the one with SYMBOL SHIFT in it.
  $F668,$04 Read the last row of keys.
  $F66C,$02 Ignore SYMBOL SHIFT (bit #N$01).
  $F66E,$02,b$01 Keep only the keys (bits 0-4).
  $F670,$02,b$01 Flip them, so that any being pressed are set.
  $F672,$02 Jump to #R$F675 if one is being pressed.
  $F674,$01 Return with #N$00.
N $F675 A key in this row is being pressed, so find out which one it is.
@ $F675 label=Read_Keyboard_FindKey
  $F675,$04 Jump to #R$F67C if it's this one.
  $F679,$03 Move on to the next key and jump to #R$F675.
N $F67C This is the key.
@ $F67C label=Read_Keyboard_Found
  $F67C,$01 Fetch its character.
  $F67D,$01 Return.

b $F67E Keyboard Characters
@ $F67E label=KeyboardCharacters
D $F67E The character for each key, in the order that #R$F640 reads them. The
. first one is CAPS SHIFT and the second one in the last row is SYMBOL SHIFT,
. but these are never used.
E $F67E View the equivalent data in;
. #LIST
. { #FLUNKY$D9FC }
. LIST#
  $F67E,$05 "#STR(#PC,$04,$05)".
L $F67E,$05,$08

c $F6A6 Update High Score
@ $F6A6 label=Update_HighScore
D $F6A6 Writes the score into the text for the main menu, and replaces the high
. score if the player has beaten it.
E $F6A6 View the equivalent code in;
. #LIST
. { #FLUNKY$92B5 }
. LIST#
  $F6A6,$07 Fetch the score (#R$72DD), and point #REGix at where it goes in the
. text (#R$F4F8(#N$F504)).
  $F6AD,$01 Stash the score on the stack.
  $F6AE,$03 Call #R$EB20 to write it.
  $F6B1,$01 Restore the score from the stack.
  $F6B2,$08 Return if it's lower than the high score (#R$72F3).
  $F6BA,$04 Set the high score (#R$72F3) to the score.
  $F6BE,$07 Call #R$EB20 to write it into the text (#R$F4F8(#N$F516)).
  $F6C5,$01 Return.

w $F6C6 Table: Logo Positions
@ $F6C6 label=Table_LogoPositions
D $F6C6 The attribute buffer address of the top-left corner of each logo. There
. are #N$04 on the left of the menu, followed by #N$04 on the right. #R$F6D6
. uses these to draw the logos, and #R$F70A uses them to change their colours.
  $F6C6,$02 #N(#PEEK(#PC)+#PEEK(#PC+$01)*$0100,$04,$04) (attribute buffer).
L $F6C6,$02,$08

c $F6D6 Draw Logos
@ $F6D6 label=Draw_Logos
D $F6D6 Draws all #N$08 of the logos on the main menu.
E $F6D6 Continue on to #R$F70A.
N $F6D6 #PUSHS #POKES$4000,$00,$1B00
. #SIM(start=$F6D6,stop=$F73F)
. #UDGTABLE { #SCR$02,$00,$00,$20,$18(main-menu-logo) } UDGTABLE# #POPS
  $F6D6,$06 Use the logo's tiles (#R$F741) as the character set (#R$72F9).
  $F6DC,$04 Draw them in #COLOUR$00 for now (#R$7307), so that they can't be
. seen.
  $F6E0,$01 Tile numbers are a single byte, so clear #REGd.
  $F6E1,$06 There are #N$08 logos, with their positions at #R$F6C6.
N $F6E7 Draw each logo in turn.
@ $F6E7 label=Draw_Logos_Loop
  $F6E7,$01 Stash the number of logos left on the stack.
  $F6E8,$06 Fetch the position of this logo.
  $F6EE,$02 Start with tile #N$01.
  $F6F0,$02 The logo is #N$06 rows high.
N $F6F2 Draw a row of tiles.
@ $F6F2 label=Draw_Logos_Row
  $F6F2,$02 The logo is #N$09 tiles wide.
N $F6F4 Draw each tile.
@ $F6F4 label=Draw_Logos_Tile
  $F6F4,$03 Call #R$EB67 to print the tile.
  $F6F7,$04 Move on to the next tile and jump to #R$F6F4 until the row is done.
  $F6FB,$01 Stash the tile number on the stack.
  $F6FC,$03 Move down to the start of the next row.
  $F6FF,$01 Restore the tile number from the stack.
  $F700,$03 Jump to #R$F6F2 until all of the rows are done.
  $F703,$04 Move on to the next position.
  $F707,$01 Restore the number of logos left from the stack.
  $F708,$02 Jump to #R$F6E7 until they are all done.

c $F70A Colour Logos
@ $F70A label=Colour_Logos
D $F70A Picks a new colour for each of the logos on the main menu. No logo is
. ever the same colour as the one before it.
N $F70A #PUSHS #POKES$4000,$00,$1B00 #SIM(start=$F6D6,stop=$F70A)
. #POKES$EAE2,$13 #POKES$EAE3,$2B #POKES$F740,$FF #SIM(start=$F70A,stop=$F73F)
. #SCR$02,$00,$00,$20,$18(*lcc1) #POKES$EAE2,$26
. #POKES$EAE3,$56 #POKES$F740,$FF #SIM(start=$F70A,stop=$F73F)
. #SCR$02,$00,$00,$20,$18(*lcc2) #POKES$EAE2,$39
. #POKES$EAE3,$81 #POKES$F740,$FF #SIM(start=$F70A,stop=$F73F)
. #SCR$02,$00,$00,$20,$18(*lcc3) #POKES$EAE2,$4C
. #POKES$EAE3,$AC #POKES$F740,$FF #SIM(start=$F70A,stop=$F73F)
. #SCR$02,$00,$00,$20,$18(*lcc4) #POKES$EAE2,$5F
. #POKES$EAE3,$D7 #POKES$F740,$FF #SIM(start=$F70A,stop=$F73F)
. #SCR$02,$00,$00,$20,$18(*lcc5)
. #UDGTABLE { #FRAMES(lcc1,12;lcc2;lcc3;lcc4;lcc5)(logo-cycle) } UDGTABLE# #POPS
  $F70A,$04 Point #REGix at the logo positions (#R$F6C6).
  $F70E,$02 Clear #REGd, for moving down the screen later.
  $F710,$02 There are #N$08 logos.
N $F712 Colour each logo in turn.
@ $F712 label=Colour_Logos_Loop
  $F712,$01 Stash the number of logos left on the stack.
  $F713,$03 Point #REGhl at the last colour (#R$F740).
  $F716,$02 There are #N$05 colours to pick from.
N $F718 Keep going until the colour is different.
@ $F718 label=Colour_Logos_PickColour
  $F718,$03 Call #R$EAE5 to pick a random number.
  $F71B,$03 Jump to #R$F718 to pick again if it's the same as last time.
  $F71E,$01 Remember it for the next logo.
  $F71F,$05 Turn it into a PAPER colour from #INK$02 to #INK($06), with INK as
. #INK$00.
  $F724,$06 Fetch the position of this logo.
  $F72A,$02 The logo is #N$06 rows high.
N $F72C Colour a row of the logo.
@ $F72C label=Colour_Logos_Row
  $F72C,$02 The logo is #N$09 characters wide.
N $F72E Colour each character.
@ $F72E label=Colour_Logos_Character
  $F72E,$04 Write the colour to each character in the row.
  $F732,$03 Move down to the start of the next row.
  $F735,$03 Jump to #R$F72C until all of the rows are done.
  $F738,$04 Move on to the next position.
  $F73C,$01 Restore the number of logos left from the stack.
  $F73D,$02 Jump to #R$F712 until they are all done.
  $F73F,$01 Return.

g $F740 Last Logo Colour
@ $F740 label=LastLogoColour
D $F740 The random number for the colour of the last logo (#R$F70A), so that the
. next one can be different.
B $F740,$01

b $F741 Graphics: Logo
@ $F741 label=Graphics_Logo
D $F741 The tiles for the logo on the main menu (#R$F6D6). Tile #N$00 is never
. drawn.
N $F741 #UDGARRAY9,$47,$04($F749-$F8F1-$08)(trap-door-logo)
  $F741,$08 #N((#PC-$F741)/$08): #UDG(#PC)
L $F741,$08,$37,$02

c $F8F9 Set Pending Sound
@ $F8F9 label=Set_PendingSound
D $F8F9 Chooses a sound, which #R$F9AF plays later. Only one sound can be
. waiting, and the first one to be chosen is kept unless the new one has bit
. #N$07 set.
R $F8F9 A Sound number, with bit 7 set to replace any sound which is already waiting
E $F8F9 View the equivalent code in;
. #LIST
. { #FLUNKY$D899 }
. LIST#
  $F8F9,$04 Jump to #R$F901 if this sound doesn't have to be played (bit #N$07).
  $F8FD,$03 Set the pending sound (#R$7309).
  $F900,$01 Return.
N $F901 This sound can only be used if there isn't one waiting already.
@ $F901 label=Set_PendingSound_TestWaiting
  $F901,$01 Stash the sound number on the stack.
  $F902,$06 Jump to #R$F90D if a sound is already waiting (#R$7309).
  $F908,$01 Restore the sound number from the stack.
  $F909,$03 Set the pending sound (#R$7309).
  $F90C,$01 Return.
N $F90D Keep the sound which is already waiting.
@ $F90D label=Set_PendingSound_Ignore
  $F90D,$01 Restore the sound number from the stack.
  $F90E,$01 Return.

b $F90F Sound Data
@ $F90F label=SoundData
D $F90F Eight bytes for each sound, starting with sound #N$01. #R$F9AF plays
. them.
. #TABLE(default,centre,centre)
. { =h Byte | =h Meaning }
. { #N$00 | Number of passes }
. { #N$01 | Number of pulses in each pass }
. { #N$02 | How long the speaker is off in the first pulse }
. { #N$03 | How long the speaker is on in the first pulse }
. { #N$04 | Change in the time on after each pulse }
. { #N$05 | Change in the time off after each pulse }
. { #N$06 | High byte of the address of some noise, or #N$80 for none }
. { #N$07 | Unused }
. TABLE#
E $F90F View the equivalent data in;
. #LIST
. { #FLUNKY$D8AE }
. LIST#
  $F90F,$08 Sound #N$01: a point of the bonus being added to the score
. (#R$AEF7).
  $F917,$08 Sound #N$02: the bonus is about to be paid (#R$AED6).
  $F91F,$08 Sound #N$03: unused.
  $F927,$08 Sound #N$04: something landing in a container (#R$B3B7).
  $F92F,$08 Sound #N$05: the trap door opening (#R$EE0B).
  $F937,$08 Sound #N$06: the trap door closing (#R$EDE8).
  $F93F,$08 Sound #N$07: something landing anywhere else (#R$B409).
  $F947,$08 Sound #N$08: the ghost coming through the trap door (#R$BDAD).
  $F94F,$08 Sound #N$09: the screen flashing (#R$EA62).
  $F957,$08 Sound #N$0A: a new message (#R$E294). The number of pulses is
. changed for each note.
  $F95F,$08 Sound #N$0B: running out of time (#R$AC6D).
  $F967,$08 Sound #N$0C: the dumb waiter (#R$ADF6) or the weight (#R$AFE3)
. moving.
  $F96F,$08 Sound #N$0D: Drutt moving (#R$D234, #R$D2B1 and #R$D2FB).
  $F977,$08 Sound #N$0E: the weight landing (#R$B062 and #R$B130), or the
. crusher landing (#R$CC8B).
  $F97F,$08 Sound #N$0F: a plant growing (#R$CEB8).
  $F987,$08 Sound #N$10: something being pushed (#R$F00B and #R$F0BF).
  $F98F,$08 Sound #N$11: an eyeball being crushed (#R$CC18), or Drutt eating a
. worm (#R$D06C and #R$D229).
  $F997,$08 Sound #N$12: the mobile flamer moving (#R$C635).
  $F99F,$08 Sound #N$13: the mobile flamer getting ready to move (#R$C71E and
. #R$C732).
  $F9A7,$08 Sound #N$14: the mobile flamer shooting a flame (#R$C3D7).

c $F9AF Play Pending Sound
@ $F9AF label=Play_PendingSound
D $F9AF Plays the pending sound, if there is one. Everything else stops until it
. has finished.
E $F9AF View the equivalent code in;
. #LIST
. { #FLUNKY$D956 }
. LIST#
  $F9AF,$03 Fetch the pending sound (#R$7309).
  $F9B2,$02,b$01 Remove bit 7, which only matters to #R$F8F9.
  $F9B4,$01 Return if there isn't a sound to play.
  $F9B5,$02 Stash #REGix on the stack.
  $F9B7,$04 Each sound uses #N$08 bytes.
  $F9BB,$04 There is no sound waiting now (#R$7309).
  $F9BF,$07 Point #REGix at the data for this sound. Sounds are numbered from
. #N($01), so this counts from #N$08 bytes before #R$F90F.
  $F9C6,$03 Fetch the number of passes.
N $F9C9 Every pass starts with the same length of pulse.
@ $F9C9 label=Play_PendingSound_Pass
  $F9C9,$03 Fetch the number of pulses.
  $F9CC,$06 Fetch how long the speaker is off and on for.
  $F9D2,$03 Fetch the high byte of the noise address. The low byte isn't set, so
. it's whatever #REGl already was.
N $F9D5 Each pulse turns the speaker on for a while, and then off again.
@ $F9D5 label=Play_PendingSound_Pulse
  $F9D5,$01 Stash the pulse and pass counters on the stack.
  $F9D6,$03 Keep the border the same colour (#R$EA6C).
  $F9D9,$04 Turn the speaker on.
  $F9DD,$01 Fetch how long it stays on.
N $F9DE Leave the speaker on.
@ $F9DE label=Play_PendingSound_On
  $F9DE,$03 Wait for that long.
  $F9E1,$04 Jump to #R$F9F3 if this sound doesn't have any noise.
  $F9E5,$02 Fetch the next byte of noise, which is part of the ROM.
N $F9E7 Leave the speaker on for longer. This is different for every pulse,
. which makes the sound rough.
@ $F9E7 label=Play_PendingSound_Noise
  $F9E7,$0C Wait for as long as the byte says.
N $F9F3 This is the second part of the pulse.
@ $F9F3 label=Play_PendingSound_TurnOff
  $F9F3,$04 Turn the speaker off.
  $F9F7,$01 Fetch how long it stays off.
N $F9F8 Leave the speaker off.
@ $F9F8 label=Play_PendingSound_Off
  $F9F8,$03 Wait for that long.
  $F9FB,$05 Change how long the speaker is on for next time.
  $FA00,$05 Change how long the speaker is off for next time.
  $FA05,$01 Restore the pulse and pass counters from the stack.
  $FA06,$02 Jump to #R$F9D5 until all of the pulses are done.
  $FA08,$03 Jump to #R$F9C9 until all of the passes are done.
  $FA0B,$02 Restore #REGix from the stack.
  $FA0D,$01 Return.

b $FA0E Buffer: Saved Game
@ $FA0E label=Buffer_SavedGame
D $FA0E The entities and the game state as they were at the start, saved by
. #R$AFA9. #R$AB31 copies them back for each new game.
  $FA0E,$01CE The entities (#R$8EE9).
  $FBDC,$01 Unused.
  $FBDD,$3A The game state (#R$72AE).

u $FC17
  $FC17,$55

c $FC6C Play Menu Music
@ $FC6C label=Play_MenuMusic
@ $FC6C org=$FC6C
D $FC6C Starts the menu music from the beginning, and plays it until a key is
. pressed. #R$AAB3 copies all of the music code here from #R$6F04.
E $FC6C Continue on to #R$FC78.
N $FC6C #HTML(#PUSHS #AUDIO1,$FC6C,$FCAB(menu-music.wav) #POPS)
  $FC6C,$06 Start channel one (#R$FC87) at #R$FE3B.
  $FC72,$06 Start channel two (#R$FC8B) at #R$FF19.

c $FC78 Wait For Key With Menu Music
@ $FC78 label=Wait_KeyWithMenuMusic
D $FC78 Plays the menu music, from wherever it had got to, until a key is
. pressed. #R$F5EA changes the instruction at #R$FC80, to wait until no keys are
. being pressed instead.
  $FC78,$01 Disable interrupts.
N $FC79 The keyboard is only read between notes.
@ $FC79 label=Wait_KeyWithMenuMusic_Loop
  $FC79,$03 Call #R$FCB3 to play the next note.
  $FC7C,$04 Call #SKOOLKID$028E(KEY_SCAN), which returns #N$FF in #REGe if no
. keys are being pressed.
@ $FC80 label=Wait_KeyWithMenuMusic_TestKeys
  $FC80,$02 Jump to #R$FC79 if no keys are being pressed.
  $FC82,$01 No operation.
  $FC83,$01 Return.

g $FC84 Menu Music State
@ $FC84 label=MenuMusic_CurrentNote_ChannelOne
D $FC84 Where the menu music has got to. Channel one plays notes and drums, and
. channel two plays notes. While channel one is playing a drum, the note in
. channel two is how the drum sounds instead.
B $FC84,$01 The current note in channel one.
@ $FC85 label=MenuMusic_CurrentNote_ChannelTwo
B $FC85,$01 The current note in channel two.
@ $FC86 label=MenuMusic_BorderColour
B $FC86,$01 The colour of the border while the music plays, which is always
. #INK(#PEEK(#PC)).
@ $FC87 label=Pointer_MenuMusic_ChannelOne
W $FC87,$02 The position in channel one (#R$FE3B).
@ $FC89 label=Pointer_MenuMusic_ChannelOne_Repeat
W $FC89,$02 Where channel one repeats from.
@ $FC8B label=Pointer_MenuMusic_ChannelTwo
W $FC8B,$02 The position in channel two (#R$FF19).
@ $FC8D label=Pointer_MenuMusic_ChannelTwo_Repeat
W $FC8D,$02 Where channel two repeats from.
@ $FC8F label=MenuMusic_Speed
B $FC8F,$01 The speed of the music, where a higher number is faster.

c $FC90 Fetch Next Note
@ $FC90 label=Fetch_NextNote
D $FC90 Moves a channel on to its next note, and goes back to where it repeats
. from after the last one.
R $FC90 HL Address of the channel's position (#R$FC87 or #R$FC8B)
R $FC90 O:A The note
  $FC90,$03 Fetch the position of the last note.
  $FC93,$01 Move on to the next one.
N $FC94 #R$FCAB also comes here, to fetch the note at the repeat position.
@ $FC94 label=Fetch_NextNote_Fetch
  $FC94,$01 Fetch the note.
  $FC95,$04 Jump to #R$FCAB if this is the end of the music (#N$40).
  $FC99,$03 Store the new position.
  $FC9C,$01 Return.

c $FC9D Convert Note
@ $FC9D label=Convert_Note
D $FC9D Looks up the pitch of a note.
R $FC9D HL Address of the note
R $FC9D O:A Note number, where bit 7 is set for a drum
R $FC9D O:E The same as A
R $FC9D O:H Pitch of the note
R $FC9D O:L Always 1, so that the channel starts straight away
  $FC9D,$03 Fetch the note, and add #N($0C), as the lowest one is #N$F4.
  $FCA0,$06 The pitches are at #R$FD40.
  $FCA6,$02 Fetch the pitch.
  $FCA8,$02 The channel starts straight away.
  $FCAA,$01 Return.

c $FCAB Repeat Channel
@ $FCAB label=Repeat_Channel
D $FCAB Sends a channel back to where it repeats from.
R $FCAB HL Address of the second byte of the channel's position
  $FCAB,$04 Fetch where the channel repeats from, which is stored after its
. position.
  $FCAF,$02 Point #REGhl back at the channel's position.
  $FCB1,$02 Jump to #R$FC94 to fetch the note.

c $FCB3 Play Next Note
@ $FCB3 label=Play_NextNote
D $FCB3 Plays the next note of the menu music. The speaker can only play one
. thing at a time, so this switches between the two channels quickly enough for
. both to be heard.
  $FCB3,$09 Call #R$FC90 to fetch the next note for channel one, and store it at
. #R$FC84.
  $FCBC,$09 Call #R$FC90 to fetch the next note for channel two, and store it at
. #R$FC85.
  $FCC5,$06 Call #R$FC9D to find the pitch of the note in channel one.
  $FCCB,$05 Jump to #R$FD76 if it's a drum.
  $FCD0,$01 Stash the pitch for channel one on the stack.
  $FCD1,$06 Call #R$FC9D to find the pitch of the note in channel two.
  $FCD7,$01 Restore the pitch for channel one from the stack.
  $FCD8,$04 Jump to #R$FCE0 if channel two is playing a note (the pitch isn't
. #N$01).
  $FCDC,$04 Jump to #R$FD22 if channel one is resting as well.
N $FCE0 At least one of the channels is playing something.
@ $FCE0 label=Play_NextNote_Start
  $FCE0,$06 Fetch the speed of the music (#R$FC8F), which sets the length of the
. note.
  $FCE6,$07 Start both channels with the speaker off, and keep the border the
. same colour (#R$FC86). Channel one uses #REGa and channel two uses #REGa'.
  $FCED,$02 Keep the pitch for channel one in #REGixh.
  $FCEF,$02 Bit #N$04 is the speaker.
N $FCF1 Each time around this loop takes the same time, whichever way it goes.
@ $FCF1 label=Play_NextNote_Loop
  $FCF1,$02 Use up some time.
N $FCF3 Channel one has its turn first.
@ $FCF3 label=Play_NextNote_ChannelOne
  $FCF3,$01 Switch to channel one.
  $FCF4,$01 Count down to its next change.
  $FCF5,$02 Send channel one to the speaker.
  $FCF7,$02 Jump to #R$FD10 if it isn't time for channel one to change.
  $FCF9,$02 Start counting down from the pitch again.
  $FCFB,$01 Turn the speaker on or off for channel one.
  $FCFC,$01 Switch to channel two.
  $FCFD,$04 Jump to #R$FD17 if it isn't time for channel two to change.
N $FD01 Channel two is changing.
@ $FD01 label=Play_NextNote_ChangeChannelTwo
  $FD01,$02 Send channel two to the speaker.
  $FD03,$01 Start counting down from the pitch again.
  $FD04,$01 Turn the speaker on or off for channel two.
  $FD05,$02 Jump to #R$FCF1 until this part of the note is done.
  $FD07,$04 Jump to #R$FCF3 until the whole note is done.
  $FD0B,$01 Return.

u $FD0C
D $FD0C Nothing uses this text.
T $FD0C,$04 "#STR(#PC,$04,$04)".

c $FD10 Play Channel Two
@ $FD10 label=Play_ChannelTwo
D $FD10 Gives channel two its turn, when channel one isn't changing (#R$FCB3).
  $FD10,$02 This never jumps, and only uses up some time.
  $FD12,$01 Switch to channel two.
  $FD13,$04 Jump to #R$FD01 if it's time for channel two to change.
N $FD17 Channel two isn't changing.
@ $FD17 label=Play_ChannelTwo_NoChange
  $FD17,$02 Send channel two to the speaker.
  $FD19,$02 Use up some time.
  $FD1B,$02 Jump to #R$FCF1 until this part of the note is done.
  $FD1D,$04 Jump to #R$FCF3 until the whole note is done.
  $FD21,$01 Return.

c $FD22 Play Rest
@ $FD22 label=Play_Rest
D $FD22 Waits for the length of a note, as neither channel is playing anything.
  $FD22,$05 Work out the length of a note from the speed of the music (#R$FC8F).
N $FD27 #R$FD76 also uses this, for the gaps in a drum.
@ $FD27 label=Play_Rest_Start
  $FD27,$02 Stash the length and #REGaf on the stack.
  $FD29,$02 Each part of the rest is #N($0100,$04,$04) loops long.
N $FD2B Nothing here has any effect, as it only shifts part of the ROM.
@ $FD2B label=Play_Rest_Loop
  $FD2B,$0E Use up some time, and jump to #R$FD2B until this part is done.
  $FD39,$04 Jump to #R$FD2B until the whole rest is done.
  $FD3D,$02 Restore #REGaf and the length from the stack.
  $FD3F,$01 Return.

b $FD40 Table: Note Pitches
@ $FD40 label=Table_NotePitches
D $FD40 The pitch of each note, from the lowest to the highest. These are how
. long to wait before turning the speaker on or off, so lower numbers are higher
. notes. The last one is a rest.
  $FD40,$35,$0C
  $FD75,$01 Rest.

c $FD76 Play Drum
@ $FD76 label=Play_Drum
D $FD76 Plays a drum instead of a pair of notes. Most of the drums are made of
. four parts, and each part is either noise or silence.
R $FD76 A Type of drum: #N$FF for noise all the way through, #N$C0 for a falling sound, or anything else for four parts
  $FD76,$06 Fetch how the noise sounds from channel two (#R$FC85).
  $FD7C,$03 Call #R$FD99 to work out the length of the drum.
  $FD7F,$04 Jump to #R$FDAE if this drum is all noise (#N$FF).
  $FD83,$05 Jump to #R$FDEB if this is the falling drum (#N$C0).
  $FD88,$02 There are #N$04 parts.
  $FD8A,$01 Each part is a quarter of the length.
  $FD8B,$04 Skip the first four bits, as the parts are in bits #N$03 to #N$00.
N $FD8F Play each part in turn.
@ $FD8F label=Play_Drum_Part
  $FD8F,$01 Fetch the bit for this part.
  $FD90,$03 If it's set, call #R$FDAE to play some noise.
  $FD93,$03 If it's reset, call #R$FD27 to wait.
  $FD96,$02 Jump to #R$FD8F until all of the parts are done.
  $FD98,$01 Return.

c $FD99 Calculate Drum Length
@ $FD99 label=Calculate_DrumLength
D $FD99 Works out how long a drum lasts, from the speed of the music.
R $FD99 O:B Length of the whole drum
R $FD99 O:C The same as B
R $FD99 O:E Length of a quarter of the drum, which is at least 1
  $FD99,$01 Stash the type of drum on the stack.
  $FD9A,$06 Work out the length from the speed of the music (#R$FC8F).
  $FDA0,$07 Divide it by four.
  $FDA7,$05 Use #N$01 if that leaves nothing.
N $FDAC The length is ready.
@ $FDAC label=Calculate_DrumLength_Return
  $FDAC,$01 Restore the type of drum from the stack.
  $FDAD,$01 Return.

c $FDAE Play Noise
@ $FDAE label=Play_Noise
D $FDAE Makes some noise for a drum. This uses the bytes of the ROM from
. #N($03E8,$04,$04) onwards to turn the speaker on and off.
R $FDAE C Length of the noise
R $FDAE D Pattern of eight bits, where the speaker only changes on the bits which are set
  $FDAE,$03 Stash #REGaf, #REGhl and the length on the stack.
  $FDB1,$03 Keep the border the same colour (#R$FC86).
  $FDB4,$02 Each part of the noise is #N($0100,$04,$04) loops long.
  $FDB6,$03 Point #REGhl at the ROM.
N $FDB9 The pattern repeats after every eight loops.
@ $FDB9 label=Play_Noise_Loop
  $FDB9,$05 Jump to #R$FDDD if the speaker doesn't change this time.
  $FDBE,$01 Move on to the next byte of the ROM.
  $FDBF,$05 Jump to #R$FDD9 if bit #N$00 of it isn't set.
  $FDC4,$02 Turn the speaker on.
M $FDC6,$04 Use up some time, as the second of these undoes the first.
  $FDC6,$02,b$01 Flip bits 0, 1 and 7.
  $FDC8,$02,b$01 Flip them back.
N $FDCA The speaker is either on or off by now.
@ $FDCA label=Play_Noise_Output
  $FDCA,$02 Send it to the speaker.
N $FDCC #R$FDDD also comes here, without changing the speaker.
@ $FDCC label=Play_Noise_Next
  $FDCC,$05 Jump to #R$FDB9 until this part of the noise is done.
  $FDD1,$04 Jump to #R$FDB9 until all of the noise is done.
  $FDD5,$03 Restore the length, #REGhl and #REGaf from the stack.
  $FDD8,$01 Return.
N $FDD9 The bit from the ROM isn't set.
@ $FDD9 label=Play_Noise_Off
  $FDD9,$02 Turn the speaker off.
  $FDDB,$02 Jump to #R$FDCA.
N $FDDD The speaker stays as it is.
@ $FDDD label=Play_Noise_NoChange
  $FDDD,$0C Use up as much time as changing the speaker would. None of these
. jumps are ever taken.
  $FDE9,$02 Jump to #R$FDCC.

c $FDEB Play Falling Drum
@ $FDEB label=Play_FallingDrum
D $FDEB Plays a drum which quickly falls in pitch, using a series of very short
. beeps.
R $FDEB B Length of the drum
  $FDEB,$0A Look up how many beeps to use for this length (#R$FE23).
  $FDF5,$03 Start with a very high pitch.
N $FDF8 Play each beep in turn.
@ $FDF8 label=Play_FallingDrum_Loop
  $FDF8,$01 Stash the number of beeps left on the stack.
  $FDF9,$03 Each beep is as short as possible.
  $FDFC,$01 Stash the pitch on the stack.
  $FDFD,$03 Call #R$FE0A to play the beep.
  $FE00,$01 Restore the pitch from the stack.
  $FE01,$05 Make the next beep lower.
  $FE06,$01 Restore the number of beeps left from the stack.
  $FE07,$02 Jump to #R$FDF8 until all of the beeps are done.
  $FE09,$01 Return.

c $FE0A Play Drum Beep
@ $FE0A label=Play_DrumBeep
D $FE0A Plays one beep of the falling drum. This does the same as the start of
. #SKOOLKID$03B5(BEEPER), and then jumps into the middle of it, so that the
. border is the right colour.
R $FE0A DE Length of the beep
R $FE0A HL Pitch of the beep
  $FE0A,$05 Divide the low byte of the pitch by four, keeping the original in
. #REGa.
  $FE0F,$01 Flip the original, as this is how much of the delay to skip.
  $FE10,$02,b$01 Keep only the remainder (bits 0-1).
  $FE12,$09 Point #REGix at the place in #SKOOLKID$03B5(BEEPER) which gives the
. right delay.
  $FE1B,$03 Keep the border the same colour (#R$FC86).
  $FE1E,$03 Call #SKOOLKID$03B5(BEEPER), after the part that sets the border.
  $FE21,$01 Disable interrupts, as #SKOOLKID$03B5(BEEPER) enables them.
  $FE22,$01 Return.

b $FE23 Table: Falling Drum Beeps
@ $FE23 label=Table_FallingDrumBeeps
D $FE23 How many beeps #R$FDEB plays for each length of drum, starting from a
. length of #N$00.
  $FE23,$18

b $FE3B Menu Music: Channel One
@ $FE3B label=MenuMusic_ChannelOne
@ $FE3B org=$FE3B
D $FE3B The notes and drums for channel one. #R$FC9D turns the notes into
. pitches.
. #TABLE(default,centre,centre)
. { =h Byte | =h Meaning }
. { #N$F4-#N$FF | The lowest notes }
. { #N$00-#N$28 | The rest of the notes }
. { #N$29 | Rest }
. { #N$40 | End of the music }
. { #N$B4 | Falling drum }
. { #N$E5 | Drum with noise in the last quarter }
. { #N$EC | Drum with noise in the first quarter }
. { #N$F3 | Drum which is all noise }
. TABLE#
  $FE3B,$01 Unused, as #R$FC90 moves on before it fetches a note.
N $FE3C This part is only played once.
  $FE3C,$10
N $FE4C The music repeats from here.
@ $FE4C label=MenuMusic_ChannelOne_Repeat
  $FE4C,$20,$10
N $FE6C #R$FC87 points here until #R$FC6C sends the channel back to its start.
@ $FE6C label=MenuMusic_ChannelOne_InitialPosition
  $FE6C,$AC,$10
  $FF18,$01 Terminator.

b $FF19 Menu Music: Channel Two
@ $FF19 label=MenuMusic_ChannelTwo
D $FF19 The notes for channel two, in the same format as #R$FE3B. When channel
. one plays a drum, the byte here is the pattern for its noise (#R$FDAE).
  $FF19,$01 Unused, as #R$FC90 moves on before it fetches a note.
N $FF1A This part is only played once.
  $FF1A,$10
N $FF2A The music repeats from here.
@ $FF2A label=MenuMusic_ChannelTwo_Repeat
  $FF2A,$20,$10
N $FF4A #R$FC8B points here until #R$FC6C sends the channel back to its start.
@ $FF4A label=MenuMusic_ChannelTwo_InitialPosition
  $FF4A,$AC,$10
  $FFF6,$01 Terminator.
N $FFF7 This is the copy of #R$728E(#N$728F).
T $FFF7,$08 "#STR(#PC,$04,$08)".
  $FFFF,$01
