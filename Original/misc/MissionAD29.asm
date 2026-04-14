* MissionAD 2000 by Per Jonsson & Buster Blom © DeadZoft 1995/96
* TODO:
* fix the weaponsystem, add damagevalue to the weapon, rename the structs etc.
* add routine & struct for fire colors
* fix keys to control screens, lives, money, etc to get more playtestingready
* fix positions with big collision (get it in the middle) (maybe random small explosions)
* junk: levelloader, shop, intro, gamover etc....
* BUGS: Rope <-> Enemybug hero don't die when in a non enemybob.
*       Priority bugs. hero ontop of enemies, enemies behind background.
*       Fix attached sprites when ducking.
*       Fixa Dubbelbuffringsfel!
*       VARFÖR INGEN BAKGRUNDSFÄRG????? PÅ A500+ ????????????
*       Fixa Ridenfollow buggen level2, två olika bobbar över varandra med olika egenskaper, tar bara ena...

* (Spr hight = 21, when duck add 11 ypos hight = 9 )

		OUTPUT	mission:Mission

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
		PUTBP	InfoCop2,InfoFrame+2240
		PUTBP	InfoCop3,InfoFrame+(2240*2)
		PUTBP	InfoCop4,InfoFrame+(2240*3)
		PUTBP	InfoCop5,InfoFrame+(2240*4)

		lea	SpriteData2,a5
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

.vbwait		cmp.b	#$00,$dff006
		bne.s	.vbwait
		move.l	#IntroCopper,$dff080
		;move.l	#Copper,$dff080
		clr.w	$dff088
		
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

.pause		;btst	#2,$dff016
		;beq.s	.pause
		btst	#2,$dff016
		bne.s	.justtest
		lea	SpriteData2,a5
		move.w	Points,spr_XPos(a5)
		move.w	Money,spr_YPos(a5)	

.justtest		tst.w	New_Level_Flag
		beq.s	.nonewlevel
		bsr	LoadNextLevel
.nonewlevel	bsr	NewClearScreen
		;movem.l	d0-6/a0-6,-(sp)
		jsr	P60_Music
		;movem.l	(sp)+,d0-6/a0-6
		bsr	TestNextScreen
		bsr	GetJoystick
		bsr	TestMark
		bsr.s	TestRullband
		bsr	TestWalls
		bsr	TestJumpFall
		bsr	MoveGubbe
		bsr	TestCollision
		bsr	TestWallExplosion
		bsr	TestExplosion
		bsr	TestShoot
		bsr	MoveEnemies
		bsr	PrintPoints
		;bsr	PlaySounds
		bsr	ShowPosition

		btst	#6,$bfe001
		bne	Main
		jsr	P60_End
		rts

TestRullband:	clr.l	d0		;justatestforrullband!!!
		clr.l	d1		;Funkar hyffsat!!!
		lea	SpriteData2,a5
		move.w	spr_XPos(a5),d0
		move.w	spr_YPos(a5),d1
		add.w	spr_Hight(a5),d1
		lsr.w	#3,d0
		lsr.w	#3,d1
		mulu	#40,d1
		move.l	CurScreen,a0
		move.l	screen_Map(a0),a0
		add.w	#20,a0		;add grime header
		add.w	d0,d1
		lsl.w	#1,d1
		move.w	0(a0,d1.w),d0	;get right mappice
		move.w	4(a0,d1.w),d2	;get right mappice
		cmp.w	#1240,d0		;pis 1240 left | 1241 = right
		beq.s	.left
		cmp.w	#1240,d2		;pis 1240 left | 1241 = right
		beq.s	.left
		cmp.w	#1241,d0		;pis 1240 left | 1241 = right
		beq.s	.right
		cmp.w	#1241,d2		;pis 1240 left | 1241 = right
		beq.s	.right
		rts
.left		subq.w	#2,spr_XPos(a5)
		rts
.right		addq.w	#2,spr_XPos(a5)
		rts

TestMark:		lea	SpriteData2,a5
		move.l	spr_CurSprite(a5),a1	;get current Sprite
		move.w	spr_SpriteCnt(a5),d0
		lsl.l	#8,d0
		add.l	d0,a1		; * 4096 current sprite in a1
		clr.l	d0
		clr.l	d1
		clr.l	d2
		clr.l	d3
		clr.l	d4
		clr.l	d5
		clr.l	d6
		clr.l	d7
		move.w	spr_Hight(a5),d0
		lsl.w	#2,d0		;mulu 4 
		subq.w	#$8,d0
		move.w	(a1,d0.w),d3	;fix feetmask
		addq.w	#$4,d0
		or.w	(a1,d0.w),d3	;fix feetmask
		addq.w	#$4,d0
		or.w	(a1,d0.w),d3	;fix feetmask
		addq.w	#$4,d0
		or.w	(a1,d0.w),d3	;fix feetmask
		
		lea	MarkMask,a0	;get maskpic for background
		move.w	spr_XPos(a5),d0
		move.w	d0,d2
		lsr.w	#3,d0		;get right screenbyte
		
		move.w	spr_YPos(a5),d1
		add.w	spr_Hight(a5),d1	;add to under feet
		lsl.w	#6,d1		;* screenwwidth 64 bytes
		add.l	d0,d1		;right byte under sprite in screen

		and.l	#$7,d2		;rol value in d2
		rol.l	#$8,d3		;feetmask in d3
		ror.l	d2,d3		;ror d3 to get right pos
		move.b	0(a0,d1.w),d4	;background in d4 
		lsl.l	#$8,d4
		move.b	1(a0,d1.w),d4
		lsl.l	#$8,d4
		move.b	2(a0,d1.w),d4	;3 bytes of background in d4

		add.l	#64,a0		;add to next row
		move.b	0(a0,d1.w),d5	;background in d5
		lsl.l	#$8,d5		;to check if passing mark
		move.b	1(a0,d1.w),d5
		lsl.l	#$8,d5
		move.b	2(a0,d1.w),d5	;3 bytes of background in d4

		add.l	#64,a0		;add to next row
		move.b	0(a0,d1.w),d6	;background in d6
		lsl.l	#$8,d6
		move.b	1(a0,d1.w),d6
		lsl.l	#$8,d6
		move.b	2(a0,d1.w),d6	;3 bytes of background in d4

		add.l	#64,a0		;add to next row
		move.b	0(a0,d1.w),d7	;background in d7
		lsl.l	#$8,d7
		move.b	1(a0,d1.w),d7
		lsl.l	#$8,d7
		move.b	2(a0,d1.w),d7	;3 bytes of background in d4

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

TestWalls:	lea	SpriteData2,a5
		move.l	spr_CurSprite(a5),a1	;get current Sprite
		move.w	spr_SpriteCnt(a5),d0
		;move.l	spr_FeetMasks(a5),a2	;get calculated feetmasks
		;lsl.w	#1,d0
		;move.w	(a2,d0.w),d3

		;move.w	d3,Kuken
		;move.w	d3,Kuken+2
		lsl.l	#8,d0		;get right spritedata
		add.l	d0,a1		;current sprite in a1

		clr.l	d1
		clr.l	d2
		clr.l	d3
		clr.l	d4

		move.w	spr_Hight(a5),d0
		lsl.w	#2,d0		;mulu 4 
		subq.w	#$8,d0
		move.w	(a1,d0.w),d3	;fix feetmask
		addq.w	#$4,d0
		or.w	(a1,d0.w),d3	;fix feetmask
		addq.w	#$4,d0
		or.w	(a1,d0.w),d3	;fix feetmask
		addq.w	#$4,d0
		or.w	(a1,d0.w),d3	;fix feetmask

		move.w	d3,Kuken
		;move.w	d3,Kuken+2


		lea	WallMask,a0
		move.w	spr_XPos(a5),d0		;get xpos
		add.w	spr_XAdd(a5),d0		;add xadden to position
		move.w	d0,d2
		lsr.w	#3,d0		;get right byte

		move.w	spr_YPos(a5),d1
		add.w	spr_Hight(a5),d1
		subq.w	#1,d1		;sub 1 to get ON feet

		lsl.w	#6,d1		;multiply screenwidth
		add.l	d0,d1		;right byte under sprite in screen

		and.l	#$7,d2		;rol value in d2
		lsl.l	#$8,d3		;feetmask in d3
		lsr.l	d2,d3		;ror d3 to get right pos
		move.b	0(a0,d1.w),d4	;background in d4
		lsl.l	#$8,d4
		move.b	1(a0,d1.w),d4
		lsl.l	#$8,d4
		move.b	2(a0,d1.w),d4	;get 3 bytes of backgrd
		and.l	d4,d3		;check collision
		tst.l	d3
		beq.s	.oktomove
		clr.w	spr_XAdd(a5)	;clr adder no move
.oktomove		rts

TestCollision:	lea	$dff000,a6	;WORKING!!!!
		;move.w	#%0011101010101010,clxcon(a6)
		clr.w	d2
		;bset	#13,d2	or sprite 2 & 3
		bset	#12,d2
		bset	#11,d2
		bset	#6,d2
		bset	#5,d2
		bset	#0,d2
		;move.w	#$3861,clxcon(a6)
		move.w	d2,clxcon(a6)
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
		bhi.s	.testnext

.testbottom	move.w	enemy_Hight(a0),d3
		add.w	d3,d2
		cmp.w	d0,d2
		ble.s	.testnext

		bset	#enemy_BFlag_Hit,enemy_Flags(a0)
		subq.w	#1,enemy_Hits(a0)
		tst.w	enemy_Hits(a0)
		bne.s	.nodead
		bset	#enemy_BFlag_Dead,enemy_Flags(a0)
		move.w	enemy_XPos(a0),exp_XPos
		move.w	enemy_YPos(a0),exp_YPos
		move.w	#15,Explosion
		move.b	enemy_TypeData(a0),d0
		and.l	#$ff,d0
		add.w	d0,Points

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

		clr.w	Fire
		clr.w	fire_MoveCount(a1)
		clr.w	fire_XPos(a1)
		clr.w	fire_YPos(a1)
		rts

TestSprCollision:	btst	#5,d1		;test if sprite 1 hit col8 pfd2
		beq	.rts
		move.l	CurScreen,a0
		move.l	screen_Enemies(a0),a0
		lea	SpriteData2,a5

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
		;bsr.s	TestEnemyTypes		;-""- but test all of them, but bugs on the right side coz of the length of the bob.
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
		subq.w	#1,Health		
		move.w	spr_XPos(a5),exp_XPos
		move.w	spr_YPos(a5),exp_YPos
		move.w	#2*60,Undead
		move.w	#15,Explosion
		move.w	StartXPos,spr_XPos(a5)
		move.w	StartYPos,spr_YPos(a5)
		tst.w	Health
		bne.s	.nolives
		move.w	#-1,GameOver
.nolives		rts

.followx		ext.w	d1		;type data in d1, here add/sub value for sprite
		add.w	d1,spr_XPos(a5)	;add to spr xpos.
		rts

.followy		ext.w	d1		;type data in d1, here add/sub value for sprite
		add.w	d1,spr_YPos(a5)	;add to spr ypos.
		clr.w	Fall
		rts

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
.coin		add.w	d1,Money	
		bset	#enemy_BFlag_Dead,enemy_Flags(a0)
		rts
.health		add.w	d1,Health	
		bset	#enemy_BFlag_Dead,enemy_Flags(a0)
		rts
.shield		bset	#enemy_BFlag_Dead,enemy_Flags(a0)
		rts
.firepower	bset	#enemy_BFlag_Dead,enemy_Flags(a0)
		rts

TestJumpFall:	lea	SpriteData2,a5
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
		rts


TestShoot:	tst.w	Fire
		beq	.nofire
		tst.l	CurWeapon
		beq	.nofire
		lea	SpriteData2,a5
		move.l	CurWeapon,a2	;firestruct in a2

		tst.w	fire_XPos(a2)	;if empty first time
		bne.s	.notfirst
		tst.w	fire_YPos(a2)
		bne.s	.notfirst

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
		clr.w	d0		;clear sprite when no fire
		move.w	d0,6(a0)
		move.w	d0,2(a0)
		rts

TestNextScreen:	move.l	Level1,a0
		move.l	level_Screens(a0),a1
		lea	SpriteData2,a5
		move.w	spr_XPos(a5),d0
		move.w	spr_YPos(a5),d1
		cmp.w	#320-16,d0
		bge.s	.nextright
		cmp.w	#0,d0
		ble.s	.nextleft
		cmp.w	#0-24,d1	;24 orginal
		ble	.nextup
		cmp.w	#200-21,d1	;subs 21 spr_hight
		bge	.nextdown
		rts

.nextright	clr.w	SpritePtr+2	;cleara sprpos
		clr.w	SpritePtr+6	;cleara sprpos
		move.l	CurScreenNr,d1
		addq.l	#1,d1
		move.l	d1,CurScreenNr
		lsl.l	#2,d1
		add.l	d1,a1
		move.l	(a1),CurScreen
		move.w	#1,spr_XPos(a5)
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
		move.l	CurScreenNr,d1
		subq.l	#1,d1
		move.l	d1,CurScreenNr
		lsl.l	#2,d1
		add.l	d1,a1
		move.l	(a1),CurScreen
		move.w	#320-17,spr_XPos(a5)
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
		move.w	level_XSize(a0),d2
		move.l	CurScreenNr,d1
		sub.w	d2,d1
		move.l	d1,CurScreenNr
		lsl.l	#2,d1
		add.l	d1,a1
		move.l	(a1),CurScreen
		add.w	#200,spr_YPos(a5)	;#200 orginalet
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
		move.w	level_XSize(a0),d2
		move.l	CurScreenNr,d1
		add.w	d2,d1
		move.l	d1,CurScreenNr
		lsl.l	#2,d1
		add.l	d1,a1
		move.l	(a1),CurScreen
		sub.w	#200,spr_YPos(a5)
		clr.w	StartXPos
		clr.w	StartYPos
		move.l	CurWeapon,a3
		clr.w	fire_YPos(a3)
		move.w	#1,WallExplosion
		bsr	ClearBobScreen
		bsr	PrintScreen
		bsr	FixMasks
		bra	Main

GetJoystick:	lea	SpriteData2,a5
		btst	#7,$bfe001	;firebutton
		bne.s	.nofire
		move.w	#-1,Fire
		move.l	spr_RightFire(a5),spr_CurSprite(a5)
		tst.w	spr_Direction(a5)
		beq.s	.nofire
		move.l	spr_LeftFire(a5),spr_CurSprite(a5)

.nofire		clr.w	Duck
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

.alive		lea	SpriteData2,a5
		move.l	spr_CurSprite(a5),a1
		tst.w	Duck
		beq.s	.noduck
		clr.l	d0
		move.l	spr_DuckRight(a5),a1
		tst.w	spr_Direction(a5)
		beq.s	.showsprite2
		move.l	spr_DuckLeft(a5),a1
		bra.s	.showsprite2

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
.showsprite	add.w	d0,spr_XPos(a5)
		move.w	spr_SpriteCnt(a5),d0

.showsprite2	lsl.l	#8,d0		;mulu 4096*spritenr
		add.l	d0,a1
		move.l	a1,a0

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
		rts

.noexplode	cmp.w	#EN_JUMP,d1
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
		lea	InfoFrame2,a1
		add.l	#607,a1		;? add to right pointpos
		bsr	Print

		clr.l	d0
		move.w	Health,d0
		bsr	HexToDec	;dec is in d0-d4
		lea	InfoFrame2,a1
		add.l	#614,a1		;? add to right pointpos
		bsr	Print

		clr.l	d0
		move.w	Lives,d0
		bsr	HexToDec	;dec is in d0-d4
		lea	InfoFrame2,a1
		add.l	#621,a1		;? add to right pointpos
		bsr	Print

		clr.l	d0
		move.w	Money,d0
		bsr	HexToDec	;dec is in d0-d4
		lea	InfoFrame2,a1
		add.l	#628,a1		;? add to right pointpos
		bsr	Print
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

.plot		moveq.l	#8,d7			;fonthight -1
.loop		move.b	(a2,d0.w),(a1)		;bpl 1
		move.b	(a3,d0.w),(56*40)(a1)	;bpl 2
		add.w	#10,d0			;add to next row in fontdata
		add.w	#40,a1			;add to next row in bitmap
		dbf	d7,.loop			;loop
		sub.w	#(40*9)-1,a1		;reset bpl pointer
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
		add.w	#24,a1
		dbf	d6,.loop1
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

PlaySounds:	lea	$dff0a0,a6	;not workin satisfying!
		tst.w	Fire
		beq.s	.rts

		clr.w	Fire.snd
		clr.w	Fire.snd+2

.fire		move.l	#Fire.snd,(a6)	;ptr to smpl.data
		move.w	#4200/2,$4(a6)	;ptr length
		move.w	#200,$6(a6)	;period
		move.w	#64,$8(a6)	;volume
		move.w	#$8001,$dff096	;put on channel 1

		move.b	$dff006,d0
		add.b	#2,d0
.wait		cmp.b	$dff006,d0
		bne.s	.wait
		move.w	#2,$4(a6)		;ptr length
		move.w	#$8001,$dff096	;put on channel 1
		rts
.rts		move.w	#$0001,$dff096	;put off channel 1
		rts

SetupSprite:	move.l	#Pic4a,Buf1Screen
		move.l	#Pic4,Buf2Screen
		move.w	#4,exp_Speed	;intialize explosion speed
		move.w	#2,wexp_Speed	;intialize explosion speed
		move.w	#5,Lives		;intialize gamevalues
		move.w	#100,Health	;intialize gamevalues

		lea	SpriteData2,a5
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

		

.fixfeetmask	lea	FeetMasks,a0		;spritedata
		lea	SpriteData2,a5
		lea	RoboSprites,a1

		moveq.l	#$3,d7			;antal animationer

.loop1		moveq.l	#$f,d6			;antal spritar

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
		add.l	#4096,a1		;get next sprite
		dbf	d6,.loop2
		dbf	d7,.loop1
		rts

UnLoadLevel:	move.l	Load_Level,d1
		beq.s	.noload
		LIB	UnLoadSeg,Dos
.noload		rts

LoadNextLevel:	jsr	P60_End		;stop curr music
		bsr	ClearAllScreen
		move.l	Interna,$dff09a	;turn on system
		move.w	#$8020,$dff096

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
		beq.s	.error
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

		move.l	Load_Level,a2		;init the music
		add.l	a2,a2
		add.l	a2,a2
		move.l	level_MusicData(a2),a0
		move.l	level_MusicSamples(a2),a1
		jsr	P60_Init

		bsr	PrintScreen
		bsr	FixMasks
		bsr	SetupSprite
		clr.w	New_Level_Flag
.error		rts


ShowPosition:	lea	$dff000,a6
		clr.l	d0
		clr.l	d1
		move.w	joy0dat(a6),d0
		move.w	d0,d1
		lsr.w	#8,d1
		and.w	#$ff,d0	;xpos
		lsl.w	#1,d0
		and.w	#$ff,d1	;ypos
		move.w	d0,Points
		move.w	d1,Money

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

		add.w	#16,d0
		move.b	d0,2(a0)

		move.l	a0,d0
		lea	MousePtr,a0
		move.w	d0,6(a0)
		swap	d0
		move.w	d0,2(a0)
		bsr	PrintPoints
.rts		rts

ClearAllScreen:	lea	BitMapData,a0	;detta verkar suspekt!!!
		move.l	#(BitMapDataSize),d7
		subq.l	#1,d7
.loop		clr.b	(a0)+
		clr.b	(a0)+
		clr.b	(a0)+
		clr.b	(a0)+
		clr.b	(a0)+
		clr.b	(a0)+
		clr.b	(a0)+
		clr.b	(a0)+
		dbf	d7,.loop
		rts

ClearBobScreen:	lea	Pic4,a0
		move.l	#((64*256)*3)*2,d7	;*6 = 3+3 skärmar a 200 x 64 bytes 
		subq.l	#1,d7
.loop		clr.b	(a0)+
		dbf	d7,.loop
		rts


********************** Intro ********************************
Intro:
		lea	MusicIntroDat,a0	;moduldat i a0
		lea	MusicIntroSam,a1	;samples i a1
		jsr	P60_Init
		bsr	CalcFontTab
		bsr	CopyIntroPic
		bsr	GetRowSize
		;bsr	IntroMain


IntroMain:	cmp.b	#$f0,$dff006
		bne.s	IntroMain
.mloop		cmp.b	#$ff,$dff006		
		bne.s	.mloop
		jsr	P60_Music
		btst	#$6,$bfe001
		bne.s	IntroMain
		;move.l	#Copper,$dff080
		;clr.w	$dff088
		;jsr	P60_End
		rts


GetRowSize:	lea	GameText,a0
		lea	GameFontTab,a1
		move.l	GameTextCounter,d0
		clr.l	d2
		clr.l	d3
		clr.l	d4
.loop		move.b	(a0,d0),d3	;get curr char
		bne.s	.cont		;bne if not end of text
		move.w	#320,d2
		sub.w	d4,d2
		lsr.w	#1,d2
		move.w	d2,GameTextXPos
		bra	PrintIntro

.cont		cmp.b	#1,d3
		bne.s	.cont2		;bne if not end of row
		move.w	#320,d2
		sub.w	d4,d2
		lsr.w	#1,d2
		move.w	d2,GameTextXPos
		bra.s	PrintIntro

.cont2		sub.b	#" ",d3
		lsl.w	#1,d3
		add.l	(a1,d3),d4
		addq.l	#1,d0
		bra.s	.loop

PrintIntro:	lea	GameText,a0
		lea	GameFontTab,a2
		move.l	GameTextCounter,d0
		clr.l	d3
		clr.l	d4

		move.b	(a0,d0),d3
		bne.s	.cont		;bne if not end of text
		bra	.ready
.cont		cmp.b	#1,d3
		bne.s	.cont2		;bne if not end of row
		add.w	#22,GameTextYPos	;Add to the yposition
		clr.w	GameTextXPos
		addq.l	#1,GameTextCounter
		bra	GetRowSize

.cont2		sub.b	#" ",d3
		move.l	d3,d4
		lsl.w	#1,d4		;get right pos for fonttab
		move.w	(a2,d4),d4	;get fontlength in d4
		mulu	#160,d3		;mulu the fonthight
		lea	GameFont,a1	;get fontdata in a1
		
		add.l	d3,a1		;get right pos in data

		lea	Pic4,a4		;lea btpl data inn a4
		move.w	GameTextYPos,d1
		lsl	#7,d1		;mulu 128
		add.l	d1,a4		;get rihgt ypos
		
		clr.l	d0
		move.w	GameTextXPos,d0
		move.l	d0,d6
		lsr.w	#4,d0
		and.l	#$f,d6
		rol.w	#4,d6
		rol.w	#4,d6
		rol.w	#4,d6
		or.w	#$0dfc,d6
		lsl.w	#1,d0
		add.w	d0,a4		;get right xpos

		lea	$dff000,a6

.blitchar		btst	#6,dmaconr(a6)
		bne.s	.blitchar
	
		clr.w	bltcon1(a6)	;blt control reg 1
		move.w	d6,bltcon0(a6)	;blt con 1
		move.l	a1,bltapt(a6)	;blt a source
		move.l	a4,bltbpt(a6)	;blt b source
		clr.l	bltcpt(a6)	;blt c source
		move.l	a4,bltdpt(a6)	;blt destination
		move.w	#$ffff,bltafwm(a6)	;blt mask
		move.w	#0,bltamod(a6)	;a modulo
		move.w	#64-4,bltbmod(a6)	;b modulo
		move.w	#64-4,bltdmod(a6)	;dest modulo
		move.w	#(40*64)+2,bltsize(a6)	;sizeof blit

		add.w	d4,GameTextXPos
		addq.l	#1,GameTextCounter
		
		bra	PrintIntro
.ready		rts
		

CopyIntroPic:	lea	IntroPicture,a0	;get picdata
		lea	Pic1,a1		;get bitplane

		move.l	#(256*3)-1,d7	;get picture to bitplanedata
.loop1		move.l	#40-1,d6
.loop2		move.b	(a0)+,(a1)+
		dbf	d6,.loop2
		add.l	#24,a1
		dbf	d7,.loop1
		rts


CalcFontTab:	lea	GameFont,a0	;97 tecken
		lea	GameFontTab,a1	;propotionell tabell över bokstäverna
		move.l	#97-1,d7		;fontcounter

		move.l	#(20*2)-1,d6	;fonthight	
		clr.l	d0
.orloop		or.w	(a0),d0		;ora in i d0
		addq.l	#4,a0
		dbf	d6,.orloop

		move.l	#15,d1		;length on char in pixels -1

		move.l	d1,d6		;get length in d2
.btstloop		btst	#0,d0
		bne.s	.nextchar		;
		lsr.w	#1,d0
		dbf	d6,.btstloop

.nextchar		addq.w	#2,d6
		move.w	d6,(a1)+		;move current size in fontab
		move.l	#(20*2)-1,d6
		clr.l	d0
		dbf	d7,.orloop
		move.w	#8,GameFontTab	;Space size!
		rts



		section	diverse,data
GfxName:		dc.b	'graphics.library',0
DosName:		dc.b	'dos.library',0
		dc.b	'This is just an alphabeta preview not for spreading!!',0
		dc.b	'$VER: Mission Version 0.1',0
		even


GameText:		dc.b	'Welcome to a beta of',1
		dc.b	'THE BOUNTY HUNTER',1
		dc.b	'in the chase of',1
		dc.b	'Wild Morgan',1
		dc.b	' ',1
		dc.b	'By:',1
		dc.b	'Per Jonsson',1
		dc.b	'&',1
 		dc.b	'Buster Blom',1
		dc.b	' ',1
		dc.b	'(c) 1996 DeadZoft',1
		dc.b	0


LevelList:	dc.l	.mission1
		dc.l	.mission2
		dc.l	0

.mission1		dc.b	'mission:level1.1.dat',0
		even
.mission2		dc.b	'mission:level1.2.dat',0
		even
		section	empty,bss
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
GameTextXPos:	ds.w	1
GameTextYPos:	ds.w	1
New_Level_Flag:	ds.w	1

		* Global variables *
Money:		ds.w	1
Points:		ds.w	1
Health:		ds.w	1
Lives:		ds.w	1

Fire:		ds.w	1
Jump:		ds.w	1
Fall:		ds.w	1
Move:		ds.w	1
Duck:		ds.w	1
Ride:		ds.w	1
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
FeetMasks:	ds.w	16*4
GameFontTab:	ds.w	100
MarkMask:		ds.b	256*64	
WallMask:		ds.b	256*64	

		section	data,data
SpriteData2:	* Robo-Bob 2
		dc.l	RoboSprites	;ptr to walk left anim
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
		dc.l	FeetMasks		;pointer to Feetmasks
		dc.w	21		;hight in pixels
		dc.w	12		;Antal jump values
		dc.w	12		;Antal fall values
		dc.w	1		;horizontal speed on sprite
		dc.w	7		;adjustment in y pos
		dc.w	0		;direction
		dc.w	0,0,0		;xpos,ypos,xadd
		dc.w	0		;spritecounter

.SpriteColors	dc.w	$0000,$0ccf,$088e,$0554
.JumpTable	dc.w	00,-4,-4,-3,-3,-2,-2,-2,-1,-1,-1,-1 ;first word = dummy
.FallTable	dc.w	00,01,01,01,01,02,02,02,03,03,04,04 ;-- " " --


SpriteFireTable:	dc.l	0
		dc.l	.flame
		dc.l	.flamelong
		dc.l	.flame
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


ScoreGfx:		incbin	mission:pics/score.r
IntroPicture:	incbin	mission:pics/intropicture.r	;saved as interl 320x256 3 bitpl

		section	copper,data_c
		cnop	0,8

Copper:		dc.w	$0107,$fffe
		dc.w	$0096,$8020		;put on spritedma
copper1:		dc.w	$00e0,$0000,$00e2,$0000
copper2:		dc.w	$00e4,$0000,$00e6,$0000
copper3:		dc.w	$00e8,$0000,$00ea,$0000
copper4:		dc.w	$00ec,$0000,$00ee,$0000
copper5:		dc.w	$00f0,$0000,$00f2,$0000
copper6:		dc.w	$00f4,$0000,$00f6,$0000
		dc.w	$0100,$6400
		dc.w	$008e,$2c81,$0090,$2cc1
		dc.w	$0092,$0038,$0094,$00d0
		dc.w	$0108,152,$010a,152
		dc.w	$0104,%00000111	;blpcon2 priority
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
		dc.w	$0100,$5200 ;,$0106,$0000
		;dc.w	$008e,$2c81,$0090,$2cc1
		;dc.w	$0092,$0038,$0094,$00d0
		dc.w	$0108,$0000,$010a,$0000
InfoCop1:		dc.w	$00e0,$0000,$00e2,$0000
InfoCop2:		dc.w	$00e4,$0000,$00e6,$0000
InfoCop3:		dc.w	$00e8,$0000,$00ea,$0000
InfoCop4:		dc.w	$00ec,$0000,$00ee,$0000
InfoCop5:		dc.w	$00f0,$0000,$00f2,$0000

		dc.w	$0180,$0000,$0182,$0fff,$0184,$0eee,$0186,$0ccc
		dc.w	$0188,$0aaa,$018a,$0666,$018c,$0444,$018e,$0337 ; $0337 fontpalette 1

		dc.w	$0190,$0a50,$0192,$0f70,$0194,$0ff0,$0196,$00f0
		dc.w	$0198,$00ff,$019a,$000f,$019c,$0b0f,$019e,$088a ; $088a fontpalette 2

		dc.w	$01a0,$0888,$01a2,$0f50,$01a4,$0fb0,$01a6,$0ff0
		dc.w	$01a8,$0bf0,$01aa,$05f0,$01ac,$00f0,$01ae,$00f7
		dc.w	$01b0,$00ff,$01b2,$009f,$01b4,$000f,$01b6,$050f
		dc.w	$01b8,$0b0f,$01ba,$0f0f,$01bc,$0f0b,$01be,$0f05

		dc.l	-2

		cnop	0,8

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



		dc.w	$0190,$0000,$0192,$0fff
		dc.w	$0194,$099b,$0196,$0446
		dc.w	$0198,$05f0,$019a,$0160
		dc.w	$019c,$0f00,$019e,$0222

		dc.l	-2

		section	screen,bss_c
		cnop	0,8
BitMapData:
Pic1:		ds.b	64		;background
Pic2:		ds.b	64
Pic3:		ds.b	192*256
		cnop	0,8

Pic4:		ds.b	64		;bobscreen
		ds.b	64
		ds.b	192*256
		cnop	0,8

Pic4a:		ds.b	64		;bobscreen
		ds.b	64
		ds.b	192*256

BitMapDataSize	equ	*-BitMapData

		section	gfx,data_c
		cnop	0,8
GameFont:		incbin	mission:pics/gamefont.r	;gridsaved 97 (16x20 interl)
		cnop	0,8
RoboSprites:	incbin	mission:pics/robosprites.data
		cnop	0,8
SpriteDuckLeft:	incbin	mission:pics/robotduck.left2.data
		cnop	0,8
SpriteDuckRight:	incbin	mission:pics/robotduck.right2.data
		cnop	0,8
SpriteExplosion:	incbin	mission:pics/explosion.data
		cnop	0,8
SpriteWallExp:	incbin	mission:pics/wallexp.data
		cnop	0,8
InfoFrame:	incbin	mission:pics/infoframe.r *5 bitplanes 320*56
InfoFrame2:	equ	InfoFrame+(2240*2)
		cnop	0,8
SpriteFire:	dc.w	0,0
		dc.w	$ffff,$ffff
		dc.w	0,0
Fire.snd:		incbin	mline:samples/skott	;4200 bytes
		cnop	0,8


SpriteFire1L:	dc.w	$0000,$0000	;"komet"
		dc.w	$7800,$7800
		dc.w	$b4a0,$cf60
		dc.w	$ff68,$8098
		dc.w	$bb80,$cc80
		dc.w	$7800,$7800
		dc.w	$0000,$0000

SpriteFire2L:	dc.w	$0000,$0000	;"Firelazer"
		dc.w	$d300,$2f00
		dc.w	$0000,$0000

SpriteFire3L:	dc.w	$0000,$0000	;"BiggerFireLaser"
		dc.w	$ae00,$de00
		dc.w	$7900,$8700
		dc.w	$ae00,$de00
		dc.w	$0000,$0000

SpriteFire4L:	dc.w	$0000,$0000	;"Longer Firelazer"
		dc.w	$7fd3,$802f
		dc.w	$0000,$0000

SpriteFire1R:	dc.w	$0000,$0000
		dc.w	$001e,$001e
		dc.w	$052d,$06f3
		dc.w	$16ff,$1901
		dc.w	$01dd,$0133
		dc.w	$001e,$001e
		dc.w	$0000,$0000

SpriteFire2R:	dc.w	$0000,$0000
		dc.w	$00cb,$00f4
		dc.w	$0000,$0000

SpriteFire3R:	dc.w	$0000,$0000
		dc.w	$0075,$007b
		dc.w	$009e,$00e1
		dc.w	$0075,$007b
		dc.w	$0000,$0000

SpriteFire4R:	dc.w	$0000,$0000
		dc.w	$cbfe,$f401
		dc.w	$0000,$0000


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
		dc.w	%0000000000000000,0	
Kuken:		dc.w	%0000000000000000,0	
		dc.w	%0000000000000000,0	
		dc.w	%1000000000000000,0	
		dc.w	%1000000000000000,0	
		dc.w	%1000000000000000,0	
		dc.w	%1000000000000000,0	
		dc.w	%1000000000000000,0	
		dc.w	%1000000000000000,0	
		dc.w	0,0		;endword


		section	chip,data_c
MusicIntroDat:	incbin	mission:P60.bounty
MusicIntroSam:	incbin	mission:smp.bounty


*****************************************************************

		section	musiccode,code
* The Player 6.0A for DevPac 3 and later *

;start	= 6	;Starting position

fade	= 0	;0 = normal
		;1 = use master volume

system	= 0	;0 = killer
		;1 = friendly

CIA	= 0	;system!1	;0 = disabled
		;1 = enabled
		;System friendly version always CIA

exec	= 1	;0 = ExecBase destroyed
		;1 = ExecBase valid

lev6	= 1	;0 = NonLev6
		;1 = Lev6 used

opt020	= 0	;0 = MC680x0
		;1 = MC68020 or better

channels	= 4	;amount of channels to be played

use	= -1	;The Usecode

	include	'include:Player6.i'

	section	Player6.0A,code

	;movem.l	d0-a6,-(sp)
	;lea	$dff000,a6
	;ifeq	system
	;move	$1c(a6),-(sp)
	;move	#$7fff,$9a(a6)
	;move	#$e000,$9a(a6)
	;move	2(a6),-(sp)
	;move	#$7ff,$96(a6)
	;endc

	;lea	P60_data,a0	;Module
	;sub.l	a1,a1		;Samples
	;lea	samples,a2	;Sample buffer
	;moveq	#0,d0		;Auto Detect
	;bsr	P60_motuuli+P60_InitOffset

	;tst	d0		;Went ok?
	;bne.s	P60_exit

P60_sync
	ifeq	CIA
	move.l	4(a6),d0
	andi.l	#$1ff00,d0
	cmp.l	#$8100,d0
	bne.b	P60_sync

P60_sync2
	move.l	4(a6),d0
	andi.l	#$1ff00,d0
	cmp.l	#$8200,d0
	bne.b	P60_sync2

	move	#$fff,$180(a6)
	bsr	P60_motuuli+P60_MusicOffset
	clr	$180(a6)

	moveq	#0,d0
	move	6(a6),d0
	sub.l	#$8200,d0
	cmp.l	P60_raster(pc),d0
	ble.b	P60_kosj
	move	d0,P60_raster+2
P60_kosj
	tst	P60_raster2+2
	bne.b	P60_doing
	move	d0,P60_raster2+2
	bra.b	P60_doneg
P60_doing
	add.l	P60_raster2(pc),d0
	asr.l	#1,d0
	move.l	d0,P60_raster2
P60_doneg
	addq.l	#1,P60_frames

	ifne	fade
	btst	#10,$16(a6)
	bne.b	P60_jid
	move	P60_diri(pc),d0
	sub	d0,P60_motuuli+P60_MasterVolume
	bne.b	P60_judo
	neg	P60_diri
	bra.b	P60_jid
P60_judo
	cmp	#64,P60_motuuli+P60_MasterVolume
	bne.b	P60_jid
	neg	P60_diri
	endc

P60_jid
	endc

	btst	#6,$bfe001
	bne	P60_sync

P60_exit
	bsr.s	P60_motuuli+P60_EndOffset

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

	move.l	P60_raster(pc),d0
	move.l	P60_raster2(pc),d1
	move.l	P60_frames(pc),d2
	move.l	P60_positionbase(pc),a0
	move.l	P60_patternbase(pc),a1
	move.l	P60_spos(pc),a2
	rts

P60_IRQsave	dc	0
P60_DMAsave	dc	0
P60_raster	dc.l	0
P60_raster2	dc.l	0
P60_frames	dc.l	0
P60_diri		dc	1

*********************************
*        Player 6.0A ®		*
*   All in one-DevPac3-version	*
*        Version 600.2		*
*   © 1992-93 Jarno Paananen	*
*     All rights reserved	*
*********************************


******** START OF BINARY FILE **************

P60_motuuli
	bra.s	P60_Init
	ifeq	CIA
	bra	P60_Music
	else
	rts
	rts
	endc
	bra	P60_End
	rts				;no P60_SetRepeat
	rts

P60_master	dc	64		;Master volume (0-64)
P60_Tempo		dc	1		;Use tempo? 0=no,non-zero=yes
P60_play		dc	1		;Stop flag (0=stop)
P60_E8		dc	0		;Info nybble after command E8

P60_Temp0Offset
	dc.l	P60_temp0-P60_motuuli
P60_Temp1Offset
	dc.l	P60_temp1-P60_motuuli
P60_Temp2Offset
	dc.l	P60_temp2-P60_motuuli
P60_Temp3Offset
	dc.l	P60_temp3-P60_motuuli

P60_getnote	macro
	moveq	#$7e,d0
	and.b	(a5),d0
	beq.b	.nonote
	ifne	P60_vib
	clr.b	P60_VibPos(a5)
	endc
	ifne	P60_tre
	clr.b	P60_TrePos(a5)
	endc

	ifne	P60_ft
	add	P60_Fine(a5),d0
	endc
	move	d0,P60_Note(a5)
	move	(a2,d0),P60_Period(a5)

.nonote
	endm

	ifne	CIA

	ifeq	system
P60_intti
	movem.l	d0-a6,-(sp)
	tst.b	$bfdd00
	move.b	#$7e,$bfdd00

	lea	$dff000,a6
;	move	#$fff,$180(a6)
	bsr	P60_Music
;	move	#0,$180(a6)
	move	#$2000,$9c(a6)
	movem.l	(sp)+,d0-a6
	rte

	else
P60_lev6server
	movem.l	d2-d7/a2-a6,-(sp)
	lea	$dff000,a6
	lea	P60_cn(pc),a3
	move	P60_server(pc),d0
	beq.b	P60_musica
	subq	#1,d0
	beq	P60_dmason
	bra	P60_setrepeat
P60_musica
	bsr	P60_Music
P60_ohi	movem.l	(sp)+,d2-d7/a2-a6
	moveq	#1,d0
	rts
	endc
	endc

;­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­
;­ Call P60_Init to initialize the playroutine	­
;­ D0 --> Timer detection (for CIA-version)	­
;­ A0 --> Address to the module			­
;­ A1 --> Address to samples/0			­
;­ A2 --> Address to sample buffer		­
;­ D0 <-- 0 if succeeded			­
;­ A6 <-- $DFF000				­
;­ Uses D0-A6			­
;­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­

P60_Init
	cmp.l	#"P60A",(a0)+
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

	lea	P60_cn(pc),a3
	moveq	#$1f,d1
	and.b	3(a0),d1
	move.l	a0,-(sp)
	lea	P60_Samples(pc),a4
	subq	#1,d1
	moveq	#0,d4
P60_lopos
	move.l	a6,(a4)+
	move	(a2)+,d4
	bpl.b	P60_kook
	neg	d4
	lea	P60_Samples-16(pc),a5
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
	bra.b	P60_jatk

P60_kook
	move.l	a6,d6
	tst.b	3(a0)
	bpl.b	P60_jatk

	move.l	d4,d0
	subq.l	#2,d0
	bmi.b	P60_jatk
	move.l	a6,a5
	move.b	(a5)+,d2
	sub.b	(a5),d2
	move.b	d2,(a5)+
.loop	sub.b	(a5),d2
	move.b	d2,(a5)+
	sub.b	(a5),d2
	move.b	d2,(a5)+
	dbf	d0,.loop

P60_jatk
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
	bra.b	P60_gene
.norepeat
	move.l	d6,(a4)+
	move	#1,(a4)+
P60_gene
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
	add.l	d4,a6
	add.l	d4,a6
.kop	dbf	d1,P60_lopos

	move.l	(sp)+,a0
	and.b	#$7f,3(a0)

	move.l	a2,-(sp)

	lea	P60_temp0(pc),a1
	lea	P60_temp1(pc),a2
	lea	P60_temp2(pc),a4
	lea	P60_temp3(pc),a5
	moveq	#Channel_Block_SIZE/2-2,d0

	moveq	#0,d1
.cl	move	d1,(a1)+
	move	d1,(a2)+
	move	d1,(a4)+
	move	d1,(a5)+
	dbf	d0,.cl

	move.l	(sp)+,a2
	move.l	a2,P60_positionbase-P60_cn(a3)

	moveq	#$7f,d1
	and.b	2(a0),d1

	ifeq	opt020
	lsl	#3,d1
	lea	(a2,d1.l),a4
	else
	lea	(a2,d1.l*8),a4
	endc
	move.l	a4,P60_possibase-P60_cn(a3)

	move.l	a4,a1
	moveq	#-1,d0
.search	cmp.b	(a1)+,d0
	bne.b	.search
	move.l	a1,P60_patternbase-P60_cn(a3)	

	ifd	start
	lea	start(a4),a4
	endc

	moveq	#0,d0
	move.b	(a4)+,d0
	move.l	a4,P60_spos-P60_cn(a3)
	lsl	#3,d0
	add.l	d0,a2

	move.l	a1,a4
	moveq	#0,d0	
	move	(a2)+,d0
	lea	(a4,d0.l),a1
	move.l	a1,P60_ChaPos+P60_temp0-P60_cn(a3)
	move	(a2)+,d0
	lea	(a4,d0.l),a1
	move.l	a1,P60_ChaPos+P60_temp1-P60_cn(a3)
	move	(a2)+,d0
	lea	(a4,d0.l),a1
	move.l	a1,P60_ChaPos+P60_temp2-P60_cn(a3)
	move	(a2)+,d0
	lea	(a4,d0.l),a1
	move.l	a1,P60_ChaPos+P60_temp3-P60_cn(a3)

	lea	P60_setrepeat(pc),a0
	move.l	a0,P60_intaddr-P60_cn(a3)

	move	#63,P60_rowpos-P60_cn(a3)
	move	#6,P60_speed-P60_cn(a3)
	move	#5,P60_speed2-P60_cn(a3)
	clr	P60_speedis1-P60_cn(a3)

	ifne	P60_pl
	clr.l	P60_plcount-P60_cn(a3)
	endc

	ifne	P60_pde
	clr	P60_pdelay-P60_cn(a3)
	endc
	clr	(a3)

	moveq	#2,d0
	and.b	$bfe001,d0
	move.b	d0,P60_ofilter-P60_cn(a3)
	bset	#1,$bfe001

	ifeq	system
	ifne	exec
	move.l	4.w,a6
	moveq	#0,d0
	btst	d0,297(a6)
	beq.b	.no68010

	lea	P60_liko(pc),a5
	jsr	-$1e(a6)

.no68010
	move.l	d0,a0
	lea	$78(a0),a0
	else
	lea	$78.w,a0
	endc

	move.l	a0,P60_vektori-P60_cn(a3)
	move.l	(a0),P60_oldlev6-P60_cn(a3)
	lea	P60_dmason(pc),a1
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
	move	#$2000,$9a(a6)
	lea	$bfd000,a0
	move.b	#$7f,$d00(a0)
	move.b	#8,$e00(a0)
	endc

	ifeq	CIA
	move.b	#$4a,$400(a0)
	move.b	#1,$500(a0)
	move.b	#$81,$d00(a0)
	endc

	ifne	CIA
	move	(sp)+,d0
	subq	#1,d0
	beq.b	P60_ForcePAL
	subq	#1,d0
	beq.b	P60_NTSC
	ifne	exec
	move.l	4.w,a1
	cmp.b	#60,$212(a1)	;VBlankFrequency
	beq.b	P60_NTSC
	endc
P60_ForcePAL
	move.l	#1773447,d0	;PAL
	bra.b	P60_setcia
P60_NTSC
	move.l	#1789773,d0	;NTSC
P60_setcia
	move.l	d0,P60_timer-P60_cn(a3)
	divu	#125,d0
	move	d0,P60_thi2-P60_cn(a3)
	sub	#$1c8*2,d0
	move	d0,P60_thi-P60_cn(a3)

	ifeq	system
	move.b	d0,$400(a0)
	lsr	#8,d0
	move.b	d0,$500(a0)

	lea	P60_intti(pc),a1
	move.l	a1,P60_tintti-P60_cn(a3)
	move.l	P60_vektori(pc),a2
	move.l	a1,(a2)

	move.b	#$81,$d00(a0)
	move.b	#$19,$e00(a0)
	moveq	#0,d0
	endc
	endc


	ifeq	system
	move	#$e000,$9a(a6)
	rts

	ifne	exec
P60_liko
	dc.l	$4E7A0801		;MOVEC	VBR,d0
	rte
	endc
	endc

	ifne	system
	move.l	a6,-(sp)
	clr	P60_server-P60_cn(a3)

	move.l	4.w,a6
	moveq	#-1,d0
	jsr	-$14a(a6)
	move.b	d0,P60_sigbit-P60_cn(a3)
	bmi	P60_err

	lea	P60_allocport(pc),a1
	move.l	a1,P60_portti-P60_cn(a3)
	move.b	d0,15(a1)
	move.l	a1,-(sp)
	suba.l	a1,a1
	jsr	-$126(a6)
	move.l	(sp)+,a1
	move.l	d0,16(a1)
	lea	P60_reqlist(pc),a0
	move.l	a0,(a0)
	addq.l	#4,(a0)
	clr.l	4(a0)
	move.l	a0,8(a0)

	lea	P60_dat(pc),a1
	move.l	a1,P60_reqdata-P60_cn(a3)
	lea	P60_allocreq(pc),a1
	lea	P60_audiodev(pc),a0
	moveq	#0,d0
	moveq	#0,d1
	move.l	4.w,a6
	jsr	-$1bc(a6)
	tst.b	d0
	bne	P60_err
	st.b	P60_audioopen-P60_cn(a3)

	lea	P60_timerint(pc),a1
	move.l	a1,P60_timerdata-P60_cn(a3)
	lea	P60_lev6server(pc),a1
	move.l	a1,P60_timerdata+8-P60_cn(a3)

	moveq	#0,d3
	lea	P60_cianame(pc),a1
	move.b	#'b',3(a1)
P60_openciares
	moveq	#0,d0
	jsr	-$1f2(a6)
	move.l	d0,P60_ciares-P60_cn(a3)
	beq.b	P60_tryCIAA
	move.l	d0,a6
	lea	P60_timerinterrupt(pc),a1
	moveq	#0,d0
	jsr	-6(a6)
	tst.l	d0
	beq.b	P60_gottimer
	addq.l	#4,d3
	lea	P60_timerinterrupt(pc),a1
	moveq	#1,d0
	jsr	-6(a6)
	tst.l	d0
	beq.b	P60_gottimer
P60_tryCIAA
	lea	P60_cianame(pc),a1
	cmp.b	#'b',3(a1)
	bne.b	P60_err
	subq.b	#1,3(a1)
	moveq	#8,d3
	bra.b	P60_openciares

P60_gottimer
	lea	P60_craddr+8(pc),a6
	move.l	P60_ciaaddr(pc,d3),d0
	move.l	d0,(a6)
	sub	#$100,d0
	move.l	d0,-(a6)
	moveq	#2,d3
	btst	#9,d0
	bne.b	P60_timerB
	subq.b	#1,d3
	add	#$100,d0
P60_timerB
	add	#$900,d0
	move.l	d0,-(a6)
	move.l	d0,a0
	and.b	#%10000000,(a0)
	move.b	d3,P60_timeropen-P60_cn(a3)
	moveq	#0,d0

	move.l	P60_craddr+4(pc),a1
	move.b	P60_tlo(pc),(a1)
	move.b	P60_thi(pc),$100(a1)
	or.b	#$19,(a0)
P60_pois
	move.l	(sp)+,a6
	rts

P60_err	moveq	#-1,d0
	bra.b	P60_pois
	rts

P60_ciaaddr
	dc.l	$bfd500,$bfd700,$bfe501,$bfe701
	endc

;­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­
;­     	Call P60_End to stop the music		­
;­   A6 --> Customchip baseaddress ($DFF000)	­
;­		Uses D0/D1/A0/A1/A3		­
;­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­
	
P60_End	moveq	#0,d0
	move	d0,$a8(a6)
	move	d0,$b8(a6)
	move	d0,$c8(a6)
	move	d0,$d8(a6)
	move	#$f,$96(a6)

	and.b	#~2,$bfe001
	move.b	P60_ofilter(pc),d0
	or.b	d0,$bfe001

	ifeq	system
	move	#$2000,$9a(a6)
	move.l	P60_vektori(pc),a0
	move.l	P60_oldlev6(pc),(a0)

	else
	move.l	a6,-(sp)
	lea	P60_cn(pc),a3
	moveq	#0,d0
	move.b	P60_timeropen(pc),d0
	beq.b	P60_rem1
	move.l	P60_ciares(pc),a6
	lea	P60_timerinterrupt(pc),a1
	subq.b	#1,d0
	jsr	-12(a6)
P60_rem1
	move.l	4.w,a6
	tst.b	P60_audioopen-P60_cn(a3)
	beq.b	P60_rem2
	lea	P60_allocreq(pc),a1
	jsr	-$1c2(a6)
	clr.b	P60_audioopen-P60_cn(a3)
P60_rem2
	moveq	#0,d0
	move.b	P60_sigbit(pc),d0
	bmi.b	P60_rem3
	jsr	-$150(a6)
	st	P60_sigbit-P60_cn(a3)
P60_rem3
	move.l	(sp)+,a6
	endc
	rts

	ifne	fade
P60_mfade
	move	P60_master(pc),d0
	move	P60_temp0+P60_Shadow(pc),d1
	mulu	d0,d1
	lsr	#6,d1
	move	d1,$a8(a6)

	ifgt	channels-1
	move	P60_temp1+P60_Shadow(pc),d1
	mulu	d0,d1
	lsr	#6,d1
	move	d1,$b8(a6)
	endc

	ifgt	channels-2
	move	P60_temp2+P60_Shadow(pc),d1
	mulu	d0,d1
	lsr	#6,d1
	move	d1,$c8(a6)
	endc

	ifgt	channels-3
	move	P60_temp3+P60_Shadow(pc),d1
	mulu	d0,d1
	lsr	#6,d1
	move	d1,$d8(a6)
	endc
	rts
	endc
	
;­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­
;­ Call P60_Music every frame to play the music	­
;­ A6 --> Customchip baseaddress ($DFF000)	­
;­          	Uses A0-A5/D0-D7		­
;­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­­

P60_Music
	lea	P60_cn(pc),a3

	tst	P60_play-P60_cn(a3)
	bne.b	P60_ohitaaa
	ifne	CIA
	ifeq	system
	move.l	P60_vektori(pc),a5
	move.l	P60_tintti(pc),(a5)
	move.b	P60_tlo2(pc),$bfd400
	move.b	P60_thi2(pc),$bfd500

	else
	move.l	P60_craddr+4(pc),a0
	move.b	P60_tlo2(pc),(a0)
	move.b	P60_thi2(pc),$100(a0)
	endc
	endc
	rts

P60_ohitaaa
	ifne	fade
	pea	P60_mfade(pc)
	endc

	moveq	#Channel_Block_SIZE,d6
	moveq	#16,d7

	move	(a3),d4
	addq	#1,d4
	cmp	P60_speed(pc),d4
	beq	P60_playtime

	move	d4,(a3)

P60_delay
	ifne	CIA
	ifeq	system
	move.l	P60_vektori(pc),a5
	move.l	P60_tintti(pc),(a5)
	move.b	P60_tlo2(pc),$bfd400
	move.b	P60_thi2(pc),$bfd500

	else
	move.l	P60_craddr+4(pc),a0
	move.b	P60_tlo2(pc),(a0)
	move.b	P60_thi2(pc),$100(a0)
	endc
	endc

	lea	P60_temp0(pc),a5
	lea	$a0(a6),a4

	moveq	#channels-1,d5
P60_lopas
	tst	P60_OnOff(a5)
	beq	P60_contfxdone
	moveq	#$f,d0
	and	(a5),d0
	ifeq	opt020
	add	d0,d0
	move	P60_jtab2(pc,d0),d0
	else
	move	P60_jtab2(pc,d0*2),d0
	endc
	jmp	P60_jtab2(pc,d0)

P60_jtab2
	dc	P60_contfxdone-P60_jtab2

	ifne	P60_pu
	dc	P60_portup-P60_jtab2
	else
	dc	P60_contfxdone-P60_jtab2
	endc

	ifne	P60_pd
	dc	P60_portdwn-P60_jtab2
	else
	dc	P60_contfxdone-P60_jtab2
	endc

	ifne	P60_tp
	dc	P60_toneport-P60_jtab2
	else
	dc	P60_contfxdone-P60_jtab2
	endc

	ifne	P60_vib
	dc	P60_vib2-P60_jtab2
	else
	dc	P60_contfxdone-P60_jtab2
	endc

	ifne	P60_tpvs
	dc	P60_tpochvslide-P60_jtab2
	else
	dc	P60_contfxdone-P60_jtab2
	endc

	ifne	P60_vbvs
	dc	P60_vibochvslide-P60_jtab2
	else
	dc	P60_contfxdone-P60_jtab2
	endc

	ifne	P60_tre
	dc	P60_tremo-P60_jtab2
	else
	dc	P60_contfxdone-P60_jtab2
	endc

	ifne	P60_arp
	dc	P60_arpeggio-P60_jtab2
	else
	dc	P60_contfxdone-P60_jtab2
	endc

	dc	P60_contfxdone-P60_jtab2

	ifne	P60_vs
	dc	P60_volslide-P60_jtab2
	else
	dc	P60_contfxdone-P60_jtab2
	endc

	dc	P60_contfxdone-P60_jtab2
	dc	P60_contfxdone-P60_jtab2
	dc	P60_contfxdone-P60_jtab2

	ifne	P60_ec
	dc	P60_contecommands-P60_jtab2
	else
	dc	P60_contfxdone-P60_jtab2
	endc
	dc	P60_contfxdone-P60_jtab2

	ifne	P60_ec
P60_contecommands
	move.b	P60_Info(a5),d0
	and	#$f0,d0
	lsr	#3,d0
	move	P60_etab2(pc,d0),d0
	jmp	P60_etab2(pc,d0)

P60_etab2
	dc	P60_contfxdone-P60_etab2

	ifne	P60_fsu
	dc	P60_fineup2-P60_etab2
	else
	dc	P60_contfxdone-P60_etab2
	endc

	ifne	P60_fsd
	dc	P60_finedwn2-P60_etab2
	else
	dc	P60_contfxdone-P60_etab2
	endc

	dc	P60_contfxdone-P60_etab2
	dc	P60_contfxdone-P60_etab2

	dc	P60_contfxdone-P60_etab2
	dc	P60_contfxdone-P60_etab2

	dc	P60_contfxdone-P60_etab2
	dc	P60_contfxdone-P60_etab2

	ifne	P60_rt
	dc	P60_retrig-P60_etab2
	else
	dc	P60_contfxdone-P60_etab2
	endc

	ifne	P60_fvu
	dc	P60_finevup2-P60_etab2
	else
	dc	P60_contfxdone-P60_etab2
	endc

	ifne	P60_fvd
	dc	P60_finevdwn2-P60_etab2
	else
	dc	P60_contfxdone-P60_etab2
	endc

	ifne	P60_nc
	dc	P60_notecut-P60_etab2
	else
	dc	P60_contfxdone-P60_etab2
	endc

	ifne	P60_nd
	dc	P60_notedelay-P60_etab2
	else
	dc	P60_contfxdone-P60_etab2
	endc

	dc	P60_contfxdone-P60_etab2
	dc	P60_contfxdone-P60_etab2
	endc

	ifne	P60_fsu
P60_fineup2
	tst	(a3)
	bne	P60_contfxdone
	moveq	#$f,d0
	and.b	P60_Info(a5),d0
	sub	d0,P60_Period(a5)
	moveq	#113,d0
	cmp	P60_Period(a5),d0
	ble.b	.jup
	move	d0,P60_Period(a5)
.jup	move	P60_Period(a5),6(a4)
	bra	P60_contfxdone
	endc

	ifne	P60_fsd
P60_finedwn2
	tst	(a3)
	bne	P60_contfxdone
	moveq	#$f,d0
	and.b	P60_Info(a5),d0
	add	d0,P60_Period(a5)
	cmp	#856,P60_Period(a5)
	ble.b	.jup
	move	#856,P60_Period(a5)
.jup	move	P60_Period(a5),6(a4)
	bra	P60_contfxdone
	endc

	ifne	P60_fvu
P60_finevup2
	tst	(a3)
	bne	P60_contfxdone
	moveq	#$f,d0
	and.b	P60_Info(a5),d0
	add	d0,P60_Volume(a5)
	moveq	#64,d0
	cmp	P60_Volume(a5),d0
	bge.b	.jup
	move	d0,P60_Volume(a5)
.jup	move	P60_Volume(a5),8(a4)
	bra	P60_contfxdone
	endc

	ifne	P60_fvd
P60_finevdwn2
	tst	(a3)
	bne	P60_contfxdone
	moveq	#$f,d0
	and.b	P60_Info(a5),d0
	sub	d0,P60_Volume(a5)
	bpl.b	.jup
	clr	P60_Volume(a5)
.jup	move	P60_Volume(a5),8(a4)
	bra	P60_contfxdone
	endc

	ifne	P60_nc
P60_notecut
	moveq	#$f,d0
	and.b	P60_Info(a5),d0
	cmp	(a3),d0
	bne	P60_contfxdone
	ifeq	fade
	clr	8(a4)
	else
	clr	P60_Shadow(a5)
	endc
	clr	P60_Volume(a5)
	bra	P60_contfxdone
	endc

	ifne	P60_nd
P60_notedelay
	moveq	#$f,d0
	and.b	P60_Info(a5),d0
	cmp	(a3),d0
	bne	P60_contfxdone

	moveq	#$7e,d0
	and.b	(a5),d0
	beq	P60_contfxdone
	move	P60_DMABit(a5),d0
	move	d0,$96(a6)
	or	d0,P60_dma-P60_cn(a3)
	move.l	P60_Sample(a5),a1
	move.l	(a1)+,(a4)+
	move	(a1),(a4)+
	move	P60_Period(a5),(a4)
	subq.l	#6,a4
	ifeq	system
	lea	P60_dmason(pc),a1
	move.l	P60_vektori(pc),a0
	move.l	a1,(a0)
	endc

	ifeq	CIA
	move.b	#$19,$bfde00
	else
	ifeq	system
	move.b	#$4a,$bfd400
	move.b	#1,$bfd500
	else
	move	#1,P60_server-P60_cn(a3)
	move.l	P60_craddr+4(pc),a1
	move.b	#$4a,(a1)
	move.b	#1,$100(a1)
	endc
	endc

	bra	P60_contfxdone
	endc

	ifne	P60_rt
P60_retrig
	subq	#1,P60_RetrigCount(a5)
	bne	P60_contfxdone
	move	P60_DMABit(a5),d0
	move	d0,$96(a6)
	or	d0,P60_dma-P60_cn(a3)
	move.l	P60_Sample(a5),a1
	move.l	(a1)+,(a4)
	move	(a1),4(a4)

	ifeq	system
	lea	P60_dmason(pc),a1
	move.l	P60_vektori(pc),a0
	move.l	a1,(a0)
	endc

	ifeq	CIA
	move.b	#$19,$bfde00
	else
	ifeq	system
	move.b	#$4a,$bfd400
	move.b	#1,$bfd500
	else
	move	#1,P60_server-P60_cn(a3)
	move.l	P60_craddr+4(pc),a1
	move.b	#$4a,(a1)
	move.b	#1,$100(a1)
	endc
	endc

	moveq	#$f,d0
	and.b	P60_Info(a5),d0
	move	d0,P60_RetrigCount(a5)
	bra	P60_contfxdone
	endc

	ifne	P60_arp
P60_arplist
	dc.b 0,1,2,0,1,2,0,1,2,0,1,2,0,1,2,0,1,2,0,1,2,0,1,2,0,1,2,0,1,2,0,1

P60_arpeggio
	move	(a3),d0
	move.b	P60_arplist(pc,d0),d0
	beq.b	.arp0
	subq.b	#1,d0
	beq.b	P60_arp1
	moveq	#$f,d0
	and.b	P60_Info(a5),d0
	bra.b	P60_arp3

.arp0	move	P60_Note(a5),d0
	move	P60_periods(pc,d0),6(a4)
	bra	P60_contfxdone
P60_arp1
	move.b	P60_Info(a5),d0
	lsr	#4,d0
P60_arp3
	add	d0,d0
	add	P60_Note(a5),d0
	move	P60_periods(pc,d0),6(a4)
	bra	P60_contfxdone
	endc

P60_periods
	ifne	P60_ft
	incbin	periods
	else
	incbin	periods.nft
	endc

	ifne	P60_vs
P60_volslide
	move.b	P60_Info(a5),d0
	sub.b	d0,P60_Volume+1(a5)
	bpl.b	.test
	clr	P60_Volume(a5)
	ifeq	fade
	clr	8(a4)
	else
	clr	P60_Shadow(a5)
	endc
	bra	P60_contfxdone
.test	moveq	#64,d0
	cmp	P60_Volume(a5),d0
	bge.b	.ncs
	move	d0,P60_Volume(a5)
	ifeq	fade
	move	d0,8(a4)
	else
	move	d0,P60_Shadow(a5)
	endc
	bra.b	P60_contfxdone
.ncs	
	ifeq	fade
	move	P60_Volume(a5),8(a4)
	else
	move	P60_Volume(a5),P60_Shadow(a5)
	endc
	bra.b	P60_contfxdone
	endc

	ifne	P60_tpvs
P60_tpochvslide
	move.b	P60_Info(a5),d0
	sub.b	d0,P60_Volume+1(a5)
	bpl.b	.test
	clr	P60_Volume(a5)
	ifeq	fade
	clr	8(a4)
	else
	clr	P60_Shadow(a5)
	endc
	bra.b	P60_toneport
.test	moveq	#64,d0
	cmp	P60_Volume(a5),d0
	bge.b	.ncs
	move	d0,P60_Volume(a5)
.ncs
	ifeq	fade
	move	P60_Volume(a5),8(a4)
	else
	move	P60_Volume(a5),P60_Shadow(a5)
	endc
	endc

	ifne	P60_tp
P60_toneport
	move	P60_ToPeriod(a5),d0
	beq.b	P60_contfxdone
	move	P60_TPSpeed(a5),d1
	cmp	P60_Period(a5),d0
	blt.b	.topoup

	add	d1,P60_Period(a5)
	cmp	P60_Period(a5),d0
	bgt.b	P60_toposetper
	move	d0,P60_Period(a5)
	clr	P60_ToPeriod(a5)
	move	d0,6(a4)
	bra.b	P60_contfxdone

.topoup
	sub	d1,P60_Period(a5)
	cmp	P60_Period(a5),d0
	blt.b	P60_toposetper
	move	d0,P60_Period(a5)
	clr	P60_ToPeriod(a5)
P60_toposetper
	move	P60_Period(a5),6(a4)
	else
	nop
	endc

P60_contfxdone
	ifne	P60_il
	bsr	P60_funk2
	endc

	add.l	d6,a5
	add.l	d7,a4
	dbf	d5,P60_lopas

	cmp	P60_speed2(pc),d4
	beq.b	P60_preplay
	rts

	ifne	P60_pu
P60_portup
	moveq	#0,D0
	move.b	P60_Info(a5),d0
	sub	d0,P60_Period(a5)
	moveq	#113,d0
	cmp	P60_Period(a5),d0
	ble.b	.skip
	move	d0,P60_Period(a5)
	move	d0,6(a4)
	bra.b	P60_contfxdone
.skip
	move	P60_Period(a5),6(a4)
	bra.b	P60_contfxdone
	endc

	ifne	P60_pd
P60_portdwn
	moveq	#0,d0
	move.b	P60_Info(a5),d0
	add	d0,P60_Period(a5)
	cmp	#856,P60_Period(a5)
	ble.b	.skip
	move	#856,d0
	move	d0,P60_Period(a5)
	move	d0,6(a4)
	bra.b	P60_contfxdone
.skip
	move	P60_Period(a5),6(a4)
	bra.b	P60_contfxdone
	endc

P60_preplay
	ifne	P60_pde
	tst	P60_pdelay-P60_cn(a3)
	beq.b	.djdj
	rts
.djdj
	endc

	lea	P60_temp0(pc),a5
	lea	P60_Samples-16(pc),a0

	moveq	#channels-1,d5
P60_loaps
	ifne	P60_pl
	lea	P60_TData(a5),a1
	move	2(a5),(a1)+
	move.l	P60_ChaPos(a5),(a1)+
	move.l	P60_TempPos(a5),(a1)+
	move	P60_TempLen(a5),(a1)
	endc

	tst.b	P60_Pack(a5)
	beq.b	P60_takeone
	bmi.b	.keepsame

	subq.b	#1,P60_Pack(a5)
	clr	P60_OnOff(a5)
	add.l	d6,a5
	dbf	d5,P60_loaps
	rts

.keepsame
	addq.b	#1,P60_Pack(a5)
	bra.b	P60_dko

P60_takeone
	tst.b	P60_TempLen+1(a5)
	beq.b	P60_takenorm

	subq.b	#1,P60_TempLen+1(a5)
	move.l	P60_TempPos(a5),a2

P60_jedi
	move.b	(a2)+,(a5)
	bpl.b	P60_normal
	not.b	(a5)+
	move.b	(a2)+,(a5)+
	ifeq	opt020
	move.b	(a2)+,(a5)+
	move.b	(a2)+,(a5)+
	else
	move	(a2)+,(a5)+
	endc

	subq.l	#4,a5
	move.l	a2,P60_TempPos(a5)
	bra.b	P60_dko
	
P60_normal
	ifeq	opt020
	move.b	(a2)+,1(a5)
	move.b	(a2)+,2(a5)
	else
	move	(a2)+,1(a5)
	endc

	move.l	a2,P60_TempPos(a5)
	bra.b	P60_dko

P60_takenorm
	move.l	P60_ChaPos(a5),a2
	move.b	(a2)+,(a5)
	bmi.b	P60_packed
	ifeq	opt020
	move.b	(a2)+,1(a5)
	move.b	(a2)+,2(a5)
	else
	move	(a2)+,1(a5)
	endc
	move.l	a2,P60_ChaPos(a5)
	bra.b	P60_dko

P60_kuiskus
	move.b	(a2)+,P60_TempLen+1(a5)
	moveq	#0,d0
	ifeq	opt020
	move.b	(a2)+,d0
	lsl	#8,d0
	move.b	(a2)+,d0
	else
	move	(a2)+,d0
	endc

	move.l	a2,P60_ChaPos(a5)
	sub.l	d0,a2
	bra.b	P60_jedi

P60_packed
	cmp.b	#$80,(a5)
	beq.b	P60_kuiskus
	not.b	(a5)+
	move.b	(a2)+,(a5)+
	ifeq	opt020
	move.b	(a2)+,(a5)+
	move.b	(a2)+,(a5)+
	else
	move	(a2)+,(a5)+
	endc
	subq.l	#4,a5
	move.l	a2,P60_ChaPos(a5)

P60_dko	st	P60_OnOff(a5)
	move	(a5),d0
	and	#$1f0,d0
	beq.b	.koto
	lea	(a0,d0),a1
	move.l	a1,P60_Sample(a5)
	ifne	P60_ft
	move.l	P60_SampleVolume(a1),P60_Volume(a5)
	else
	move	P60_SampleVolume(a1),P60_Volume(a5)
	endc
	ifne	P60_il
	move.l	P60_RepeatOffset(a1),P60_Wave(a5)
	endc
	ifne	P60_sof
	clr	P60_Offset(a5)
	endc

.koto	add.l	d6,a5
	dbf	d5,P60_loaps
	rts

P60_playtime
	clr	(a3)
	ifne	P60_pde
	tst	P60_pdelay-P60_cn(a3)
	beq.b	.djdj
	subq	#1,P60_pdelay-P60_cn(a3)
	bra	P60_delay
.djdj
	endc

	tst	P60_speedis1-P60_cn(a3)
	beq.b	.mo
	bsr	P60_preplay

.mo	lea	P60_temp0(pc),a5
	lea	$a0(a6),a4

	ifne	system
	moveq	#1,d4
	move	d4,P60_server-P60_cn(a3)
	move.l	P60_craddr+4(pc),a1
	move.b	#$4a,(a1)
	move.b	d4,$100(a1)
	else
	lea	P60_dmason(pc),a1
	move.l	P60_vektori(pc),a2
	move.l	a1,(a2)

	ifeq	CIA
	move.b	#$19,$bfde00
	else
	move.b	#$4a,$bfd400
	move.b	#1,$bfd500
	endc
	endc

	lea	P60_periods(pc),a2

	moveq	#0,d4
	moveq	#channels-1,d5
P60_los	tst	P60_OnOff(a5)
	beq.b	P60_nocha

	moveq	#$f,d0
	and	(a5),d0
	lea	P60_jtab(pc),a1
	add	d0,d0
	add.l	d0,a1
	add	(a1),a1
	jmp	(a1)

P60_fxdone
	moveq	#$7e,d0
	and.b	(a5),d0
	beq.b	P60_nocha
	ifne	P60_vib
	clr.b	P60_VibPos(a5)
	endc
	ifne	P60_tre
	clr.b	P60_TrePos(a5)
	endc

 	ifne	P60_ft
	add	P60_Fine(a5),d0
	endc
	move	d0,P60_Note(a5)
	move	(a2,d0),P60_Period(a5)

P60_zample
	ifne	P60_sof
	tst	P60_Offset(a5)
	bne	P60_pek
	endc

	or	P60_DMABit(a5),d4
	move	d4,$96(a6)
	move.l	P60_Sample(a5),a1
	move.l	(a1)+,(a4)
	move	(a1),4(a4)

P60_nocha
	ifeq	fade
	move.l	P60_Period(a5),6(a4)
	else
	move	P60_Period(a5),6(a4)
	move	P60_Volume(a5),P60_Shadow(a5)
	endc

P60_skip
	ifne	P60_il
	bsr	P60_funk2
	endc

	add.l	d6,a5
	add.l	d7,a4
	dbf	d5,P60_los

	move.b	d4,P60_dma+1-P60_cn(a3)

	ifne	P60_pl
	tst.b	P60_plflag+1-P60_cn(a3)
	beq.b	P60_ohittaa

	lea	P60_temp0(pc),a1
	lea	P60_looppos(pc),a0
	moveq	#channels-1,d0
.talt	move.b	1(a0),3(a1)
	addq.l	#2,a0
	move.l	(a0)+,P60_ChaPos(a1)
	move.l	(a0)+,P60_TempPos(a1)
	move	(a0)+,P60_TempLen(a1)
	add.l	d6,a1
	dbf	d0,.talt

	move	P60_plrowpos(pc),P60_rowpos-P60_cn(a3)
	clr.b	P60_plflag+1-P60_cn(a3)
	rts
	endc

P60_ohittaa
	subq	#1,P60_rowpos-P60_cn(a3)
	bmi.b	P60_nextpattern
	rts

P60_nextpattern
	ifne	P60_pl
	clr	P60_plflag-P60_cn(a3)
	endc
	move.l	P60_patternbase(pc),a4
	moveq	#63,d0
	move	d0,P60_rowpos-P60_cn(a3)
	move.l	P60_spos(pc),a1
	move.b	(a1)+,d0
	bpl.b	P60_dk
	move.l	P60_possibase(pc),a1
	move.b	(a1)+,d0
P60_dk	move.l	a1,P60_spos-P60_cn(a3)
	lsl	#3,d0
	move.l	P60_positionbase(pc),a1
	add.l	d0,a1

	move	(a1)+,d0
	lea	(a4,d0.l),a2
	move.l	a2,P60_ChaPos+P60_temp0-P60_cn(a3)
	move	(a1)+,d0
	lea	(a4,d0.l),a2
	move.l	a2,P60_ChaPos+P60_temp1-P60_cn(a3)
	move	(a1)+,d0
	lea	(a4,d0.l),a2
	move.l	a2,P60_ChaPos+P60_temp2-P60_cn(a3)
	move	(a1),d0
	add.l	d0,a4
	move.l	a4,P60_ChaPos+P60_temp3-P60_cn(a3)
	rts

	ifne	P60_tp
P60_settoneport
	move.b	P60_Info(a5),d0
	beq.b	P60_toponochange
	move.b	d0,P60_TPSpeed+1(a5)
P60_toponochange
	moveq	#$7e,d0
	and.b	(a5),d0
	beq	P60_nocha
	add	P60_Fine(a5),d0
	move	d0,P60_Note(a5)
	move	(a2,d0),P60_ToPeriod(a5)
	bra	P60_nocha
	endc

	ifne	P60_sof
P60_sampleoffse
	moveq	#$7e,d0
	and.b	(a5),d0
	beq	P60_nocha
	ifne	P60_vib
	clr.b	P60_VibPos(a5)
	endc
	ifne	P60_tre
	clr.b	P60_TrePos(a5)
	endc

	ifne	P60_ft
	add	P60_Fine(a5),d0
	endc
	move	d0,P60_Note(a5)
	move	(a2,d0),P60_Period(a5)

	moveq	#0,d1
	move	#$ff00,d1
	and	2(a5),d1
	beq.b	P60_pek
	add	d1,P60_Offset(a5)
P60_pek	move	P60_Offset(a5),d1
	move	d1,P60_Offset(a5)
	or	P60_DMABit(a5),d4
	move	d4,$96(a6)
	move.l	P60_Sample(a5),a1
	move.l	(a1)+,d0
	add.l	d1,d0
	move.l	d0,(a4)
	lsr	#1,d1
	move	(a1),d0
	sub	d1,d0
	bpl.b	P60_offok
	move.l	-4(a1),(a4)
	moveq	#1,d0
P60_offok
	move	d0,4(a4)
	bra	P60_nocha
	endc

	ifne	P60_vl
P60_volum
	move.b	P60_Info(a5),P60_Volume+1(a5)
	bra	P60_fxdone
	endc

	ifne	P60_pj
P60_posjmp
	moveq	#0,d0
	move.b	P60_Info(a5),d0
	add.l	P60_possibase(pc),d0
	move.l	d0,P60_spos-P60_cn(a3)
	endc

	ifne	P60_pb
P60_pattbreak
	moveq	#64,d0
	move	d0,P60_rowpos-P60_cn(a3)
	move.l	P60_spos(pc),a1
	move.l	P60_patternbase(pc),a0
	move.b	(a1)+,d0
	bpl.b	P60_dk2
	move.l	P60_possibase(pc),a1
	move.b	(a1)+,d0
P60_dk2	move.l	a1,P60_spos-P60_cn(a3)
	move.l	P60_positionbase(pc),a1
	lsl	#3,d0
	add.l	d0,a1
	movem	(a1),d0-d3
	lea	(a0,d0.l),a1
	move	d1,d0
	move.l	a1,P60_ChaPos+P60_temp0-P60_cn(a3)
	lea	(a0,d0.l),a1
	move.l	a1,P60_ChaPos+P60_temp1-P60_cn(a3)
	move	d2,d0
	lea	(a0,d0.l),a1
	move.l	a1,P60_ChaPos+P60_temp2-P60_cn(a3)
	move	d3,d0
	add.l	d0,a0
	move.l	a0,P60_ChaPos+P60_temp3-P60_cn(a3)
	bra	P60_fxdone
	endc

	ifne	P60_vib
P60_vibrato
	move.b	P60_Info(a5),d0
	beq	P60_fxdone
	move.b	d0,d1
	move.b	P60_VibCmd(a5),d2
	and.b	#$f,d0
	beq.b	P60_vibskip
	and.b	#$f0,d2
	or.b	d0,d2
P60_vibskip
	and.b	#$f0,d1
	beq.b	P60_vibskip2
	and.b	#$f,d2
	or.b	d1,d2
P60_vibskip2
	move.b	d2,P60_VibCmd(a5)
	bra	P60_fxdone
	endc

	ifne	P60_tre
P60_settremo
	move.b	P60_Info(a5),d0
	beq	P60_fxdone
	move.b	d0,d1
	move.b	P60_TreCmd(a5),d2
	moveq	#$f,d3
	and.b	d3,d0
	beq.b	P60_treskip
	and.b	#$f0,d2
	or.b	d0,d2
P60_treskip
	and.b	#$f0,d1
	beq.b	P60_treskip2
	and.b	d3,d2
	or.b	d1,d2
P60_treskip2
	move.b	d2,P60_TreCmd(a5)
	bra	P60_fxdone
	endc

	ifne	P60_ec
P60_ecommands
	move.b	P60_Info(a5),d0
	and.b	#$f0,d0
	lsr	#3,d0
	move	P60_etab(pc,d0),d0
	jmp	P60_etab(pc,d0)

P60_etab
	ifne	P60_fi
	dc	P60_filter-P60_etab
	else
	dc	P60_fxdone-P60_etab
	endc

	ifne	P60_fsu
	dc	P60_fineup-P60_etab
	else
	dc	P60_fxdone-P60_etab
	endc

	ifne	P60_fsd
	dc	P60_finedwn-P60_etab
	else
	dc	P60_fxdone-P60_etab
	endc

	dc	P60_fxdone-P60_etab
	dc	P60_fxdone-P60_etab

	ifne	P60_sft
	dc	P60_setfinetune-P60_etab
	else
	dc	P60_fxdone-P60_etab
	endc

	ifne	P60_pl
	dc	P60_patternloop-P60_etab
	else
	dc	P60_fxdone-P60_etab
	endc

	dc	P60_fxdone-P60_etab

	ifne	P60_timing
	dc	P60_sete8-P60_etab
	else
	dc	P60_fxdone-P60_etab
	endc

	ifne	P60_rt
	dc	P60_setretrig-P60_etab
	else
	dc	P60_fxdone-P60_etab
	endc

	ifne	P60_fvu
	dc	P60_finevup-P60_etab
	else
	dc	P60_fxdone-P60_etab
	endc

	ifne	P60_fvd
	dc	P60_finevdwn-P60_etab
	else
	dc	P60_fxdone-P60_etab
	endc

	dc	P60_fxdone-P60_etab

	ifne	P60_nd
	dc	P60_ndelay-P60_etab
	else
	dc	P60_fxdone-P60_etab
	endc

	ifne	P60_pde
	dc	P60_pattdelay-P60_etab
	else
	dc	P60_fxdone-P60_etab
	endc

	ifne	P60_il
	dc	P60_funk-P60_etab
	else
	dc	P60_fxdone-P60_etab
	endc
	endc

	ifne	P60_fi
P60_filter
	move.b	P60_Info(a5),d0
	and.b	#$fd,$bfe001
	or.b	d0,$bfe001
	bra	P60_fxdone
	endc

	ifne	P60_fsu
P60_fineup
	P60_getnote

	moveq	#$f,d0
	and.b	P60_Info(a5),d0
	sub	d0,P60_Period(a5)
	moveq	#113,d0
	cmp	P60_Period(a5),d0
	ble.b	.jup
	move	d0,P60_Period(a5)
.jup	moveq	#$7e,d0
	and.b	(a5),d0
	bne	P60_zample
	bra	P60_nocha
	endc

	ifne	P60_fsd
P60_finedwn
	P60_getnote

	moveq	#$f,d0
	and.b	P60_Info(a5),d0
	add	d0,P60_Period(a5)
	cmp	#856,P60_Period(a5)
	ble.b	.jup
	move	#856,P60_Period(a5)
.jup	moveq	#$7e,d0
	and.b	(a5),d0
	bne	P60_zample
	bra	P60_nocha
	endc

	ifne	P60_sft
P60_setfinetune
	moveq	#$f,d0
	and.b	P60_Info(a5),d0
	ifeq	opt020
	add	d0,d0
	move	P60_mulutab(pc,d0),P60_Fine(a5)
	else
	move	P60_mulutab(pc,d0*2),P60_Fine(a5)
	endc
	bra	P60_fxdone

P60_mulutab
	dc	0,74,148,222,296,370,444,518,592,666,740,814,888,962,1036,1110
	endc

	ifne	P60_pl
P60_patternloop
	moveq	#$f,d0
	and.b	P60_Info(a5),d0
	beq.b	P60_setloop

	tst.b	P60_plflag-P60_cn(a3)
	bne.b	P60_noset

	move	d0,P60_plcount-P60_cn(a3)
	st.b	P60_plflag-P60_cn(a3)
P60_noset
	tst	P60_plcount-P60_cn(a3)
	bne.b	P60_looppaa
	clr.b	P60_plflag-P60_cn(a3)
	bra	P60_fxdone
	
P60_looppaa
	st.b	P60_plflag+1-P60_cn(a3)
	subq	#1,P60_plcount-P60_cn(a3)
	bra	P60_fxdone

P60_setloop
	tst.b	P60_plflag-P60_cn(a3)
	bne	P60_fxdone
	move	P60_rowpos(pc),P60_plrowpos-P60_cn(a3)
	lea	P60_temp0+P60_TData(pc),a1
	lea	P60_looppos(pc),a0
	moveq	#channels-1,d0
.talt	move.l	(a1)+,(a0)+
	move.l	(a1)+,(a0)+
	move.l	(a1),(a0)+
	subq.l	#8,a1
	add.l	d6,a1
	dbf	d0,.talt
	bra	P60_fxdone
	endc

	ifne	P60_fvu
P60_finevup
	moveq	#$f,d0
	and.b	P60_Info(a5),d0
	add	d0,P60_Volume(a5)
	moveq	#64,d0
	cmp	P60_Volume(a5),d0
	bge	P60_fxdone
	move	d0,P60_Volume(a5)
	bra	P60_fxdone
	endc

	ifne	P60_fvd
P60_finevdwn
	moveq	#$f,d0
	and.b	P60_Info(a5),d0
	sub	d0,P60_Volume(a5)
	bpl	P60_fxdone
	clr	P60_Volume(a5)
	bra	P60_fxdone
	endc

	ifne	P60_timing
P60_sete8
	moveq	#$f,d0
	and.b	P60_Info(a5),d0
	move	d0,P60_E8-P60_cn(a3)
	bra	P60_fxdone
	endc

	ifne	P60_rt
P60_setretrig
	moveq	#$f,d0
	and.b	P60_Info(a5),d0
	move	d0,P60_RetrigCount(a5)
	bra	P60_fxdone
	endc

	ifne	P60_nd
P60_ndelay
	moveq	#$7e,d0
	and.b	(a5),d0
	beq	P60_skip
	ifne	P60_vib
	clr.b	P60_VibPos(a5)
	endc
	ifne	P60_tre
	clr.b	P60_TrePos(a5)
	endc
	ifne	P60_ft
	add	P60_Fine(a5),d0
	endc
	move	d0,P60_Note(a5)
	move	(a2,d0),P60_Period(a5)
	ifeq	fade
	move	P60_Volume(a5),8(a4)
	else
	move	P60_Volume(a5),P60_Shadow(a5)
	endc
	bra	P60_skip
	endc

	ifne	P60_pde
P60_pattdelay
	moveq	#$f,d0
	and.b	P60_Info(a5),d0
	move	d0,P60_pdelay-P60_cn(a3)
	bra	P60_fxdone
	endc

	ifne	P60_sd
P60_cspeed
	move.b	P60_Info(a5),d0

	ifne	CIA
	tst	P60_Tempo-P60_cn(a3)
	beq.b	P60_VBlank
	cmp.b	#32,d0
	bhs.b	P60_STempo
	endc

P60_VBlank
	cmp.b	#1,d0
	beq.b	P60_jkd

	move.b	d0,P60_speed+1-P60_cn(a3)
	subq.b	#1,d0
	move.b	d0,P60_speed2+1-P60_cn(a3)
	clr	P60_speedis1-P60_cn(a3)
	bra	P60_fxdone

P60_jkd	move.b	d0,P60_speed+1-P60_cn(a3)
	move.b	d0,P60_speed2+1-P60_cn(a3)
	st	P60_speedis1-P60_cn(a3)
	bra	P60_fxdone


	ifne	CIA
P60_STempo
	move.l	P60_timer(pc),d1
	divu	d0,d1
	move	d1,P60_thi2-P60_cn(a3)
	sub	#$1c8*2,d1
	move	d1,P60_thi-P60_cn(a3)
	bra	P60_fxdone
	endc
	endc

	ifne	P60_vbvs
P60_vibochvslide
	move.b	P60_Info(a5),d0
	sub.b	d0,P60_Volume+1(a5)
	bpl.b	P60_test62
	clr	P60_Volume(a5)
	ifeq	fade
	clr	8(a4)
	else
	clr	P60_Shadow(a5)
	endc
	bra.b	P60_vib2
P60_test62
	moveq	#64,d0
	cmp	P60_Volume(a5),d0
	bge.b	.ncs2
	move	d0,P60_Volume(a5)
.ncs2
	ifeq	fade
	move	P60_Volume(a5),8(a4)
	else
	move	P60_Volume(a5),P60_Shadow(a5)
	endc
	endc

	ifne	P60_vib
P60_vib2
	move	#$f00,d0
	move	P60_VibCmd(a5),d1
	and	d1,d0
	lsr	#2,d0
	
	lsr	#1,d1
	and	#$3e,d1
	add	d1,d0

	move	P60_Period(a5),d1
	tst.b	P60_VibPos(a5)
	bmi.b	.vibneg
	add	P60_vibtab(pc,d0),d1
	bra.b	P60_vib4

.vibneg	sub	P60_vibtab(pc,d0),d1

P60_vib4
	move	d1,6(a4)
	move.b	P60_VibCmd(a5),d0
	lsr.b	#2,d0
	and	#$3c,d0
	add.b	d0,P60_VibPos(a5)
	bra	P60_contfxdone
	endc

	ifne	P60_tre
P60_tremo
	move	#$f00,d0
	move	P60_TreCmd(a5),d1
	and	d1,d0
	lsr	#2,d0
	
	lsr	#1,d1
	and	#$3e,d1
	add	d1,d0

	move	P60_Volume(a5),d1
	tst.b	P60_TrePos(a5)
	bmi.b	.treneg
	add	P60_vibtab(pc,d0),d1
	cmp	#64,d1
	ble.b	P60_tre4
	moveq	#64,d1
	bra.b	P60_tre4

.treneg	sub	P60_vibtab(pc,d0),d1
	bpl.b	P60_tre4
	moveq	#0,d1
P60_tre4
	ifeq	fade
	move	d1,8(a4)
	else
	move	d1,P60_Shadow(a5)
	endc

	move.b	P60_TreCmd(a5),d0
	lsr.b	#2,d0
	and	#$3c,d0
	add.b	d0,P60_TrePos(a5)
	bra	P60_contfxdone
	endc

	ifne	P60_vib!P60_tre
P60_vibtab	incbin	vibtab
	endc

	ifne	P60_il
P60_funk
	moveq	#$f,d0
	and.b	P60_Info(a5),d0
	move.b	d0,P60_Funkspd(a5)
	bra	P60_fxdone

P60_funk2
	moveq	#0,d0
	move.b	P60_Funkspd(a5),d0
	beq.b	P60_funkend
	move.b	P60_FunkTable(pc,d0),d0
	add.b	d0,P60_Funkoff(a5)
	bpl.b	P60_funkend
	clr.b	P60_Funkoff(a5)

	move.l	P60_Sample(a5),a1
	move.l	P60_RepeatOffset(a1),d1
	move	P60_RepeatLength(a1),d0
	add.l	d0,d0
	add.l	d1,d0
	move.l	P60_Wave(a5),a0
	addq.l	#1,a0
	cmp.l	d0,a0
	blo.b	P60_funkok
	move.l	d1,a0
P60_funkok
	move.l	a0,P60_Wave(a5)
	not.b	(a0)
P60_funkend
	rts

P60_FunkTable dc.b 0,5,6,7,8,10,11,13,16,19,22,26,32,43,64,128
	endc

P60_jtab
	dc	P60_fxdone-*
	dc	P60_fxdone-*
	dc	P60_fxdone-*

	ifne	P60_tp
	dc	P60_settoneport-*
	else
	dc	P60_fxdone-*
	endc

	ifne	P60_vib
	dc	P60_vibrato-*
	else
	dc	P60_fxdone-*
	endc

	ifne	P60_tpvs
	dc	P60_toponochange-*
	else
	dc	P60_fxdone-*
	endc

	dc	P60_fxdone-*

	ifne	P60_tre
	dc	P60_settremo-*
	else
	dc	P60_fxdone-*
	endc

	dc	P60_fxdone-*

	ifne	P60_sof
	dc	P60_sampleoffse-*
	else
	dc	P60_fxdone-*
	endc
	dc	P60_fxdone-*

	ifne	P60_pj
	dc	P60_posjmp-*
	else
	dc	P60_fxdone-*
	endc

	ifne	P60_vl
	dc	P60_volum-*
	else
	dc	P60_fxdone-*
	endc

	ifne	P60_pb
	dc	P60_pattbreak-*
	else
	dc	P60_fxdone-*
	endc

	ifne	P60_ec
	dc	P60_ecommands-*
	else
	dc	P60_fxdone-*
	endc
	
	ifne	P60_sd
	dc	P60_cspeed-*
	else
	dc	P60_fxdone-*
	endc

P60_dmason
	ifeq	system
	tst.b	$bfdd00
	move.l	a0,-(sp)
	move.l	P60_vektori(pc),a0
	move.l	P60_intaddr(pc),(a0)
	move.l	(sp)+,a0
	move	P60_dma(pc),$dff096
	move	#$2000,$dff09c
	move.b	#$19,$bfde00
	rte

	else
	move	P60_dma(pc),$96(a6)
	addq	#1,P60_server-P60_cn(a3)
	move.l	P60_craddr(pc),a0
	move.b	#$19,(a0)
	bra	P60_ohi
	endc


P60_setrepeat
	ifeq	system
	tst.b	$bfdd00
	movem.l	a0/a1,-(sp)
	lea	$dff0a0,a1
	else
	lea	$a0(a6),a1
	endc

	move.l	P60_Sample+P60_temp0(pc),a0
	addq.l	#6,a0
	move.l	(a0)+,(a1)+
	move	(a0),(a1)

	ifgt	channels-1
	move.l	P60_Sample+P60_temp1(pc),a0
	addq.l	#6,a0
	move.l	(a0)+,12(a1)
	move	(a0),16(a1)
	endc
	
	ifgt	channels-2
	move.l	P60_Sample+P60_temp2(pc),a0
	addq.l	#6,a0
	move.l	(a0)+,28(a1)
	move	(a0),32(a1)
	endc

	ifgt	channels-3
	move.l	P60_Sample+P60_temp3(pc),a0
	addq.l	#6,a0
	move.l	(a0)+,44(a1)
	move	(a0),48(a1)
	endc

	ifne	system
	clr	P60_server-P60_cn(a3)
	move.l	P60_craddr+4(pc),a0
	move.b	P60_tlo(pc),(a0)
	move.b	P60_thi(pc),$100(a0)
	bra	P60_ohi
	else

	move	#$2000,-8(a1)
	ifne	CIA
	move.l	P60_vektori(pc),a0
	move.l	P60_tintti(pc),(a0)
	move.b	P60_tlo(pc),$bfd400
	move.b	P60_thi(pc),$bfd500
	endc

	movem.l	(sp)+,a0/a1
	rte
	endc

P60_temp0
	dcb.b	Channel_Block_SIZE-2
	dc	1
P60_temp1
	dcb.b	Channel_Block_SIZE-2
	dc	2
P60_temp2
	dcb.b	Channel_Block_SIZE-2
	dc	4
P60_temp3
	dcb.b	Channel_Block_SIZE-2
	dc	8

P60_cn	dc	0
P60_dma	dc	$8200
P60_rowpos
	dc	0
P60_speed
	dc	0
P60_speed2
	dc	0
P60_speedis1
	dc	0
P60_spos
	dc.l	0
	ifeq	system
P60_vektori
	dc.l	0
	endc
P60_ofilter
	dc	0
	ifne	CIA
P60_tintti
	dc.l	0
P60_thi	dc.b	0
P60_tlo	dc.b	0
P60_thi2
	dc.b	0
P60_tlo2
	dc.b	0
P60_timer
	dc.l	0
	endc

	ifne	P60_pl
P60_plcount
	dc	0
P60_plflag
	dc	0
P60_plreset
	dc	0
P60_plrowpos
	dc	0
P60_looppos
	dcb.b	12*channels
	endc

	ifne	P60_pde
P60_pdelay
	dc	0
	endc
P60_Samples
	dcb.b	16*31
P60_positionbase
	dc.l	0
P60_possibase
	dc.l	0
P60_patternbase
	dc.l	0
P60_intaddr
	dc.l	0
P60_oldlev6
	dc.l	0
	ifne	system
P60_server
	dc	0
P60_miscbase	dc.l	0
P60_audioopen	dc.b	0
P60_sigbit	dc.b	-1
P60_ciares	dc.l	0
P60_craddr	dc.l	0,0,0

P60_dat		dc	$f00
P60_timerinterrupt
		dc	0,0,0,0,127
P60_timerdata	dc.l	0,0,0

P60_allocport	dc.l	0,0
		dc.b	4,0
		dc.l	0
		dc.b	0,0
		dc.l	0
P60_reqlist	dc.l	0,0,0
		dc.b	5,0
P60_allocreq	dc.l	0,0
		dc	127
		dc.l	0
P60_portti	dc.l	0
		dc	68
		dc.l	0,0,0
		dc	0
P60_reqdata	dc.l	0
		dc.l	1,0,0,0,0,0,0
		dc	0
P60_audiodev	dc.b	'audio.device',0

P60_cianame	dc.b	'ciax.resource',0
P60_timeropen	dc.b	0
P60_timerint	dc.b	'P60TimerInterrupt',0
	endc
P60_etu

******** END OF BINARY FILE **************

	;section	smp,data_c
samples	;ds.b	$32600		;uncomment if you have packed samples
				;and insert sample buffer length
