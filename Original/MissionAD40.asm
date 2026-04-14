* MissionAD 2000 by Per Jonsson & Buster Blom © DeadZoft 1995/96
* TODO:
*       FIXA EV. OPTIMERINGAR, skriv ut olika poäng på olika frames, bör spara en del på A500!

*       JANNE TODO: AV/på LJUD
*                   pause & styra med knappar
*                   fixa triggern för joyen (på uppsläppet)
*                   music av på? (naaaa..)




* (Spr hight = 21, when duck add 11 ypos hight = 9 )

		;OUTPUT	mission:Mission
		OUTPUT	hd1:spel/BountyHunter/BountyHunter

		opt	o+,w-

		incdir	include:
		include	exec/exec.i
		include	exec/exec_lib.i
		include	graphics/graphics_lib.i
		include	graphics/gfxbase.i
		include	hardware/custom.i
		include	dos/dos.i
		include	dos/dos_lib.i
		include	mission.i		;myincludes

LIB		MACRO
		move.l	\2_Base,a6
		jsr	_LVO\1(a6)
		ENDM

PUTBP		MACRO
		lea	\1,a0	;initcop
		move.l	#\2,d0
		move.w	d0,6(a0)
		swap	d0
		move.w	d0,2(a0)
		ENDM

		section	code,code

		include	devpac:examples/easystart.i

Start:		move.l	$4.w,Sys_Base
		bsr	OpenLibraries
		bsr	OpenView
		move.w	#-1,New_Level_Flag
		bsr	Intro

.vbwait		cmp.b	#$00,$dff006
		bne.s	.vbwait
		move.l	#Copper,$dff080
		clr.w	$dff088

		bsr	Main
		bsr	CloseView
		bsr	UnLoadLevel
		bsr	CloseLibraries
.rts		clr.l	d0
		rts

OpenLibraries:	move.l	#37,d0
		lea	DosName,a1
		LIB	OpenLibrary,Sys
		move.l	d0,Dos_Base
		beq.s	.error
.error		rts
CloseLibraries:	move.l	Dos_Base,a1
		LIB	CloseLibrary,Sys
		rts

OpenView:		PUTBP	IntroCopper1,Pic1
		PUTBP	IntroCopper3,Pic2
		PUTBP	IntroCopper5,Pic3
		PUTBP	IntroCopper2,Pic4
		PUTBP	IntroCopper4,Pic4+64
		PUTBP	IntroCopper6,Pic4+128

		PUTBP	copper1,Pic1
		PUTBP	copper3,Pic2
		PUTBP	copper5,Pic3

		PUTBP	copper2,Pic4
		PUTBP	copper4,Pic4+64
		PUTBP	copper6,Pic4+128

		PUTBP	InfoCop1,InfoFrame
		PUTBP	InfoCop2,InfoFrame2
		PUTBP	InfoCop3,InfoFrame3
		PUTBP	InfoCop4,InfoFrame4

		PUTBP	LoadCopper1,Pic1
		PUTBP	LoadCopper2,Pic2

		lea	SpriteData,a5
		move.l	spr_Left(a5),d0
		move.l	d0,spr_CurSprite(a5)
		lea	SpritePtr,a0
		move.w	d0,6(a0)
		swap	d0
		move.w	d0,2(a0)

		move.l	#37,d0
		lea	GfxName,a1
		LIB	OpenLibrary,Sys
		move.l	d0,Gfx_Base
		beq.s	.error
		move.l	d0,a0

		move.l	gb_ActiView(a0),WB_View

		sub.l	a1,a1
		LIB	LoadView,Gfx
		LIB	WaitTOF,Gfx
		LIB	WaitTOF,Gfx

		move.l	$dff01c,Interna
		or.l	#$80008000,Interna
		move.l	#$7fff7fff,$dff09a
		;move.w	#$0020,$dff096
		move.w	#$4711,$dff142

;.vbwait		cmp.b	#$00,$dff006
;		bne.s	.vbwait
;		move.l	#IntroCopper,$dff080
;		;move.l	#Copper,$dff080
;		clr.w	$dff088
;		
		clr.l	d0
		rts
.error		move.l	#-1,d0
		rts

CloseView:	move.l	Interna,$dff09a
		move.w	#$8020,$dff096
		move.l	WB_View,a1
		LIB	LoadView,Gfx
		LIB	WaitTOF,Gfx
		LIB	WaitTOF,Gfx
		move.l	Gfx_Base,a1
		move.l	gb_copinit(a1),$dff080
		LIB	CloseLibrary,Sys
		clr.l	d0
		rts

Main:		cmp.b	#$ff,$dff006
		bne.s	Main

;.pause		btst	#2,$dff016
;		bne.s	.justtest
;		lea	SpriteData,a5
;		move.w	MouseX,spr_XPos(a5)
;		move.w	MouseY,spr_YPos(a5)

;.justtest	
		
		tst.w	Quit
		beq.s	.ok
		bra.s	.quit
.ok
		tst.w	New_Level_Flag
		beq.s	.nonewlevel
		bsr	LoadNextLevel
		beq.s	.nonewlevel
		bra.s	.end
.nonewlevel	;bsr	PrintXY

		bsr	GetJoystick
		bsr	TestMark
		bsr	NewClearScreen
		bsr	TestRullband
		bsr	TestNextScreen
		bsr	TestWalls
		bsr	TestJumpFall
		bsr	MoveGubbe
		bsr	TestCollision
		bsr	TestWallExplosion
		bsr	TestExplosion
		bsr	TestShoot
		bsr	MoveEnemies
		bsr	PrintPoints
		;bsr	ShowPosition
		bsr	Misc
		bsr	GetKeys
		bsr	PlaySound

		tst.w	Quit
		bne.s	.end

		;btst	#6,$bfe001
		;bne	Main
		bra	Main
.end		jsr	P61_End
.quit		move.w	#$8200,$dff096
		rts

PlaySound:	tst.w	SoundCounter
		bne	.nosound
		move.w	Sound,d0
		clr.l	d1
		moveq.l	#7,d7	
.loop		btst	d1,d0
		bne.s	.play
		addq.w	#$1,d1
		dbf	d7,.loop

		lea	$dff0d0,a6	;not workin satisfying!
		move.w	#1,$4(a6)		;ptr length
		move.w	#$8208,$dff096	;put on channel 1
.rts		rts

.play		lea	Sounds,a0
		lsl.w	#4,d1
		add.l	d1,a0

		lea	$dff0d0,a6	;not workin satisfying!
		move.l	sound_Pointer(a0),(a6)	;ptr to smpl.data
		move.w	sound_Length(a0),$4(a6)	;ptr length
		move.w	sound_Volume(a0),$8(a6)	;volume
		move.w	sound_Period(a0),$6(a6)	;period
		move.w	sound_Wait(a0),SoundCounter
		clr.w	Sound		

;		move.b	$dff006,d0
;		add.b	#2,d0
;.wait		cmp.b	$dff006,d0
;		bne.s	.wait

		move.w	#$8208,$dff096	;put on channel 1

;		move.b	$dff006,d0
;		add.b	#2,d0
;.wait2		cmp.b	$dff006,d0
;		bne.s	.wait2
		clr.w	Sound
		rts
.nosound		sub.w	#1,SoundCounter
		rts

SoundCounter:	ds.w	1
		even

Misc:		cmp.w	#0,Time
		beq.s	.nomoretime
		sub.w	#1,Time		

.nomoretime	tst.w	GameOver
		beq.s	.nogameover
		bsr	GameOverMain
		tst.w	Quit
		bne.s	.nogameover
		bsr	Outro
		bsr	Intro
.nogameover	rts

GetKeys:		moveq	#0,d0
		or.b	#$40,$bfee01
		and.b	#$bf,$bfee01
		move.b	$bfec01,d0
		beq	.rts

.escape		cmp.b	#$74,d0		;escape
		bne.s	.left
		move.w	#-1,GameOver
		clr.b	$bfec01
		rts
		
.left		rts
		cmp.b	#$a4,d0
		bne.s	.right
		addq.w	#1,Lives		
		clr.b	$bfec01
		rts

.right		cmp.b	#$a0,d0
		bne.s	.rts
		subq.w	#1,Lives		

.rts		clr.b	$bfec01
		rts

GetKeys2:		moveq	#0,d0
		or.b	#$40,$bfee01
		and.b	#$bf,$bfee01
		move.b	$bfec01,d0
		beq	.rts

.escape		cmp.b	#$74,d0		;escape
		bne.s	.rts
		move.w	#-1,Quit
.rts		clr.b	$bfec01
		rts



GameOverMain:	jsr	P61_End
		move.w	#44,MusicStartPos
		moveq.l	#1,d0
		move.l	#MusicIntroDat,a0
		move.l	#MusicIntroSam,a1
		move.w	#4-1,Channels
		jsr	P61_Init

		clr.w	Quit
		move.b	#64+64,GameOverSprite+1
		move.b	#72+64,GameOverSprite+113
		move.b	#80+64,GameOverSprite+225
		move.b	#88+64,GameOverSprite+337

		move.b	#144+12,GameOverSprite+2
		move.b	#144+12,GameOverSprite+114
		move.b	#144+12,GameOverSprite+226
		move.b	#144+12,GameOverSprite+338

		move.b	#100+44,GameOverSprite
		move.b	#100+44,GameOverSprite+112
		move.b	#100+44,GameOverSprite+224
		move.b	#100+44,GameOverSprite+336

		PUTBP	SpritePtr,GameOverSprite
		PUTBP	SpritePtr+8,GameOverSprite+112
		PUTBP	SpritePtr+16,GameOverSprite+224
		PUTBP	SpritePtr+24,GameOverSprite+336

.loop0		btst	#7,$bfe001	;firebutton
		beq.s	.loop0


.loop		cmp.b	#$ff,$dff006
		bne.s	.loop

		bsr	NewClearScreen
		bsr	TestRullband	;!!!!!!????????????????
		bsr	GetKeys2
		bsr	MoveEnemies
		tst.w	Quit
		bne.s	.quit
		btst	#7,$bfe001	;firebutton
		bne.s	.loop
.quit		jsr	P61_End
		clr.l	Current_Level		;Reset all the values!
		move.w	#-1,New_Level_Flag
		clr.w	GameOver
		clr.w	TextPointer

		clr.w	Explosion
		clr.w	exp_XPos
		clr.w	exp_YPos
		clr.w	WallExplosion
		clr.w	wexp_XPos
		clr.w	wexp_YPos
		clr.w	wexp_Speed
		clr.w	StartXPos
		clr.w	StartYPos

		clr.w	PresentsCounter
		clr.w	ColorCounter1
		clr.w	ColorCounter2
		clr.w	ColorPointer
		clr.w	PicCounter
		clr.w	PicChose
		clr.w	TextXPos
		clr.w	TextYPos
		clr.w	TextPointer
		clr.w	Undead
		clr.w	Points
		clr.w	Time
		clr.b	TextSpeed


		clr.w	SpritePtr+2	;cleara sprpos
		clr.w	SpritePtr+6	;cleara sprpos
		clr.w	SpritePtr+10	;cleara sprpos
		clr.w	SpritePtr+14	;cleara sprpos
		clr.w	SpritePtr+18	;cleara sprpos
		clr.w	SpritePtr+22	;cleara sprpos
		clr.w	SpritePtr+26	;cleara sprpos
		clr.w	SpritePtr+30	;cleara sprpos


		move.w	#-1,OldIntro
		rts

PrintXY:		clr.l	d0
		;move.w	MouseX,d0
		;move.b	FirePower,d0

		lea	SpriteData,a5
		move.w	spr_XPos(a5),d0

PrintTest:	bsr	HexToDec	;dec is in d0-d4
		lea	InfoFrame2,a1
		add.l	#426,a1		;? add to right pointpos
		bsr	Print

		clr.l	d0
		;move.w	MouseY,d0		
		lea	SpriteData,a5
		move.w	spr_YPos(a5),d0
		bsr	HexToDec	;dec is in d0-d4
		lea	InfoFrame2,a1
		add.l	#432,a1		;? add to right pointpos
		bsr	Print
		rts

TestRullband:	clr.l	d0		;justatestforrullband!!!
		clr.l	d1		;Funkar hyffsat!!!
		lea	SpriteData,a5
		move.w	spr_XPos(a5),d0
		bpl.s	.ok
		clr.l	d0

.ok		move.w	spr_YPos(a5),d1
		add.w	spr_Hight(a5),d1
		lsr.w	#3,d0
		lsr.w	#3,d1
		mulu	#40,d1
		move.l	CurScreen,a0
		move.l	screen_Map(a0),a0
		add.w	#20,a0		;add 20 grime header + 4 bytes for the adder ****
		add.w	d0,d1
		;add.w	#2,d1		;4 bytes !!!!!!!!!!!!!!
		lsl.w	#1,d1
		move.w	0(a0,d1.w),d0	;get right mappice
		move.w	2(a0,d1.w),d2
		move.w	4(a0,d1.w),d3	;get right mappice
		cmp.w	#1240,d0		;pis 1240 left | 1241 = right
		beq.s	.left
		cmp.w	#1240,d2		;pis 1240 left | 1241 = right
		beq.s	.left
		cmp.w	#1240,d3		;pis 1240 left | 1241 = right
		beq.s	.left
		cmp.w	#1241,d0		;pis 1240 left | 1241 = right
		beq.s	.right
		cmp.w	#1241,d2		;pis 1240 left | 1241 = right
		beq.s	.right
		cmp.w	#1241,d3		;pis 1240 left | 1241 = right
		beq.s	.right
		rts
.left		subq.w	#2,spr_XPos(a5)
		rts
.right		addq.w	#2,spr_XPos(a5)
.rts		rts

TestMark:		clr.l	d3
		lea	SpriteData,a5
		move.w	spr_SpriteCnt(a5),d0
		move.l	spr_FeetMasks(a5),a2	;get calculated feetmasks
		lsl.w	#1,d0
		move.w	(a2,d0.w),d3

		;move.w	d3,Kuken+10

		;clr.l	d0
		;clr.l	d1
		;clr.l	d2
		;clr.l	d4
		;clr.l	d5
		;clr.l	d6
		;clr.l	d7
		
		lea	MarkMask,a0	;get maskpic for background
		move.w	spr_XPos(a5),d0
		add.w	#16,d0		;test!!!!!!!!! look at move.b -2(a0)...
		move.w	d0,d2
		lsr.w	#3,d0		;get right screenbyte
		
		move.w	spr_YPos(a5),d1
		add.w	spr_Hight(a5),d1	;add to under feet
		lsl.w	#6,d1		;* screenwwidth 64 bytes
		add.l	d0,d1		;right byte under sprite in screen

		and.l	#$7,d2		;rol value in d2
		rol.l	#$8,d3		;feetmask in d3
		ror.l	d2,d3		;ror d3 to get right pos
		move.b	-2(a0,d1.w),d4	;background in d4 
		lsl.l	#$8,d4
		move.b	-1(a0,d1.w),d4
		lsl.l	#$8,d4
		move.b	0(a0,d1.w),d4	;3 bytes of background in d4

		add.l	#64,a0		;add to next row
		move.b	-2(a0,d1.w),d5	;background in d5
		lsl.l	#$8,d5		;to check if passing mark
		move.b	-1(a0,d1.w),d5
		lsl.l	#$8,d5
		move.b	0(a0,d1.w),d5	;3 bytes of background in d4

		add.l	#64,a0		;add to next row
		move.b	-2(a0,d1.w),d6	;background in d6
		lsl.l	#$8,d6
		move.b	-1(a0,d1.w),d6
		lsl.l	#$8,d6
		move.b	0(a0,d1.w),d6	;3 bytes of background in d4

		add.l	#64,a0		;add to next row
		move.b	-2(a0,d1.w),d7	;background in d7
		lsl.l	#$8,d7
		move.b	-1(a0,d1.w),d7
		lsl.l	#$8,d7
		move.b	0(a0,d1.w),d7	;3 bytes of background in d4

		move.l	d3,d1
		move.w	Fall,d0	;save d0 it's a counter
		clr.w	Fall	;clear it temporarly
		and.l	d4,d3	;check if feet on ground row 1
		bne.s	.teststartpos	;if feet on ground let it be cleard & testa startpositioner om man dör

		move.l	d1,d3
		and.l	d5,d3	;check if feet on ground row 2
		beq.s	.tst2	;if feet on ground let it be cleard & rts
		move.w	#1,Fall
		rts
.tst2		move.l	d1,d3
		and.l	d6,d3	;check if feet on ground row 3
		beq.s	.tst3	;if feet on ground let it be cleard & rts
		move.w	#5,Fall
		rts
.tst3		move.l	d1,d3
		and.l	d7,d3	;check if feet on ground row 4
		beq.s	.cont	;if feet on ground let it be cleard & rts
		move.w	#8,Fall
		rts

.cont		move.w	d0,Fall
		tst.w	d0
		bne.s	.rts
		move.w	#1,Fall
.rts		rts
.teststartpos	tst.w	StartXPos
		bne.s	.nonewstartpos
		move.w	spr_YPos(a5),StartYPos
		move.w	spr_XPos(a5),StartXPos
.nonewstartpos	rts

TestWalls:	clr.l	d3
		move.w	spr_SpriteCnt(a5),d0
		move.l	spr_FeetMasks(a5),a2	;get calculated feetmasks
		lsl.w	#1,d0
		move.w	(a2,d0.w),d3

		move.w	d3,Kuken+2

		;clr.l	d1
		;clr.l	d2
		;clr.l	d4

		lea	WallMask,a0
		move.w	spr_XPos(a5),d0		;get xpos
		add.w	#16,d0			;test look at move.b -2(a0)...
		;bpl.s	.nominus
		;clr.w	d0
.nominus		add.w	spr_XAdd(a5),d0		;add xadden to position
		move.w	d0,d2
		lsr.w	#3,d0		;get right byte

		move.w	spr_YPos(a5),d1
		cmp.w	#0-21,d1		;TEST!!!!! A little fix to nextscreenroutine
		bne.s	.nofix
		addq.w	#1,d1

.nofix		add.w	spr_Hight(a5),d1
		subq.w	#1,d1		;sub 1 to get ON feet
		lsl.w	#6,d1		;multiply screenwidth
		add.l	d0,d1		;right byte under sprite in screen

		and.l	#$7,d2		;rol value in d2
		lsl.l	#$8,d3		;feetmask in d3
		lsr.l	d2,d3		;ror d3 to get right pos
		move.b	-2(a0,d1.w),d4	;background in d4
		lsl.l	#$8,d4		;ORG is 0(a0-1(a0
		move.b	-1(a0,d1.w),d4
		lsl.l	#$8,d4
		move.b	0(a0,d1.w),d4	;get 3 bytes of backgrd
		and.l	d4,d3		;check collision
		move.w	d3,Kuken+10
		tst.l	d3
		beq.s	.oktomove
		clr.w	spr_XAdd(a5)	;clr adder no move
.oktomove		rts

TestCollision:	lea	$dff000,a6	;WORKING!!!!
		;move.w	#%0011101010101010,clxcon(a6)
		;clr.w	d2
		;;bset	#13,d2	or sprite 2 & 3
		;bset	#12,d2
		;bset	#11,d2
		;bset	#6,d2
		;bset	#5,d2
		;bset	#0,d2
		move.w	#$1861,clxcon(a6)
		;move.w	d2,clxcon(a6)
		move.w	clxdat(a6),d1

		btst	#2,d1
		beq.s	.nohitinwall
		move.w	d1,-(sp)
		bsr	TestFireWall
		move.w	(sp)+,d1

.nohitinwall	btst	#5,d1	;tst färg 8 i playf 2 hit sprite 2
		beq.s	.nohitingubb

		move.w	d1,-(sp)
		bsr	TestSprCollision
		move.w	(sp)+,d1

.nohitingubb	btst	#6,d1
		beq.s	.rts
		move.w	d1,-(sp)
		bsr	TestFireEnemies
		move.w	(sp)+,d1
.rts		rts

TestFireEnemies:	tst.w	Fire
		beq	.rts
		move.l	CurScreen,a0
		move.l	screen_Enemies(a0),a0	;get screenenemies
		move.l	CurWeapon,a1	;get pointer to weapon in a1

.testfireloop	btst	#enemy_BFlag_Dead,enemy_Flags(a0)
		bne	.testnext
		cmp.b	#enemy_Type_Enemy,enemy_Type(a0)
		bne	.testnext
		move.w	fire_XPos(a1),d0	;sprites xpos
		move.w	d0,d1		;copy xpos to d1
		add.w	#16,d1		;addera spritebredden		
		move.w	enemy_XPos(a0),d2	;enemies xpos
		cmp.w	d0,d2		;testa om lägre
		ble.s	.testrightside	;om högre testa om på vänstersidan
		cmp.w	d1,d2		;testa om högre
		bhi	.testnext		;om lägre nästa enemy

.testrightside	move.w	enemy_Width(a0),d3	;get enemywidth
		subq.w	#1,d3		;subtrahera blitterword
		lsl.w	#4,d3		;x 16
		add.w	d3,d2		;addera bredd till xpos
		cmp.w	d0,d2		;testa om x pos inside bob
		ble	.testnext		;om högre testa nästa

.testypos		move.w	fire_YPos(a1),d0		;spr ypos in d0
		move.w	d0,d1		;copy to d1
		add.w	fire_Hight(a1),d1	;add hight to d1
		move.w	enemy_YPos(a0),d2	;get enemy ypos
		cmp.w	d0,d2		;testa om lägre
		ble.s	.testbottom	;om högre testa undersida
		cmp.w	d1,d2		;testa om högre
		bhi	.testnext

.testbottom	move.w	enemy_Hight(a0),d3
		add.w	d3,d2
		cmp.w	d0,d2
		ble	.testnext

		bset	#enemy_BFlag_Hit,enemy_Flags(a0)
		subq.w	#1,enemy_Hits(a0)
		;move.l	#Sound.WallShoot,Sound
		or.w	#B_WallShoot,Sound

		tst.w	enemy_Hits(a0)
		bne.s	.nodead
		bset	#enemy_BFlag_Dead,enemy_Flags(a0)
		move.w	enemy_XPos(a0),exp_XPos
		move.w	enemy_YPos(a0),exp_YPos
		move.w	#15,Explosion
		move.b	enemy_TypeData(a0),d0
		and.l	#$ff,d0
		add.w	d0,Points
		;move.l	#Sound.DieEnemy,Sound
		or.w	#B_DieEnemy,Sound

		move.l	CurScreen,a3
		addq.w	#1,screen_Kills(a3)

.nodead		move.w	fire_XPos(a1),wexp_XPos
		move.w	fire_YPos(a1),wexp_YPos
		move.w	#9,WallExplosion

.rts2		clr.w	Fire
		clr.w	fire_MoveCount(a1)
		clr.w	fire_XPos(a1)
		clr.w	fire_YPos(a1)
.rts		rts
.testnext		move.l	enemy_Next(a0),a0
		cmp.l	#0,a0
		bne	.testfireloop
		rts

TestFireWall:	move.l	CurWeapon,a1
		move.w	fire_XPos(a1),wexp_XPos
		move.w	fire_YPos(a1),wexp_YPos
		move.w	#9,WallExplosion
		;move.l	#Sound.WallShoot,Sound
		or.w	#B_WallShoot,Sound

		clr.w	Fire
		clr.w	fire_MoveCount(a1)
		clr.w	fire_XPos(a1)
		clr.w	fire_YPos(a1)
		rts

TestSprCollision:	btst	#5,d1		;test if sprite 1 hit col8 pfd2
		beq	.rts
		move.l	CurScreen,a0
		move.l	screen_Enemies(a0),a0
		lea	SpriteData,a5

		clr.l	d4
		clr.l	d5
		tst.w	Duck
		beq.s	.testspriteloop
		moveq.w	#11,d4	;spr add from ypos when duck (10?)
		moveq.w	#9,d5	;spr hight when duck		

.testspriteloop	btst	#enemy_BFlag_Dead,enemy_Flags(a0)
		bne.s	.testnext
		move.w	spr_XPos(a5),d0	;sprites xpos
		move.w	d0,d1		;copy xpos to d1
		add.w	#16,d1		;addera spritebredden		
		move.w	enemy_XPos(a0),d2	;enemies xpos
		cmp.w	d0,d2		;testa om lägre
		ble.s	.testrightside	;om högre testa om på vänstersidan
		cmp.w	d1,d2		;testa om högre
		bhi.s	.testnext		;om lägre nästa enemy

.testrightside	move.w	enemy_Width(a0),d3	;get enemywidth
		subq.w	#1,d3		;subtrahera blitterword
		lsl.w	#4,d3		;x 16
		add.w	d3,d2		;addera bredd till xpos
		cmp.w	d0,d2		;testa om x pos inside bob
		ble.s	.testnext		;om högre testa nästa

.testypos		move.w	spr_YPos(a5),d0	;spr ypos in d0
		add.w	d4,d0		;addera 11 if ducking (inte säker på om det är rätt siffra???)
		move.w	d0,d1		;copy to d1
		add.w	spr_Hight(a5),d1	;add hight to d1
		sub.w	d5,d1		;subba 9 if ducking (inte säker på att det är rätt siffra??)
		move.w	enemy_YPos(a0),d2	;get enemy ypos
		cmp.w	d0,d2		;testa om lägre
		ble.s	.testbottom	;om högre testa undersida
		cmp.w	d1,d2		;testa om högre
		bhi.s	.testnext

.testbottom	move.w	enemy_Hight(a0),d3
		add.w	d3,d2
		cmp.w	d0,d2
		ble.s	.testnext
		bra.s	TestEnemyTypes		;ok we found right bob
						;-""- but test all of them, but bugs on the right side coz of the length of the bob.
.testnext		move.l	enemy_Next(a0),a0
		cmp.l	#0,a0
		bne.s	.testspriteloop
.rts		rts

TestEnemyTypes:	;current enemy in a0, sprite in a5 
		move.b	enemy_Type(a0),d0	;get enemy type in d0
		move.b	enemy_TypeData(a0),d1	;get data in d1

		cmp.b	#enemy_Type_Enemy,d0
		beq.s	.enemy		;ordinary enemy
		cmp.b	#enemy_Type_Hurt,d0
		beq.s	.hurt		;odödlig enemy
		cmp.b	#enemy_Type_FollowX,d0
		beq	.followx		;spr follow in xled
		cmp.b	#enemy_Type_FollowY,d0
		beq	.followy		;spr follow in yled
		cmp.b	#enemy_Type_Ride,d0
		beq	.ride		;spr ride on top
		cmp.b	#enemy_Type_Ridenfollow,d0
		beq	.ridenfollow	;spr ride on top and follow in x & y pos
		cmp.b	#enemy_Type_Exit,d0
		beq	.nextlevel
		cmp.b	#enemy_Type_Jump,d0
		beq	.jump
		cmp.b	#enemy_Type_Coin,d0
		beq	.coin
		cmp.b	#enemy_Type_Health,d0
		beq	.health
		cmp.b	#enemy_Type_Shield,d0
		beq	.shield
		cmp.b	#enemy_Type_Firepower,d0
		beq	.firepower
		rts
.enemy
.hurt		tst.w	Undead
		bne.s	.nolives
		subq.w	#1,Lives
		;move.l	#Sound.BountyDie,Sound
		or.w	#B_BountyDie,Sound
		move.w	spr_XPos(a5),exp_XPos
		move.w	spr_YPos(a5),exp_YPos
		move.w	#2*60,Undead
		move.w	#15,Explosion
		move.w	StartXPos,spr_XPos(a5)
		move.w	StartYPos,spr_YPos(a5)
		cmp.w	#-1,Lives
		bne.s	.nolives
		move.w	#-1,GameOver
.nolives		rts

.followx		ext.w	d1		;type data in d1, here add/sub value for sprite
		add.w	d1,spr_XPos(a5)	;add to spr xpos.
		rts

.followy		ext.w	d1		;type data in d1, here add/sub value for sprite
		add.w	d1,spr_YPos(a5)	;add to spr ypos.
		clr.w	Fall
		tst.w	StartYPos
		bne.s	.nostarty
		move.w	spr_YPos(a5),StartYPos
.nostarty		tst.w	StartXPos
		bne.s	.rts3
		move.w	spr_XPos(a5),StartXPos
.rts3		rts

.ride		move.w	spr_YPos(a5),d4	;move sprpos to d4
		add.w	spr_Hight(a5),d4	;get actual pos for spritefeet
		;sub.w	#10,d4		;******
		sub.w	enemy_Hight(a0),d4
		cmp.w	enemy_YPos(a0),d4
		bge.s	.noride		;if spr over then ride else noride
		move.w	enemy_YPos(a0),d4	;get enemy ypos in d4
		sub.w	spr_Hight(a5),d4	:sub spr hight
		move.b	enemy_Direction(a0),d5
		addq.w	#$1,d4
		cmp.b	#DIR_UP,d5
		bne.s	.notup
		subq.w	#$2,d4
.notup		move.w	d4,spr_YPos(a5)	;move pos to sprite
		move.w	#1,Ride
		clr.w	Fall
.noride		rts

.ridenfollow	move.w	spr_YPos(a5),d4	;move sprpos to d4
		add.w	spr_Hight(a5),d4	;get actual pos for spritefeet
		sub.w	enemy_Hight(a0),d4
		cmp.w	enemy_YPos(a0),d4
		bge.s	.noride2		;if spr over then ride else noride
		move.w	enemy_YPos(a0),d4	;get enemy ypos in d4
		sub.w	spr_Hight(a5),d4	:sub spr hight
		move.b	enemy_Direction(a0),d5
		addq.w	#$1,spr_XPos(a5)
		cmp.b	#DIR_LEFT,d5
		bne.s	.noleft
		subq.w	#$2,spr_XPos(a5)
.noleft		move.w	d4,spr_YPos(a5)	;move pos to sprite
		move.w	#1,Ride
		clr.w	Fall
.noride2		rts

.nextlevel	move.w	#-1,New_Level_Flag
		rts

.jump		move.w	#1,Jump
		rts
.coin		add.w	d1,Points
		bset	#enemy_BFlag_Dead,enemy_Flags(a0)
		;move.l	#Sound.GetCoin,Sound
		or.w	#B_GetCoin,Sound
		rts
.health		add.w	d1,Lives	
		bset	#enemy_BFlag_Dead,enemy_Flags(a0)
		;move.l	#Sound.GetHealth,Sound
		or.w	#B_GetHealth,Sound
		rts
.shield		bset	#enemy_BFlag_Dead,enemy_Flags(a0)
		rts
.firepower	bset	#enemy_BFlag_Dead,enemy_Flags(a0)
		rts

TestJumpFall:	lea	SpriteData,a5
		tst.w	Jump		;jump = flag and counter
		beq.s	.testfall		;if 0 then no jump
		move.l	spr_JumpTable(a5),a0
		move.w	Jump,d0
		cmp.w	spr_JumpAntal(a5),d0
		beq.s	.nomorejump
		lsl.w	#1,d0
		move.w	(a0,d0.w),d1	;get right jumpvalue
		add.w	d1,spr_YPos(a5)
		add.w	#1,Jump
		;move.l	#Sound.Jump,Sound
		or.w	#B_Jump,Sound
.rts		rts
.nomorejump	clr.w	Jump
		rts

.testfall		tst.w	Fall
		beq.s	.rts
		move.l	spr_FallTable(a5),a0
		move.w	Fall,d0
		cmp.w	spr_FallAntal(a5),d0
		beq.s	.contfall		;continue fall without table
		lsl.w	#1,d0
		move.w	(a0,d0.w),d1	;get right jumpvalue
		add.w	d1,spr_YPos(a5)
		add.w	#1,Fall
		rts
.contfall		addq.w	#$4,spr_YPos(a5)
		tst.w	StartYPos
		bne.s	.nostarty
		move.w	spr_YPos(a5),StartYPos
.nostarty		tst.w	StartXPos
		bne.s	.rts3
		move.w	spr_XPos(a5),StartXPos
.rts3		rts

TestShoot:	tst.w	Fire
		beq	.nofire
		tst.l	CurWeapon
		beq	.nofire
		lea	SpriteData,a5
		move.l	CurWeapon,a2	;firestruct in a2

		tst.w	fire_XPos(a2)	;if empty first time
		bne.s	.notfirst
		tst.w	fire_YPos(a2)
		bne.s	.notfirst
		or.w	#B_Shot,Sound

		move.w	spr_XPos(a5),fire_XPos(a2)	;fill in right startvalues
		move.w	fire_RelX(a2),d0
		add.w	d0,fire_XPos(a2)
		move.w	spr_YPos(a5),fire_YPos(a2)
		move.w	fire_RelY(a2),d0
		add.w	d0,fire_YPos(a2)
		move.w	spr_Direction(a5),fire_Direction(a2)

		tst.w	Duck
		beq.s	.notfirst
		add.w	#9,fire_YPos(a2)

.notfirst		move.l	fire_MoveTable(a2),a0
		move.w	fire_MoveCount(a2),d0
		cmp.w	fire_TableAntal(a2),d0
		bne.s	.ok
		clr.w	Fire
		clr.w	fire_MoveCount(a2)
		clr.w	fire_XPos(a2)
		clr.w	fire_YPos(a2)
		rts
.ok		lsl.w	#1,d0
		move.w	(a0,d0.w),d1	;get right addvalue
		tst.w	fire_Direction(a2)
		beq.s	.add
		sub.w	d1,fire_XPos(a2)
		move.l	fire_Left(a2),a0	;startptr to spriteanim
		bra.s	.goon
.add		add.w	d1,fire_XPos(a2)
		move.l	fire_Right(a2),a0	;startptr to spriteanim

.goon		tst.w	fire_AnimAntal(a2)	;OBS!!don't know if working correct!!!!
		beq.s	.noanim

		sub.w	#1,fire_AnimSpeedCnt(a2)
		tst.w	fire_AnimSpeedCnt(a2)	;nödvändig?
		bne.s	.noanim
		move.w	fire_AnimSpeed(a2),fire_AnimSpeedCnt(a2)		

		move.w	fire_AnimCnt(a2),d0
		cmp.w	fire_AnimAntal(a2),d0
		bne.s	.moreanims
		clr.w	fire_AnimCnt(a2)

.moreanims	clr.l	d0
		clr.l	d1
		move.w	fire_AnimCnt(a2),d1
		move.w	fire_Hight(a2),d0
		lsl.w	#2,d0	;* to get right pos in anim
		add.w	#8,d0	;add ctrlword
		mulu	d1,d0
		add.w	d0,a0
		add.w	#1,fire_AnimCnt(a2)

.noanim		move.w	fire_XPos(a2),d1
		add.w	#(64*2),d1
		move.w	d1,d0
		lsr.w	#1,d1
		move.b	d1,1(a0)
		bclr	#$0,3(a0)
		btst	#$0,d0
		beq.s	.cont
		bset	#$0,3(a0)
.cont		move.w	fire_YPos(a2),d0
		add.w	#44,d0
		move.b	d0,(a0)

		add.w	fire_Hight(a2),d0
		move.b	d0,2(a0)

		move.l	a0,d0
		lea	FirePtr,a0
		move.w	d0,6(a0)
		swap	d0
		move.w	d0,2(a0)
		add.w	#1,fire_MoveCount(a2)
		rts
.nofire		lea	FirePtr,a0
		clr.l	d0		;clear sprite when no fire
		move.w	d0,6(a0)
		move.w	d0,2(a0)
		rts

TestNextScreen:	lea	SpriteData,a5
		move.w	spr_XPos(a5),d0
		move.w	spr_YPos(a5),d1
		cmp.w	#320-6,d0
		bge.s	.nextright
		cmp.w	#0-10,d0	;0 = orginal
		ble	.nextleft
		cmp.w	#0-21,d1	;24 orginal
		beq	.rts
		cmp.w	#0-21,d1	;24 orginal
		ble	.nextup
		cmp.w	#200-21,d1	;subs 21 spr_hight
		bge	.nextdown
.rts		rts

.nextright	clr.w	SpritePtr+2	;cleara sprpos
		clr.w	SpritePtr+6	;cleara sprpos
		clr.w	SpritePtr+10	;cleara sprpos
		clr.w	SpritePtr+14	;cleara sprpos

		move.l	Level1,a0
		move.l	level_Screens(a0),a1
		move.l	CurScreenNr,d1
		addq.l	#1,d1
		move.l	d1,CurScreenNr
		lsl.l	#2,d1
		add.l	d1,a1
		move.l	(a1),CurScreen
		move.w	#0,spr_XPos(a5)	;1=orginal
		clr.w	StartXPos
		clr.w	StartYPos
		move.l	CurWeapon,a3
		clr.w	fire_YPos(a3)
		move.w	#1,WallExplosion
		bsr	ClearBobScreen
		bsr	PrintScreen
		bsr	FixMasks
		bra	Main

.nextleft		clr.w	SpritePtr+2	;cleara sprpos
		clr.w	SpritePtr+6	;cleara sprpos
		clr.w	SpritePtr+10	;cleara sprpos
		clr.w	SpritePtr+14	;cleara sprpos

		move.l	Level1,a0
		move.l	level_Screens(a0),a1
		move.l	CurScreenNr,d1
		subq.l	#1,d1
		move.l	d1,CurScreenNr
		lsl.l	#2,d1
		add.l	d1,a1
		move.l	(a1),CurScreen
		move.w	#320-16,spr_XPos(a5)
		clr.w	StartXPos
		clr.w	StartYPos
		move.l	CurWeapon,a3
		clr.w	fire_YPos(a3)
		move.w	#1,WallExplosion
		bsr	ClearBobScreen
		bsr	PrintScreen
		bsr	FixMasks
		bra	Main

.nextup		clr.w	SpritePtr+2	;cleara sprpos
		clr.w	SpritePtr+6	;cleara sprpos
		clr.w	SpritePtr+10	;cleara sprpos
		clr.w	SpritePtr+14	;cleara sprpos

		move.l	Level1,a0
		move.l	level_Screens(a0),a1
		move.w	level_XSize(a0),d2
		move.l	CurScreenNr,d1
		sub.w	d2,d1
		move.l	d1,CurScreenNr
		lsl.l	#2,d1
		add.l	d1,a1
		move.l	(a1),CurScreen
		add.w	#200-1,spr_YPos(a5)	;#200 orginalet
		clr.w	StartXPos
		clr.w	StartYPos
		move.l	CurWeapon,a3
		clr.w	fire_YPos(a3)
		move.w	#1,WallExplosion
		bsr	ClearBobScreen
		bsr	PrintScreen
		bsr	FixMasks
		bra	Main

.nextdown		clr.w	SpritePtr+2	;cleara sprpos
		clr.w	SpritePtr+6	;cleara sprpos
		clr.w	SpritePtr+10	;cleara sprpos
		clr.w	SpritePtr+14	;cleara sprpos

		move.l	Level1,a0
		move.l	level_Screens(a0),a1
		move.w	level_XSize(a0),d2
		move.l	CurScreenNr,d1
		add.w	d2,d1
		move.l	d1,CurScreenNr
		lsl.l	#2,d1
		add.l	d1,a1
		move.l	(a1),CurScreen
		sub.w	#200-2,spr_YPos(a5)
		clr.w	StartXPos
		clr.w	StartYPos
		move.l	CurWeapon,a3
		clr.w	fire_YPos(a3)
		move.w	#1,WallExplosion
		bsr	ClearBobScreen
		bsr	PrintScreen
		bsr	FixMasks
		bra	Main

GetJoystick:	lea	SpriteData,a5
		btst	#7,$bfe001	;firebutton
		bne.s	.nofire

		tst.b	FirePower
		bmi.s	.testfirepow
		sub.b	#2,FirePower
.testfirepow	tst.b	FirePower
		bmi.s	.nofire
		
		move.w	#-1,Fire
		move.l	spr_RightFire(a5),spr_CurSprite(a5)
		tst.w	spr_Direction(a5)
		beq.s	.nofire
		move.l	spr_LeftFire(a5),spr_CurSprite(a5)

.nofire		cmp.b	#126,FirePower
		bge.s	.firefull
		add.b	#1,FirePower

.firefull		clr.w	Duck
		lea	$dff000,a6
		move.w	joy1dat(a6),d0
		move.w	d0,d1
		lsr.w	#1,d1
		eor.w	d0,d1

		btst	#1,d0
		bne.s	.right
		btst	#9,d0
		bne.s	.left
		btst	#8,d1
		bne.s	.forward
		btst	#0,d1
		bne	.down
		rts

.right		tst.w	spr_Direction(a5)
		beq.s	.right2	
		addq.w	#3,spr_XPos(a5)
.right2		clr.w	spr_Direction(a5)
		move.w	spr_Speed(a5),spr_XAdd(a5)
		move.l	spr_Right(a5),spr_CurSprite(a5)
		move.l	#FeetMaskRight,spr_FeetMasks(a5)
		tst.w	Fire
		beq.s	.norightfire
		move.l	spr_RightFire(a5),spr_CurSprite(a5)
.norightfire	btst	#8,d1
		bne.s	.forward
		rts

.left		tst.w	spr_Direction(a5)
		bne.s	.left2
		subq.w	#3,spr_XPos(a5)
.left2		move.w	#-1,spr_Direction(a5)
		move.w	spr_Speed(a5),spr_XAdd(a5)
		neg.w	spr_XAdd(a5)
		move.l	spr_Left(a5),spr_CurSprite(a5)
		move.l	#FeetMaskLeft,spr_FeetMasks(a5)
		tst.w	Fire
		beq.s	.noleftfire
		move.l	spr_LeftFire(a5),spr_CurSprite(a5)
.noleftfire	btst	#8,d1
		bne.s	.forward
		rts

.forward		tst.w	Fall
		bne.s	.rts
		tst.w	Jump
		bne.s	.rts
		move.w	#1,Jump
.rts		rts
.down		move.w	#-1,Duck	;set ducking flag
		rts

MoveGubbe:	tst.w	Undead
		beq.s	.alive
		lea	SpriteCopCols,a0
		not.w	6(a0)
		not.w	10(a0)
		not.w	14(a0)
		sub.w	#1,Undead

.alive		lea	SpriteData,a5
		move.l	spr_CurSprite(a5),a1
		tst.w	Duck
		beq.s	.noduck
		clr.l	d0
		move.l	spr_DuckRight(a5),a1
		tst.w	spr_Direction(a5)
		beq.s	.showsprite3
		move.l	spr_DuckLeft(a5),a1
		bra.s	.showsprite3

.noduck		move.w	spr_XAdd(a5),d0
		beq.s	.showsprite
		tst.w	Ride
		bne.s	.addsprcnt
		tst.w	Jump
		bne.s	.showsprite
		tst.w	Fall
		bne.s	.showsprite
.addsprcnt	add.w	#1,spr_SpriteCnt(a5)
		and.w	#$f,spr_SpriteCnt(a5)
		cmp.w	#4,spr_SpriteCnt(a5)
		bne.s	.nostep1
		;move.l	#Sound.Step,Sound
		or.w	#B_Step,Sound
.nostep1		cmp.w	#12,spr_SpriteCnt(a5)
		bne.s	.showsprite
		;move.l	#Sound.Step,Sound
		or.w	#B_Step,Sound

.showsprite	add.w	d0,spr_XPos(a5)
		move.w	spr_SpriteCnt(a5),d0

.showsprite2	lsl.l	#8,d0		;mulu 4096*spritenr
		add.l	d0,a1
.showsprite3	move.l	a1,a0

		move.w	spr_XPos(a5),d0
		add.w	#(64*2),d0
		move.w	d0,d1
		lsr.w	#1,d0
		move.b	d0,1(a0)
		move.b	d0,129(a0)
		bclr	#$0,3(a0)
		bclr	#$0,131(a0)
		btst	#$0,d1
		beq.s	.cont
		bset	#$0,3(a0)
		bset	#$0,131(a0)
.cont
		bset	#$7,131(a0)		;attached

		move.w	spr_YPos(a5),d0
		add.w	#44,d0
		move.b	d0,(a0)		;spr 0
		move.b	d0,128(a0)	;spr 1 att

		add.w	spr_Hight(a5),d0
		move.b	d0,2(a0)		;spr 0
		move.b	d0,130(a0)	;spr 1

		move.l	a0,d0
		lea	SpritePtr,a1
		move.w	d0,6(a1)
		swap	d0
		move.w	d0,2(a1)
		swap	d0
		add.l	#128,d0

		move.w	d0,14(a1)
		swap	d0
		move.w	d0,10(a1)

.rts		clr.w	spr_XAdd(a5)
		clr.w	Ride
		rts

MoveEnemies:	lea	$dff000,a6
		move.l	CurScreen,a0
		move.l	screen_Enemies(a0),a0

.getcounter	btst	#enemy_BFlag_Dead,enemy_Flags(a0)
		bne.s	.getnext
		move.w	enemy_TableCnt(a0),d0
		move.l	enemy_Movetable(a0),a1
		cmp.l	#0,a1
		beq.s	.notags		;beq to blit

		bsr	TestTags
.notags		bsr	BlitEnemies

.getnext		move.l	enemy_Next(a0),a0
		cmp.l	#0,a0
		bne.s	.getcounter
		rts

TestTags:		move.w	(a1,d0.w),d1	;get tag from table
		cmp.w	#EN_SEEK,d1	;check whitch command.
		bne	.noseek

		move.w	2(a1,d0.w),d2	;wanted xpos
		move.w	4(a1,d0.w),d3	;wanted ypos
		move.w	enemy_XPos(a0),d0	;get x & y pos.
		move.w	enemy_YPos(a0),d1
		cmp.w	d0,d2	;compare wanted loc with actual
		beq.s	.cont2
		ble.s	.cont1	;if higher sub to x pos
		move.w	enemy_AddX(a0),d4
		add.w	d4,enemy_XPos(a0)
		move.b	#DIR_RIGHT,enemy_Direction(a0)
.cont1		cmp.w	d0,d2		
		bge.s	.cont2    
		move.w	enemy_AddX(a0),d4
		neg.w	d4
		add.w	d4,enemy_XPos(a0)
		move.b	#DIR_LEFT,enemy_Direction(a0)
.cont2		cmp.w	d1,d3	;compare wanted loc with actual
		beq.s	.cont4
		ble.s	.cont3
		move.w	enemy_AddY(a0),d4
		add.w	d4,enemy_YPos(a0)
		move.b	#DIR_DOWN,enemy_Direction(a0)
.cont3		cmp.w	d1,d3
		bge.s	.cont4
		move.w	enemy_AddY(a0),d4
		neg.w	d4
		add.w	d4,enemy_YPos(a0)
		move.b	#DIR_UP,enemy_Direction(a0)
.cont4		cmp.w	d0,d2
		bne.s	.cont5		;dont continue on tagtable
		cmp.w	d1,d3
		bne.s	.cont5
		addq.w	#$6,enemy_TableCnt(a0)	;ok to continue
.cont5		rts

.noseek		cmp.w	#EN_MVSPEED,d1
		bne.s	.nosetspeed
		move.w	2(a1,d0.w),enemy_AddX(a0)
		move.w	4(a1,d0.w),enemy_AddY(a0)
		addq.w	#$6,enemy_TableCnt(a0)
		rts

.nosetspeed	cmp.w	#EN_MOVE,d1
		bne.s	.nosetpos
		move.w	2(a1,d0.w),enemy_XPos(a0)
		move.w	4(a1,d0.w),enemy_YPos(a0)
		addq.w	#$6,enemy_TableCnt(a0)
		addq.w	#$6,d0
		bra	TestTags
		rts

.nosetpos		cmp.w	#EN_ANIM,d1
		bne.s	.nofixanim
		move.w	2(a1,d0.w),enemy_StartFrame(a0)
		move.w	4(a1,d0.w),enemy_Frames(a0)
		clr.w	enemy_CurrFrame(a0)
		clr.w	enemy_SpeedCnt(a0)
		addq.w	#$6,enemy_TableCnt(a0)
		rts

.nofixanim	cmp.w	#EN_ANSPEED,d1
		bne.s	.nosetanimspeed
		move.w	2(a1,d0.w),enemy_SpeedAnim(a0)
		move.w	4(a1,d0.w),enemy_CurrFrame(a0)
		addq.w	#$6,enemy_TableCnt(a0)
		rts

.nosetanimspeed	cmp.w	#EN_WAIT,d1
		bne.s	.nosetwait
		tst.w	4(a1,d0.w)
		bne.s	.subcounter
		move.w	2(a1,d0.w),4(a1,d0.w)
.subcounter	subq.w	#1,4(a1,d0.w)
		tst.w	4(a1,d0.w)
		bne.s	.rts
		addq.w	#$6,enemy_TableCnt(a0)
.rts		rts

.nosetwait	cmp.w	#EN_EXPLODE,d1
		bne.s	.noexplode
		addq.w	#$6,enemy_TableCnt(a0)
		move.w	enemy_XPos(a0),exp_XPos
		move.w	enemy_YPos(a0),exp_YPos
		move.w	#15,Explosion
		;move.l	#Sound.DieEnemy,Sound
		or.w	#B_DieEnemy,Sound

		rts

.noexplode	cmp.w	#EN_WAITKILLS,d1
		bne.s	.nowaitkills
		move.l	CurScreen,a3
		move.w	screen_Kills(a3),d2
		cmp.w	2(a1,d0.w),d2
		bne.s	.rts2
		addq.w	#$6,enemy_TableCnt(a0)
.rts2		rts

.nowaitkills	cmp.w	#EN_KILL,d1
		bne.s	.nokill
		bset	#enemy_BFlag_Dead,enemy_Flags(a0)		
		addq.w	#$6,enemy_TableCnt(a0)
		rts		

.nokill		cmp.w	#EN_SETMUSPOS,d1
		bne.s	.nomuspos
		clr.l	d3
		move.w	2(a1,d0.w),d3
		cmp.w	#$1,d3		;if d3 = 1 then music STOP
		bne.s	.nomusoff
		;clr.w	P61_Play

		movem.l	d0-d6/a0-a6,-(sp)
		jsr	P61_End
		movem.l	(sp)+,d0-d6/a0-a6

		addq.w	#$6,enemy_TableCnt(a0)
		rts
		
.nomusoff		cmp.w	#$2,d3		;if d3 = 2 then music ON
		bne.s	.rts2
		;move.w	#$1,P61_Play
		move.w	4(a1,d0.w),MusicStartPos	

		movem.l	d0-d6/a0-a6,-(sp)
		move.l	Level1,a2
		moveq.l	#1,d0
		move.l	level_MusicData(a2),a0
		move.l	level_MusicSamples(a2),a1
		jsr	P61_Init

		movem.l	(sp)+,d0-d6/a0-a6

		addq.w	#$6,enemy_TableCnt(a0)
		rts

;.nomuson		move.w	4(a1,d0.w),d3	;if d3 = 0 then get the other byte ->patternpos
;		movem.l	a0/a1/a3/d0-d3,-(sp)
;		move.l	d3,d0
;		jsr	P61_SetPosition
;		movem.l	(sp)+,a0/a1/a3/d0-d3
;		addq.w	#$6,enemy_TableCnt(a0)
;		rts

.nomuspos		cmp.w	#EN_JUMP,d1
		bne.s	.nojump
		move.w	2(a1,d0.w),d0
		move.w	d0,enemy_TableCnt(a0)
		bra	TestTags
		;rts

.nojump		cmp.w	#EN_END,d1
		rts


BlitEnemies:	;move.w	#$687,$dff180
		btst	#6,dmaconr(a6)
		bne.s	BlitEnemies
		move.l	Buf1Screen,a1
		move.w	#$ffff,bltafwm(a6)	;mask a
		move.w	#00,bltamod(a6)	;a modulo
		move.w	#00,bltbmod(a6)	;b modulo

		move.w	#64,d0
		move.w	enemy_Width(a0),d1
		lsl.w	#1,d1
		sub.w	d1,d0	

		move.w	d0,bltcmod(a6)	;c modulo
		move.w	d0,bltdmod(a6)	;d modulo

		move.w	enemy_YPos(a0),d1
		lsl.w	#6,d1
		add.l	d1,a1
		add.l	d1,a1
		add.l	d1,a1

		move.w	enemy_XPos(a0),d0
		move.w	d0,d1
		lsr.w	#3,d0		;right x pos
		add.w	d0,a1

		and.w	#$f,d1
		lsl.w	#8,d1
		lsl.w	#4,d1

		move.w	d1,bltcon1(a6)
		or.w	#$0fca,d1		;54 shift in d0

		move.l	enemy_Gfx(a0),d5	;a source ;bob
		move.l	enemy_Mask(a0),d6	;b source	;mask
		btst	#enemy_BFlag_Hit,enemy_Flags(a0)	;test if enemy is hit
		beq.s	.animbobs		;if no continue
		move.l	d6,d5		;if hit then turn White
		bclr	#enemy_BFlag_Hit,enemy_Flags(a0)	;clear flag

.animbobs		clr.l	d2
		clr.l	d3
		clr.l	d4
		tst.w	enemy_Frames(a0)
		beq.s	.blit		;if no counter no animation
		move.w	enemy_CurrFrame(a0),d2
		add.w	enemy_StartFrame(a0),d2
		move.w	enemy_Width(a0),d3
		lsl.l	#1,d3
		move.w	enemy_Hight(a0),d4
		mulu	#3,d4
		mulu	d3,d4
		mulu	d2,d4	
		add.l	d4,d5
		add.l	d4,d6

		move.w	enemy_SpeedAnim(a0),d3
		move.w	enemy_SpeedCnt(a0),d2
		cmp.w	d3,d2
		bne.s	.ok2
		clr.w	enemy_SpeedCnt(a0)
		addq.w	#$1,enemy_CurrFrame(a0)
.ok2		addq.w	#$1,enemy_SpeedCnt(a0)

		move.w	enemy_Frames(a0),d3
		move.w	enemy_CurrFrame(a0),d2
		cmp.w	d3,d2
		bne.s	.blit
		clr.w	enemy_CurrFrame(a0)

.blit		move.w	d1,bltcon0(a6)	;bltcon 0
		move.l	d5,bltbpt(a6)	;a source ;bob
		move.l	d6,bltapt(a6)	;b source	;mask
		move.l	a1,bltcpt(a6)	;c source
		move.l	a1,bltdpt(a6)	;destination
		move.w	enemy_Hight(a0),d0
		mulu	#3,d0
		;mulu	#64,d0
		lsl.w	#6,d0
		add.w	enemy_Width(a0),d0
		move.w	d0,bltsize(a6)	;blt size
		rts

TestExplosion:	tst.w	Explosion		;testa om nått exploderar
		beq	.rts
		sub.w	#1,exp_Speed	;explosionspeed
		bne.s	.rts
		move.w	#2,exp_Speed
		move.l	#15,d0		;antal frames in explosion
		sub.w	Explosion,d0	;subba counter to get right anim
		lea	SpriteExplosion,a0	;get grafikdata
		mulu	#320,d0		;multiplicera to right animpos
		add.l	d0,a0
		move.w	exp_XPos,d0	;get explosion xpos
		lsr.w	#1,d0
		move.w	exp_YPos,d1	;get explosion ypos
		add.w	#64,d0		;to get iin to screenframe
		add.w	#44,d1		;to get iin to screenframe
		move.b	d0,1(a0)		;insert xpos in ctrlword
		move.b	d1,(a0)		;insert ypos in ctrlword
		move.b	d1,2(a0)		;insert ypos in ctrlword
		add.b	#38,2(a0)		;add hight in ctrlword
		move.l	a0,d2

		lea	ExplosionPtr,a1
		move.w	d2,6(a1)
		swap	d2
		move.w	d2,2(a1)

		add.l	#8,a1		;next sprptr in copper
		add.b	#8,d0
		add.w	#160,a0
		move.b	d0,1(a0)		;insert xpos in ctrlword
		move.b	d1,(a0)		;insert ypos in ctrlword
		move.b	d1,2(a0)		;insert ypos in ctrlword
		add.b	#38,2(a0)		;add hight in ctrlword
		move.l	a0,d2
		move.w	d2,6(a1)
		swap	d2
		move.w	d2,2(a1)
		sub.w	#1,Explosion
.rts		rts

TestWallExplosion:	tst.w	WallExplosion	;testa om nått exploderar
		beq.s	.rts
		sub.w	#1,wexp_Speed	;subba 1 explosionspeed
		tst.w	wexp_Speed
		bne.s	.rts
		add.w	#1,wexp_YPos	;explosion going down!
		move.w	#2,wexp_Speed	;init new speed
		move.l	#9,d0		;antal frames in explosion
		sub.w	WallExplosion,d0	;subba counter to get right anim
		lea	SpriteWallExp,a0	;get spritedata
		mulu	#48,d0		;mulu to right anim
		add.l	d0,a0		;add to right pos
		move.w	wexp_XPos,d0
		lsr.w	#1,d0		;half xpos due to dubble pixmove
		move.w	wexp_YPos,d1
		add.w	#64,d0		;to get iin to screenframe
		add.w	#44-4,d1		;to get iin to screenframe (-4 for getting in middle)

		move.b	d0,1(a0)		;insert xpos in ctrlword
		move.b	d1,(a0)		;insert ypos in ctrlword
		move.b	d1,2(a0)		;insert ypos in ctrlword
		add.b	#10,2(a0)		;add hight in ctrlword
		move.l	a0,d2

		lea	WallExplosionPtr,a1
		move.w	d2,6(a1)
		swap	d2
		move.w	d2,2(a1)
		sub.w	#1,WallExplosion
.rts		rts


NewClearScreen:	lea	$dff000,a6
		move.l	CurScreen,a0
		move.l	screen_Enemies(a0),a0
.loop		;lea	Pic4,a1
		move.l	Buf1Screen,a1
.bw		btst	#6,dmaconr(a6)
		bne.s	.bw

		move.w	#64,d0
		move.w	enemy_Width(a0),d1
		lsl.w	#1,d1
		sub.w	d1,d0	
		move.w	d0,bltdmod(a6)	;d modulo

		clr.l	d0
		clr.l	d1
		move.w	enemy_XPos(a0),d0
		lsr.w	#3,d0
		move.w	enemy_YPos(a0),d1
		lsl	#6,d1
		add.l	d1,d0
		add.l	d1,d0
		add.l	d1,d0
		add.l	d0,a1
		move.w	#$0100,bltcon0(a6)	;bltcon
		move.l	a1,bltdpt(a6)	;destination

		move.w	enemy_Hight(a0),d0
		mulu	#3,d0
		mulu	#64,d0
		add.w	enemy_Width(a0),d0
		move.w	d0,bltsize(a6)	;blt size

		move.l	enemy_Next(a0),a0
		cmp.l	#0,a0
		bne.s	.loop

		move.l	Buf1Screen,d0
		move.l	Buf2Screen,d1
		move.l	d1,Buf1Screen
		move.l	d0,Buf2Screen

		lea	copper2,a0
		move.w	d1,6(a0)
		swap	d1
		move.w	d1,2(a0)
		swap	d1
		add.l	#64,d1
		move.w	d1,16+6(a0)
		swap	d1
		move.w	d1,16+2(a0)
		swap	d1
		add.l	#64,d1
		move.w	d1,32+6(a0)
		swap	d1
		move.w	d1,32+2(a0)
		rts

PrintPoints:	clr.l	d0
		move.w	Points,d0
		bsr	HexToDec	;dec is in d0-d4
		lea	InfoFrame2+85,a1
		bsr	Print

		clr.l	d0
		move.w	Time,d0
		bsr	HexToDec	;dec is in d0-d4
		lea	InfoFrame2+418,a1
		bsr	Print

PrintBar:		clr.l	d0
		move.b	FirePower,d0
		add.b	#1,d0		;get the right value
		lsr.b	#1,d0		;get the right length on powerbar
		move.b	d0,d1
		and.b	#7,d1		;get antal pixels to plot
		lsr.b	#3,d0		;get antal bytes out of bar to print

		lea	InfoFrame2+138,a2	;bitplane 1
.loop		clr.b	(0*40)(a2)
		clr.b	(1*40)(a2)
		clr.b	(2*40)(a2)
		clr.b	(3*40)(a2)
		clr.b	(4*40)(a2)
		addq.l	#$1,a2
		dbf	d0,.loop

		subq.l	#$1,a2
		move.b	#$ff,d0
		lsr.b	d1,d0
		move.b	d0,0*40(a2)
		move.b	d0,1*40(a2)
		move.b	d0,2*40(a2)
		move.b	d0,3*40(a2)
		move.b	d0,4*40(a2)
		;rts

PrintLives:	clr.l	d7
		lea	ScoreGfx,a2	;gfx data
		lea	InfoFrame2+405,a1

		move.w	#160,d0		;right position to get heart
		move.w	d0,d1

		move.w	Lives,d7
		subq.w	#$1,d7
		tst.w	d7
		bmi.s	.clr

		cmp.w	#$7,d7
		blt.s	.loop
		moveq.l	#$7,d7
.loop
		moveq.l	#6,d6			;fonthight -1
		move.w	d1,d0
.loop2		move.b	(a2,d0.w),(a1)		;bpl 1
		move.b	1(a2,d0.w),(18*40)(a1)	;bpl 2
		addq.w	#2,d0			;add to next row in fontdata
		add.w	#40,a1			;add to next row in bitmap
		dbf	d6,.loop2			;loop
		sub.w	#(40*7)-1,a1		;reset bpl pointer
		dbf	d7,.loop

.clr		moveq.l	#6,d6			;fonthight -1
.loop3		;move.b	#$ff,(a1)			;bpl 1
		;move.b	#$ff,(18*40)(a1)		;bpl 2
		clr.b	(a1)
		clr.b	(18*40)(a1)
		add.w	#40,a1			;add to next row in bitmap
		dbf	d6,.loop3			;loop
		rts


Print:		lea	ScoreGfx,a2	;bitplane 1
		lea	ScoreGfx+90,a3	;bitplane 2
		bsr.s	.plot
		move.w	d1,d0
		bsr.s	.plot
		move.w	d2,d0
		bsr.s	.plot
		move.w	d3,d0
		bsr.s	.plot
		move.w	d4,d0
		bsr.s	.plot
		rts

.plot		moveq.l	#6,d7			;fonthight -1
		lsl.w	#4,d0
.loop		move.b	(a2,d0.w),(a1)		;bpl 1
		move.b	1(a2,d0.w),(18*40)(a1)	;bpl 2
		addq.w	#2,d0			;add to next row in fontdata
		add.w	#40,a1			;add to next row in bitmap
		dbf	d7,.loop			;loop
		sub.w	#(40*7)-1,a1		;reset bpl pointer
		rts

HexToDec:		*input in d0, output d0-d4
		moveq.l	#3,d7		
.loop		divu	#10,d0
		swap	d0
		move.w	d0,-(sp)
		clr.b	d0
		swap	d0
		dbf	d7,.loop
		move.w	d0,-(sp)
		moveq.l	#0,d0
		moveq.l	#0,d1
		moveq.l	#0,d2
		moveq.l	#0,d3
		moveq.l	#0,d4
		movem.w	(sp)+,d0-d4
		rts

PrintScreen:	move.l	CurScreen,a0		;fix right screencols
		move.l	screen_Colors(a0),a1
		lea	BackGroundCols,a0
		moveq	#15,d7
.colorloop	move.w	(a1)+,2(a0)
		addq.l	#4,a0
		dbf	d7,.colorloop

		lea	Pic1,a1
		move.l	Level1,a0
		move.l	level_Graphics(a0),a4	;get background
		move.l	CurScreen,a0
		move.l	screen_Map(a0),a0		;get mapdata
		add.l	#20,a0			;fix grimeformat

		move.l	#25-1,d6		;hight/8
.loop1		move.l	#40-1,d7		;width/8
.loop2		clr.l	d0
		move.w	(a0)+,d0
		ext.l	d0
		mulu	#24,d0
		add.l	d0,a4

		move.b	0(a4),0*64(a1)	;plane 1
		move.b	1(a4),1*64(a1)	;plane 2
		move.b	2(a4),2*64(a1)	;plane 3

		move.b	3(a4),3*64(a1)	;plane 1
		move.b	4(a4),4*64(a1)	;plane 2
		move.b	5(a4),5*64(a1)	;plane 3

		move.b	6(a4),6*64(a1)	;plane 1
		move.b	7(a4),7*64(a1)	;plane 2
		move.b	8(a4),8*64(a1)	;plane 3

		move.b	9(a4),9*64(a1)	;plane 1
		move.b	10(a4),10*64(a1)	;plane 2
		move.b	11(a4),11*64(a1)	;plane 3

		move.b	12(a4),12*64(a1)	;plane 1
		move.b	13(a4),13*64(a1)	;plane 2
		move.b	14(a4),14*64(a1)	;plane 3

		move.b	15(a4),15*64(a1)	;plane 1
		move.b	16(a4),16*64(a1)	;plane 2
		move.b	17(a4),17*64(a1)	;plane 3

		move.b	18(a4),18*64(a1)	;plane 1
		move.b	19(a4),19*64(a1)	;plane 2
		move.b	20(a4),20*64(a1)	;plane 3

		move.b	21(a4),21*64(a1)	;plane 1
		move.b	22(a4),22*64(a1)	;plane 2
		move.b	23(a4),23*64(a1)	;plane 3
		sub.l	d0,a4
		add.l	#1,a1
		dbf	d7,.loop2
		add.l	#(23*64),a1
		add.l	#24,a1
		dbf	d6,.loop1

		;clr.w	EnemyKills		;clear before every screen
		rts

FixMasks:		lea	Pic1,a0
		lea	MarkMask,a3
		move.l	#25-1,d7	;hightloop
.loop1		move.l	#64-1,d6	;widthloop
.loop		move.b	(a0),d0	;pic 1
		move.b	64(a0),d1	;pic 2
		or.b	128(a0),d1	;pic 3
		and.b	d0,d1
		eor.b	d1,d0
		cmp.b	#$ff,d0	;test if full byte
		beq.s	.okplot
		clr.b	d0	;if not, clear it
.okplot		move.b	d0,(a3)+
		add.l	#$1,a0
		dbf	d6,.loop
		add.l	#(64*23),a0
		add.l	#(64*7),a3
		dbf	d7,.loop1

		lea	Pic1,a0
		lea	WallMask,a3
		move.l	#200-1,d7
.loop2		move.l	#64-1,d6
.loop3		move.b	(a0),d0
		or.b	64(a0),d0
		or.b	128(a0),d0
		move.b	d0,(a3)+
		add.l	#$1,a0
		dbf	d6,.loop3
		add.l	#128,a0
		dbf	d7,.loop2
		rts

SetupSprite:	move.l	#Pic4a,Buf1Screen
		move.l	#Pic4,Buf2Screen
		move.w	#4,exp_Speed	;intialize explosion speed
		move.w	#2,wexp_Speed	;intialize explosion speed

		lea	SpriteData,a5
		move.w	StartXPos,spr_XPos(a5)
		move.w	StartYPos,spr_YPos(a5)
		move.l	spr_Colors(a5),a0
		lea	SpriteCopCols,a1
		move.w	(a0)+,2(a1)
		move.w	(a0)+,6(a1)
		move.w	(a0)+,10(a1)
		move.w	(a0)+,14(a1)

		lea	SpriteFireTable,a0
		move.l	spr_FirePtr(a5),d0
		lsl.l	#2,d0
		move.l	(a0,d0),CurWeapon

.fixfeetmask	lea	FeetMaskLeft,a0		;spritedata
		lea	SpriteData,a5
		lea	RoboSprites,a1

		moveq.l	#$f,d6			;antal spritar
.loop1		move.w	spr_Hight(a5),d0
		lsl.w	#2,d0		;mulu 4 
		subq.w	#$8,d0
		move.w	(a1,d0.w),d1	;fix feetmask
		addq.w	#$4,d0
		or.w	(a1,d0.w),d1	;fix feetmask
		addq.w	#$4,d0
		or.w	(a1,d0.w),d1	;fix feetmask
		addq.w	#$4,d0
		or.w	(a1,d0.w),d1	;fix feetmask
		move.w	d1,(a0)
		addq.l	#2,a0
		add.l	#256,a1		;get next sprite
		dbf	d6,.loop1

		lea	FeetMaskRight,a0		;spritedata

		moveq.l	#$f,d6			;antal spritar
.loop2		move.w	spr_Hight(a5),d0
		lsl.w	#2,d0		;mulu 4 
		subq.w	#$8,d0
		move.w	(a1,d0.w),d1	;fix feetmask
		addq.w	#$4,d0
		or.w	(a1,d0.w),d1	;fix feetmask
		addq.w	#$4,d0
		or.w	(a1,d0.w),d1	;fix feetmask
		addq.w	#$4,d0
		or.w	(a1,d0.w),d1	;fix feetmask
		move.w	d1,(a0)
		addq.l	#2,a0
		add.l	#256,a1		;get next sprite
		dbf	d6,.loop2
		rts

UnLoadLevel:	move.l	Load_Level,d1
		beq.s	.noload
		LIB	UnLoadSeg,Dos
.noload		rts

LoadNextLevel:	move.w	#$8200,$dff096
		move.l	#LoadCopper,$dff080
		clr.w	$dff088
		move.w	Time,d0
		add.w	d0,Points
		jsr	P61_End		;stop curr music
		bsr	ClearAllScreen
		;bsr	ClearBobScreen
		move.l	Interna,$dff09a	;turn on system
		move.w	#$8220,$dff096	;org 8020

		move.l	#(30),d1
		LIB	Delay,Dos
		move.l	Load_Level,d1
		beq.s	.nounload
		LIB	UnLoadSeg,Dos

.nounload		lea	LevelList,a0
		move.l	Current_Level,d0
		lsl.l	#2,d0
		move.l	(a0,d0),d1
		LIB	LoadSeg,Dos
		tst.l	d0
		beq	.error
		move.l	d0,Load_Level
		lsl.l	#2,d0		;right pntr from bcpl
		move.l	d0,Level1
		move.l	d0,a0
		move.l	level_Screens(a0),a1
		move.l	level_StartScreen(a0),d0
		move.w	level_XStart(a0),StartXPos	;hero start
		move.w	level_YStart(a0),StartYPos	;hero y start
		move.l	d0,CurScreenNr
		lsl.l	#2,d0
		move.l	(a1,d0),CurScreen
		addq.l	#1,Current_Level

		move.l	#(30),d1
		LIB	Delay,Dos

		move.l	#$7fff7fff,$dff09a	; turn of system

		move.l	Level1,a2
		;move.l	Load_Level,a2		;init the music
		;add.l	a2,a2
		;add.l	a2,a2
		clr.w	MusicStartPos
		moveq.l	#1,d0
		move.l	level_MusicData(a2),a0
		move.l	level_MusicSamples(a2),a1
		move.w	#3-1,Channels
		jsr	P61_Init

		move.l	Level1,a2
		move.w	level_Time(a2),Time
		bsr	PrintScreen
		bsr	FixMasks
		bsr	SetupSprite
		clr.w	New_Level_Flag
		move.l	#Copper,$dff080
		clr.w	$dff088
		clr.l	d0
		rts
.error		move.w	#-1,d0
		rts


ShowPosition:	lea	$dff000,a6
		clr.l	d0
		clr.l	d1
		move.w	joy0dat(a6),d0
		move.w	d0,d1
		lsr.w	#8,d1
		and.w	#$ff,d0	;xpos
		lsl.w	#1,d0
		and.w	#$ff,d1	;ypos
		move.w	d0,MouseX
		move.w	d1,MouseY

		move.w	d1,d2

		lea	MouseSpr,a0
		add.w	#(64*2),d0
		move.w	d0,d1
		lsr.w	#1,d0
		move.b	d0,1(a0)
		bclr	#$0,3(a0)
		btst	#$0,d1
		beq.s	.cont
		bset	#$0,3(a0)
.cont		move.w	d2,d0	;move ypos to d0
		add.w	#44,d0
		move.b	d0,(a0)

		add.w	#17,d0
		move.b	d0,2(a0)

		move.l	a0,d0
		lea	MousePtr,a0
		move.w	d0,6(a0)
		swap	d0
		move.w	d0,2(a0)
		;bsr	PrintPoints
.rts		rts

ClearAllScreen:	lea	Pic1,a0	;detta verkar suspekt!!!
		lea	Pic4,a1	;detta verkar suspekt!!!
		lea	Pic4a,a2	;detta verkar suspekt!!!
		move.l	#(192*256)-1,d7
.loop		clr.b	(a0)+
		clr.b	(a1)+
		clr.b	(a2)+
		dbf	d7,.loop
		rts

ClearBobScreen:	lea	Pic4,a0
		move.l	#((192*256)*2)-1,d7	;*6 = 3+3 skärmar a 200 x 64 bytes 
.loop		clr.b	(a0)+
		dbf	d7,.loop
		rts

********************* Intro & Outro *******************************

Intro:		move.w	#6,Lives	
		move.w	#10,PicCounter
		clr.w	PresentsCounter
		move.w	#4-1,Channels

		bsr	ClearAllScreen

		move.l	#IntroCopper,$dff080
		clr.w	$dff088

		clr.w	TextXPos
		clr.w	TextYPos
		clr.w	TextPointer
		move.l	#IntroText,Text

		tst.w	OldIntro
		beq.s	.firsttime

		moveq.l	#1,d0
		move.w	#2,MusicStartPos
		lea	MusicIntroDat,a0	;moduldat i a0
		lea	MusicIntroSam,a1	;samples i a1
		jsr	P61_Init
		bra.s	IntroMain2

.firsttime	moveq.l	#1,d0
		clr.w	MusicStartPos
		lea	MusicIntroDat,a0	;moduldat i a0
		lea	MusicIntroSam,a1	;samples i a1
		jsr	P61_Init

		move.w	#COLORSPEED,ColorCounter2
IntroMain1:	cmp.b	#$f0,$dff006
		bne.s	IntroMain1
.mloop		cmp.b	#$ff,$dff006		
		bne.s	.mloop
		bsr	Presents
		addq.w	#1,PresentsCounter
		cmp.w	#(13*60)-30,PresentsCounter
		bne.s	IntroMain1
		bsr	ClearAllScreen
		move.w	#$fff,IntroFontCol+6
		move.w	#$99b,IntroFontCol+10
		move.w	#$556,IntroFontCol+14

IntroMain2:	btst	#7,$bfe001	;firebutton
		beq.s	IntroMain2

.nloop		cmp.b	#$f0,$dff006
		bne.s	.nloop
.mloop		cmp.b	#$ff,$dff006		
		bne.s	.mloop
		bsr	PrintIntroText
		bsr	CopyIntroPic
		btst	#7,$bfe001	;firebutton
		bne.s	IntroMain2
		move.w	#3-1,Channels
		rts


Outro:		move.w	#4-1,Channels
		moveq.l	#1,d0
		move.w	#0,MusicStartPos
		lea	MusicOutroDat,a0	;moduldat i a0
		lea	MusicOutroSam,a1	;samples i a1
		jsr	P61_Init
		bsr	ClearAllScreen
		bsr.s	CopyOutroPic

		move.l	#IntroCopper,$dff080
		clr.w	$dff088

		clr.w	TextXPos
		clr.w	TextYPos
		clr.w	TextPointer
		move.l	#OutroText,Text

;		move.w	#$fff,IntroFontCol+6
;		move.w	#$99b,IntroFontCol+10
;		move.w	#$556,IntroFontCol+14



OutroMain:	btst	#7,$bfe001	;firebutton
		beq.s	OutroMain

.nloop		cmp.b	#$f0,$dff006
		bne	.nloop
.mloop		cmp.b	#$ff,$dff006		
		bne.s	.mloop
		bsr	PrintIntroText
		btst	#7,$bfe001	;firebutton
		bne	OutroMain
		jsr	P61_End
		rts

CopyOutroPic:	lea	OutroPicture,a0	;get picdata
		lea	Pic1,a1		;get bitplane
		move.l	#(141*3)-1,d7	;get picture to bitplanedata
.loop1		move.l	#40-1,d6
.loop2		move.b	(a0)+,(a1)+
		dbf	d6,.loop2
		add.l	#24,a1
		dbf	d7,.loop1
		lea	OutroColors,a0

		lea	IntroColCops,a1
		move.l	#7,d7
.loop3		move.w	(a0)+,2(a1)
		addq.l	#4,a1
		dbf	d7,.loop3
		rts



CopyIntroPic:	subq.w	#1,PicCounter
		tst.w	PicCounter
		bne.s	.rtskuken
		cmp.w	#0,PicChose
		beq	.intrologo
		cmp.w	#1,PicChose
		beq.s	.introcase
		cmp.w	#2,PicChose
		beq	.intropic
.rtskuken		rts

.intrologo	lea	IntroLogo,a0	;get picdata
		lea	Pic1,a1		;get bitplane
		move.l	#(141*3)-1,d7	;get picture to bitplanedata
.loop1b		move.l	#40-1,d6
.loop2b		move.b	(a0)+,(a1)+
		dbf	d6,.loop2b
		add.l	#24,a1
		dbf	d7,.loop1b
		lea	LogoColors,a0
		lea	IntroColCops,a1
		move.l	#7,d7
.loop3b		move.w	(a0)+,2(a1)
		addq.l	#4,a1
		dbf	d7,.loop3b
		move.w	#1,PicChose
		move.w	#(5*60),PicCounter
.rts2		rts

.introcase	lea	IntroCase,a0
		lea	Pic4+((128*90)+27),a1	;ypos + xpos
		move.l	#(29*2)-1,d7		;ysize -1
.loop1a		move.l	#11-1,d6			;xsize in bytes -1
.loop2a		move.b	(a0)+,(a1)+
		dbf	d6,.loop2a
		add.l	#53,a1
		dbf	d7,.loop1a
		move.w	#2,PicChose
		move.w	#(15*60),PicCounter
		rts

.intropic		******
		lea	Pic4+((128*90)+27),a1	;ypos + xpos
		move.l	#(29*2)-1,d7		;ysize -1
.loop1aa		move.l	#11-1,d6			;xsize in bytes -1
.loop2aa		clr.b	(a1)+
		dbf	d6,.loop2aa
		add.l	#53,a1
		dbf	d7,.loop1aa
		*******

		lea	IntroPicture,a0	;get picdata
		lea	Pic1,a1		;get bitplane
		move.l	#(141*3)-1,d7	;get picture to bitplanedata
.loop1		move.l	#40-1,d6
.loop2		move.b	(a0)+,(a1)+
		dbf	d6,.loop2
		add.l	#24,a1
		dbf	d7,.loop1
		lea	PicColors,a0
		lea	IntroColCops,a1
		move.l	#7,d7
.loop3		move.w	(a0)+,2(a1)
		addq.l	#4,a1
		dbf	d7,.loop3
		clr.w	PicChose
		move.w	#(20*60),PicCounter
.rts		rts



PrintIntroText:	tst.w	ClrScrFlag
		beq.s	.noclear
		bra	ClearText
.noclear		tst.w	TextSpeed
		bne	.rts

		move.w	#2,TextSpeed

.ifspace		move.w	TextPointer,d1		
		move.l	Text,a0
		lea	IntroFontTab,a2

		move.b	(a0,d1.w),d0	;character
		and.l	#$ff,d0
		tst.b	d0
		beq	.rts

		cmp.b	#1,d0
		bne.s	.nolinefeed
		clr.w	TextXPos
		add.w	#8,TextYPos		
		addq.w	#$1,TextPointer
		rts

.nolinefeed	cmp.b	#"\",d0		;\ = set X position (OBS! *2 to get full screen!!!!)
		bne.s	.noxset
		addq.w	#1,d1
		move.b	(a0,d1.w),d0
		
		lsl.w	#1,d0
		move.w	d0,TextXPos
		add.w	#2,TextPointer
		rts

.noxset		cmp.b	#"|",d0		;| = set Y position
		bne.s	.noyset
		addq.w	#1,d1
		move.b	(a0,d1.w),d0
		and.w	#$ff,d0
		
		move.w	d0,TextYPos
		add.w	#2,TextPointer
		rts

.noyset		cmp.b	#" ",d0
		bne.s	.nospace
		addq.w	#$3,TextXPos
		add.w	#1,TextPointer
		bra	.ifspace

.nospace		cmp.b	#"c",d0
		bne.s	.noclrscr
		move.w	#-1,ClrScrFlag
		rts

.noclrscr		cmp.b	#"w",d0
		bne.s	.nosetwait

		add.w	#1,d1
		move.b	(a0,d1.w),d0
		and.w	#$ff,d0
		lsl.w	#6,d0
		move.w	d0,TextSpeed
		add.w	#2,TextPointer
		rts

.nosetwait	cmp.b	#"r",d0
		bne.s	.noresetptr
		clr.w	TextPointer
		rts

.noresetptr	sub.b	#" ",d0
		move.b	(a2,d0.w),d2	;get fontab in d2
		lsl.w	#4,d0		;get right pos in fontgfx
		lea	IntroFont,a0
		add.w	d0,a0		;add to right char

		lea	Pic4,a1
		move.w	TextYPos,d1
		lsl	#7,d1		;mulu 128
		add.w	d1,a1		;add right ypos

		move.w	TextXPos,d0
		ext.w	d2
		add.w	d2,TextXPos

		move.w	d0,d1
		lsr.w	#$4,d0		;divu 16
		not.b	d1
		and.w	#$f,d1		;an and to ror right

		lsl.w	#1,d0
		add.w	d0,a1		;add right xpos

		move.l	#16-1,d7
.loop		clr.l	d0
		move.b	(a0)+,d0
		rol.l	d1,d0
		or.l	d0,(a1)
		add.w	#64,a1
		dbf	d7,.loop

		addq.w	#$1,TextPointer
.rts		subq.w	#1,TextSpeed
		rts

ClearText:	cmp.w	#113,ClearTextPos
		beq	.firstcleared
		tst.b	ClearTextPos
		beq.s	.noup
		bra.s	.upwego

.noup		clr.l	d0
		lea	Pic4+(128*142),a0	;get rightclearpos
		move.w	ClearTextPos,d0
		move.b	#%01010101,d3

		btst	#0,d0
		bne.s	.chgpat
		move.b	#%10101010,d3
		
.chgpat		lsl.w	#7,d0
		add.l	d0,a0
		move.l	a0,a1
		add.l	#64,a1

		moveq.l	#39,d7
.loop1		and.b	d3,(a0)+
		and.b	d3,(a1)+
		dbf	d7,.loop1
		add.w	#1,ClearTextPos
		rts	

.upwego		clr.l	d0
		lea	Pic4+(128*141),a0	;get rightclearpos
		move.w	ClearTextPos,d0
		lsr.w	#8,d0
		move.b	#%10101010,d3

		btst	#0,d0
		beq.s	.chgpat2
		move.b	#%01010101,d3
		
.chgpat2		lsl.w	#7,d0
		add.l	d0,a0
		move.l	a0,a1
		add.l	#64,a1

		moveq.l	#39,d7
.loop2		and.b	d3,(a0)+
		and.b	d3,(a1)+
		dbf	d7,.loop2
		sub.b	#1,ClearTextPos
		tst.b	ClearTextPos
		beq.s	.allcleared
		rts	


.firstcleared	move.b	#113,ClearTextPos
		rts

.allcleared	clr.w	ClearTextPos
		clr.w	ClrScrFlag
		add.w	#1,TextPointer
		rts


COLORSPEED	EQU	4

Presents:		cmp.w	#0,PresentsCounter
		bne.s	.nopres1
		bsr	.printpres1		;print fist pic

.nopres1		cmp.w	#0,PresentsCounter
		bne.s	.nocol1
		move.w	#17,ColorCounter1		;fade up

.nocol1		cmp.w	#(6*60)-(16*COLORSPEED),PresentsCounter
		bne.s	.nocol2
		move.w	#17,ColorCounter1		;fade down	

.nocol2		cmp.w	#(6*60)+20,PresentsCounter
		bne.s	.nopres2
		bsr	.printpres2		;print next pic

.nopres2		cmp.w	#(6*60)+20,PresentsCounter
		bne.s	.nocol3
		move.w	#17,ColorCounter1		;fade up

.nocol3		cmp.w	#((11*60)-(16*COLORSPEED)),PresentsCounter
		bne.s	.getcolors
		move.w	#17,ColorCounter1		;fade down


.getcolors	tst.w	ColorCounter1
		beq.s	.colrts
		subq.w	#1,ColorCounter2
		bne.s	.colrts
		lea	Färger,a0
		lea	IntroFontCol,a1
		move.w	ColorPointer,d0
		move.w	(a0,d0.w),6(a1)
		add.w	#64,d0
		move.w	(a0,d0.w),10(a1)
		add.w	#64,d0
		move.w	(a0,d0.w),14(a1)
		addq.w	#2,ColorPointer
		subq.w	#1,ColorCounter1
		move.w	#COLORSPEED,ColorCounter2
		cmp.w	#66,ColorPointer
		bne.s	.colrts
		clr.w	ColorPointer
.colrts		rts


.printpres1	lea	PresentsPicture,a0
		lea	Pic4+((64*156)+8),a1	;ypos + xpos
		move.l	#(28*2)-1,d7		;ysize -1
.loop1		move.l	#26-1,d6			;xsize in bytes -1
.loop2		move.b	(a0)+,(a1)+
		dbf	d6,.loop2
		add.l	#38,a1
		dbf	d7,.loop1
		rts

.printpres2	lea	PresentsPicture+((28*26)*2),a0
		lea	Pic4+((64*156)+8),a1	;ypos + xpos
		move.l	#((85-28)*2)-1,d7		;ysize -1
.loop3		move.l	#26-1,d6			;xsize in bytes -1
.loop4		move.b	(a0)+,(a1)+
		dbf	d6,.loop4
		add.l	#38,a1
		dbf	d7,.loop3	
.rts		rts

Text:		ds.l	1
PresentsCounter:	ds.w	1
ColorCounter1:	ds.w	1
ColorCounter2:	ds.w	1
ColorPointer:	ds.w	1
PicCounter:	ds.w	1
PicChose:		ds.w	1
TextXPos:		ds.w	1
TextYPos:		ds.w	1
TextPointer:	ds.w	1
ClearTextPos:	ds.w	1
ClrScrFlag:	ds.w	1
TextSpeed:	ds.w	1
		even
IntroText:	*"\" = x pos *2
		*"|" = Y pos
		* w+byyte = wait frames ggr 64
		* c = clear text
		* r = reset textpointer

		dc.b	"|",0,"\",0
		dc.b	'VERSION 1.0'
		dc.b	"|",142,"\",0

		dc.b	'DEADZOFT ARE PROUD TO PRESENT:',1
		dc.b	1                             
		dc.b	'                                   BOUNTY HUNTER',1			  
		dc.b	'                         CASE 4711: THE WILD MORGAN CHASE',1
		dc.b	1
		dc.b	"MADE BETWEEN AUGUST '95 AND AUGUST '96 BY PER JONSSON & BUSTER BLOM.",1
		dc.b	1
		dc.b	'A TWO-LEVEL DEMO OF THE GAME, COMING SOON IF YOU WANT IT SO!!!',1
		dc.b	'IF YOU ENJOY THE GAME, SEND US SOME FEEDBACK AND WE WILL EVENTUALLY',1
		dc.b	"FINISH THIS, THE GREATEST JUMP'N'SHOOTIE OF ALL TIME FOR YOUR",1
		dc.b	"SATISFACTION IN THE FUTURE.",1
		dc.b	1
		dc.b	"     YOU'LL SEE IN THE DOCUMENT WHERE TO SEND YOUR FEEDBACK.",1
		dc.b	"        OTHERWISE YOU'LL FIND IT HERE, IN THIS INTRO-TEXT.",1
		dc.b	"w",4,"c"


		dc.b	"|",142,"\",0
		dc.b	'               CODING: PER JONSSON',1
		dc.b	1
		dc.b	'               GRAPHICS: PER JONSSON & BUSTER BLOM',1
		dc.b	1
		dc.b	'               MUSIC & SFX: BUSTER BLOM',1
		dc.b	1
		dc.b	'               BETATESTING:',1
		dc.b	"                            JANNE  'ICEPIC' JOHANSSON",1
		dc.b	"                            GLENN  'XT600' BJORCKEN  ",1
		dc.b	"                            JONAS  'SUNBUZZ' HOLMBERG",1
		dc.b	"                            MARCUS 'POLARN' JOHANSSON",1
		dc.b	"w",4,"c"

		dc.b	"|",142,"\",0
		dc.b	'THIS GAME IS A TRIBUTE TO ALL OF YOU AMIGA OWNERS WHO PREVIOUSLY',1
 		dc.b	'OWNED A COMMODORE 64. (ALL VIC-20-OWNERS CAN FEEL INCLUDED TOO.)',1
		dc.b	1,1
		dc.b	'IT IS ALSO DEDICATED TO THE MEMORY OF JAY MINER',1
		dc.b	'THE FATHER OF AMIGA,',1,1
		dc.b	'MAY HE REST IN PEACE.',1
		dc.b	"w",4,"c"


		dc.b	"|",142,"\",0
		dc.b	"THERE ARE SOME FACTORS WE'D LIKE TO THANK BECAUSE THEY MADE THIS GAME POSSIBLE.",1
		dc.b	'THEY ARE:',1,"w",4
		dc.b	'-THE GUYS WHO MADE THE FIRST TUNES ON AEGIS SONIX AND PHENOMENA',1
		dc.b	'   (THE METALBAND:-) FOR BEING ON THE TAPE WE HAVE LISTENED TO',1
		dc.b	'   CONTINOUSLY DURING THE MAKING OF THIS GAME.',1,"w",4
		dc.b	'-GOTHIA TOBAK FOR MAKING SNUS, WHICH WE USED CONTINOUSLY DURING',1
		dc.b	'   THE MAKING OF THIS GAME.',1,"w",4
		dc.b	'-THE WORKERS, FOR MAKING ALL THE LEVELS AND GIVING US TIME TO',1
		dc.b	"   TAKE CARE OF OTHER THINGS. (YOU'LL KNOW'EM WHEN YOU SEE'EM.)",1,"w",4
		dc.b	'-ALL OF YOU NICE LADS ON #AMIGA & #AMIGASWE ON EFNET.',1,"w",4
		dc.b	'-JARNO PAANANEN FOR PLAYER 6.1A.',1,"w",4
		dc.b	'-MORTEN ERIKSEN FOR PICCON 2.50.'
		dc.b	"w",4,"c"

		dc.b	"|",142,"\",0
		dc.b	'SEND YOUR FEEDBACK TO EITHER:',1
		dc.b	1
		dc.b	'PER JONSSON',1
		dc.b	'MANHEMSGATAN 1, 2 TR',1
		dc.b	'126 52 HAGERSTEN',1
		dc.b	'SWEDEN',1
		dc.b	1	
		dc.b	'PHONE: +46(0)8-182327',1
		dc.b	'E-MAIL: PERTY@ODEN.SE',1
		dc.b	'HTTP://WWW.ODEN.SE/-PERTY',1
		dc.b	'IRC: PERTY AT #AMIGA & #AMIGASWE',1
		dc.b	"w",4,"c"

		dc.b	"|",142,"\",0
		dc.b	'OR YOU SEND IT TO:',1
		dc.b	1
		dc.b	'BUSTER BLOM',1
		dc.b	'FOLKUNGAGATAN 98, 2 TR.',1
		dc.b	'116 30 STOCKHOLM',1
		dc.b	'SWEDEN',1
		dc.b	1	
		dc.b	'PHONE: +46(0)8-6416742',1
		dc.b	"w",4,"c"

		dc.b	"|",142,"\",0
		dc.b	'THIS IS ALL FROM US FOR NOW, LOOK OUT FOR OTHER DEADZOFT PRODUCTIONS',1
		dc.b	'IN THE FUTURE.',1
		dc.b	1
		dc.b	"PRESS FIREBUTTON AS IF YOU HAVEN'T ALREADY",1,1
		dc.b	'PRESS ESCAPE AT GAMEOVER TO QUIT',1,1
		dc.b	'ENJOY THE GAME.',1
		dc.b	1
		dc.b	'REGARDS / BURTY & PERTY DEADZOFT 1996.',1
		dc.b	"w",4,"cr"
		even

OutroText:	dc.b	"|",142,"\",0
		dc.b	'EITHER YOU MADE IT TO THE END OF THE DEMO OR FAILED!',1,1
		dc.b	'NOW!! IF YOU WANT TO SEE A COMPLETE GAME LET US KNOW...',1
		dc.b	"WE'RE NOT GOING TO SPEND ANOTHER SIX MONTH DOING SOME LEVELS AND",1
		dc.b	'NICE GRAPHICS IF NOONE IS GOING TO PLAY IT.',1,1
		dc.b	"THE GAMEENGINE IS READY. IT'S ONLY THE GRAPHICS, LAYOUT AND NEW TUNES",1
		dc.b	'WHICH HAVE TO BE MADE.',1,1
		dc.b	'YOU ARE ALSO WELCOME TO CONTACT US IF YOU WANT TO DO SOME GRAPHICS',1
		dc.b	'OR DESIGN LEVELS.',1
		dc.b	"w",4,"c"

		dc.b	"|",142,"\",0
		dc.b	'IF YOU WANT TO CONTINUE THE DEVELOPMENT OF THIS GAME OR MAYBE JUST',1
		dc.b	'WANT THE SOURCE, CONTACT US... WE MAY BE NICE AND GIVE IT TO YOU :-)',1
		dc.b	"w",4,"c"

		dc.b	"|",142,"\",0
		dc.b	'IN THE FINISHED VERSION YOU WILL FIND AMONG OTHER THINGS:',1
		dc.b	' MULTIDIRECTIONAL LEVELS',1
		dc.b	' DIFFERENT WEAPONS TO USE',1
		dc.b	' MENU CHOICES IN THE BEGINNING',1
		dc.b	' DIFFERENT KINDS OF PLATFORMS',1
		dc.b	' VARIOUS TYPES OF ARMOUR',1
		dc.b	' OTHER LEVELTHEMES',1
		dc.b	' LOTS OF DANGEROUS BADGUYS',1
		dc.b	' AND YOUR VERY BRIGHT IDEAS AND SUGGESTIONS',1
		dc.b	1
		dc.b	'THAT IS, IF YOU SEND ENOUGH FEEDBACK, ALL OF YOU OUT THERE... ',1
		dc.b	"w",4,"c"

		dc.b	"|",142,"\",0
		dc.b	'THIS GAME WAS DEVELOPED IN ASSEMBLER WITH DEVPAC 3',1,1
		dc.b	'THE SOURCE IS ABOUT 112 KB (THE PLAYER IS ABOUT 40%)',1
		dc.b	'TOTAL ENEMIES TO KILL IS ABOUT 50',1
		dc.b	'THE BOBGRAPHICS IS ABOUT 160 KB',1
		dc.b	'OTHER GRAPHICS ABOUT 104 KB',1
		dc.b	'ALL THE MUSIC IS ABOUT 630 KB',1
		dc.b	"w",4,"c"

		dc.b	"|",142,"\",0
		dc.b	"WELL, THAT'S JUST ABOUT IT, REALLY.",1
		dc.b	'WE HOPE YOU HAVE ENJOYED THIS DEMO AS MUCH AS WE DID (AT FIRST)',1
		dc.b	'NOW, WE JUST HAVE TO CALL IT A DAY AND WAIT FOR THE FEEDBACK TO',1
		dc.b	'ARRIVE...',1
		dc.b	1
		dc.b	"UNTIL THEN, WE'LL START OUR NEXT PROJECT, THAT FOR NOW IS CALLED",1
		dc.b	'"MALICE", SO STAY TUNED FOR THAT ONE, AND OTHER DEADZOFT',1
		dc.b	'PRODUCTIONS IN THE FUTURE.',1
		dc.b	1
		dc.b	'                             REGARDS / BURTY & PERTY 24/9 1996',1
		dc.b	"w",4,"cr"

		even

IntroFont:	incbin	mission:pics/newfont.r
		even
IntroFontTab:	;	  ! " # $ % & ` ( ) * + , - . /
		dc.b	3,2,5,6,5,5,5,2,5,5,5,5,2,5,2,5

		;	0 1 2 3 4 5 6 7 8 9 : ; < = > ? @
		dc.b	5,3,5,5,5,5,5,5,5,5,2,2,5,5,5,5,6

		;	A B C D E F G H I J K L M N O P Q R S T U V W X Y Z  
		dc.b	5,5,5,5,5,5,5,5,2,5,5,5,6,5,5,5,6,5,5,4,5,5,6,5,5,5,2 
		even

Färger:		dc.w	$0000,$0000,$0222,$0333,$0444,$0444,$0666,$0777,$0888,$0888
		dc.w	$0aaa,$0bbb,$0bbb,$0ccc,$0eee,$0fff,$0fff,$0eee,$0ddd,$0ccc
		dc.w	$0bbb,$0aaa,$0999,$0888,$0777,$0666,$0555,$0444,$0333,$0222
		dc.w	$0111,$0000

		dc.w	$0000,$0000,$0111,$0112,$0222,$0333,$0334,$0445,$0445,$0556
		dc.w	$0667,$0668,$0778,$0779,$088a,$099b,$088a,$0779,$0778,$0668
		dc.w	$0667,$0556,$0556,$0445,$0334,$0334,$0223,$0222,$0112,$0111
		dc.w	$0000,$0000

		dc.w	$0000,$0000,$0000,$0111,$0111,$0112,$0222,$0223,$0223,$0333
		dc.w	$0334,$0334,$0445,$0445,$0446,$0556,$0556,$0556,$0445,$0445
		dc.w	$0445,$0334,$0334,$0333,$0223,$0222,$0112,$0111,$0111,$0000
		dc.w	$0000,$0000

LogoColors:	dc.w	$0000,$0fff,$0cdd,$09ab,$0789,$0568,$0356,$0234
PicColors:	dc.w	$0000,$0fff,$0fe0,$006f,$0444,$0888,$0ccc,$0d20
OutroColors:	dc.w	$0000,$0ccc,$0f00,$0014,$024c,$035d,$047e,$0127

****************************************************************************************
		section	diverse,data
GfxName:		dc.b	'graphics.library',0
		even
DosName:		dc.b	'dos.library',0
		even
		dc.b	'$VER: Bountyhunter Demo Version 1.0 © DeadZoft 29 sept 1996',0
		even
		dcb.b	888,$ff

LevelList:	dc.l	.mission1
		dc.l	.mission2
		dc.l	0

.mission1		dc.b	'progdir:level1.1.dat',0
		even
.mission2		dc.b	'progdir:level1.2.dat',0
		even

		section	emptykr,bss
Sys_Base:		ds.l	1
Gfx_Base:		ds.l	1
Dos_Base:		ds.l	1
WB_View:		ds.l	1
Interna:		ds.l	1
CurScreen:	ds.l	1
CurScreenNr:	ds.l	1
CurWeapon:	ds.l	1
Buf1Screen:	ds.l	1
Buf2Screen:	ds.l	1
Level1:		ds.l	1
Load_Level:	ds.l	1
Current_Level:	ds.l	1
GameTextCounter:	ds.l	1
Sound:		ds.w	1
GameTextXPos:	ds.w	1
GameTextYPos:	ds.w	1
New_Level_Flag:	ds.w	1

		* Global variables *
Points:		ds.w	1
Lives:		ds.w	1
Channels:		ds.w	1
FirePower:	ds.w	1
Fire:		ds.w	1
Jump:		ds.w	1
Fall:		ds.w	1
Move:		ds.w	1
Duck:		ds.w	1
Ride:		ds.w	1
Time:		ds.w	1
Quit:		ds.w	1
Undead:		ds.w	1
Explosion:	ds.w	1
exp_XPos:	 	ds.w	1
exp_YPos:		ds.w	1
exp_Speed		ds.w	1
WallExplosion:	ds.w	1
wexp_XPos:	ds.w	1
wexp_YPos:	ds.w	1
wexp_Speed	ds.w	1
StartXPos:	ds.w	1
StartYPos:	ds.w	1
GameOver:		ds.w	1
;EnemyKills:	ds.w	1
MouseX:		ds.w	1
MouseY:		ds.w	1
MusicStartPos:	ds.w	1
OldIntro:		ds.w	1
FeetMaskLeft:	ds.w	16
FeetMaskRight:	ds.w	16
GameFontTab:	ds.w	100
MarkMask:		ds.b	256*64	
WallMask:		ds.b	256*64	
		even

		section	divdata,data
Sounds:
Sound.DieEnemy:	dc.l	DieEnemy.sound	;pointer to sounddata
		dc.w	(7400/2)+2	;length on sound in bytes/2
		dc.w	503		;period
		dc.w	44		;volume
		dc.w	30		;wait
		dc.w	0,0		;dummy

Sound.BountyDie:	dc.l	BountyDie.sound	;pointer to sounddata
		dc.w	(14588/2)+2		;length on sound in bytes/2
		dc.w	500		;period
		dc.w	44		;volume
		dc.w	30,0,0		;wait,dummy,dummy

Sound.GetCoin:	dc.l	GetCoin.sound	;pointer to sounddata
		dc.w	(5118/2)+2		;length on sound in bytes/2
		dc.w	200		;period
		dc.w	30		;volume
		dc.w	0,0,0		;dummy

Sound.GetHealth:	dc.l	GetHealth.sound	;pointer to sounddata
		dc.w	(7070/2)+2	;length on sound in bytes/2
		dc.w	200		;period
		dc.w	30		;volume
		dc.w	0,0,0		;dummy

Sound.Shot:	dc.l	EnemyShoot.sound	;pointer to sounddata
		dc.w	(1542/2)+2	;length on sound in bytes/2
		dc.w	311		;period		
		dc.w	20		;volume
		dc.w	0,0,0		;dummy

Sound.Step:	dc.l	Step.sound	;pointer to sounddata
		dc.w	(600/2)+2		;length on sound in bytes/2
		dc.w	634		;period
		dc.w	30		;volume
		dc.w	0,0,0		;dummy

Sound.Jump:	dc.l	Jump.sound	;pointer to sounddata
		dc.w	(4194/2)+2	;length on sound in bytes/2
		dc.w	317		;period
		dc.w	20		;volume
		dc.w	0,0,0		;dummy

Sound.WallShoot:	dc.l	WallShoot.sound	;pointer to sounddata
		dc.w	(4960/2)+2	;length on sound in bytes/2
		dc.w	224		;period
		dc.w	20		;volume
		dc.w	0,0,0		;dummy

SpriteData:	dc.l	RoboSprites	;ptr to walk left anim
		dc.l	RoboSprites+4096	;ptr to walk right anim
		dc.l	RoboSprites+(4096*2) ;ptr to walk fire left anim
		dc.l	RoboSprites+(4096*3) ;ptr to walk fire right anim
		dc.l	SpriteDuckLeft	;ptr to duck left data
		dc.l	SpriteDuckRight	;ptr to duck right data
		dc.l	1	;SpriteFireData	;ptr to firesprite
		dc.l	.SpriteColors	;ptr to sprcolors
		dc.l	.JumpTable	;ptr to jumptable
		dc.l	.FallTable	;ptr to falltable
		dc.l	0		;current sprite internal
		dc.l	FeetMaskLeft	;pointer to Feetmasks
		dc.w	21		;hight in pixels
		dc.w	12		;Antal jump values
		dc.w	12		;Antal fall values
		dc.w	1		;horizontal speed on sprite
		dc.w	0		;adjustment in y pos
		dc.w	0		;direction
		dc.w	0,0,0		;xpos,ypos,xadd
		dc.w	0		;spritecounter
		dc.l	0		;current maskdata pointer

.SpriteColors	dc.w	$0000,$0ccf,$088e,$0554
.JumpTable	dc.w	00,-4,-4,-3,-3,-2,-2,-2,-1,-1,-1,-1 ;first word = dummy
.FallTable	dc.w	00,01,01,01,01,02,02,02,03,03,04,04 ;-- " " --


SpriteFireTable:	dc.l	0
		dc.l	.flame
		dc.l	.flamelong
		dc.l	-1

.flame		dc.l	SpriteFireANL	;leftskottpointer
		dc.l	SpriteFireANR	;rightskottpointer
		dc.l	0		;pointer to firecolors (not used)
		dc.l	.flametable	;pointer to firemovetable
		dc.w	0		;tablecounter (internal)
		dc.w	8		;antal moves in table
		dc.w	3,2		;antal animframes, speed
		dc.w	0,2		;anim, speed counter (internal)
		dc.w	0,0		;xpos,ypos (internal)
		dc.w	2		;hight
		dc.w	4,7		;relX,relY to mainsprite
		dc.w	0		;direction
.flametable	dc.w	4,4,4,4,4,4,4,4

.flamelong	dc.l	SpriteFireANL	;leftskottpointer
		dc.l	SpriteFireANR	;rightskottpointer
		dc.l	0		;pointer to firecolors (not used)
		dc.l	.flamelongtable	;pointer to firemovetable
		dc.w	0		;tablecounter (internal)
		dc.w	16		;antal moves in table
		dc.w	3,2		;antal animframes, speed
		dc.w	0,2		;anim, speed counter (internal)
		dc.w	0,0		;xpos,ypos (internal)
		dc.w	2		;hight
		dc.w	4,7		;relX,relY to mainsprite
		dc.w	0		;direction
.flamelongtable	dc.w	4,4,4,4,4,4,4,4,4,4,4,4,4,4,4,4
		even

ScoreGfx:		incbin	mission:pics/points.r
		even
IntroPicture:	incbin	mission:pics/intropicture.r		;saved as interl 320x141 3 bitpl
		even
OutroPicture:	incbin	mission:pics/outropic.r		;saved as interl 320x141 3 bitpl
		even
IntroLogo:	incbin	mission:pics/bountyhunterlogo.r	;saved as interl 320x141 3 bitpl
		even
PresentsPicture:	incbin	mission:pics/presents.r		;saved as interl 192x84 2 bitpl (1:st 192x26)
		even
IntroCase:	incbin	mission:pics/minicase.r		;saved as interl 88x29 2 bitpl
		even
;LoadingPic:	incbin	mission:pics/loading.r		;saved as interl 104x12 2 bitpl
;		even
MusicIntroDat:	incbin	mission:P61.intromus
		even
MusicOutroDat:	incbin	mission:P61.outro
		even

		section	copper,data_c
		dc.l	"COP:"
Copper:		dc.w	$0128,$0000,$012a,$0000	;Testar detta om det fixar spritebug på A500!!
		dc.w	$0107,$fffe
		dc.w	$0096,$8020		;put on spritedma
		dc.w	$0100,$6400
copper1:		dc.w	$00e0,$0000,$00e2,$0000
copper2:		dc.w	$00e4,$0000,$00e6,$0000
copper3:		dc.w	$00e8,$0000,$00ea,$0000
copper4:		dc.w	$00ec,$0000,$00ee,$0000
copper5:		dc.w	$00f0,$0000,$00f2,$0000
copper6:		dc.w	$00f4,$0000,$00f6,$0000
		dc.w	$008e,$2c81,$0090,$05c1
		dc.w	$0092,$0038,$0094,$00d0
		dc.w	$0108,152,$010a,152
		;dc.w	$0104,%00000111	;blpcon2 priority  ORGINAL Blir fel på A5000
		dc.w	$0104,%00000100	;blpcon2 priority  detta funkar på A500+ en!!!
		dc.w	$0102,$0000	;bplcon1
		;dc.w	$0106,%01000000	;blpcon3 AGAstuff
		;dc.w	$01fc,%00000000	;fetchmode
		;dc.w	$010c,%00000001	;color choise

BackGroundCols:	dc.w	$0180,$0000,$0182,$0f33 ;fff
		dc.w	$0184,$0fbb,$0186,$0f66
		dc.w	$0188,$0f77,$018a,$0f88
		dc.w	$018c,$0f66,$018e,$0f44

EnemyCols:	dc.w	$0190,$0000,$0192,$0F55 ;fff
		dc.w	$0194,$099b,$0196,$0446
		dc.w	$0198,$05f0,$019a,$0160
		dc.w	$019c,$0f00,$019e,$0222

SpritePtr:	dc.w	$0120,$0000,$0122,$0000	;spr0ptr
		dc.w	$0124,$0000,$0126,$0000	;spr1ptr
FirePtr:		dc.w	$0128,$0000,$012a,$0000	;spr2ptr
WallExplosionPtr:	dc.w	$012c,$0000,$012e,$0000	;spr3ptr
ExplosionPtr:	dc.w	$0130,$0000,$0132,$0000	;spr4ptr
ExplosionPtr2:	dc.w	$0134,$0000,$0136,$0000	;spr5ptr
MousePtr:
GubExpPtr1:	dc.w	$0138,$0000,$013a,$0000	;spr6ptr
GubExpPtr2:	dc.w	$013c,$0000,$013e,$0000	;spr7ptr

SpriteCopCols:	dc.w	$01a0,$0000,$01a2,$024C	;gubbe
		dc.w	$01a4,$0643,$01a6,$0D97	;gubbe

FirecopCols:	dc.w	$01a8,$0000,$01aa,$0ff0	;Fire col
		dc.w	$01ac,$0f71,$01ae,$0a00	;Fire col

		dc.w	$01b0,$0000,$01b2,$0fff	;explosion
		dc.w	$01b4,$0ff0,$01b6,$0f00	;explosion
		dc.w	$01b8,$0000,$01ba,$0aaa
		dc.w	$01bc,$0777,$01be,$0333

******************** POINT & INFO SCREEN ************************
		dc.w	$f407,$fffe
		;dc.w	$0096,$0020
		;dc.w	$0142,4711
		dc.w	$0100,$4200 ;,$0106,$0000
		;dc.w	$008e,$2c81,$0090,$2cc1
		;dc.w	$0092,$0038,$0094,$00d0
		dc.w	$0108,$0000,$010a,$0000
InfoCop1:		dc.w	$00e0,$0000,$00e2,$0000
InfoCop2:		dc.w	$00e4,$0000,$00e6,$0000
InfoCop3:		dc.w	$00e8,$0000,$00ea,$0000
InfoCop4:		dc.w	$00ec,$0000,$00ee,$0000

		dc.w	$0180,$0000,$0182,$0000
		dc.w	$0184,$0225,$0186,$00f0	;bountyshadow, pointscolor
		dc.w	$0188,$066f,$018a,$0070	;bountycolor , pointshadow
		dc.w	$018c,$0fff,$018e,$0333	;????        ,points outline
		dc.w	$0190,$0fff,$0192,$0f00	;????        ,textcolor
		dc.w	$0194,$0800,$0196,$0333	;textshadow  ,textoutline

		dc.w	$0198,$000,$019a,$0000	;bar leftcol, not used

		dc.w	$019c,$0f0f,$019e,$0fff	;left bar backcol

		dc.w	$f707,$fffe
		dc.w	$0198,$022f,$019c,$0f22	;bar leftcol, bar rightcol
		dc.w	$f807,$fffe
		dc.w	$0198,$044f,$019c,$0f44	;bar leftcol, bar rightcol
		dc.w	$f907,$fffe
		dc.w	$0198,$066f,$019c,$0f66	;bar leftcol, bar rightcol
		dc.w	$fa07,$fffe
		dc.w	$0198,$044f,$019c,$0f44	;bar leftcol, bar rightcol
		dc.w	$fb07,$fffe
		dc.w	$0198,$022f,$019c,$0f22	;bar leftcol, bar rightcol

		dc.l	-2

******************** INTRO SCREEN ************************

IntroCopper:	dc.w	$0107,$fffe
		dc.w	$0096,$0020		;turn off spritedma
IntroCopper1:	dc.w	$00e0,$0000,$00e2,$0000
IntroCopper2:	dc.w	$00e4,$0000,$00e6,$0000
IntroCopper3:	dc.w	$00e8,$0000,$00ea,$0000
IntroCopper4:	dc.w	$00ec,$0000,$00ee,$0000
IntroCopper5:	dc.w	$00f0,$0000,$00f2,$0000
IntroCopper6:	dc.w	$00f4,$0000,$00f6,$0000
		dc.w	$0100,$5400
		dc.w	$008e,$2c81,$0090,$2cc1
		dc.w	$0092,$0038,$0094,$00d0
		dc.w	$0108,152,$010a,88
		dc.w	$0102,$0000
		dc.w	$0104,%01000000	;blpcon2 priority
		;dc.w	$0106,%01000000	;blpcon3 AGAstuff
		;dc.w	$01fc,%00000000	;fetchmode
		;dc.w	$010c,%00000001	;color choise

IntroColCops:	dc.w	$0180,$0000,$0182,$0fff	;logo background colors
		dc.w	$0184,$0fe0,$0186,$006f
		dc.w	$0188,$0444,$018a,$0888
		dc.w	$018c,$0ccc,$018e,$0d20

IntroFontCol:	dc.w	$0190,$0000,$0192,$0000	;fontcolor
		dc.w	$0194,$0000,$0196,$0000
		dc.w	$0198,$05f0,$019a,$0160
		dc.w	$019c,$0f00,$019e,$0222

		dc.l	-2

******************** LOAD SCREEN ************************

LoadCopper:	dc.w	$0107,$fffe
		dc.w	$0096,$0020		;turn off spritedma
LoadCopper1:	dc.w	$00e0,$0000,$00e2,$0000
LoadCopper2:	dc.w	$00e4,$0000,$00e6,$0000
		dc.w	$0100,$2400
		dc.w	$008e,$2c81,$0090,$2cc1
		dc.w	$0092,$0038,$0094,$00d0
		dc.w	$0108,000,$010a,00
		dc.w	$0102,$0000
		dc.w	$0104,%01000000	;blpcon2 priority

		dc.w	$0180,$0000,$0182,$0fff	;logo background colors
		dc.w	$0184,$0fe0,$0186,$006f
		dc.l	-2

		section	screen,bss_c
BitMapData:
Pic1:		ds.b	64		;background
Pic2:		ds.b	64
Pic3:		ds.b	(192*256)-128
Pic4:		ds.b	64		;bobscreen
		ds.b	64
		ds.b	(192*256)-128
Pic4a:		ds.b	64		;bobscreen
		ds.b	64
		ds.b	(192*256)-128

BitMapDataSize	equ	*-BitMapData

		section	gfx,data_c
RoboSprites:	incbin	mission:pics/robosprites.data
		even
SpriteDuckLeft:	incbin	mission:pics/robotduck.left2.data
		even
SpriteDuckRight:	incbin	mission:pics/robotduck.right2.data
		even
SpriteExplosion:	incbin	mission:pics/explosion.data
		even
SpriteWallExp:	incbin	mission:pics/wallexp.data
		even

InfoFrame:	incbin	mission:pics/scoreboard.r	;4 bitplanes 320*18
InfoFrame2:	equ	InfoFrame+(18*40)
InfoFrame3:	equ	InfoFrame+((18*40)*2)
InfoFrame4:	equ	InfoFrame+((18*40)*3)
		cnop	0,8
		even

GameOverSprite:	incbin	mission:pics/gamover.data
		even

SpriteFireANL:	dc.w	$0000,$0000	;3 frames 2 pixels hight
		dc.w	$dac0,$2740
		dc.w	$ea80,$1d80
		dc.w	$0000,$0000

		dc.w	$0000,$0000
		dc.w	$ed80,$1380
		dc.w	$d540,$2ec0
		dc.w	$0000,$0000

		dc.w	$0000,$0000
		dc.w	$d680,$2dc0
		dc.w	$ea80,$1780
		dc.w	$0000,$0000


SpriteFireANR:	dc.w	$0000,$0000	;3 frames 2 pixels hög
		dc.w	$d6c0,$b900
		dc.w	$55c0,$6e00
		dc.w	$0000,$0000

		dc.w	$0000,$0000
		dc.w	$6dc0,$7200
		dc.w	$aac0,$dd00
		dc.w	$0000,$0000

		dc.w	$0000,$0000
		dc.w	$5ac0,$ed00
		dc.w	$55c0,$7a00
		dc.w	$0000,$0000

MouseSpr:		dc.w	0,0		;ctrlword	
		dc.w	%1111111111111111,0	
		dc.w	%1000000000000000,0	
		dc.w	%1000000000000000,0	
		dc.w	%1000000000000000,0	
		dc.w	%1000000000000000,0	
		dc.w	%1000000000000000,0	
		dc.w	%1000000000000000,0	
Kuken:		dc.w	%1000000000000000,0	
		dc.w	%1000000000000000,0	
		dc.w	%1000000000000000,0	
		dc.w	%1000000000000000,0	
		dc.w	%1000000000000000,0	
		dc.w	%1000000000000000,0	
		dc.w	%1000000000000000,0	
		dc.w	%1000000000000000,0	
		dc.w	%1000000000000000,0	
		dc.w	0,0		;endword

		even
MusicIntroSam:	incbin	mission:smp.intromus
		even
MusicOutroSam:	incbin	mission:smp.outro
		even

BountyDie.sound:	dc.l	0
		incbin	mission:sfx/bountydie
		even

DieEnemy.sound:	dc.l	0
		incbin	mission:sfx/dieenemy
		even

EnemyShoot.sound:	dc.l	0
		incbin	mission:sfx/enemyshoot
		even

GetCoin.sound:	dc.l	0
		incbin	mission:sfx/getcoin
		even

GetHealth.sound:	dc.l	0
		incbin	mission:sfx/gethealth
		even

Jump.sound:	dc.l	0
		incbin	mission:sfx/jump
		even

Step.sound:	dc.l	0
		incbin	mission:sfx/step
		even

WallShoot.sound:	dc.l	0
		incbin	mission:sfx/wallshoot
		even

*****************************************************************

* The Player 6.1A for Devpac 3 (and later ;) *
* NEEDS:
*		Default sizes must be words (ASM-One default...)
*		Preferably no optimizations on (the jump table must be word jumps)
*		Tested with Devpac 3.04
		
;start = 34		;Starting position

fade	= 0		;0 = Normal, NO master volume control possible
		;1 = Use master volume (P61_Master)

jump	= 1	;0 = do NOT include position jump code (P61_SetPosition)
		;1 = Include

system	= 0	;0 = killer
		;1 = friendly

CIA	= 1	;0 = CIA disabled
		;1 = CIA enabled

exec	= 1		;0 = ExecBase destroyed
		;1 = ExecBase valid

lev6	= 1		;0 = NonLev6
		;1 = Lev6 used

opt020	= 0	;0 = MC680x0 code
		;1 = MC68020+ or better

channels	= 4	;amount of channels to be played

use	= -1	;The Usecode

	incdir	include:
	include	mission:Player61.i


	section	Player6.1A,code

	movem.l	d0-a6,-(sp)
	lea	$dff000,a6
	ifeq	system
	move	$1c(a6),-(sp)
	move	#$7fff,$9a(a6)
	move	2(a6),-(sp)
	move	#$7ff,$96(a6)
	endc

;	lea	P61_data,a0	;Module
	sub.l	a1,a1		;No separate samples
;	lea	P61_smp,a1	;Samples

	lea	samples,a2	;Sample buffer
	moveq	#0,d0		;Auto Detect
	bsr	P61_motuuli+P61_InitOffset

	tst	d0		;Went ok?
	bne	P61_exit

P61_sync
	ifeq	CIA
	move.l	4(a6),d0
	andi.l	#$1ff00,d0
	cmp.l	#$8100,d0
	bne.b	P61_sync

P61_sync2
	move.l	4(a6),d0
	andi.l	#$1ff00,d0
	cmp.l	#$8200,d0
	bne.b	P61_sync2

	move	#$fff,$180(a6)
	bsr	P61_motuuli+P61_MusicOffset
	clr	$180(a6)

	moveq	#0,d0
	move	6(a6),d0
	sub.l	#$8200,d0
	cmp.l	P61_raster(pc),d0
	ble.b	P61_kosj
	move	d0,P61_raster+2
P61_kosj
	tst	P61_raster2+2
	bne.b	P61_doing
	move	d0,P61_raster2+2
	bra.b	P61_doneg
P61_doing
	add.l	P61_raster2(pc),d0
	asr.l	#1,d0
	move.l	d0,P61_raster2
P61_doneg
	addq.l	#1,P61_frames

	ifne	fade
	btst	#2,$16(a6)
	bne.b	P61_jid
	move	P61_diri(pc),d0
	sub	d0,P61_motuuli+P61_MasterVolume
	bne.b	P61_judo
	neg	P61_diri
	bra.b	P61_jid
P61_judo
	cmp	#64,P61_motuuli+P61_MasterVolume
	bne.b	P61_jid
	neg	P61_diri
	endc

P61_jid
	endc

	btst	#6,$bfe001
	bne	P61_sync

P61_exit
	bsr	P61_motuuli+P61_EndOffset

	ifeq	system
	move	(sp)+,d7
	bset	#15,d7
	move	#$7ff,$96(a6)
	move	d7,$96(a6)

	move	(sp)+,d7
	bset	#15,d7
	move	#$7fff,$9a(a6)
	move	d7,$9a(a6)
	endc
	movem.l	(sp)+,d0-a6

	move.l	P61_raster(pc),d0
	move.l	P61_raster2(pc),d1
	move.l	P61_frames(pc),d2
	move.l	P61_positionbase(pc),a0
	move.l	P61_patternbase(pc),a1
	move.l	P61_spos(pc),a2
	rts

P61_IRQsave	dc	0
P61_DMAsave	dc	0
P61_raster	dc.l	0
P61_raster2	dc.l	0
P61_frames	dc.l	0
P61_diri		dc	1

*********************************
*        Player 6.1A ®		*
*      All in one-version	*
*        Version 610.2		*
*   © 1992-95 Jarno Paananen	*
*     All rights reserved	*
*********************************


******** START OF BINARY FILE **************

P61_motuuli
	bra.w	P61_Init
	ifeq	CIA
	bra.w	P61_Music
	else
	rts
	rts
	endc
	bra.w	P61_End
	rts				;no P61_SetRepeat
	rts
	bra.w	P61_SetPosition

P61_Master	dc	64		;Master volume (0-64)
P61_Tempo		dc	1		;Use tempo? 0=no,non-zero=yes
P61_Play		dc	1		;Stop flag (0=stop)
P61_E8		dc	0		;Info nybble after command E8
P61_VBR		dc.l	0		;If you're using non-valid execbase
					;put VBR here! (Otherwise 0 assumed)
					;You can also get VBR from here, if
					;using exec-valid version

P61_Pos		dc	0		;Current song position
P61_Patt		dc	0		;Current pattern
P61_CRow		dc	0		;Current pattern row

P61_Temp0Offset
	dc.l	P61_temp0-P61_motuuli
P61_Temp1Offset
	dc.l	P61_temp1-P61_motuuli
P61_Temp2Offset
	dc.l	P61_temp2-P61_motuuli
P61_Temp3Offset
	dc.l	P61_temp3-P61_motuuli

P61_getnote	macro
	moveq	#$7e,d0
	and.b	(a5),d0
	beq.b	.nonote
	ifne	P61_vib
	clr.b	P61_VibPos(a5)
	endc
	ifne	P61_tre
	clr.b	P61_TrePos(a5)
	endc

	ifne	P61_ft
	add	P61_Fine(a5),d0
	endc
	move	d0,P61_Note(a5)
	move	(a2,d0),P61_Period(a5)

.nonote
	endm

	ifeq	system
	ifne	CIA
P61_intti
	movem.l	d0-a6,-(sp)
	tst.b	$bfdd00
	lea	$dff000,a6
	move	#$2000,$9c(a6)
;	move	#$fff,$180(a6)
	bsr	P61_Music
;	move	#0,$180(a6)
	movem.l	(sp)+,d0-a6
	nop
	rte
	endc
	endc

	ifne	system
P61_lev6server
	movem.l	d2-d7/a2-a6,-(sp)
	lea	P61_timeron(pc),a0
	tst	(a0)
	beq.b	P61_ohi

	lea	$dff000,a6
	move	P61_server(pc),d0
	beq.b	P61_musica
	subq	#1,d0
	beq	P61_dmason
	bra	P61_setrepeat

P61_musica
	bsr	P61_Music

P61_ohi	movem.l	(sp)+,d2-d7/a2-a6
	moveq	#1,d0
	rts
	endc

;­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­
;­ Call P61_Init to initialize the playroutine	­
;­ D0 --> Timer detection (for CIA-version)	­
;­ A0 --> Address to the module			­
;­ A1 --> Address to samples/0 if in the module	­
;­ A2 --> Address to sample buffer		­
;­ D0 <-- 0 if succeeded			­
;­ A6 <-- $DFF000				­
;­ 		Uses D0-A6			­
;­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­

P61_Init
	cmp.l	#"P61A",(a0)+
	beq.b	.modok
	subq.l	#4,a0

.modok
	ifne	CIA
	move	d0,-(sp)
	endc

	moveq	#0,d0
	cmp.l	d0,a1
	bne.b	.redirect

	move	(a0),d0
	lea	(a0,d0.l),a1
.redirect
	move.l	a2,a6
	lea	8(a0),a2
	moveq	#$40,d0
	and.b	3(a0),d0
	bne.b	.buffer
	move.l	a1,a6
	subq.l	#4,a2
.buffer

	lea	P61_cn(pc),a3
	moveq	#$1f,d1
	and.b	3(a0),d1
	move.l	a0,-(sp)
	lea	P61_samples(pc),a4
	subq	#1,d1
	moveq	#0,d4
P61_lopos
	move.l	a6,(a4)+
	move	(a2)+,d4
	bpl.b	P61_kook
	neg	d4
	lea	P61_samples-16(pc),a5
	ifeq	opt020
	asl	#4,d4
	move.l	(a5,d4),d6
	else
	add	d4,d4
	move.l	(a5,d4*8),d6
	endc
	move.l	d6,-4(a4)
	move	4(a5,d4),d4
	sub.l	d4,a6
	sub.l	d4,a6
	bra.b	P61_jatk

P61_kook
	move.l	a6,d6
	tst.b	3(a0)
	bpl.b	P61_jatk

	tst.b	(a2)
	bmi.b	P61_jatk

	move	d4,d0
	subq	#2,d0
	bmi.b	P61_jatk

	move.l	a1,a5
	move.b	(a5)+,d2
	sub.b	(a5),d2
	move.b	d2,(a5)+
.loop	sub.b	(a5),d2
	move.b	d2,(a5)+
	sub.b	(a5),d2
	move.b	d2,(a5)+
	dbf	d0,.loop

P61_jatk
	move	d4,(a4)+
	moveq	#0,d2
	move.b	(a2)+,d2
	moveq	#0,d3
	move.b	(a2)+,d3

	moveq	#0,d0
	move	(a2)+,d0
	bmi.b	.norepeat

	move	d4,d5
	sub	d0,d5
	move.l	d6,a5

	add.l	d0,a5
	add.l	d0,a5

	move.l	a5,(a4)+
	move	d5,(a4)+
	bra.b	P61_gene
.norepeat
	move.l	d6,(a4)+
	move	#1,(a4)+
P61_gene
	move	d3,(a4)+
	moveq	#$f,d0
	and	d2,d0
	mulu	#74,d0
	move	d0,(a4)+

	tst	-6(a2)
	bmi.b	.nobuffer

	moveq	#$40,d0
	and.b	3(a0),d0
	beq.b	.nobuffer

	move	d4,d7
	tst.b	d2
	bpl.b	.copy

	subq	#1,d7
	moveq	#0,d5
	moveq	#0,d4
.lo	move.b	(a1)+,d4
	moveq	#$f,d3
	and	d4,d3
	lsr	#4,d4

	sub.b	.table(pc,d4),d5
	move.b	d5,(a6)+
	sub.b	.table(pc,d3),d5
	move.b	d5,(a6)+
	dbf	d7,.lo
	bra.b	.kop

.copy	add	d7,d7
	subq	#1,d7
.cob	move.b	(a1)+,(a6)+
	dbf	d7,.cob
	bra.b	.kop

.table dc.b	0,1,2,4,8,16,32,64,128,-64,-32,-16,-8,-4,-2,-1

.nobuffer
	move.l	d4,d6
	add.l	d6,d6
	add.l	d6,a6
	add.l	d6,a1
.kop	dbf	d1,P61_lopos

	move.l	(sp)+,a0
	and.b	#$7f,3(a0)

	move.l	a2,-(sp)

	lea	P61_temp0(pc),a1
	lea	P61_temp1(pc),a2
	lea	P61_temp2(pc),a4
	lea	P61_temp3(pc),a5
	moveq	#Channel_Block_SIZE/2-2,d0

	moveq	#0,d1
.cl	move	d1,(a1)+
	move	d1,(a2)+
	move	d1,(a4)+
	move	d1,(a5)+
	dbf	d0,.cl

	lea	P61_temp0-P61_cn(a3),a1
	lea	P61_emptysample-P61_cn(a3),a2
	;moveq	#channels-1,d0
	move.w	Channels,d0
.loo	move.l	a2,P61_Sample(a2)
	dbf	d0,.loo

	move.l	(sp)+,a2
	move.l	a2,P61_positionbase-P61_cn(a3)

	moveq	#$7f,d1
	and.b	2(a0),d1

	ifeq	opt020
	lsl	#3,d1
	lea	(a2,d1.l),a4
	else
	lea	(a2,d1.l*8),a4
	endc
	move.l	a4,P61_possibase-P61_cn(a3)

	move.l	a4,a1
	moveq	#-1,d0
.search	cmp.b	(a1)+,d0
	bne.b	.search
	move.l	a1,P61_patternbase-P61_cn(a3)	
	move.l	a1,d0
	sub.l	a4,d0
	move	d0,P61_slen-P61_cn(a3)

	;ifd	start		;removed by me
	;lea	start(a4),a4	; -""-
	;endc			; -""-    look at top of playroutine!!!

	add.w	MusicStartPos,a4	;added by me /perty

	moveq	#0,d0
	move.b	(a4)+,d0
	move.l	a4,P61_spos-P61_cn(a3)
	lsl	#3,d0
	add.l	d0,a2

	move.l	a1,a4
	moveq	#0,d0	
	move	(a2)+,d0
	lea	(a4,d0.l),a1
	move.l	a1,P61_ChaPos+P61_temp0-P61_cn(a3)
	move	(a2)+,d0
	lea	(a4,d0.l),a1
	move.l	a1,P61_ChaPos+P61_temp1-P61_cn(a3)
	move	(a2)+,d0
	lea	(a4,d0.l),a1
	move.l	a1,P61_ChaPos+P61_temp2-P61_cn(a3)
	move	(a2)+,d0
	lea	(a4,d0.l),a1
	move.l	a1,P61_ChaPos+P61_temp3-P61_cn(a3)

	lea	P61_setrepeat(pc),a0
	move.l	a0,P61_intaddr-P61_cn(a3)

	move	#63,P61_rowpos-P61_cn(a3)
	move	#6,P61_speed-P61_cn(a3)
	move	#5,P61_speed2-P61_cn(a3)
	clr	P61_speedis1-P61_cn(a3)

	ifne	P61_pl
	clr.l	P61_plcount-P61_cn(a3)
	endc

	ifne	P61_pde
	clr	P61_pdelay-P61_cn(a3)
	clr	P61_pdflag-P61_cn(a3)
	endc
	clr	(a3)

	moveq	#2,d0
	and.b	$bfe001,d0
	move.b	d0,P61_ofilter-P61_cn(a3)
	bset	#1,$bfe001

	ifeq	system
	ifne	exec
	move.l	4.w,a6
	moveq	#0,d0
	btst	d0,297(a6)
	beq.b	.no68010

	lea	P61_liko(pc),a5
	jsr	-$1e(a6)

.no68010
	move.l	d0,P61_VBR-P61_cn(a3)
	endc

	move.l	P61_VBR-P61_cn(a3),a0
	lea	$78(a0),a0
	move.l	a0,P61_vektori-P61_cn(a3)

	move.l	(a0),P61_oldlev6-P61_cn(a3)
	lea	P61_dmason(pc),a1
	move.l	a1,(a0)
	endc

	moveq	#0,d0
	lea	$dff000,a6
	move	d0,$a8(a6)
	move	d0,$b8(a6)
	move	d0,$c8(a6)
	move	d0,$d8(a6)
	move	#$f,$96(a6)

	ifeq	system
	lea	P61_dmason(pc),a1
	move.l	a1,(a0)
	move	#$2000,$9a(a6)
	lea	$bfd000,a0
	lea	P61_timers(pc),a1
	move.b	#$7f,$d00(a0)
	move.b	#$10,$e00(a0)
	move.b	#$10,$f00(a0)
	move.b	$400(a0),(a1)+
	move.b	$500(a0),(a1)+
	move.b	$600(a0),(a1)+
	move.b	$700(a0),(a1)
	endc

	ifeq	system!CIA
	move.b	#$82,$d00(a0)
	endc

	ifne	CIA
	move	(sp)+,d0
	subq	#1,d0
	beq.b	P61_ForcePAL
	subq	#1,d0
	beq.b	P61_NTSC
	ifne	exec
	move.l	4.w,a1
	cmp.b	#60,$213(a1)	;PowerSupplyFrequency
	beq.b	P61_NTSC
	endc
P61_ForcePAL
	move.l	#1773447,d0	;PAL
	bra.b	P61_setcia
P61_NTSC
	move.l	#1789773,d0	;NTSC
P61_setcia
	move.l	d0,P61_timer-P61_cn(a3)
	divu	#125,d0
	move	d0,P61_thi2-P61_cn(a3)
	sub	#$1f0*2,d0
	move	d0,P61_thi-P61_cn(a3)

	ifeq	system
	move	P61_thi2-P61_cn(a3),d0
	move.b	d0,$400(a0)
	lsr	#8,d0
	move.b	d0,$500(a0)
	lea	P61_intti(pc),a1
	move.l	a1,P61_tintti-P61_cn(a3)
	move.l	P61_vektori(pc),a2
	move.l	a1,(a2)
	move.b	#$83,$d00(a0)
	move.b	#$11,$e00(a0)
	endc
	endc

	ifeq	system
	move	#$e000,$9a(a6)
	moveq	#0,d0
	rts

	ifne	exec
P61_liko
	dc.l	$4E7A0801		;MOVEC	VBR,d0
	rte
	endc
	endc

	ifne	system
	move.l	a6,-(sp)

	ifne	CIA
	clr	P61_server-P61_cn(a3)
	else
	move	#1,P61_server-P61_cn(a3)
	endc

	move.l	4.w,a6
	moveq	#-1,d0
	jsr	-$14a(a6)
	move.b	d0,P61_sigbit-P61_cn(a3)
	bmi	P61_err

	lea	P61_allocport(pc),a1
	move.l	a1,P61_portti-P61_cn(a3)
	move.b	d0,15(a1)
	move.l	a1,-(sp)
	suba.l	a1,a1
	jsr	-$126(a6)
	move.l	(sp)+,a1
	move.l	d0,16(a1)
	lea	P61_reqlist(pc),a0
	move.l	a0,(a0)
	addq.l	#4,(a0)
	clr.l	4(a0)
	move.l	a0,8(a0)

	lea	P61_dat(pc),a1
	move.l	a1,P61_reqdata-P61_cn(a3)
	lea	P61_allocreq(pc),a1
	lea	P61_audiodev(pc),a0
	moveq	#0,d0
	moveq	#0,d1
	jsr	-$1bc(a6)
	tst.l	d0
	bne	P61_err
	st.b	P61_audioopen-P61_cn(a3)

	lea	P61_timerint(pc),a1
	move.l	a1,P61_timerdata-P61_cn(a3)
	lea	P61_lev6server(pc),a1
	move.l	a1,P61_timerdata+8-P61_cn(a3)

	moveq	#0,d3
	lea	P61_cianame(pc),a1
P61_openciares
	moveq	#0,d0
	move.l	4.w,a6
	jsr	-$1f2(a6)
	move.l	d0,P61_ciares-P61_cn(a3)
	beq.b	P61_err
	move.l	d0,a6
	lea	P61_timerinterrupt(pc),a1
	moveq	#0,d0
	jsr	-6(a6)
	tst.l	d0
	beq.b	P61_gottimer
	addq.l	#4,d3
	lea	P61_timerinterrupt(pc),a1
	moveq	#1,d0
	jsr	-6(a6)
	tst.l	d0
	bne.b	P61_err

P61_gottimer
	lea	P61_craddr+8(pc),a6
	move.l	P61_ciaaddr(pc,d3),d0
	move.l	d0,(a6)
	sub	#$100,d0
	move.l	d0,-(a6)
	moveq	#2,d3
	btst	#9,d0
	bne.b	P61_timerB
	subq.b	#1,d3
	add	#$100,d0
P61_timerB
	add	#$900,d0
	move.l	d0,-(a6)
	move.l	d0,a0
	and.b	#%10000000,(a0)
	move.b	d3,P61_timeropen-P61_cn(a3)
	moveq	#0,d0
	ifne	CIA
	move.l	P61_craddr+4(pc),a1
	move.b	P61_tlo(pc),(a1)
	move.b	P61_thi(pc),$100(a1)
	endc
	or.b	#$19,(a0)
	st	P61_timeron-P61_cn(a3)
P61_pois
	move.l	(sp)+,a6
	rts

P61_err	moveq	#-1,d0
	bra.b	P61_pois
	rts

P61_ciaaddr
	dc.l	$bfd500,$bfd700
	endc

;­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­
;­     	Call P61_End to stop the music		­
;­   A6 --> Customchip baseaddress ($DFF000)	­
;­		Uses D0/D1/A0/A1/A3		­
;­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­

P61_End	moveq	#0,d0
	move	d0,$a8(a6)
	move	d0,$b8(a6)
	move	d0,$c8(a6)
	move	d0,$d8(a6)
	move	#$f,$96(a6)

	and.b	#~2,$bfe001
	move.b	P61_ofilter(pc),d0
	or.b	d0,$bfe001

	ifeq	system
	move	#$2000,$9a(a6)
	move.l	P61_vektori(pc),a0
	move.l	P61_oldlev6(pc),(a0)
	lea	$bfd000,a0
	lea	P61_timers(pc),a1
	move.b	(a1)+,$400(a0)
	move.b	(a1)+,$500(a0)
	move.b	(a1)+,$600(a0)
	move.b	(a1)+,$700(a0)
	move.b	#$10,$e00(a0)
	move.b	#$10,$f00(a0)

	else

	clr	P61_timeron-P61_cn(a3)
	move.l	a6,-(sp)
	lea	P61_cn(pc),a3
	moveq	#0,d0
	move.b	P61_timeropen(pc),d0
	beq.b	P61_rem1
	move.l	P61_ciares(pc),a6
	lea	P61_timerinterrupt(pc),a1
	subq.b	#1,d0
	jsr	-12(a6)
P61_rem1
	move.l	4.w,a6
	tst.b	P61_audioopen-P61_cn(a3)
	beq.b	P61_rem2
	lea	P61_allocreq(pc),a1
	jsr	-$1c2(a6)
	clr.b	P61_audioopen-P61_cn(a3)
P61_rem2
	moveq	#0,d0
	move.b	P61_sigbit(pc),d0
	bmi.b	P61_rem3
	jsr	-$150(a6)
	st	P61_sigbit-P61_cn(a3)
P61_rem3
	move.l	(sp)+,a6
	endc
	rts

	ifne	fade
P61_mfade
	move	P61_Master(pc),d0
	move	P61_temp0+P61_Shadow(pc),d1
	mulu	d0,d1
	lsr	#6,d1
	move	d1,$a8(a6)

	ifgt	channels-1
	move	P61_temp1+P61_Shadow(pc),d1
	mulu	d0,d1
	lsr	#6,d1
	move	d1,$b8(a6)
	endc

	ifgt	channels-2
	move	P61_temp2+P61_Shadow(pc),d1
	mulu	d0,d1
	lsr	#6,d1
	move	d1,$c8(a6)
	endc

	ifgt	channels-3
	move	P61_temp3+P61_Shadow(pc),d1
	mulu	d0,d1
	lsr	#6,d1
	move	d1,$d8(a6)
	endc
	rts
	endc
	

;­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­
;­ Call P61_SetPosition to jump to a specific	­
;­	      position in the song.		­
;­ D0.l --> Position				­
;­ Starts from the beginning if out of limits.	­
;­          	Uses A0/A1/A3/D0-D3		­
;­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­

	ifne	jump
P61_SetPosition
	lea	P61_cn(pc),a3
	ifne	P61_pl
	clr	P61_plflag-P61_cn(a3)
	endc
	moveq	#0,d1
	move.b	d0,d1
	move.l	d1,d0
	cmp	P61_slen-P61_cn(a3),d0
	blo.b	.e
	moveq	#0,d0
.e	move	d0,P61_Pos-P61_cn(a3)
	add.l	P61_possibase(pc),d0
	move.l	d0,P61_spos-P61_cn(a3)

	moveq	#64,d0
	move	d0,P61_rowpos-P61_cn(a3)
	clr	P61_CRow-P61_cn(a3)
	move.l	P61_spos(pc),a1
	move.l	P61_patternbase(pc),a0
	addq	#1,P61_Pos-P61_cn(a3)
	move.b	(a1)+,d0
	move.l	a1,P61_spos-P61_cn(a3)
	move.l	P61_positionbase(pc),a1
	move	d0,P61_Patt-P61_cn(a3)
	lsl	#3,d0
	add.l	d0,a1
	movem	(a1),d0-d3
	lea	(a0,d0.l),a1
	move	d1,d0
	move.l	a1,P61_ChaPos+P61_temp0-P61_cn(a3)
	lea	(a0,d0.l),a1
	move.l	a1,P61_ChaPos+P61_temp1-P61_cn(a3)
	move	d2,d0
	lea	(a0,d0.l),a1
	move.l	a1,P61_ChaPos+P61_temp2-P61_cn(a3)
	move	d3,d0
	add.l	d0,a0
	move.l	a0,P61_ChaPos+P61_temp3-P61_cn(a3)
	rts
	endc

;­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­
;­ Call P61_Music every frame to play the music	­
;­	  _NOT_ if CIA-version is used!		­
;­ A6 --> Customchip baseaddress ($DFF000)	­
;­          	Uses A0-A5/D0-D7		­
;­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­

P61_Music
	lea	P61_cn(pc),a3

	tst	P61_Play-P61_cn(a3)
	bne.b	P61_ohitaaa
	ifne	CIA
	ifne	system
	move.l	P61_craddr+4(pc),a0
	move.b	P61_tlo2(pc),(a0)
	move.b	P61_thi2(pc),$100(a0)
	endc
	endc
	rts

P61_ohitaaa
	ifne	fade
	pea	P61_mfade(pc)
	endc

	moveq	#Channel_Block_SIZE,d6
	moveq	#16,d7

	move	(a3),d4
	addq	#1,d4
	cmp	P61_speed(pc),d4
	beq	P61_playtime

	move	d4,(a3)

P61_delay
	ifne	CIA
	ifne	system
	move.l	P61_craddr+4(pc),a0
	move.b	P61_tlo2(pc),(a0)
	move.b	P61_thi2(pc),$100(a0)
	endc
	endc

	lea	P61_temp0(pc),a5
	lea	$a0(a6),a4

	;moveq	#channels-1,d5
	move.w	Channels,d5		;added by me!
P61_lopas
	tst	P61_OnOff(a5)
	beq	P61_contfxdone
	moveq	#$f,d0
	and	(a5),d0
	ifeq	opt020
	add	d0,d0
	move	P61_jtab2(pc,d0),d0
	else
	move	P61_jtab2(pc,d0*2),d0
	endc
	jmp	P61_jtab2(pc,d0)

P61_jtab2
	dc	P61_contfxdone-P61_jtab2

	ifne	P61_pu
	dc	P61_portup-P61_jtab2
	else
	dc	P61_contfxdone-P61_jtab2
	endc

	ifne	P61_pd
	dc	P61_portdwn-P61_jtab2
	else
	dc	P61_contfxdone-P61_jtab2
	endc

	ifne	P61_tp
	dc	P61_toneport-P61_jtab2
	else
	dc	P61_contfxdone-P61_jtab2
	endc

	ifne	P61_vib
	dc	P61_vib2-P61_jtab2
	else
	dc	P61_contfxdone-P61_jtab2
	endc

	ifne	P61_tpvs
	dc	P61_tpochvslide-P61_jtab2
	else
	dc	P61_contfxdone-P61_jtab2
	endc

	ifne	P61_vbvs
	dc	P61_vibochvslide-P61_jtab2
	else
	dc	P61_contfxdone-P61_jtab2
	endc

	ifne	P61_tre
	dc	P61_tremo-P61_jtab2
	else
	dc	P61_contfxdone-P61_jtab2
	endc

	ifne	P61_arp
	dc	P61_arpeggio-P61_jtab2
	else
	dc	P61_contfxdone-P61_jtab2
	endc

	dc	P61_contfxdone-P61_jtab2

	ifne	P61_vs
	dc	P61_volslide-P61_jtab2
	else
	dc	P61_contfxdone-P61_jtab2
	endc

	dc	P61_contfxdone-P61_jtab2
	dc	P61_contfxdone-P61_jtab2
	dc	P61_contfxdone-P61_jtab2

	ifne	P61_ec
	dc	P61_contecommands-P61_jtab2
	else
	dc	P61_contfxdone-P61_jtab2
	endc
	dc	P61_contfxdone-P61_jtab2

	ifne	P61_ec
P61_contecommands
	move.b	P61_Info(a5),d0
	and	#$f0,d0
	lsr	#3,d0
	move	P61_etab2(pc,d0),d0
	jmp	P61_etab2(pc,d0)

P61_etab2
	dc	P61_contfxdone-P61_etab2

	ifne	P61_fsu
	dc	P61_fineup2-P61_etab2
	else
	dc	P61_contfxdone-P61_etab2
	endc

	ifne	P61_fsd
	dc	P61_finedwn2-P61_etab2
	else
	dc	P61_contfxdone-P61_etab2
	endc

	dc	P61_contfxdone-P61_etab2
	dc	P61_contfxdone-P61_etab2

	dc	P61_contfxdone-P61_etab2
	dc	P61_contfxdone-P61_etab2

	dc	P61_contfxdone-P61_etab2
	dc	P61_contfxdone-P61_etab2

	ifne	P61_rt
	dc	P61_retrig-P61_etab2
	else
	dc	P61_contfxdone-P61_etab2
	endc

	ifne	P61_fvu
	dc	P61_finevup2-P61_etab2
	else
	dc	P61_contfxdone-P61_etab2
	endc

	ifne	P61_fvd
	dc	P61_finevdwn2-P61_etab2
	else
	dc	P61_contfxdone-P61_etab2
	endc

	ifne	P61_nc
	dc	P61_notecut-P61_etab2
	else
	dc	P61_contfxdone-P61_etab2
	endc

	ifne	P61_nd
	dc	P61_notedelay-P61_etab2
	else
	dc	P61_contfxdone-P61_etab2
	endc

	dc	P61_contfxdone-P61_etab2
	dc	P61_contfxdone-P61_etab2
	endc

	ifne	P61_fsu
P61_fineup2
	tst	(a3)
	bne	P61_contfxdone
	moveq	#$f,d0
	and.b	P61_Info(a5),d0
	sub	d0,P61_Period(a5)
	moveq	#113,d0
	cmp	P61_Period(a5),d0
	ble.b	.jup
	move	d0,P61_Period(a5)
.jup	move	P61_Period(a5),6(a4)
	bra	P61_contfxdone
	endc

	ifne	P61_fsd
P61_finedwn2
	tst	(a3)
	bne	P61_contfxdone
	moveq	#$f,d0
	and.b	P61_Info(a5),d0
	add	d0,P61_Period(a5)
	cmp	#856,P61_Period(a5)
	ble.b	.jup
	move	#856,P61_Period(a5)
.jup	move	P61_Period(a5),6(a4)
	bra	P61_contfxdone
	endc

	ifne	P61_fvu
P61_finevup2
	tst	(a3)
	bne	P61_contfxdone
	moveq	#$f,d0
	and.b	P61_Info(a5),d0
	add	d0,P61_Volume(a5)
	moveq	#64,d0
	cmp	P61_Volume(a5),d0
	bge.b	.jup
	move	d0,P61_Volume(a5)
.jup	move	P61_Volume(a5),8(a4)
	bra	P61_contfxdone
	endc

	ifne	P61_fvd
P61_finevdwn2
	tst	(a3)
	bne	P61_contfxdone
	moveq	#$f,d0
	and.b	P61_Info(a5),d0
	sub	d0,P61_Volume(a5)
	bpl.b	.jup
	clr	P61_Volume(a5)
.jup	move	P61_Volume(a5),8(a4)
	bra	P61_contfxdone
	endc

	ifne	P61_nc
P61_notecut
	moveq	#$f,d0
	and.b	P61_Info(a5),d0
	cmp	(a3),d0
	bne	P61_contfxdone
	ifeq	fade
	clr	8(a4)
	else
	clr	P61_Shadow(a5)
	endc
	clr	P61_Volume(a5)
	bra	P61_contfxdone
	endc

	ifne	P61_nd
P61_notedelay
	moveq	#$f,d0
	and.b	P61_Info(a5),d0
	cmp	(a3),d0
	bne	P61_contfxdone

	moveq	#$7e,d0
	and.b	(a5),d0
	beq	P61_contfxdone
	move	P61_DMABit(a5),d0
	move	d0,$96(a6)
	or	d0,P61_dma-P61_cn(a3)
	move.l	P61_Sample(a5),a1		;* Trigger *
	move.l	(a1)+,(a4)+			;Pointer
	move	(a1),(a4)+			;Length
	move	P61_Period(a5),(a4)
	subq.l	#6,a4

	ifeq	system
	lea	P61_dmason(pc),a1
	move.l	P61_vektori(pc),a0
	move.l	a1,(a0)
	move.b	#$f0,$bfd600
	move.b	#$01,$bfd700
	move.b	#$19,$bfdf00
	else
	move	#1,P61_server-P61_cn(a3)
	move.l	P61_craddr+4(pc),a1
	move.b	#$f0,(a1)
	move.b	#1,$100(a1)
	endc
	bra	P61_contfxdone
	endc

	ifne	P61_rt
P61_retrig
	subq	#1,P61_RetrigCount(a5)
	bne	P61_contfxdone
	move	P61_DMABit(a5),d0
	move	d0,$96(a6)
	or	d0,P61_dma-P61_cn(a3)
	move.l	P61_Sample(a5),a1		;* Trigger *
	move.l	(a1)+,(a4)			;Pointer
	move	(a1),4(a4)			;Length

	ifeq	system
	lea	P61_dmason(pc),a1
	move.l	P61_vektori(pc),a0
	move.l	a1,(a0)
	move.b	#$f0,$bfd600
	move.b	#$01,$bfd700
	move.b	#$19,$bfdf00
	else
	move	#1,P61_server-P61_cn(a3)
	move.l	P61_craddr+4(pc),a1
	move.b	#$f0,(a1)
	move.b	#1,$100(a1)
	endc

	moveq	#$f,d0
	and.b	P61_Info(a5),d0
	move	d0,P61_RetrigCount(a5)
	bra	P61_contfxdone
	endc

	ifne	P61_arp
P61_arplist
 dc.b 0,1,-1,0,1,-1,0,1,-1,0,1,-1,0,1,-1,0,1,-1,0,1,-1,0,1,-1,0,1,-1,0,1,-1,0,1

P61_arpeggio
	move	(a3),d0
	move.b	P61_arplist(pc,d0),d0
	beq.b	.arp0
	bmi.b	.arp1

	move.b	P61_Info(a5),d0
	lsr	#4,d0
	bra.b	.arp3

.arp0	move	P61_Note(a5),d0
	move	P61_periods(pc,d0),6(a4)
	bra	P61_contfxdone

.arp1	moveq	#$f,d0
	and.b	P61_Info(a5),d0

.arp3	add	d0,d0
	add	P61_Note(a5),d0
	move	P61_periods(pc,d0),6(a4)
	bra	P61_contfxdone
	endc

P61_periods
	ifne	P61_ft
	incbin	periods
	else
	incbin	periods.nft
	endc

	ifne	P61_vs
P61_volslide
	move.b	P61_Info(a5),d0
	sub.b	d0,P61_Volume+1(a5)
	bpl.b	.test
	clr	P61_Volume(a5)
	ifeq	fade
	clr	8(a4)
	else
	clr	P61_Shadow(a5)
	endc
	bra	P61_contfxdone
.test	moveq	#64,d0
	cmp	P61_Volume(a5),d0
	bge.b	.ncs
	move	d0,P61_Volume(a5)
	ifeq	fade
	move	d0,8(a4)
	else
	move	d0,P61_Shadow(a5)
	endc
	bra.b	P61_contfxdone
.ncs
	ifeq	fade
	move	P61_Volume(a5),8(a4)
	else
	move	P61_Volume(a5),P61_Shadow(a5)
	endc
	bra.b	P61_contfxdone
	endc

	ifne	P61_tpvs
P61_tpochvslide
	move.b	P61_Info(a5),d0
	sub.b	d0,P61_Volume+1(a5)
	bpl.b	.test
	clr	P61_Volume(a5)
	ifeq	fade
	clr	8(a4)
	else
	clr	P61_Shadow(a5)
	endc
	bra.b	P61_toneport
.test	moveq	#64,d0
	cmp	P61_Volume(a5),d0
	bge.b	.ncs
	move	d0,P61_Volume(a5)
.ncs
	ifeq	fade
	move	P61_Volume(a5),8(a4)
	else
	move	P61_Volume(a5),P61_Shadow(a5)
	endc
	endc

	ifne	P61_tp
P61_toneport
	move	P61_ToPeriod(a5),d0
	beq.b	P61_contfxdone
	move	P61_TPSpeed(a5),d1
	cmp	P61_Period(a5),d0
	blt.b	.topoup

	add	d1,P61_Period(a5)
	cmp	P61_Period(a5),d0
	bgt.b	.setper
	move	d0,P61_Period(a5)
	clr	P61_ToPeriod(a5)
	move	d0,6(a4)
	bra.b	P61_contfxdone

.topoup
	sub	d1,P61_Period(a5)
	cmp	P61_Period(a5),d0
	blt.b	.setper
	move	d0,P61_Period(a5)
	clr	P61_ToPeriod(a5)
.setper
	move	P61_Period(a5),6(a4)
	else
	nop
	endc

P61_contfxdone
	ifne	P61_il
	bsr	P61_funk2
	endc

	add.l	d6,a5
	add.l	d7,a4
	dbf	d5,P61_lopas

	cmp	P61_speed2(pc),d4
	beq.b	P61_preplay
	rts

	ifne	P61_pu
P61_portup
	moveq	#0,D0
	move.b	P61_Info(a5),d0
	sub	d0,P61_Period(a5)
	moveq	#113,d0
	cmp	P61_Period(a5),d0
	ble.b	.skip
	move	d0,P61_Period(a5)
	move	d0,6(a4)
	bra.b	P61_contfxdone
.skip
	move	P61_Period(a5),6(a4)
	bra.b	P61_contfxdone
	endc

	ifne	P61_pd
P61_portdwn
	moveq	#0,d0
	move.b	P61_Info(a5),d0
	add	d0,P61_Period(a5)
	cmp	#856,P61_Period(a5)
	ble.b	.skip
	move	#856,d0
	move	d0,P61_Period(a5)
	move	d0,6(a4)
	bra.b	P61_contfxdone
.skip
	move	P61_Period(a5),6(a4)
	bra.b	P61_contfxdone
	endc

	ifne	P61_pde
P61_return
	rts

P61_preplay
	tst	P61_pdflag-P61_cn(a3)
	bne.b	P61_return
	else
P61_preplay
	endc

	lea	P61_temp0(pc),a5
	lea	P61_samples-16(pc),a0

	;moveq	#channels-1,d5
	move.w	Channels,d5		;added by me!
P61_loaps
	ifne	P61_pl
	lea	P61_TData(a5),a1
	move	2(a5),(a1)+
	move.l	P61_ChaPos(a5),(a1)+
	move.l	P61_TempPos(a5),(a1)+
	move	P61_TempLen(a5),(a1)
	endc

	move.b	P61_Pack(a5),d0
	and.b	#$3f,d0
	beq.b	P61_takeone

	tst.b	P61_Pack(a5)
	bmi.b	.keepsame

	subq.b	#1,P61_Pack(a5)
	clr	P61_OnOff(a5)			; Empty row
	add.l	d6,a5
	dbf	d5,P61_loaps
	rts

.keepsame
	subq.b	#1,P61_Pack(a5)
	bra	P61_dko

P61_takeone
	tst.b	P61_TempLen+1(a5)
	beq.b	P61_takenorm

	subq.b	#1,P61_TempLen+1(a5)
	move.l	P61_TempPos(a5),a2

P61_jedi
	move.b	(a2)+,d0
	moveq	#%01100000,d1
	and.b	d0,d1
	cmp.b	#%01100000,d1
	bne.b	.all

	moveq	#%01110000,d1
	and.b	d0,d1
	cmp.b	#%01110000,d1
	bne.b	.cmd

	moveq	#%01111000,d1
	and.b	d0,d1
	cmp.b	#%01111000,d1
	bne.b	.note

.empty	clr	P61_OnOff(a5)			; Empty row
	clr	(a5)+
	clr.b	(a5)+
	tst.b	d0
	bpl.b	.ex
	move.b	(a2)+,(a5)			; Compression info
	bra.b	.ex

.all	move.b	d0,(a5)+
	ifeq	opt020
	move.b	(a2)+,(a5)+
	move.b	(a2)+,(a5)+
	else
	move	(a2)+,(a5)+
	endc
	tst.b	d0
	bpl.b	.ex
	move.b	(a2)+,(a5)			; Compression info
	bra.b	.ex

.cmd	moveq	#$f,d1
	and	d0,d1
	move	d1,(a5)+			; cmd
	move.b	(a2)+,(a5)+			; info
	tst.b	d0
	bpl.b	.ex
	move.b	(a2)+,(a5)			; Compression info
	bra.b	.ex

.note	moveq	#7,d1
	and	d0,d1
	lsl	#8,d1
	move.b	(a2)+,d1
	lsl	#4,d1
	move	d1,(a5)+
	clr.b	(a5)+	
	tst.b	d0
	bpl.b	.ex
	move.b	(a2)+,(a5)			; Compression info
.ex	subq.l	#3,a5
	move.l	a2,P61_TempPos(a5)
	bra	P61_dko


P61_takenorm
	move.l	P61_ChaPos(a5),a2

	move.b	(a2)+,d0
	moveq	#%01100000,d1
	and.b	d0,d1
	cmp.b	#%01100000,d1
	bne.b	.all

	moveq	#%01110000,d1
	and.b	d0,d1
	cmp.b	#%01110000,d1
	bne.b	.cmd

	moveq	#%01111000,d1
	and.b	d0,d1
	cmp.b	#%01111000,d1
	bne.b	.note

.empty	clr	P61_OnOff(a5)			; Empty row
	clr	(a5)+
	clr.b	(a5)+
	tst.b	d0
	bpl.b	.proccomp
	move.b	(a2)+,(a5)			; Compression info
	bra.b	.proccomp


.all	move.b	d0,(a5)+
	ifeq	opt020
	move.b	(a2)+,(a5)+
	move.b	(a2)+,(a5)+
	else
	move	(a2)+,(a5)+
	endc
	tst.b	d0
	bpl.b	.proccomp
	move.b	(a2)+,(a5)			; Compression info
	bra.b	.proccomp

.cmd	moveq	#$f,d1
	and	d0,d1
	move	d1,(a5)+			; cmd
	move.b	(a2)+,(a5)+			; info
	tst.b	d0
	bpl.b	.proccomp
	move.b	(a2)+,(a5)			; Compression info
	bra.b	.proccomp

.note	moveq	#7,d1
	and	d0,d1
	lsl	#8,d1
	move.b	(a2)+,d1
	lsl	#4,d1
	move	d1,(a5)+
	clr.b	(a5)+	
	tst.b	d0
	bpl.b	.proccomp
	move.b	(a2)+,(a5)			; Compression info

.proccomp
	subq.l	#3,a5
	move.l	a2,P61_ChaPos(a5)

	tst.b	d0
	bpl.b	P61_dko

	move.b	3(a5),d0
	move.b	d0,d1
	and	#%11000000,d1
	beq.b	P61_dko				; Empty datas
	cmp.b	#%10000000,d1
	beq.b	P61_dko				; Same datas

	clr.b	3(a5)
	and	#$3f,d0
	move.b	d0,P61_TempLen+1(a5)

	cmp.b	#%11000000,d1
	beq.b	.bit16				; 16-bit

	moveq	#0,d0				; 8-bit
	move.b	(a2)+,d0
	move.l	a2,P61_ChaPos(a5)
	sub.l	d0,a2
	bra	P61_jedi

.bit16	moveq	#0,d0
	ifeq	opt020
	move.b	(a2)+,d0
	lsl	#8,d0
	move.b	(a2)+,d0
	else
	move	(a2)+,d0
	endc

	move.l	a2,P61_ChaPos(a5)
	sub.l	d0,a2
	bra	P61_jedi


P61_dko	st	P61_OnOff(a5)
	move	(a5),d0
	and	#$1f0,d0
	beq.b	.koto
	lea	(a0,d0),a1
	move.l	a1,P61_Sample(a5)
	ifne	P61_ft
	move.l	P61_SampleVolume(a1),P61_Volume(a5)
	else
	move	P61_SampleVolume(a1),P61_Volume(a5)
	endc
	ifne	P61_il
	move.l	P61_RepeatOffset(a1),P61_Wave(a5)
	endc
	ifne	P61_sof
	clr	P61_Offset(a5)
	endc

.koto	add.l	d6,a5
	dbf	d5,P61_loaps
	rts

P61_playtime
	clr	(a3)

	ifne	P61_pde
	tst	P61_pdelay-P61_cn(a3)
	beq.b	.djdj
	subq	#1,P61_pdelay-P61_cn(a3)
	bne	P61_delay
	tst	P61_speedis1-P61_cn(a3)
	bne	P61_delay
	clr	P61_pdflag-P61_cn(a3)
	bra	P61_delay
.djdj
	clr	P61_pdflag-P61_cn(a3)
	endc

	tst	P61_speedis1-P61_cn(a3)
	beq.b	.mo
	bsr	P61_preplay

.mo	lea	P61_temp0(pc),a5
	lea	$a0(a6),a4

	ifeq	system
	lea	P61_dmason(pc),a1
	move.l	P61_vektori(pc),a0
	move.l	a1,(a0)
	move.b	#$f0,$bfd600
	move.b	#$01,$bfd700
	move.b	#$19,$bfdf00
	else
	move	#1,P61_server-P61_cn(a3)
	move.l	P61_craddr+4(pc),a1
	move.b	#$f0,(a1)
	move.b	#1,$100(a1)
	endc

	lea	P61_periods(pc),a2

	moveq	#0,d4
	;moveq	#channels-1,d5
	move.w	Channels,d5		;added by me!

P61_los	tst	P61_OnOff(a5)
	beq.b	P61_nocha

	moveq	#$f,d0
	and	(a5),d0
	lea	P61_jtab(pc),a1
	add	d0,d0
	add.l	d0,a1
	add	(a1),a1
	jmp	(a1)

P61_fxdone
	moveq	#$7e,d0
	and.b	(a5),d0
	beq.b	P61_nocha
	ifne	P61_vib
	clr.b	P61_VibPos(a5)
	endc
	ifne	P61_tre
	clr.b	P61_TrePos(a5)
	endc

 	ifne	P61_ft
	add	P61_Fine(a5),d0
	endc
	move	d0,P61_Note(a5)
	move	(a2,d0),P61_Period(a5)

P61_zample
	ifne	P61_sof
	tst	P61_Offset(a5)
	bne	P61_pek
	endc

	or	P61_DMABit(a5),d4
	move	d4,$96(a6)
	move.l	P61_Sample(a5),a1		;* Trigger *
	move.l	(a1)+,(a4)			;Pointer
	move	(a1),4(a4)			;Length

P61_nocha
	ifeq	fade
	move.l	P61_Period(a5),6(a4)
	else
	move	P61_Period(a5),6(a4)
	move	P61_Volume(a5),P61_Shadow(a5)
	endc

P61_skip
	ifne	P61_il
	bsr	P61_funk2
	endc

	add.l	d6,a5
	add.l	d7,a4
	dbf	d5,P61_los

	move.b	d4,P61_dma+1-P61_cn(a3)

	ifne	P61_pl
	tst.b	P61_plflag+1-P61_cn(a3)
	beq.b	P61_ohittaa

	lea	P61_temp0(pc),a1
	lea	P61_looppos(pc),a0
	;moveq	#channels-1,d0
					;Added by me/Perty
	move.w	Channels,d0		;-""-

.talt	move.b	1(a0),3(a1)
	addq.l	#2,a0
	move.l	(a0)+,P61_ChaPos(a1)
	move.l	(a0)+,P61_TempPos(a1)
	move	(a0)+,P61_TempLen(a1)
	add.l	d6,a1
	dbf	d0,.talt

	move	P61_plrowpos(pc),P61_rowpos-P61_cn(a3)
	clr.b	P61_plflag+1-P61_cn(a3)
	moveq	#63,d0
	sub	P61_rowpos-P61_cn(a3),d0
	move	d0,P61_CRow-P61_cn(a3)
	rts
	endc

P61_ohittaa
	subq	#1,P61_rowpos-P61_cn(a3)
	bmi.b	P61_nextpattern
	moveq	#63,d0
	sub	P61_rowpos-P61_cn(a3),d0
	move	d0,P61_CRow-P61_cn(a3)
	rts

P61_nextpattern
	ifne	P61_pl
	clr	P61_plflag-P61_cn(a3)
	endc
	move.l	P61_patternbase(pc),a4
	moveq	#63,d0
	move	d0,P61_rowpos-P61_cn(a3)
	clr	P61_CRow-P61_cn(a3)
	move.l	P61_spos(pc),a1
	addq	#1,P61_Pos-P61_cn(a3)
	move.b	(a1)+,d0
	bpl.b	P61_dk
	move.l	P61_possibase(pc),a1
	move.b	(a1)+,d0
	clr	P61_Pos-P61_cn(a3)
P61_dk	move.l	a1,P61_spos-P61_cn(a3)
	move	d0,P61_Patt-P61_cn(a3)
	lsl	#3,d0
	move.l	P61_positionbase(pc),a1
	add.l	d0,a1

	move	(a1)+,d0
	lea	(a4,d0.l),a2
	move.l	a2,P61_ChaPos+P61_temp0-P61_cn(a3)
	move	(a1)+,d0
	lea	(a4,d0.l),a2
	move.l	a2,P61_ChaPos+P61_temp1-P61_cn(a3)
	move	(a1)+,d0
	lea	(a4,d0.l),a2
	move.l	a2,P61_ChaPos+P61_temp2-P61_cn(a3)
	move	(a1),d0
	add.l	d0,a4
	move.l	a4,P61_ChaPos+P61_temp3-P61_cn(a3)
	rts

	ifne	P61_tp
P61_settoneport
	move.b	P61_Info(a5),d0
	beq.b	P61_toponochange
	move.b	d0,P61_TPSpeed+1(a5)
P61_toponochange
	moveq	#$7e,d0
	and.b	(a5),d0
	beq	P61_nocha
	add	P61_Fine(a5),d0
	move	d0,P61_Note(a5)
	move	(a2,d0),P61_ToPeriod(a5)
	bra	P61_nocha
	endc

	ifne	P61_sof
P61_sampleoffse
	moveq	#0,d1
	move	#$ff00,d1
	and	2(a5),d1
	bne.b	.deq
	move	P61_LOffset(a5),d1
.deq	move	d1,P61_LOffset(a5)
	add	d1,P61_Offset(a5)

	moveq	#$7e,d0
	and.b	(a5),d0
	beq	P61_nocha

	move	P61_Offset(a5),d2
	add	d1,P61_Offset(a5)		; THIS IS A PT-FEATURE!
	move	d2,d1

	ifne	P61_vib
	clr.b	P61_VibPos(a5)
	endc
	ifne	P61_tre
	clr.b	P61_TrePos(a5)
	endc

	ifne	P61_ft
	add	P61_Fine(a5),d0
	endc
	move	d0,P61_Note(a5)
	move	(a2,d0),P61_Period(a5)
	bra.b	P61_hup

P61_pek	moveq	#0,d1
	move	P61_Offset(a5),d1
P61_hup	or	P61_DMABit(a5),d4
	move	d4,$96(a6)
	move.l	P61_Sample(a5),a1		;* Trigger *
	move.l	(a1)+,d0
	add.l	d1,d0
	move.l	d0,(a4)				;Pointer
	lsr	#1,d1
	move	(a1),d0
	sub	d1,d0
	bpl.b	P61_offok
	move.l	-4(a1),(a4)			;Pointer is over the end
	moveq	#1,d0
P61_offok
	move	d0,4(a4)			;Length
	bra	P61_nocha
	endc

	ifne	P61_vl
P61_volum
	move.b	P61_Info(a5),P61_Volume+1(a5)
	bra	P61_fxdone
	endc

	ifne	P61_pj
P61_posjmp
	moveq	#0,d0
	move.b	P61_Info(a5),d0
	cmp	P61_slen-P61_cn(a3),d0
	blo.b	.e
	moveq	#0,d0
.e	move	d0,P61_Pos-P61_cn(a3)
	add.l	P61_possibase(pc),d0
	move.l	d0,P61_spos-P61_cn(a3)
	endc

	ifne	P61_pb
P61_pattbreak
	moveq	#64,d0
	move	d0,P61_rowpos-P61_cn(a3)
	clr	P61_CRow-P61_cn(a3)
	move.l	P61_spos(pc),a1
	move.l	P61_patternbase(pc),a0
	addq	#1,P61_Pos-P61_cn(a3)
	move.b	(a1)+,d0
	bpl.b	P61_dk2
	move.l	P61_possibase(pc),a1
	move.b	(a1)+,d0
	clr	P61_Pos-P61_cn(a3)
P61_dk2	move.l	a1,P61_spos-P61_cn(a3)
	move.l	P61_positionbase(pc),a1
	move	d0,P61_Patt-P61_cn(a3)
	lsl	#3,d0
	add.l	d0,a1
	movem	(a1),d0-d3
	lea	(a0,d0.l),a1
	move	d1,d0
	move.l	a1,P61_ChaPos+P61_temp0-P61_cn(a3)
	lea	(a0,d0.l),a1
	move.l	a1,P61_ChaPos+P61_temp1-P61_cn(a3)
	move	d2,d0
	lea	(a0,d0.l),a1
	move.l	a1,P61_ChaPos+P61_temp2-P61_cn(a3)
	move	d3,d0
	add.l	d0,a0
	move.l	a0,P61_ChaPos+P61_temp3-P61_cn(a3)
	bra	P61_fxdone
	endc

	ifne	P61_vib
P61_vibrato
	move.b	P61_Info(a5),d0
	beq	P61_fxdone
	move.b	d0,d1
	move.b	P61_VibCmd(a5),d2
	and.b	#$f,d0
	beq.b	P61_vibskip
	and.b	#$f0,d2
	or.b	d0,d2
P61_vibskip
	and.b	#$f0,d1
	beq.b	P61_vibskip2
	and.b	#$f,d2
	or.b	d1,d2
P61_vibskip2
	move.b	d2,P61_VibCmd(a5)
	bra	P61_fxdone
	endc

	ifne	P61_tre
P61_settremo
	move.b	P61_Info(a5),d0
	beq	P61_fxdone
	move.b	d0,d1
	move.b	P61_TreCmd(a5),d2
	moveq	#$f,d3
	and.b	d3,d0
	beq.b	P61_treskip
	and.b	#$f0,d2
	or.b	d0,d2
P61_treskip
	and.b	#$f0,d1
	beq.b	P61_treskip2
	and.b	d3,d2
	or.b	d1,d2
P61_treskip2
	move.b	d2,P61_TreCmd(a5)
	bra	P61_fxdone
	endc

	ifne	P61_ec
P61_ecommands
	move.b	P61_Info(a5),d0
	and.b	#$f0,d0
	lsr	#3,d0
	move	P61_etab(pc,d0),d0
	jmp	P61_etab(pc,d0)

P61_etab
	ifne	P61_fi
	dc	P61_filter-P61_etab
	else
	dc	P61_fxdone-P61_etab
	endc

	ifne	P61_fsu
	dc	P61_fineup-P61_etab
	else
	dc	P61_fxdone-P61_etab
	endc

	ifne	P61_fsd
	dc	P61_finedwn-P61_etab
	else
	dc	P61_fxdone-P61_etab
	endc

	dc	P61_fxdone-P61_etab
	dc	P61_fxdone-P61_etab

	ifne	P61_sft
	dc	P61_setfinetune-P61_etab
	else
	dc	P61_fxdone-P61_etab
	endc

	ifne	P61_pl
	dc	P61_patternloop-P61_etab
	else
	dc	P61_fxdone-P61_etab
	endc

	dc	P61_fxdone-P61_etab

	ifne	P61_timing
	dc	P61_sete8-P61_etab
	else
	dc	P61_fxdone-P61_etab
	endc

	ifne	P61_rt
	dc	P61_setretrig-P61_etab
	else
	dc	P61_fxdone-P61_etab
	endc

	ifne	P61_fvu
	dc	P61_finevup-P61_etab
	else
	dc	P61_fxdone-P61_etab
	endc

	ifne	P61_fvd
	dc	P61_finevdwn-P61_etab
	else
	dc	P61_fxdone-P61_etab
	endc

	dc	P61_fxdone-P61_etab

	ifne	P61_nd
	dc	P61_ndelay-P61_etab
	else
	dc	P61_fxdone-P61_etab
	endc

	ifne	P61_pde
	dc	P61_pattdelay-P61_etab
	else
	dc	P61_fxdone-P61_etab
	endc

	ifne	P61_il
	dc	P61_funk-P61_etab
	else
	dc	P61_fxdone-P61_etab
	endc
	endc

	ifne	P61_fi
P61_filter
	move.b	P61_Info(a5),d0
	and.b	#$fd,$bfe001
	or.b	d0,$bfe001
	bra	P61_fxdone
	endc

	ifne	P61_fsu
P61_fineup
	P61_getnote

	moveq	#$f,d0
	and.b	P61_Info(a5),d0
	sub	d0,P61_Period(a5)
	moveq	#113,d0
	cmp	P61_Period(a5),d0
	ble.b	.jup
	move	d0,P61_Period(a5)
.jup	moveq	#$7e,d0
	and.b	(a5),d0
	bne	P61_zample
	bra	P61_nocha
	endc

	ifne	P61_fsd
P61_finedwn
	P61_getnote

	moveq	#$f,d0
	and.b	P61_Info(a5),d0
	add	d0,P61_Period(a5)
	cmp	#856,P61_Period(a5)
	ble.b	.jup
	move	#856,P61_Period(a5)
.jup	moveq	#$7e,d0
	and.b	(a5),d0
	bne	P61_zample
	bra	P61_nocha
	endc

	ifne	P61_sft
P61_setfinetune
	moveq	#$f,d0
	and.b	P61_Info(a5),d0
	ifeq	opt020
	add	d0,d0
	move	P61_mulutab(pc,d0),P61_Fine(a5)
	else
	move	P61_mulutab(pc,d0*2),P61_Fine(a5)
	endc
	bra	P61_fxdone

P61_mulutab
	dc	0,74,148,222,296,370,444,518,592,666,740,814,888,962,1036,1110
	endc

	ifne	P61_pl
P61_patternloop
	moveq	#$f,d0
	and.b	P61_Info(a5),d0
	beq.b	P61_setloop

	tst.b	P61_plflag-P61_cn(a3)
	bne.b	P61_noset

	move	d0,P61_plcount-P61_cn(a3)
	st.b	P61_plflag-P61_cn(a3)
P61_noset
	tst	P61_plcount-P61_cn(a3)
	bne.b	P61_looppaa
	clr.b	P61_plflag-P61_cn(a3)
	bra	P61_fxdone
	
P61_looppaa
	st.b	P61_plflag+1-P61_cn(a3)
	subq	#1,P61_plcount-P61_cn(a3)
	bra	P61_fxdone

P61_setloop
	tst.b	P61_plflag-P61_cn(a3)
	bne	P61_fxdone
	move	P61_rowpos(pc),P61_plrowpos-P61_cn(a3)
	lea	P61_temp0+P61_TData(pc),a1
	lea	P61_looppos(pc),a0
	;moveq	#channels-1,d0
	move.w	Channels,d0	;added by me! /perty

.talt	move.l	(a1)+,(a0)+
	move.l	(a1)+,(a0)+
	move.l	(a1),(a0)+
	subq.l	#8,a1
	add.l	d6,a1
	dbf	d0,.talt
	bra	P61_fxdone
	endc

	ifne	P61_fvu
P61_finevup
	moveq	#$f,d0
	and.b	P61_Info(a5),d0
	add	d0,P61_Volume(a5)
	moveq	#64,d0
	cmp	P61_Volume(a5),d0
	bge	P61_fxdone
	move	d0,P61_Volume(a5)
	bra	P61_fxdone
	endc

	ifne	P61_fvd
P61_finevdwn
	moveq	#$f,d0
	and.b	P61_Info(a5),d0
	sub	d0,P61_Volume(a5)
	bpl	P61_fxdone
	clr	P61_Volume(a5)
	bra	P61_fxdone
	endc

	ifne	P61_timing
P61_sete8
	moveq	#$f,d0
	and.b	P61_Info(a5),d0
	move	d0,P61_E8-P61_cn(a3)
	bra	P61_fxdone
	endc

	ifne	P61_rt
P61_setretrig
	moveq	#$f,d0
	and.b	P61_Info(a5),d0
	move	d0,P61_RetrigCount(a5)
	bra	P61_fxdone
	endc

	ifne	P61_nd
P61_ndelay
	moveq	#$7e,d0
	and.b	(a5),d0
	beq	P61_skip
	ifne	P61_vib
	clr.b	P61_VibPos(a5)
	endc
	ifne	P61_tre
	clr.b	P61_TrePos(a5)
	endc
	ifne	P61_ft
	add	P61_Fine(a5),d0
	endc
	move	d0,P61_Note(a5)
	move	(a2,d0),P61_Period(a5)
	ifeq	fade
	move	P61_Volume(a5),8(a4)
	else
	move	P61_Volume(a5),P61_Shadow(a5)
	endc
	bra	P61_skip
	endc

	ifne	P61_pde
P61_pattdelay
	moveq	#$f,d0
	and.b	P61_Info(a5),d0
	move	d0,P61_pdelay-P61_cn(a3)
	st	P61_pdflag-P61_cn(a3)
	bra	P61_fxdone
	endc

	ifne	P61_sd
P61_cspeed
	moveq	#0,d0
	move.b	P61_Info(a5),d0

	ifne	CIA
	tst	P61_Tempo-P61_cn(a3)
	beq.b	P61_VBlank
	cmp.b	#32,d0
	bhs.b	P61_STempo
	endc

P61_VBlank
	cmp.b	#1,d0
	beq.b	P61_jkd

	move.b	d0,P61_speed+1-P61_cn(a3)
	subq.b	#1,d0
	move.b	d0,P61_speed2+1-P61_cn(a3)
	clr	P61_speedis1-P61_cn(a3)
	bra	P61_fxdone

P61_jkd	move.b	d0,P61_speed+1-P61_cn(a3)
	move.b	d0,P61_speed2+1-P61_cn(a3)
	st	P61_speedis1-P61_cn(a3)
	bra	P61_fxdone


	ifne	CIA
P61_STempo
	move.l	P61_timer(pc),d1
	divu	d0,d1
	move	d1,P61_thi2-P61_cn(a3)
	sub	#$1f0*2,d1
	move	d1,P61_thi-P61_cn(a3)

	ifeq	system
	move	P61_thi2-P61_cn(a3),d1
	move.b	d1,$bfd400
	lsr	#8,d1
	move.b	d1,$bfd500
	endc

	bra	P61_fxdone
	endc
	endc



	ifne	P61_vbvs
P61_vibochvslide
	move.b	P61_Info(a5),d0
	sub.b	d0,P61_Volume+1(a5)
	bpl.b	P61_test62
	clr	P61_Volume(a5)
	ifeq	fade
	clr	8(a4)
	else
	clr	P61_Shadow(a5)
	endc
	bra.b	P61_vib2
P61_test62
	moveq	#64,d0
	cmp	P61_Volume(a5),d0
	bge.b	.ncs2
	move	d0,P61_Volume(a5)
.ncs2
	ifeq	fade
	move	P61_Volume(a5),8(a4)
	else
	move	P61_Volume(a5),P61_Shadow(a5)
	endc
	endc

	ifne	P61_vib
P61_vib2
	move	#$f00,d0
	move	P61_VibCmd(a5),d1
	and	d1,d0
	lsr	#3,d0

	lsr	#2,d1
	and	#$1f,d1
	add	d1,d0

	move	P61_Period(a5),d1
	moveq	#0,d2
	move.b	P61_vibtab(pc,d0),d2

	tst.b	P61_VibPos(a5)
	bmi.b	.vibneg
	add	d2,d1
	bra.b	P61_vib4

.vibneg	sub	d2,d1

P61_vib4
	move	d1,6(a4)
	move.b	P61_VibCmd(a5),d0
	lsr.b	#2,d0
	and	#$3c,d0
	add.b	d0,P61_VibPos(a5)
	bra	P61_contfxdone
	endc

	ifne	P61_tre
P61_tremo
	move	#$f00,d0
	move	P61_TreCmd(a5),d1
	and	d1,d0
	lsr	#3,d0
	
	lsr	#2,d1
	and	#$1f,d1
	add	d1,d0

	move	P61_Volume(a5),d1
	moveq	#0,d2
	move.b	P61_vibtab(pc,d0),d2

	tst.b	P61_TrePos(a5)
	bmi.b	.treneg
	add	d2,d1
	cmp	#64,d1
	ble.b	P61_tre4
	moveq	#64,d1
	bra.b	P61_tre4

.treneg	sub	d2,d1
	bpl.b	P61_tre4
	moveq	#0,d1
P61_tre4
	ifeq	fade
	move	d1,8(a4)
	else
	move	d1,P61_Shadow(a5)
	endc

	move.b	P61_TreCmd(a5),d0
	lsr.b	#2,d0
	and	#$3c,d0
	add.b	d0,P61_TrePos(a5)
	bra	P61_contfxdone
	endc

	ifne	P61_vib!P61_tre
P61_vibtab	incbin	vibtab
	endc

	ifne	P61_il
P61_funk
	moveq	#$f,d0
	and.b	P61_Info(a5),d0
	move.b	d0,P61_Funkspd(a5)
	bra	P61_fxdone

P61_funk2
	moveq	#0,d0
	move.b	P61_Funkspd(a5),d0
	beq.b	P61_funkend
	move.b	P61_FunkTable(pc,d0),d0
	add.b	d0,P61_Funkoff(a5)
	bpl.b	P61_funkend
	clr.b	P61_Funkoff(a5)

	move.l	P61_Sample(a5),a1
	move.l	P61_RepeatOffset(a1),d1
	move	P61_RepeatLength(a1),d0
	add.l	d0,d0
	add.l	d1,d0
	move.l	P61_Wave(a5),a0
	addq.l	#1,a0
	cmp.l	d0,a0
	blo.b	P61_funkok
	move.l	d1,a0
P61_funkok
	move.l	a0,P61_Wave(a5)
	not.b	(a0)
P61_funkend
	rts

P61_FunkTable dc.b 0,5,6,7,8,10,11,13,16,19,22,26,32,43,64,128
	endc

P61_jtab
	dc	P61_fxdone-*
	dc	P61_fxdone-*
	dc	P61_fxdone-*

	ifne	P61_tp
	dc	P61_settoneport-*
	else
	dc	P61_fxdone-*
	endc

	ifne	P61_vib
	dc	P61_vibrato-*
	else
	dc	P61_fxdone-*
	endc

	ifne	P61_tpvs
	dc	P61_toponochange-*
	else
	dc	P61_fxdone-*
	endc

	dc	P61_fxdone-*

	ifne	P61_tre
	dc	P61_settremo-*
	else
	dc	P61_fxdone-*
	endc

	dc	P61_fxdone-*

	ifne	P61_sof
	dc	P61_sampleoffse-*
	else
	dc	P61_fxdone-*
	endc
	dc	P61_fxdone-*

	ifne	P61_pj
	dc	P61_posjmp-*
	else
	dc	P61_fxdone-*
	endc

	ifne	P61_vl
	dc	P61_volum-*
	else
	dc	P61_fxdone-*
	endc

	ifne	P61_pb
	dc	P61_pattbreak-*
	else
	dc	P61_fxdone-*
	endc

	ifne	P61_ec
	dc	P61_ecommands-*
	else
	dc	P61_fxdone-*
	endc
	
	ifne	P61_sd
	dc	P61_cspeed-*
	else
	dc	P61_fxdone-*
	endc


P61_dmason
	ifeq	system
	tst.b	$bfdd00
	move	#$2000,$dff09c
	move.b	#$19,$bfdf00
	move.l	a0,-(sp)
	move.l	P61_vektori(pc),a0
	move.l	P61_intaddr(pc),(a0)
	move.l	(sp)+,a0
	move	P61_dma(pc),$dff096
	nop
	rte

	else

	move	P61_dma(pc),$96(a6)
	lea	P61_server(pc),a3
	addq	#1,(a3)
	move.l	P61_craddr(pc),a0
	move.b	#$19,(a0)
	bra	P61_ohi
	endc


P61_setrepeat
	ifeq	system
	tst.b	$bfdd00
	movem.l	a0/a1,-(sp)
	lea	$dff0a0,a1
	move	#$2000,-4(a1)
	else
	lea	$a0(a6),a1
	endc

	move.l	P61_Sample+P61_temp0(pc),a0
	addq.l	#6,a0
	move.l	(a0)+,(a1)+
	move	(a0),(a1)

	ifgt	channels-1
	move.l	P61_Sample+P61_temp1(pc),a0
	addq.l	#6,a0
	move.l	(a0)+,12(a1)
	move	(a0),16(a1)
	endc
	
	ifgt	channels-2
	move.l	P61_Sample+P61_temp2(pc),a0
	addq.l	#6,a0
	move.l	(a0)+,28(a1)
	move	(a0),32(a1)
	endc

	ifgt	channels-3

	cmp.w	#2,Channels
	beq.s	.nnejje				;added by me
	move.l	P61_Sample+P61_temp3(pc),a0		;This can be!!!!HERE!
	addq.l	#6,a0
	move.l	(a0)+,44(a1)
	move	(a0),48(a1)
.nnejje						;added by me
	endc

	ifne	system
	ifne	CIA
	lea	P61_server(pc),a3
	clr	(a3)
	move.l	P61_craddr+4(pc),a0
	move.b	P61_tlo(pc),(a0)
	move.b	P61_thi(pc),$100(a0)
	endc
	bra	P61_ohi
	endc

	ifeq	system
	ifne	CIA
	move.l	P61_vektori(pc),a0
	move.l	P61_tintti(pc),(a0)
	endc
	movem.l	(sp)+,a0/a1
	nop
	rte
	endc

P61_temp0		dcb.b	Channel_Block_SIZE-2
		dc	1

P61_temp1		dcb.b	Channel_Block_SIZE-2
		dc	2

P61_temp2		dcb.b	Channel_Block_SIZE-2
		dc	4

P61_temp3		dcb.b	Channel_Block_SIZE-2
		dc	8

P61_cn		dc	0
P61_dma		dc	$8200
P61_rowpos	dc	0
P61_slen		dc	0
P61_speed		dc	0
P61_speed2	dc	0
P61_speedis1	dc	0
P61_spos		dc.l	0

	ifeq	system
P61_vektori	dc.l	0
P61_oldlev6	dc.l	0
	endc

P61_ofilter	dc	0
P61_timers	dc.l	0

	ifne	CIA
P61_tintti	dc.l	0
P61_thi		dc.b	0
P61_tlo		dc.b	0
P61_thi2		dc.b	0
P61_tlo2		dc.b	0
P61_timer		dc.l	0
	endc

	ifne	P61_pl
P61_plcount	dc	0
P61_plflag	dc	0
P61_plreset	dc	0
P61_plrowpos	dc	0
P61_looppos	dcb.b	12*channels
	endc

	ifne	P61_pde
P61_pdelay	dc	0
P61_pdflag	dc	0
	endc

P61_samples	dcb.b	16*31
P61_emptysample	dcb.b	16
P61_positionbase	dc.l	0
P61_possibase	dc.l	0
P61_patternbase	dc.l	0
P61_intaddr	dc.l	0

	ifne	system
P61_server	dc	0
P61_miscbase	dc.l	0
P61_audioopen	dc.b	0
P61_sigbit	dc.b	-1
P61_ciares	dc.l	0
P61_craddr	dc.l	0,0,0
P61_dat		dc	$f00
P61_timerinterrupt	dc	0,0,0,0,127
P61_timerdata	dc.l	0,0,0
P61_timeron	dc	0
P61_allocport	dc.l	0,0
		dc.b	4,0
		dc.l	0
		dc.b	0,0
		dc.l	0
P61_reqlist	dc.l	0,0,0
		dc.b	5,0
P61_allocreq	dc.l	0,0
		dc	127
		dc.l	0
P61_portti	dc.l	0
		dc	68
		dc.l	0,0,0
		dc	0
P61_reqdata	dc.l	0
		dc.l	1,0,0,0,0,0,0
		dc	0
P61_audiodev	dc.b	'audio.device',0

P61_cianame	dc.b	'ciab.resource',0
P61_timeropen	dc.b	0
P61_timerint	dc.b	'P61_TimerInterrupt',0,0
	endc
P61_etu


******** END OF BINARY FILE **************

;	;section	chip,data_c
;P61_data	incbin	"P61:P61.stay cool..."
;P61_smp	incbin	"ram:SMP.fields of green"

	;section	smp,bss_c
samples	;ds.b	$10000		;uncomment if you have packed samples
				;and insert sample buffer length
