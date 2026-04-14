 * Level 1.2

		OUTPUT	mission:level1.2.dat
		include	mission:mission.i
		section	levelstruct,data

TOP:		move.l	#Level1.2,d0
		rts
		even

Level1.2:		dc.l	Level1_gfx	;pointer to backgound grafix
		dc.l	Screens
		dc.l	LevelName
		dc.l	MusicData
		dc.l	MusicSamples
		dc.l	12		;22		;StartScreen-1
		dc.w	12,2		;xsize,ysize
		dc.w	80,60		;xstart,ystart for hero
		dc.w	40000		;time

Screens:		dc.l	0,0,0,0,BonusScreen,0,0,0,0,0,0,0
		dc.l	Screen1,Screen2,Screen3,Screen4,Screen5,Screen6,Screen7,Screen8,Screen9,Screen10,Screen11,Screen12

LevelName:	dc.b	'Second Level',0
		dc.b	'$VER: Level 2 of BountyHunter 1.0 demo 29 sept 1996 © DeadZoft',0
		dcb.b	460,$ff
		even

******************** Bonus Bana ************************************
BonusScreen:	dc.l	.ScreenEnemies
		dc.l	.ScreenName
		dc.l	.ScreenColors
		dc.l	.ScreenMap
		dc.w	0

.ScreenEnemies	dc.l	.money1	;Nextenemy
		dc.l	Rope	;Pointer to gfx
		dc.l	Rope.mask	;Pointer to mask
		dc.l	0	;ptr to movetable
		dc.w	0	;tablecounter
		dc.w	0,0,0	;animation frames, speed
		dc.w	0,0	;animation
		dc.b	enemy_Type_FollowY,-4	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	12	;Hight in pixels
		dc.w	132,200-12	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits


.money1		dc.l	.money2	;Nextenemy
		dc.l	Money	;Pointer to gfx
		dc.l	Money.mask	;Pointer to mask
		dc.l	0	;ptr to movetable
		dc.w	0	;tablecounter
		dc.w	0,4,4	;animation frames, speed
		dc.w	1,0	;animation
		dc.b	enemy_Type_Coin,200	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	6	;Hight in pixels
		dc.w	160,200-14	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits

.money2		dc.l	.money3	;Nextenemy
		dc.l	Money	;Pointer to gfx
		dc.l	Money.mask	;Pointer to mask
		dc.l	0	;ptr to movetable
		dc.w	0	;tablecounter
		dc.w	0,4,4	;animation frames, speed
		dc.w	1,0	;animation
		dc.b	enemy_Type_Coin,200	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	6	;Hight in pixels
		dc.w	170,200-14	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits


.money3		dc.l	.money4	;Nextenemy
		dc.l	Money	;Pointer to gfx
		dc.l	Money.mask	;Pointer to mask
		dc.l	0	;ptr to movetable
		dc.w	0	;tablecounter
		dc.w	0,4,4	;animation frames, speed
		dc.w	1,0	;animation
		dc.b	enemy_Type_Coin,200	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	6	;Hight in pixels
		dc.w	180,200-14	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits


.money4		dc.l	.money5	;Nextenemy
		dc.l	Money	;Pointer to gfx
		dc.l	Money.mask	;Pointer to mask
		dc.l	0	;ptr to movetable
		dc.w	0	;tablecounter
		dc.w	0,4,4	;animation frames, speed
		dc.w	1,0	;animation
		dc.b	enemy_Type_Coin,200	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	6	;Hight in pixels
		dc.w	190,200-14	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits

.money5		dc.l	.byggub1	;Nextenemy
		dc.l	Money	;Pointer to gfx
		dc.l	Money.mask	;Pointer to mask
		dc.l	0	;ptr to movetable
		dc.w	0	;tablecounter
		dc.w	0,4,4	;animation frames, speed
		dc.w	1,0	;animation
		dc.b	enemy_Type_Coin,200	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	6	;Hight in pixels
		dc.w	200,200-14	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits

.byggub1		dc.l	.byggub2	;Nextenemy
		dc.l	ByggGubb1	;Pointer to gfx
		dc.l	ByggGubb1.mask	;Pointer to mask
		dc.l	.bygg1_move	;ptr to movetable
		dc.w	0	;tablecounter
		dc.w	0,2,8	;animation frames, speed
		dc.w	0,0	;animation
		dc.b	enemy_Type_Dummy,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	27	;Hight in pixels
		dc.w	128,37	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits
.bygg1_move	dc.w	EN_ANIM,0,2
		dc.w	EN_WAIT,8*8,0 ;antal frames * speed
		dc.w	EN_ANIM,2,2
		dc.w	EN_WAIT,2*8,0 ;antal frames * speed
		dc.w	EN_ANIM,4,2
		dc.w	EN_WAIT,8*8,0 ;antal frames * speed
		dc.w	EN_ANIM,6,2
		dc.w	EN_WAIT,2*8,0 ;antal frames * speed
		dc.w	EN_JUMP,0,0

.byggub2		dc.l	.byggub3	;Nextenemy
		dc.l	ByggGubb2	;Pointer to gfx
		dc.l	ByggGubb2.mask	;Pointer to mask
		dc.l	0	;ptr to movetable
		dc.w	0	;tablecounter
		dc.w	0,6,5	;animation frames, speed
		dc.w	0,0	;animation
		dc.b	enemy_Type_Dummy,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	3	;Width in words inkl blitword
		dc.w	33	;Hight in pixels
		dc.w	40,159	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits

.byggub3		dc.l	.byggub4	;Nextenemy
		dc.l	ByggGubb3	;Pointer to gfx
		dc.l	ByggGubb3.mask	;Pointer to mask
		dc.l	0	;ptr to movetable
		dc.w	0	;tablecounter
		dc.w	0,2,2	;animation frames, speed
		dc.w	0,0	;animation
		dc.b	enemy_Type_Dummy,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	3	;Width in words inkl blitword
		dc.w	23	;Hight in pixels
		dc.w	30,41	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits

.byggub4		dc.l	.byggub5	;Nextenemy
		dc.l	ByggGubb4	;Pointer to gfx
		dc.l	ByggGubb4.mask	;Pointer to mask
		dc.l	.bygg4_move	;ptr to movetable
		dc.w	0	;tablecounter
		dc.w	1,2,4	;animation frames, speed
		dc.w	0,0	;animation
		dc.b	enemy_Type_Dummy,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	3	;Width in words inkl blitword
		dc.w	22	;Hight in pixels
		dc.w	208,122	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits
.bygg4_move	dc.w	EN_ANIM,1,2
		dc.w	EN_WAIT,10*4,0 ;antal frames * speed
		dc.w	EN_ANIM,3,2
		dc.w	EN_WAIT,2*4,0 ;antal frames * speed
		dc.w	EN_ANIM,5,2
		dc.w	EN_WAIT,10*4,0 ;antal frames * speed
		dc.w	EN_ANIM,7,2
		dc.w	EN_WAIT,2*4,0 ;antal frames * speed
		dc.w	EN_JUMP,0,0

.byggub5		dc.l	.byggub6	;Nextenemy
		dc.l	ByggGubb5	;Pointer to gfx
		dc.l	ByggGubb5.mask	;Pointer to mask
		dc.l	.bygg5_move	;ptr to movetable
		dc.w	0	;tablecounter
		dc.w	0,4,6	;animation frames, speed
		dc.w	0,0	;animation
		dc.b	enemy_Type_Dummy,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	3	;Width in words inkl blitword
		dc.w	29	;Hight in pixels
		dc.w	272,115	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits
.bygg5_move	dc.w	EN_ANIM,0,4
		dc.w	EN_WAIT,20*6,0 ;antal frames * speed
		dc.w	EN_ANIM,4,1
		dc.w	EN_WAIT,1*6,0 ;antal frames * speed
		dc.w	EN_ANIM,5,2
		dc.w	EN_WAIT,10*6,0 ;antal frames * speed
		dc.w	EN_ANIM,7,1
		dc.w	EN_WAIT,1*6,0 ;antal frames * speed
		dc.w	EN_JUMP,0,0

.byggub6		dc.l	0	;Nextenemy
		dc.l	ByggGubb6	;Pointer to gfx
		dc.l	ByggGubb6.mask	;Pointer to mask
		dc.l	0	;ptr to movetable
		dc.w	0	;tablecounter
		dc.w	0,4,4	;animation frames, speed
		dc.w	0,0	;animation
		dc.b	enemy_Type_Dummy,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	29	;Hight in pixels
		dc.w	96,163	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits


.ScreenName	dc.b	'Bonus!',0
		even
.ScreenColors	
		dc.w	$0000,$0fff,$0bbb,$0555,$0f00,$05f0,$009f,$0fb0
		dc.w	$0000,$0fff,$099b,$0446,$008f,$0fac,$0f00,$0222
		;dc.w	$0000,$0fff,$0aac,$0446,$05f0,$0160,$0f00,$0222
.ScreenMap	incbin	mission:level1/map2.13
		even


******************** Screen 1 *******************************
Screen1:		dc.l	.ScreenEnemies
		dc.l	.ScreenName
		dc.l	.ScreenColors
		dc.l	.ScreenMap
		dc.w	0

.ScreenEnemies	dc.l	.enemy0a	;Nextenemy
		dc.l	Drip	;Pointer to gfx
		dc.l	Drip.mask	;Pointer to mask
		dc.l	.enemy_move0	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	0,9,2	;animation frames, speed
		dc.w	0,0	;animation
		dc.b	enemy_Type_Hurt,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	9	;Hight in pixels
		dc.w	168,43	;XPos,YPos
		dc.w	0,1	;XSpeed,YSpeed
		dc.w	0	;hits
.enemy_move0	dc.w	EN_MOVE,168,43
		dc.w	EN_ANIM,0,9
		dc.w	EN_WAIT,2*8,0 ;antal frames * speed
		dc.w	EN_ANIM,9,1
		dc.w	EN_SEEK,168,111
		dc.w	EN_ANIM,10,8
		dc.w	EN_WAIT,2*8,0
		dc.w	EN_JUMP,0,0

.enemy0a		dc.l	.enemy0b	;Nextenemy
		dc.l	Drip	;Pointer to gfx
		dc.l	Drip.mask	;Pointer to mask
		dc.l	.enemy_move0a	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	0,0,2	;animation frames, speed
		dc.w	0,0	;animation
		dc.b	enemy_Type_Hurt,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	9	;Hight in pixels
		dc.w	188,43	;XPos,YPos
		dc.w	0,1	;XSpeed,YSpeed
		dc.w	0	;hits
.enemy_move0a	dc.w	EN_WAIT,60,0
		dc.w	EN_MOVE,188,43
		dc.w	EN_ANIM,0,9
		dc.w	EN_WAIT,2*8,0 ;antal frames * speed
		dc.w	EN_ANIM,9,1
		dc.w	EN_SEEK,188,111
		dc.w	EN_ANIM,10,8
		dc.w	EN_WAIT,2*8,0
		dc.w	EN_JUMP,6,0

.enemy0b		dc.l	.enemy0c	;Nextenemy
		dc.l	Drip	;Pointer to gfx
		dc.l	Drip.mask	;Pointer to mask
		dc.l	.enemy_move0b	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	0,0,2	;animation frames, speed
		dc.w	0,0	;animation
		dc.b	enemy_Type_Hurt,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	9	;Hight in pixels
		dc.w	208,43	;XPos,YPos
		dc.w	0,1	;XSpeed,YSpeed
		dc.w	0	;hits
.enemy_move0b	dc.w	EN_WAIT,120,0
		dc.w	EN_MOVE,208,43
		dc.w	EN_ANIM,0,9
		dc.w	EN_WAIT,2*8,0 ;antal frames * speed
		dc.w	EN_ANIM,9,1
		dc.w	EN_SEEK,208,111
		dc.w	EN_ANIM,10,8
		dc.w	EN_WAIT,2*8,0
		dc.w	EN_JUMP,6,0

.enemy0c		dc.l	.enemy0d	;Nextenemy
		dc.l	Drip	;Pointer to gfx
		dc.l	Drip.mask	;Pointer to mask
		dc.l	.enemy_move0c	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	0,0,2	;animation frames, speed
		dc.w	0,0	;animation
		dc.b	enemy_Type_Hurt,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	9	;Hight in pixels
		dc.w	228,43	;XPos,YPos
		dc.w	0,1	;XSpeed,YSpeed
		dc.w	0	;hits
.enemy_move0c	dc.w	EN_WAIT,180,0
		dc.w	EN_MOVE,228,43
		dc.w	EN_ANIM,0,9
		dc.w	EN_WAIT,2*8,0 ;antal frames * speed
		dc.w	EN_ANIM,9,1
		dc.w	EN_SEEK,228,111
		dc.w	EN_ANIM,10,8
		dc.w	EN_WAIT,2*8,0
		dc.w	EN_JUMP,6,0

.enemy0d		dc.l	.enemy0e	;Nextenemy
		dc.l	Drip	;Pointer to gfx
		dc.l	Drip.mask	;Pointer to mask
		dc.l	.enemy_move0d	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	0,0,2	;animation frames, speed
		dc.w	0,0	;animation
		dc.b	enemy_Type_Hurt,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	9	;Hight in pixels
		dc.w	280,43	;XPos,YPos
		dc.w	0,1	;XSpeed,YSpeed
		dc.w	0	;hits
.enemy_move0d	dc.w	EN_WAIT,30,0
		dc.w	EN_MOVE,280,43
		dc.w	EN_ANIM,0,9
		dc.w	EN_WAIT,2*8,0 ;antal frames * speed
		dc.w	EN_ANIM,9,1
		dc.w	EN_SEEK,280,119
		dc.w	EN_ANIM,10,8
		dc.w	EN_WAIT,2*8,0
		dc.w	EN_JUMP,6,0

.enemy0e		dc.l	.enemy1a	;Nextenemy
		dc.l	Drip	;Pointer to gfx
		dc.l	Drip.mask	;Pointer to mask
		dc.l	.enemy_move0e	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	0,0,2	;animation frames, speed
		dc.w	0,0	;animation
		dc.b	enemy_Type_Hurt,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	9	;Hight in pixels
		dc.w	300,43	;XPos,YPos
		dc.w	0,1	;XSpeed,YSpeed
		dc.w	0	;hits
.enemy_move0e	dc.w	EN_WAIT,60,0
		dc.w	EN_MOVE,300,43
		dc.w	EN_ANIM,0,9
		dc.w	EN_WAIT,2*8,0 ;antal frames * speed
		dc.w	EN_ANIM,9,1
		dc.w	EN_SEEK,300,119
		dc.w	EN_ANIM,10,8
		dc.w	EN_WAIT,2*8,0
		dc.w	EN_JUMP,6,0

.enemy1a		dc.l	.enemy1b	;Nextenemy
		dc.l	Trollie	;Pointer to gfx
		dc.l	Trollie.mask	;Pointer to mask
		dc.l	.enemy_move1a	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	0,10,3	;animation frames, speed
		dc.w	0,0	;animation
		dc.b	enemy_Type_Hurt,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	64	;Hight in pixels
		dc.w	64,128	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits
.enemy_move1a	dc.w	EN_ANIM,0,10
		dc.w	EN_WAIT,3*10,0 ;antal frames * speed
		dc.w	EN_ANIM,11,8
		dc.w	EN_ANSPEED,2,0
		dc.w	EN_WAIT,6*(2*8),0 ;antal frames * speed
		dc.w	EN_ANIM,19,10
		dc.w	EN_ANSPEED,3,0
		dc.w	EN_WAIT,3*9,0
		dc.w	EN_JUMP,0,0

.enemy1b		dc.l	.enemy1c	;Nextenemy
		dc.l	Trollie	;Pointer to gfx
		dc.l	Trollie.mask	;Pointer to mask
		dc.l	.enemy_move1b	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	0,0,3	;animation frames, speed
		dc.w	0,0	;animation
		dc.b	enemy_Type_Hurt,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	64	;Hight in pixels
		dc.w	96,128	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits

.enemy_move1b	dc.w	EN_WAIT,60,0
		dc.w	EN_ANIM,0,10
		dc.w	EN_WAIT,3*10,0 ;antal frames * speed
		dc.w	EN_ANIM,11,8
		dc.w	EN_ANSPEED,2,0
		dc.w	EN_WAIT,6*(2*8),0 ;antal frames * speed
		dc.w	EN_ANIM,19,10
		dc.w	EN_ANSPEED,3,0
		dc.w	EN_WAIT,3*9,0
		dc.w	EN_JUMP,6,0

.enemy1c		dc.l	.enemy1d	;Nextenemy
		dc.l	Trollie	;Pointer to gfx
		dc.l	Trollie.mask	;Pointer to mask
		dc.l	.enemy_move1c	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	0,0,3	;animation frames, speed
		dc.w	0,0	;animation
		dc.b	enemy_Type_Hurt,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	64	;Hight in pixels
		dc.w	128,128	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits

.enemy_move1c	dc.w	EN_ANIM,0,10
		dc.w	EN_WAIT,3*10,0 ;antal frames * speed
		dc.w	EN_ANIM,11,8
		dc.w	EN_ANSPEED,2,0
		dc.w	EN_WAIT,6*(2*8),0 ;antal frames * speed
		dc.w	EN_ANIM,19,10
		dc.w	EN_ANSPEED,3,0
		dc.w	EN_WAIT,3*9,0
		dc.w	EN_JUMP,0,0

.enemy1d		dc.l	.enemy1e	;Nextenemy
		dc.l	Trollie	;Pointer to gfx
		dc.l	Trollie.mask	;Pointer to mask
		dc.l	.enemy_move1d	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	0,0,3	;animation frames, speed
		dc.w	0,0	;animation
		dc.b	enemy_Type_Hurt,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	64	;Hight in pixels
		dc.w	160,128	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits

.enemy_move1d	dc.w	EN_WAIT,60,0
		dc.w	EN_ANIM,0,10
		dc.w	EN_WAIT,3*10,0 ;antal frames * speed
		dc.w	EN_ANIM,11,8
		dc.w	EN_ANSPEED,2,0
		dc.w	EN_WAIT,6*(2*8),0 ;antal frames * speed
		dc.w	EN_ANIM,19,10
		dc.w	EN_ANSPEED,3,0
		dc.w	EN_WAIT,3*9,0
		dc.w	EN_JUMP,6,0

.enemy1e		dc.l	.enemy1f	;Nextenemy
		dc.l	Trollie	;Pointer to gfx
		dc.l	Trollie.mask	;Pointer to mask
		dc.l	.enemy_move1e	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	0,0,3	;animation frames, speed
		dc.w	0,0	;animation
		dc.b	enemy_Type_Hurt,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	64	;Hight in pixels
		dc.w	192,128	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits

.enemy_move1e	dc.w	EN_ANIM,0,10
		dc.w	EN_WAIT,3*10,0 ;antal frames * speed
		dc.w	EN_ANIM,11,8
		dc.w	EN_ANSPEED,2,0
		dc.w	EN_WAIT,6*(2*8),0 ;antal frames * speed
		dc.w	EN_ANIM,19,10
		dc.w	EN_ANSPEED,3,0
		dc.w	EN_WAIT,3*9,0
		dc.w	EN_JUMP,0,0

.enemy1f		dc.l	0	;Nextenemy
		dc.l	Trollie	;Pointer to gfx
		dc.l	Trollie.mask	;Pointer to mask
		dc.l	.enemy_move1f	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	0,0,3	;animation frames, speed
		dc.w	0,0	;animation
		dc.b	enemy_Type_Hurt,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	64	;Hight in pixels
		dc.w	224,128	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits

.enemy_move1f	dc.w	EN_WAIT,60,0
		dc.w	EN_ANIM,0,10
		dc.w	EN_WAIT,3*10,0 ;antal frames * speed
		dc.w	EN_ANIM,11,8
		dc.w	EN_ANSPEED,2,0
		dc.w	EN_WAIT,6*(2*8),0 ;antal frames * speed
		dc.w	EN_ANIM,19,10
		dc.w	EN_ANSPEED,3,0
		dc.w	EN_WAIT,3*9,0
		dc.w	EN_JUMP,6,0

.ScreenName	dc.b	'Starting...',0
		even
.ScreenColors	dc.w	$0000,$0fff,$0bbb,$0555,$0f00,$05f0,$009f,$0fb0
		dc.w	$0000,$0fff,$0aac,$0446,$05f0,$0160,$0f00,$0222
.ScreenMap	incbin	mission:level1/map2.1
		even

******************** Screen 2 *******************************
Screen2:		dc.l	.ScreenEnemies
		dc.l	.ScreenName
		dc.l	.ScreenColors
		dc.l	.ScreenMap
		dc.w	0

.ScreenEnemies	dc.l	.enemy1a	;Nextenemy
		dc.l	ElectroLeft	;Pointer to gfx
		dc.l	ElectroLeft.mask	;Pointer to mask
		dc.l	.enemy_move1	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	0,1,2	;animation frames, speed value
		dc.w	0,0	;animation speed, counter
		dc.b	enemy_Type_Hurt,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	3	;Width in words inkl blitword
		dc.w	7	;Hight in pixels
		dc.w	17,105	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits
.enemy_move1	dc.w	EN_ANIM,0,1
		dc.w	EN_WAIT,120,0
		dc.w	EN_WAIT,20,0
		dc.w	EN_ANIM,1,3
		dc.w	EN_WAIT,160,0
		dc.w	EN_ANIM,1,3
		dc.w	EN_WAIT,60,0
		dc.w	EN_ANIM,0,1
		dc.w	EN_WAIT,100,0
		dc.w	EN_ANIM,1,3
		dc.w	EN_JUMP,6,0

.enemy1a		dc.l	.enemy1b	;Nextenemy
		dc.l	SpInvader	;Pointer to gfx
		dc.l	SpInvader.mask	;Pointer to mask
		dc.l	.enemy_move1a	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	0,3,3	;animation frames, speed value
		dc.w	0,0	;animation speed, counter
		dc.b	enemy_Type_Enemy,40	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	3	;Width in words inkl blitword
		dc.w	19	;Hight in pixels
		dc.w	160,40	;XPos,YPos
		dc.w	1,1	;XSpeed,YSpeed
		dc.w	4	;hits
.enemy_move1a	dc.w	EN_SEEK,120,50
		dc.w	EN_SEEK,170,70
		dc.w	EN_SEEK,218,50
		dc.w	EN_JUMP,0,0

.enemy1b		dc.l	.enemy2	;Nextenemy
		dc.l	SpInvader	;Pointer to gfx
		dc.l	SpInvader.mask	;Pointer to mask
		dc.l	.enemy_move1b	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	0,3,3	;animation frames, speed value
		dc.w	0,0	;animation speed, counter
		dc.b	enemy_Type_Enemy,40	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	3	;Width in words inkl blitword
		dc.w	19	;Hight in pixels
		dc.w	180,40	;XPos,YPos
		dc.w	1,1	;XSpeed,YSpeed
		dc.w	4	;hits
.enemy_move1b	dc.w	EN_SEEK,170,50
		dc.w	EN_SEEK,218,70
		dc.w	EN_SEEK,120,50
		dc.w	EN_JUMP,0,0

.enemy2		dc.l	.enemy3a	;Nextenemy
		dc.l	Monitor	;Pointer to gfx
		dc.l	Monitor.mask	;Pointer to mask
		dc.l	0	;ptr to movetable
		dc.w	0	;tablecounter
		dc.w	0,2,4	;startframe,antal, speed
		dc.w	0,0	;animation
		dc.b	enemy_Type_Hurt,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	16	;Hight in pixels
		dc.w	296,43	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits

.enemy3a		dc.l	.enemy3b	;Nextenemy
		dc.l	Tintinvt	;Pointer to gfx
		dc.l	Tintinvt.mask	;Pointer to mask
		dc.l	.enemy_move3a	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	0,3,2	;animation frames, speed value
		dc.w	0,0	;animation speed, counter
		dc.b	enemy_Type_Hurt,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	15	;Hight in pixels
		dc.w	84,182	;XPos,YPos
		dc.w	1,2	;XSpeed,YSpeed
		dc.w	4	;hits
.enemy_move3a	dc.w	EN_WAIT,22,0
		dc.w	EN_SEEK,84,96
		dc.w	EN_MOVE,84,182
		dc.w	EN_JUMP,0,0

.enemy3b		dc.l	.enemy3c	;Nextenemy
		dc.l	Tintinvt	;Pointer to gfx
		dc.l	Tintinvt.mask	;Pointer to mask
		dc.l	.enemy_move3b	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	0,3,2	;animation frames, speed value
		dc.w	0,0	;animation speed, counter
		dc.b	enemy_Type_Hurt,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	15	;Hight in pixels
		dc.w	116,182	;XPos,YPos
		dc.w	1,2	;XSpeed,YSpeed
		dc.w	4	;hits
.enemy_move3b	dc.w	EN_WAIT,24,0
		dc.w	EN_SEEK,116,96
		dc.w	EN_MOVE,116,182
		dc.w	EN_JUMP,0,0

.enemy3c		dc.l	.enemy3d	;Nextenemy
		dc.l	Tintinvt	;Pointer to gfx
		dc.l	Tintinvt.mask	;Pointer to mask
		dc.l	.enemy_move3c	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	0,3,2	;animation frames, speed value
		dc.w	0,0	;animation speed, counter
		dc.b	enemy_Type_Hurt,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	15	;Hight in pixels
		dc.w	148,182	;XPos,YPos
		dc.w	1,2	;XSpeed,YSpeed
		dc.w	4	;hits
.enemy_move3c	dc.w	EN_WAIT,26,0
		dc.w	EN_SEEK,148,96
		dc.w	EN_MOVE,148,182
		dc.w	EN_JUMP,0,0

.enemy3d		dc.l	.enemy3e	;Nextenemy
		dc.l	Tintinvt	;Pointer to gfx
		dc.l	Tintinvt.mask	;Pointer to mask
		dc.l	.enemy_move3d	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	0,3,2	;animation frames, speed value
		dc.w	0,0	;animation speed, counter
		dc.b	enemy_Type_Hurt,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	15	;Hight in pixels
		dc.w	180,182	;XPos,YPos
		dc.w	1,2	;XSpeed,YSpeed
		dc.w	4	;hits
.enemy_move3d	dc.w	EN_WAIT,28,0
		dc.w	EN_SEEK,180,96
		dc.w	EN_MOVE,180,182
		dc.w	EN_JUMP,0,0

.enemy3e		dc.l	.enemy4	;Nextenemy
		dc.l	Tintinvt	;Pointer to gfx
		dc.l	Tintinvt.mask	;Pointer to mask
		dc.l	.enemy_move3e	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	0,3,2	;animation frames, speed value
		dc.w	0,0	;animation speed, counter
		dc.b	enemy_Type_Hurt,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	15	;Hight in pixels
		dc.w	212,182	;XPos,YPos
		dc.w	1,2	;XSpeed,YSpeed
		dc.w	4	;hits
.enemy_move3e	dc.w	EN_WAIT,30,0
		dc.w	EN_SEEK,212,96
		dc.w	EN_MOVE,212,182
		dc.w	EN_JUMP,0,0

.enemy4		dc.l	0	;Nextenemy
		dc.l	Money	;Pointer to gfx
		dc.l	Money.mask	;Pointer to mask
		dc.l	0	;ptr to movetable
		dc.w	0	;tablecounter
		dc.w	0,4,4	;animation frames, speed
		dc.w	1,0	;animation
		dc.b	enemy_Type_Coin,200	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	6	;Hight in pixels
		dc.w	48,44	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits

.ScreenName	dc.b	'Starting...',0
		even
.ScreenColors	dc.w	$0000,$0fff,$0bbb,$0555,$0f00,$05f0,$009f,$0fb0
		dc.w	$0000,$0fff,$0aac,$0446,$0ff0,$0f70,$0f00,$0222

.ScreenMap	incbin	mission:level1/map2.2
		even

******************** Screen 3 *******************************

Screen3:		dc.l	.ScreenEnemies
		dc.l	.ScreenName
		dc.l	.ScreenColors
		dc.l	.ScreenMap
		dc.w	0

.ScreenEnemies	dc.l	.enemy1b	;Nextenemy
		dc.l	Ship	;Pointer to gfx
		dc.l	Ship.mask	;Pointer to mask
		dc.l	.enemy_table1a	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	2,2,2	;animation
		dc.w	0,0	;animation speed, counter
		dc.b	enemy_Type_Enemy,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	48/16	;Width in words inkl blitword
		dc.w	13	;Hight in pixels
		dc.w	232,66	;XPos,YPos
		dc.w	2,1	;XSpeed,YSpeed
		dc.w	2	;hits

.enemy_table1a	dc.w	EN_SEEK,64,66
		dc.w	EN_ANIM,0,2
		dc.w	EN_SEEK,232,66
		dc.w	EN_ANIM,2,2
		dc.w	EN_JUMP,0,0

.enemy1b		dc.l	.enemy1c	;Nextenemy
		dc.l	Ship	;Pointer to gfx
		dc.l	Ship.mask	;Pointer to mask
		dc.l	.enemy_table1b	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	0,2,2	;animation
		dc.w	0,0	;animation speed, counter
		dc.b	enemy_Type_Enemy,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	48/16	;Width in words inkl blitword
		dc.w	13	;Hight in pixels
		dc.w	64,70	;XPos,YPos
		dc.w	1,1	;XSpeed,YSpeed
		dc.w	2	;hits

.enemy_table1b	dc.w	EN_SEEK,232,70
		dc.w	EN_ANIM,2,2
		dc.w	EN_SEEK,64,70
		dc.w	EN_ANIM,0,2
		dc.w	EN_JUMP,0,0

.enemy1c		dc.l	.enemy1d	;Nextenemy
		dc.l	Ship	;Pointer to gfx
		dc.l	Ship.mask	;Pointer to mask
		dc.l	.enemy_table1c	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	0,2,2	;animation
		dc.w	0,0	;animation speed, counter
		dc.b	enemy_Type_Enemy,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	48/16	;Width in words inkl blitword
		dc.w	13	;Hight in pixels
		dc.w	168,74	;XPos,YPos
		dc.w	1,1	;XSpeed,YSpeed
		dc.w	2	;hits

.enemy_table1c	dc.w	EN_SEEK,232,74
		dc.w	EN_ANIM,2,2
		dc.w	EN_SEEK,64,74
		dc.w	EN_ANIM,0,2
		dc.w	EN_JUMP,0,0

.enemy1d		dc.l	.enemy2	;Nextenemy
		dc.l	Ship	;Pointer to gfx
		dc.l	Ship.mask	;Pointer to mask
		dc.l	.enemy_table1d	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	2,2,2	;animation
		dc.w	0,0	;animation speed, counter
		dc.b	enemy_Type_Enemy,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	48/16	;Width in words inkl blitword
		dc.w	13	;Hight in pixels
		dc.w	128,76	;XPos,YPos
		dc.w	1,1	;XSpeed,YSpeed
		dc.w	2	;hits

.enemy_table1d	dc.w	EN_SEEK,64,76
		dc.w	EN_ANIM,0,2
		dc.w	EN_SEEK,232,76
		dc.w	EN_ANIM,2,2
		dc.w	EN_JUMP,0,0

.enemy2		dc.l	.enemy4a	;Nextenemy
		dc.l	Fire	;Pointer to gfx
		dc.l	Fire.mask	;Pointer to mask
		dc.l	0	;ptr to movetable
		dc.w	0	;tablecounter
		dc.w	0,3,4	;animation frames speed
		dc.w	0,0	;animation counter
		dc.b	enemy_Type_Hurt,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	64/16	;Width in words inkl blitword
		dc.w	16	;Hight in pixels
		dc.w	264,96	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits

.enemy4a		dc.l	.enemy4b		;Nextenemy
		dc.l	Tintinhz	;Pointer to gfx
		dc.l	Tintinhz.mask	;Pointer to mask
		dc.l	.move4a		;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	0,3,2	;animation frames, speed
		dc.w	0,0	;animation
		dc.b	enemy_Type_Hurt,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	7	;Hight in pixels
		dc.w	100,30	;XPos,YPos
		dc.w	2,0	;XSpeed,YSpeed
		dc.w	0	;hits
.move4a		dc.w	EN_ANIM,0,3
		dc.w	EN_SEEK,248,30
		dc.w	EN_ANIM,3,3
		dc.w	EN_SEEK,40,30
		dc.w	EN_JUMP,0,0

.enemy4b		dc.l	.enemy5		;Nextenemy
		dc.l	Tintinhz	;Pointer to gfx
		dc.l	Tintinhz.mask	;Pointer to mask
		dc.l	.move4b		;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	0,3,2	;animation frames, speed
		dc.w	1,0	;animation
		dc.b	enemy_Type_Hurt,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	7	;Hight in pixels
		dc.w	0,20	;XPos,YPos
		dc.w	2,0	;XSpeed,YSpeed
		dc.w	0	;hits
.move4b		dc.w	EN_ANIM,0,3
		dc.w	EN_SEEK,248,20
		dc.w	EN_ANIM,3,3
		dc.w	EN_SEEK,40,20
		dc.w	EN_JUMP,0,0

.enemy5		dc.l	.enemy6a	;Nextenemy
		dc.l	SkruvRob	;Pointer to gfx
		dc.l	SkruvRob.mask	;Pointer to mask
		dc.l	.enemy_move5	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	0,3,2	;animation frames, speed
		dc.w	0,0	;animation
		dc.b	enemy_Type_Enemy,100	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	4	;Width in words inkl blitword
		dc.w	22	;Hight in pixels
		dc.w	100,105	;XPos,YPos
		dc.w	4,0	;XSpeed,YSpeed
		dc.w	4	;hits
.enemy_move5	dc.w	EN_ANIM,0,3
		dc.w	EN_SEEK,216,105
		dc.w	EN_ANIM,3,12
		dc.w	EN_WAIT,24,0
		dc.w	EN_ANIM,15,3
		dc.w	EN_SEEK,40,105
		dc.w	EN_ANIM,18,12
		dc.w	EN_WAIT,24,0
		dc.w	EN_JUMP,0,0

.enemy6a		dc.l	.enemy6b	;Nextenemy
		dc.l	SpInvader	;Pointer to gfx
		dc.l	SpInvader.mask	;Pointer to mask
		dc.l	.enemy_move6a	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	0,3,3	;animation frames, speed value
		dc.w	0,0	;animation speed, counter
		dc.b	enemy_Type_Enemy,40	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	3	;Width in words inkl blitword
		dc.w	19	;Hight in pixels
		dc.w	256,120	;XPos,YPos
		dc.w	1,1	;XSpeed,YSpeed
		dc.w	4	;hits
.enemy_move6a	dc.w	EN_SEEK,256,120
		dc.w	EN_SEEK,256,173
		dc.w	EN_JUMP,0,0

.enemy6b		dc.l	.enemy7a	;Nextenemy
		dc.l	SpInvader	;Pointer to gfx
		dc.l	SpInvader.mask	;Pointer to mask
		dc.l	.enemy_move6b	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	0,3,3	;animation frames, speed value
		dc.w	0,0	;animation speed, counter
		dc.b	enemy_Type_Enemy,40	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	3	;Width in words inkl blitword
		dc.w	19	;Hight in pixels
		dc.w	288,173	;XPos,YPos
		dc.w	1,1	;XSpeed,YSpeed
		dc.w	4	;hits
.enemy_move6b	dc.w	EN_SEEK,288,120
		dc.w	EN_SEEK,288,173
		dc.w	EN_JUMP,0,0

.enemy7a		dc.l	.enemy7b	;Nextenemy
		dc.l	Drip2	;Pointer to gfx
		dc.l	Drip2.mask	;Pointer to mask
		dc.l	.enemy_move7a	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	0,10,2	;animation frames, speed
		dc.w	0,0	;animation
		dc.b	enemy_Type_Hurt,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	16	;Hight in pixels
		dc.w	180,144	;XPos,YPos
		dc.w	0,1	;XSpeed,YSpeed
		dc.w	0	;hits
.enemy_move7a	dc.w	EN_MOVE,180,144
		dc.w	EN_ANIM,0,1
		dc.w	EN_WAIT,20,0
		dc.w	EN_ANIM,0,11
		dc.w	EN_WAIT,2*10,0 ;antal frames * speed
		dc.w	EN_ANIM,11,1
		dc.w	EN_SEEK,180,176
		dc.w	EN_ANIM,12,10
		dc.w	EN_WAIT,2*10,0
		dc.w	EN_JUMP,0,0

.enemy7b		dc.l	.enemy8	;Nextenemy
		dc.l	Drip2	;Pointer to gfx
		dc.l	Drip2.mask	;Pointer to mask
		dc.l	.enemy_move7b	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	0,0,2	;animation frames, speed
		dc.w	0,0	;animation
		dc.b	enemy_Type_Hurt,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	16	;Hight in pixels
		dc.w	200,144	;XPos,YPos
		dc.w	0,1	;XSpeed,YSpeed
		dc.w	0	;hits
.enemy_move7b	dc.w	EN_WAIT,40,0
		dc.w	EN_MOVE,200,144
		dc.w	EN_ANIM,0,11
		dc.w	EN_WAIT,2*10,0 ;antal frames * speed
		dc.w	EN_ANIM,11,1
		dc.w	EN_SEEK,200,176
		dc.w	EN_ANIM,12,10
		dc.w	EN_WAIT,2*10,0
		dc.w	EN_JUMP,6,0

.enemy8		dc.l	.enemy9	;Nextenemy
		dc.l	PowerUps	;Pointer to gfx
		dc.l	PowerUps.mask	;Pointer to mask
		dc.l	.enemy_move8	;ptr to movetable
		dc.w	0	;tablecounter
		dc.w	0,0,0	;animation frames, speed
		dc.w	0,0	;animation
		dc.b	enemy_Type_Health,1	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	13	;Hight in pixels
		dc.w	132,160	;XPos,YPos
		dc.w	0,1	;XSpeed,YSpeed
		dc.w	0	;hits

.enemy_move8	dc.w	EN_SEEK,132,160
		dc.w	EN_SEEK,132,168
		dc.w	EN_JUMP,0,0

.enemy9		dc.l	0	;Nextenemy
		dc.l	Money	;Pointer to gfx
		dc.l	Money.mask	;Pointer to mask
		dc.l	0	;ptr to movetable
		dc.w	0	;tablecounter
		dc.w	0,4,4	;animation frames, speed
		dc.w	1,0	;animation
		dc.b	enemy_Type_Coin,200	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	6	;Hight in pixels
		dc.w	12,82	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits


.ScreenName	dc.b	'Starting...',0
		even
.ScreenColors	dc.w	$0000,$0fff,$0bbb,$0555,$0f00,$05f0,$009f,$0fb0
		dc.w	$0000,$0fff,$0aac,$0446,$0ff0,$0f70,$0f00,$0222

.ScreenMap	incbin	mission:level1/map2.3
		even

******************** Screen 4 *******************************
Screen4:		dc.l	.ScreenEnemies
		dc.l	.ScreenName
		dc.l	.ScreenColors
		dc.l	.ScreenMap
		dc.w	0

.ScreenEnemies	dc.l	.enemy4b	;Nextenemy
		dc.l	Saw	;Pointer to gfx
		dc.l	Saw.mask	;Pointer to mask
		dc.l	.move4a		;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	0,10,2	;animation frames, speed
		dc.w	0,0	;animation
		dc.b	enemy_Type_Hurt,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	28	;Hight in pixels
		dc.w	60,0	;XPos,YPos
		dc.w	1,0	;XSpeed,YSpeed
		dc.w	0	;hits

.move4a		dc.w	EN_SEEK,55,0
		dc.w	EN_SEEK,75,0
		dc.w	EN_JUMP,0,0

.enemy4b		dc.l	.enemy4c	;Nextenemy
		dc.l	Saw	;Pointer to gfx
		dc.l	Saw.mask	;Pointer to mask
		dc.l	.move4b		;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	0,10,2	;animation frames, speed
		dc.w	2,0	;animation
		dc.b	enemy_Type_Hurt,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	28	;Hight in pixels
		dc.w	120,0	;XPos,YPos
		dc.w	1,0	;XSpeed,YSpeed
		dc.w	0	;hits

.move4b		dc.w	EN_SEEK,115,0
		dc.w	EN_SEEK,135,0
		dc.w	EN_JUMP,0,0

.enemy4c		dc.l	.enemy4d	;Nextenemy
		dc.l	Saw	;Pointer to gfx
		dc.l	Saw.mask	;Pointer to mask
		dc.l	.move4c		;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	0,10,2	;animation frames, speed
		dc.w	7,0	;animation
		dc.b	enemy_Type_Hurt,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	28	;Hight in pixels
		dc.w	180,0	;XPos,YPos
		dc.w	1,0	;XSpeed,YSpeed
		dc.w	0	;hits

.move4c		dc.w	EN_SEEK,175,0
		dc.w	EN_SEEK,195,0
		dc.w	EN_JUMP,0,0

.enemy4d		dc.l	.enemy5a	;Nextenemy
		dc.l	Saw	;Pointer to gfx
		dc.l	Saw.mask	;Pointer to mask
		dc.l	.move4d		;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	0,10,2	;animation frames, speed
		dc.w	5,0	;animation
		dc.b	enemy_Type_Hurt,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	28	;Hight in pixels
		dc.w	240,0	;XPos,YPos
		dc.w	1,0	;XSpeed,YSpeed
		dc.w	0	;hits

.move4d		dc.w	EN_SEEK,235,0
		dc.w	EN_SEEK,255,0
		dc.w	EN_JUMP,0,0

.enemy5a		dc.l	.enemy5b	;Nextenemy
		dc.l	Money	;Pointer to gfx
		dc.l	Money.mask	;Pointer to mask
		dc.l	0	;ptr to movetable
		dc.w	0	;tablecounter
		dc.w	0,4,4	;animation frames, speed
		dc.w	1,0	;animation
		dc.b	enemy_Type_Coin,200	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	6	;Hight in pixels
		dc.w	40,2	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits

.enemy5b		dc.l	.enemy5c	;Nextenemy
		dc.l	Money	;Pointer to gfx
		dc.l	Money.mask	;Pointer to mask
		dc.l	0	;ptr to movetable
		dc.w	0	;tablecounter
		dc.w	0,4,4	;animation frames, speed
		dc.w	2,0	;animation
		dc.b	enemy_Type_Coin,200	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	6	;Hight in pixels
		dc.w	100,2	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits

.enemy5c		dc.l	.enemy5d	;Nextenemy
		dc.l	Money	;Pointer to gfx
		dc.l	Money.mask	;Pointer to mask
		dc.l	0	;ptr to movetable
		dc.w	0	;tablecounter
		dc.w	0,4,4	;animation frames, speed
		dc.w	3,0	;animation
		dc.b	enemy_Type_Coin,200	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	6	;Hight in pixels
		dc.w	160,2	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits

.enemy5d		dc.l	.enemy1	;Nextenemy
		dc.l	Money	;Pointer to gfx
		dc.l	Money.mask	;Pointer to mask
		dc.l	0	;ptr to movetable
		dc.w	0	;tablecounter
		dc.w	0,4,4	;animation frames, speed
		dc.w	4,0	;animation
		dc.b	enemy_Type_Coin,200	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	6	;Hight in pixels
		dc.w	220,2	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits

.enemy1		dc.l	.enemy1a	;Nextenemy
		dc.l	Fire	;Pointer to gfx
		dc.l	Fire.mask	;Pointer to mask
		dc.l	0	;ptr to movetable
		dc.w	0	;tablecounter
		dc.w	0,3,4	;animation frames speed
		dc.w	0,0	;animation counter
		dc.b	enemy_Type_Hurt,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	64/16	;Width in words inkl blitword
		dc.w	16	;Hight in pixels
		dc.w	48,96	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits

.enemy1a		dc.l	.enemy1b	;Nextenemy
		dc.l	Fire	;Pointer to gfx
		dc.l	Fire.mask	;Pointer to mask
		dc.l	0	;ptr to movetable
		dc.w	0	;tablecounter
		dc.w	0,3,4	;animation frames speed
		dc.w	0,0	;animation counter
		dc.b	enemy_Type_Hurt,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	64/16	;Width in words inkl blitword
		dc.w	16	;Hight in pixels
		dc.w	96,96	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits

.enemy1b		dc.l	.enemy1c	;Nextenemy
		dc.l	Fire	;Pointer to gfx
		dc.l	Fire.mask	;Pointer to mask
		dc.l	0	;ptr to movetable
		dc.w	0	;tablecounter
		dc.w	0,3,4	;animation frames speed
		dc.w	0,0	;animation counter
		dc.b	enemy_Type_Hurt,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	64/16	;Width in words inkl blitword
		dc.w	16	;Hight in pixels
		dc.w	144,96	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits

.enemy1c		dc.l	.enemy1d	;Nextenemy
		dc.l	Fire	;Pointer to gfx
		dc.l	Fire.mask	;Pointer to mask
		dc.l	0	;ptr to movetable
		dc.w	0	;tablecounter
		dc.w	0,3,4	;animation frames speed
		dc.w	0,0	;animation counter
		dc.b	enemy_Type_Hurt,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	64/16	;Width in words inkl blitword
		dc.w	16	;Hight in pixels
		dc.w	192,96	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits

.enemy1d		dc.l	.enemy6	;Nextenemy
		dc.l	Fire	;Pointer to gfx
		dc.l	Fire.mask	;Pointer to mask
		dc.l	0	;ptr to movetable
		dc.w	0	;tablecounter
		dc.w	0,3,4	;animation frames speed
		dc.w	0,0	;animation counter
		dc.b	enemy_Type_Hurt,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	64/16	;Width in words inkl blitword
		dc.w	16	;Hight in pixels
		dc.w	240,96	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits

.enemy6		dc.l	.enemy6a	;Nextenemy
		dc.l	ScubaRob	;Pointer to gfx
		dc.l	ScubaRob.mask	;Pointer to mask
		dc.l	.enemy_move6	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	0,18,2	;animation speed, counter
		dc.w	0,0	;animation
		dc.b	enemy_Type_Enemy,20	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	21	;Hight in pixels
		dc.w	194,139	;XPos,YPos
		dc.w	1,0	;XSpeed,YSpeed
		dc.w	4	;hits
.enemy_move6	dc.w	EN_SEEK,304,139
		dc.w	EN_SEEK,164,139
		dc.w	EN_JUMP,0,0

.enemy6a		dc.l	.enemy6b	;Nextenemy
		dc.l	ScubaRob	;Pointer to gfx
		dc.l	ScubaRob.mask	;Pointer to mask
		dc.l	.enemy_move6a	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	0,18,2	;animation speed, counter
		dc.w	0,0	;animation
		dc.b	enemy_Type_Enemy,20	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	21	;Hight in pixels
		dc.w	160,139	;XPos,YPos
		dc.w	1,0	;XSpeed,YSpeed
		dc.w	4	;hits
.enemy_move6a	dc.w	EN_WAIT,60,0
		dc.w	EN_SEEK,260,139
		dc.w	EN_WAIT,220,0
		dc.w	EN_SEEK,180,139
		dc.w	EN_JUMP,0,0

.enemy6b		dc.l	.enemy6c	;Nextenemy
		dc.l	ScubaRob	;Pointer to gfx
		dc.l	ScubaRob.mask	;Pointer to mask
		dc.l	.enemy_move6b	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	0,18,2	;animation speed, counter
		dc.w	0,0	;animation
		dc.b	enemy_Type_Enemy,20	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	21	;Hight in pixels
		dc.w	240,139	;XPos,YPos
		dc.w	2,0	;XSpeed,YSpeed
		dc.w	4	;hits
.enemy_move6b	dc.w	EN_WAIT,20,0
		dc.w	EN_SEEK,160,139
		dc.w	EN_WAIT,20,0
		dc.w	EN_SEEK,280,139
		dc.w	EN_JUMP,0,0

.enemy6c		dc.l	.enemy6d	;Nextenemy
		dc.l	ScubaRob	;Pointer to gfx
		dc.l	ScubaRob.mask	;Pointer to mask
		dc.l	.enemy_move6c	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	0,18,2	;animation speed, counter
		dc.w	0,0	;animation
		dc.b	enemy_Type_Enemy,20	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	21	;Hight in pixels
		dc.w	240,139	;XPos,YPos
		dc.w	1,0	;XSpeed,YSpeed
		dc.w	4	;hits
.enemy_move6c	dc.w	EN_WAIT,30,0
		dc.w	EN_SEEK,300,139
		dc.w	EN_WAIT,10,0
		dc.w	EN_SEEK,200,139
		dc.w	EN_WAIT,20,0
		dc.w	EN_SEEK,164,139
		dc.w	EN_JUMP,0,0

.enemy6d		dc.l	.enemy7	;Nextenemy
		dc.l	ScubaRob	;Pointer to gfx
		dc.l	ScubaRob.mask	;Pointer to mask
		dc.l	.enemy_move6d	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	0,18,2	;animation speed, counter
		dc.w	0,0	;animation
		dc.b	enemy_Type_Enemy,20	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	21	;Hight in pixels
		dc.w	240,139	;XPos,YPos
		dc.w	1,0	;XSpeed,YSpeed
		dc.w	4	;hits
.enemy_move6d	dc.w	EN_SEEK,304,139
		dc.w	EN_SEEK,200,139
		dc.w	EN_SEEK,140,139
		dc.w	EN_SEEK,260,139
		dc.w	EN_SEEK,220,139
		dc.w	EN_JUMP,0,0

.enemy7		dc.l	.enemy8	;Nextenemy
		dc.l	Pil	;Pointer to gfx
		dc.l	Pil.mask	;Pointer to mask
		dc.l	.enemy_move7	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	0,0,0	;animation speed, counter
		dc.w	0,0	;animation
		dc.b	enemy_Type_Dummy,20	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	9	;Hight in pixels
		dc.w	266,174	;XPos,YPos
		dc.w	1,0	;XSpeed,YSpeed
		dc.w	1	;hits
.enemy_move7	dc.w	EN_SEEK,256,174
		dc.w	EN_SEEK,266,174
		dc.w	EN_JUMP,0,0

.enemy8		dc.l	0	;Nextenemy
		dc.l	Elevator	;Pointer to gfx
		dc.l	Elevator.mask	;Pointer to mask
		dc.l	.enemy_move2	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	0,0,0	;animation
		dc.w	0,0	;animation speed, counter
		dc.b	enemy_Type_Ridenfollow,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	32/16	;Width in words inkl blitword
		dc.w	12	;Hight in pixels
		dc.w	100,80	;XPos,YPos
		dc.w	1,1	;XSpeed,YSpeed
		dc.w	0	;hits
.enemy_move2	dc.w	EN_SEEK,48,80
		dc.w	EN_SEEK,272,80	;88 orginal
		dc.w	EN_JUMP,0,0


.ScreenName	dc.b	'Starting...',0
		even
.ScreenColors	dc.w	$0000,$0fff,$0bbb,$0555,$0f00,$05f0,$009f,$0fb0
		dc.w	$0000,$0fff,$0aac,$0446,$0ff0,$0f70,$0f00,$0222
.ScreenMap	incbin	mission:level1/map2.4
		even

******************** Screen 5 *******************************
Screen5:		dc.l	.ScreenEnemies
		dc.l	.ScreenName
		dc.l	.ScreenColors
		dc.l	.ScreenMap
		dc.w	0

.ScreenEnemies	dc.l	.enemy4a	;Nextenemy
		dc.l	ScubaRob	;Pointer to gfx
		dc.l	ScubaRob.mask	;Pointer to mask
		dc.l	.enemy_move4	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	0,18,2	;animation speed, counter
		dc.w	0,0	;animation
		dc.b	enemy_Type_Enemy,20	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	21	;Hight in pixels
		dc.w	64,67	;XPos,YPos
		dc.w	1,0	;XSpeed,YSpeed
		dc.w	1	;hits
.enemy_move4	dc.w	EN_SEEK,304,67
		dc.w	EN_SEEK,64,67
		dc.w	EN_JUMP,0,0

.enemy4a		dc.l	.enemy4b	;Nextenemy
		dc.l	ScubaRob	;Pointer to gfx
		dc.l	ScubaRob.mask	;Pointer to mask
		dc.l	.enemy_move4a	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	0,18,2	;animation speed, counter
		dc.w	0,0	;animation
		dc.b	enemy_Type_Enemy,20	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	21	;Hight in pixels
		dc.w	100,67	;XPos,YPos
		dc.w	1,0	;XSpeed,YSpeed
		dc.w	1	;hits
.enemy_move4a	dc.w	EN_WAIT,60,0
		dc.w	EN_SEEK,260,67
		dc.w	EN_WAIT,120,0
		dc.w	EN_SEEK,80,67
		dc.w	EN_JUMP,0,0

.enemy4b		dc.l	.enemy4c	;Nextenemy
		dc.l	ScubaRob	;Pointer to gfx
		dc.l	ScubaRob.mask	;Pointer to mask
		dc.l	.enemy_move4b	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	0,18,2	;animation speed, counter
		dc.w	0,0	;animation
		dc.b	enemy_Type_Enemy,20	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	21	;Hight in pixels
		dc.w	240,67	;XPos,YPos
		dc.w	2,0	;XSpeed,YSpeed
		dc.w	1	;hits
.enemy_move4b	dc.w	EN_WAIT,20,0
		dc.w	EN_SEEK,160,67
		dc.w	EN_WAIT,20,0
		dc.w	EN_SEEK,80,67
		dc.w	EN_JUMP,0,0

.enemy4c		dc.l	.enemy4d	;Nextenemy
		dc.l	ScubaRob	;Pointer to gfx
		dc.l	ScubaRob.mask	;Pointer to mask
		dc.l	.enemy_move4c	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	0,18,2	;animation speed, counter
		dc.w	0,0	;animation
		dc.b	enemy_Type_Enemy,20	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	21	;Hight in pixels
		dc.w	240,67	;XPos,YPos
		dc.w	1,0	;XSpeed,YSpeed
		dc.w	1	;hits
.enemy_move4c	dc.w	EN_WAIT,30,0
		dc.w	EN_SEEK,300,67
		dc.w	EN_WAIT,10,0
		dc.w	EN_SEEK,200,67
		dc.w	EN_WAIT,20,0
		dc.w	EN_SEEK,64,67
		dc.w	EN_JUMP,0,0

.enemy4d		dc.l	.enemy5	;Nextenemy
		dc.l	ScubaRob	;Pointer to gfx
		dc.l	ScubaRob.mask	;Pointer to mask
		dc.l	.enemy_move4d	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	0,18,2	;animation speed, counter
		dc.w	0,0	;animation
		dc.b	enemy_Type_Enemy,20	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	21	;Hight in pixels
		dc.w	240,67	;XPos,YPos
		dc.w	1,0	;XSpeed,YSpeed
		dc.w	1	;hits
.enemy_move4d	dc.w	EN_SEEK,304,67
		dc.w	EN_SEEK,100,67
		dc.w	EN_SEEK,140,67
		dc.w	EN_SEEK,200,67
		dc.w	EN_SEEK,100,67
		dc.w	EN_JUMP,0,0

.enemy5		dc.l	.enemy5a	;Nextenemy
		dc.l	ElectroDown		;Pointer to gfx
		dc.l	ElectroDown.mask	;Pointer to mask
		dc.l	.enemy_move5	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	0,1,2	;animation frames ,speed
		dc.w	0,0	;animation
		dc.b	enemy_Type_Hurt,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	31	;Hight in pixels
		dc.w	40,43	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits

.enemy_move5	dc.w	EN_WAIT,60,0
		dc.w	EN_WAIT,25,0
		dc.w	EN_ANIM,0,1
		dc.w	EN_WAIT,60,0
		dc.w	EN_ANIM,1,3
		dc.w	EN_JUMP,6,0

.enemy5a		dc.l	.enemy5b	;Nextenemy
		dc.l	ElectroDown	;Pointer to gfx
		dc.l	ElectroDown.mask	;Pointer to mask
		dc.l	.enemy_move5a	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	0,1,2	;animation frames ,speed
		dc.w	0,0	;animation
		dc.b	enemy_Type_Hurt,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	31	;Hight in pixels
		dc.w	56,43	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits

.enemy_move5a	dc.w	EN_WAIT,20,0
		dc.w	EN_WAIT,25,0
		dc.w	EN_ANIM,0,1
		dc.w	EN_WAIT,60,0
		dc.w	EN_ANIM,1,3
		dc.w	EN_JUMP,6,0

.enemy5b		dc.l	.enemy5c	;Nextenemy
		dc.l	ElectroUp		;Pointer to gfx
		dc.l	ElectroUp.mask	;Pointer to mask
		dc.l	.enemy_move5b	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	0,1,2	;animation frames ,speed
		dc.w	0,0	;animation
		dc.b	enemy_Type_Hurt,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	31	;Hight in pixels
		dc.w	40,72	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits

.enemy_move5b	dc.w	EN_WAIT,60,0
		dc.w	EN_WAIT,25,0
		dc.w	EN_ANIM,0,1
		dc.w	EN_WAIT,60,0
		dc.w	EN_ANIM,1,3
		dc.w	EN_JUMP,6,0

.enemy5c		dc.l	.enemy6	;Nextenemy
		dc.l	ElectroUp	;Pointer to gfx
		dc.l	ElectroUp.mask	;Pointer to mask
		dc.l	.enemy_move5c	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	0,1,2	;animation frames ,speed
		dc.w	0,0	;animation
		dc.b	enemy_Type_Hurt,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	31	;Hight in pixels
		dc.w	56,72	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits

.enemy_move5c	dc.w	EN_WAIT,20,0
		dc.w	EN_WAIT,25,0
		dc.w	EN_ANIM,0,1
		dc.w	EN_WAIT,60,0
		dc.w	EN_ANIM,1,3
		dc.w	EN_JUMP,6,0

.enemy6		dc.l	.enemy6a	;Nextenemy
		dc.l	Sawblade	;Pointer to gfx
		dc.l	Sawblade.mask	;Pointer to mask
		dc.l	0		;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	0,6,1	;animation frames, speed
		dc.w	0,0	;animation
		dc.b	enemy_Type_Hurt,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	3	;Width in words inkl blitword
		dc.w	30	;Hight in pixels
		dc.w	80,0	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits

.enemy6a		dc.l	.enemy7a	;Nextenemy
		dc.l	Sawblade	;Pointer to gfx
		dc.l	Sawblade.mask	;Pointer to mask
		dc.l	0		;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	0,6,1	;animation frames, speed
		dc.w	0,0	;animation
		dc.b	enemy_Type_Hurt,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	3	;Width in words inkl blitword
		dc.w	30	;Hight in pixels
		dc.w	160,0	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits

.enemy7a		dc.l	.enemy7b	;Nextenemy
		dc.l	Stomper	;Pointer to gfx
		dc.l	Stomper.mask	;Pointer to mask
		dc.l	.enemy_table7a	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	0,8,5	;animation
		dc.w	0,0	;animation speed, counter
		dc.b	enemy_Type_Enemy,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	3	;Width in words inkl blitword
		dc.w	17	;Hight in pixels
		dc.w	200,175	;XPos,YPos
		dc.w	1,1	;XSpeed,YSpeed
		dc.w	20	;hits

.enemy_table7a	dc.w	EN_SEEK,72,175
		dc.w	EN_ANIM,8,8
		dc.w	EN_SEEK,200,175
		dc.w	EN_ANIM,0,8
		dc.w	EN_JUMP,0,0

.enemy7b		dc.l	.enemy8a	;Nextenemy
		dc.l	Stomper	;Pointer to gfx
		dc.l	Stomper.mask	;Pointer to mask
		dc.l	.enemy_table7b	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	0,8,5	;animation
		dc.w	0,0	;animation speed, counter
		dc.b	enemy_Type_Enemy,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	3	;Width in words inkl blitword
		dc.w	17	;Hight in pixels
		dc.w	100,175	;XPos,YPos
		dc.w	1,1	;XSpeed,YSpeed
		dc.w	20	;hits

.enemy_table7b	dc.w	EN_SEEK,200,175
		dc.w	EN_ANIM,8,8
		dc.w	EN_SEEK,310,175
		dc.w	EN_ANIM,0,8
		dc.w	EN_JUMP,0,0

.enemy8a		dc.l	.enemy8b	;Nextenemy
		dc.l	Spike	;Pointer to gfx
		dc.l	Spike.mask	;Pointer to mask
		dc.l	.enemy_move8a	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	5,1,4	;animation (startframe,antal,speed)
		dc.w	0,0	;animation
		dc.b	enemy_Type_Hurt,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	6	;Hight in pixels
		dc.w	105,138	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits
.enemy_move8a	dc.w	EN_WAIT,30,0
		dc.w	EN_ANIM,0,5
		dc.w	EN_WAIT,20,0
		dc.w	EN_ANIM,4,1
		dc.w	EN_WAIT,60,0		
		dc.w	EN_ANIM,0,1
		dc.w	EN_WAIT,60,0
		dc.w	EN_JUMP,0,0

.enemy8b		dc.l	.enemy8c	;Nextenemy
		dc.l	Spike	;Pointer to gfx
		dc.l	Spike.mask	;Pointer to mask
		dc.l	.enemy_move8b	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	5,1,4	;animation (startframe,antal,speed)
		dc.w	0,0	;animation
		dc.b	enemy_Type_Hurt,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	6	;Hight in pixels
		dc.w	201,138	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits
.enemy_move8b	dc.w	EN_WAIT,30,0
		dc.w	EN_ANIM,0,5
		dc.w	EN_WAIT,20,0
		dc.w	EN_ANIM,4,1
		dc.w	EN_WAIT,60,0		
		dc.w	EN_ANIM,0,1
		dc.w	EN_WAIT,30,0
		dc.w	EN_JUMP,0,0

.enemy8c		dc.l	.enemy9	;Nextenemy
		dc.l	Spike	;Pointer to gfx
		dc.l	Spike.mask	;Pointer to mask
		dc.l	.enemy_move8c	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	5,1,4	;animation (startframe,antal,speed)
		dc.w	0,0	;animation
		dc.b	enemy_Type_Hurt,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	6	;Hight in pixels
		dc.w	265,114	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits
.enemy_move8c	dc.w	EN_WAIT,30,0
		dc.w	EN_ANIM,0,5
		dc.w	EN_WAIT,20,0
		dc.w	EN_ANIM,4,1
		dc.w	EN_WAIT,60,0		
		dc.w	EN_ANIM,0,1
		dc.w	EN_WAIT,30,0
		dc.w	EN_JUMP,0,0

.enemy9		dc.l	.enemy10	;Nextenemy
		dc.l	Rope	;Pointer to gfx
		dc.l	Rope.mask	;Pointer to mask
		dc.l	0	;ptr to movetable
		dc.w	0	;tablecounter
		dc.w	0,0,0	;animation frames, speed
		dc.w	0,0	;animation
		dc.b	enemy_Type_FollowY,-4	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	2	;Hight in pixels
		dc.w	132,0	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits

.enemy10		dc.l	.enemy11	;Nextenemy
		dc.l	ElectroDown	;Pointer to gfx
		dc.l	ElectroDown.mask	;Pointer to mask
		dc.l	.enemy_move10	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	0,1,2	;animation frames ,speed
		dc.w	0,0	;animation
		dc.b	enemy_Type_Hurt,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	31	;Hight in pixels
		dc.w	8,163	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits

.enemy_move10	dc.w	EN_WAIT,12*60,0
		dc.w	EN_ANIM,1,3
		dc.w	EN_END,0,0

.enemy11		dc.l	.enemy12	;Nextenemy
		dc.l	PowerUps	;Pointer to gfx
		dc.l	PowerUps.mask	;Pointer to mask
		dc.l	.enemy_move11	;ptr to movetable
		dc.w	0	;tablecounter
		dc.w	0,0,0	;animation frames, speed
		dc.w	0,0	;animation
		dc.b	enemy_Type_Health,1	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	13	;Hight in pixels
		dc.w	46,165	;XPos,YPos
		dc.w	1,1	;XSpeed,YSpeed
		dc.w	0	;hits

.enemy_move11	dc.w	EN_SEEK,46,165
		dc.w	EN_SEEK,46,175
		dc.w	EN_JUMP,0,0

.enemy12		dc.l	0	;Nextenemy
		dc.l	Drip	;Pointer to gfx
		dc.l	Drip.mask	;Pointer to mask
		dc.l	.enemy_move12	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	0,0,2	;animation frames, speed
		dc.w	0,0	;animation
		dc.b	enemy_Type_Hurt,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	9	;Hight in pixels
		dc.w	170,96	;XPos,YPos
		dc.w	0,1	;XSpeed,YSpeed
		dc.w	0	;hits
.enemy_move12	dc.w	EN_WAIT,60,0
		dc.w	EN_MOVE,170,96
		dc.w	EN_ANIM,0,9
		dc.w	EN_WAIT,2*8,0 ;antal frames * speed
		dc.w	EN_ANIM,9,1
		dc.w	EN_SEEK,170,110+16
		dc.w	EN_ANIM,10,8
		dc.w	EN_WAIT,2*8,0
		dc.w	EN_JUMP,6,0



.ScreenName	dc.b	'Starting...',0
		even
.ScreenColors	dc.w	$0000,$0fff,$0bbb,$0555,$0f00,$05f0,$009f,$0fb0
		dc.w	$0000,$0fff,$0aac,$0446,$05f0,$0160,$0f00,$0222
.ScreenMap	incbin	mission:level1/map2.5

******************** Screen 6 *******************************
		even
Screen6:		dc.l	.ScreenEnemies
		dc.l	.ScreenName
		dc.l	.ScreenColors
		dc.l	.ScreenMap
		dc.w	0

.ScreenEnemies	dc.l	.enemy2	;Nextenemy
		dc.l	Elevator	;Pointer to gfx
		dc.l	Elevator.mask	;Pointer to mask
		dc.l	.enemy_table1	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	0,0,0	;animation
		dc.w	0,0	;animation speed, counter
		dc.b	enemy_Type_Ride,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	32/16	;Width in words inkl blitword
		dc.w	12	;Hight in pixels
		dc.w	264,56	;XPos,YPos
		dc.w	1,1	;XSpeed,YSpeed
		dc.w	0	;hits

.enemy_table1	dc.w	EN_SEEK,264,80
		dc.w	EN_SEEK,264,40
		dc.w	EN_JUMP,0,0

.enemy2		dc.l	.enemy3	;Nextenemy
		dc.l	ElectroRight	;Pointer to gfx
		dc.l	ElectroRight.mask	;Pointer to mask
		dc.l	.enemy_move2	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	1,3,2	;animation frames, speed value
		dc.w	0,0	;animation speed, counter
		dc.b	enemy_Type_Hurt,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	3	;Width in words inkl blitword
		dc.w	7	;Hight in pixels
		dc.w	48,88	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits
.enemy_move2	dc.w	EN_WAIT,20,0
		dc.w	EN_ANIM,0,1
		dc.w	EN_WAIT,160,0
		dc.w	EN_ANIM,1,3
		dc.w	EN_WAIT,60,0
		dc.w	EN_ANIM,0,1
		dc.w	EN_WAIT,100,0
		dc.w	EN_ANIM,1,3
		dc.w	EN_JUMP,0,0

.enemy3		dc.l	.enemy4	;Nextenemy
		dc.l	ElectroUp	;Pointer to gfx
		dc.l	ElectroUp.mask	;Pointer to mask
		dc.l	.enemy_move3	;ptr to movetable
		dc.w	0	;tablecounter
		dc.w	0,1,2	;animation frames ,speed
		dc.w	0,0	;animation
		dc.b	enemy_Type_Hurt,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	31	;Hight in pixels
		dc.w	112,65	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits

.enemy_move3	dc.w	EN_WAIT,20,0
		dc.w	EN_WAIT,25,0
		dc.w	EN_ANIM,0,1
		dc.w	EN_WAIT,60,0
		dc.w	EN_ANIM,1,3
		dc.w	EN_JUMP,6,0

.enemy4		dc.l	.enemy5a	;Nextenemy
		dc.l	ElectroDown	;Pointer to gfx
		dc.l	ElectroDown.mask	;Pointer to mask
		dc.l	.enemy_move4	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	0,1,2	;animation frames ,speed
		dc.w	0,0	;animation
		dc.b	enemy_Type_Hurt,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	31	;Hight in pixels
		dc.w	145,56	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits

.enemy_move4	dc.w	EN_WAIT,60,0
		dc.w	EN_WAIT,25,0
		dc.w	EN_ANIM,0,1
		dc.w	EN_WAIT,60,0
		dc.w	EN_ANIM,1,3
		dc.w	EN_JUMP,6,0

.enemy5a		dc.l	.enemy5b	;Nextenemy
		dc.l	Spike	;Pointer to gfx
		dc.l	Spike.mask	;Pointer to mask
		dc.l	.enemy_move5a	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	5,1,4	;animation (startframe,antal,speed)
		dc.w	0,0	;animation
		dc.b	enemy_Type_Hurt,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	6	;Hight in pixels
		dc.w	76,90	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits
.enemy_move5a	dc.w	EN_WAIT,30,0
		dc.w	EN_ANIM,0,5
		dc.w	EN_WAIT,20,0
		dc.w	EN_ANIM,4,1
		dc.w	EN_WAIT,60,0		
		dc.w	EN_ANIM,0,1
		dc.w	EN_WAIT,60,0
		dc.w	EN_JUMP,0,0

.enemy5b		dc.l	.enemy5c	;Nextenemy
		dc.l	Spike	;Pointer to gfx
		dc.l	Spike.mask	;Pointer to mask
		dc.l	.enemy_move5b	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	5,1,4	;animation (startframe,antal,speed)
		dc.w	0,0	;animation
		dc.b	enemy_Type_Hurt,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	6	;Hight in pixels
		dc.w	130,90	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits
.enemy_move5b	dc.w	EN_WAIT,30,0
		dc.w	EN_ANIM,0,5
		dc.w	EN_WAIT,20,0
		dc.w	EN_ANIM,4,1
		dc.w	EN_WAIT,60,0		
		dc.w	EN_ANIM,0,1
		dc.w	EN_WAIT,60,0
		dc.w	EN_JUMP,0,0

.enemy5c		dc.l	.enemy5d	;Nextenemy
		dc.l	Spike	;Pointer to gfx
		dc.l	Spike.mask	;Pointer to mask
		dc.l	.enemy_move5c	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	5,1,4	;animation (startframe,antal,speed)
		dc.w	0,0	;animation
		dc.b	enemy_Type_Hurt,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	6	;Hight in pixels
		dc.w	200,90	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits
.enemy_move5c	dc.w	EN_WAIT,30,0
		dc.w	EN_ANIM,0,5
		dc.w	EN_WAIT,20,0
		dc.w	EN_ANIM,4,1
		dc.w	EN_WAIT,60,0		
		dc.w	EN_ANIM,0,1
		dc.w	EN_WAIT,60,0
		dc.w	EN_JUMP,0,0

.enemy5d		dc.l	.enemy5e	;Nextenemy
		dc.l	Spike	;Pointer to gfx
		dc.l	Spike.mask	;Pointer to mask
		dc.l	.enemy_move5d	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	5,1,4	;animation (startframe,antal,speed)
		dc.w	0,0	;animation
		dc.b	enemy_Type_Hurt,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	6	;Hight in pixels
		dc.w	210,90	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits
.enemy_move5d	dc.w	EN_WAIT,10,0
		dc.w	EN_ANIM,0,5
		dc.w	EN_WAIT,20,0
		dc.w	EN_ANIM,4,1
		dc.w	EN_WAIT,60,0		
		dc.w	EN_ANIM,0,1
		dc.w	EN_WAIT,60,0
		dc.w	EN_JUMP,0,0

.enemy5e		dc.l	.enemy5f	;Nextenemy
		dc.l	Spike	;Pointer to gfx
		dc.l	Spike.mask	;Pointer to mask
		dc.l	.enemy_move5e	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	5,1,4	;animation (startframe,antal,speed)
		dc.w	0,0	;animation
		dc.b	enemy_Type_Hurt,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	6	;Hight in pixels
		dc.w	220,90	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits
.enemy_move5e	dc.w	EN_WAIT,20,0
		dc.w	EN_ANIM,0,5
		dc.w	EN_WAIT,20,0
		dc.w	EN_ANIM,4,1
		dc.w	EN_WAIT,60,0		
		dc.w	EN_ANIM,0,1
		dc.w	EN_WAIT,60,0
		dc.w	EN_JUMP,0,0

.enemy5f		dc.l	.enemy5g	;Nextenemy
		dc.l	Spike	;Pointer to gfx
		dc.l	Spike.mask	;Pointer to mask
		dc.l	.enemy_move5f	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	5,1,4	;animation (startframe,antal,speed)
		dc.w	0,0	;animation
		dc.b	enemy_Type_Hurt,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	6	;Hight in pixels
		dc.w	230,90	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits

.enemy_move5f	dc.w	EN_WAIT,30,0
		dc.w	EN_ANIM,0,5
		dc.w	EN_WAIT,20,0
		dc.w	EN_ANIM,4,1
		dc.w	EN_WAIT,60,0		
		dc.w	EN_ANIM,0,1
		dc.w	EN_WAIT,60,0
		dc.w	EN_JUMP,0,0

.enemy5g		dc.l	.enemy6	;Nextenemy
		dc.l	Spike	;Pointer to gfx
		dc.l	Spike.mask	;Pointer to mask
		dc.l	.enemy_move5g	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	5,1,4	;animation (startframe,antal,speed)
		dc.w	0,0	;animation
		dc.b	enemy_Type_Hurt,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	6	;Hight in pixels
		dc.w	170,90	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits

.enemy_move5g	dc.w	EN_WAIT,40,0
		dc.w	EN_ANIM,0,5
		dc.w	EN_WAIT,20,0
		dc.w	EN_ANIM,4,1
		dc.w	EN_WAIT,60,0		
		dc.w	EN_ANIM,0,1
		dc.w	EN_WAIT,60,0
		dc.w	EN_JUMP,0,0

.enemy6		dc.l	.enemy7	;Nextenemy
		dc.l	Guard	;Pointer to gfx
		dc.l	Guard.mask	;Pointer to mask
		dc.l	.enemy_move6	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	4,4,2	;animation speed, counter
		dc.w	0,0	;animation
		dc.b	enemy_Type_Enemy,200	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	3	;Width in words inkl blitword
		dc.w	16	;Hight in pixels
		dc.w	100,176	;XPos,YPos
		dc.w	2,0	;XSpeed,YSpeed
		dc.w	10	;hits
.enemy_move6	dc.w	EN_ANIM,4,4
		dc.w	EN_SEEK,320,176
		dc.w	EN_ANIM,0,4
		dc.w	EN_SEEK,0,176
		dc.w	EN_ANIM,4,4
		dc.w	EN_SEEK,200,176
		dc.w	EN_ANIM,0,4
		dc.w	EN_SEEK,100,176
		dc.w	EN_JUMP,0,0


.enemy7		dc.l	0	;Nextenemy
		dc.l	Guard	;Pointer to gfx
		dc.l	Guard.mask	;Pointer to mask
		dc.l	.enemy_move7	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	4,4,2	;animation speed, counter
		dc.w	0,0	;animation
		dc.b	enemy_Type_Enemy,200	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	3	;Width in words inkl blitword
		dc.w	16	;Hight in pixels
		dc.w	200,176	;XPos,YPos
		dc.w	2,0	;XSpeed,YSpeed
		dc.w	10	;hits

.enemy_move7	dc.w	EN_ANIM,4,4
		dc.w	EN_SEEK,320,176
		dc.w	EN_ANIM,0,4
		dc.w	EN_SEEK,0,176
		dc.w	EN_ANIM,4,4
		dc.w	EN_SEEK,200,176
		dc.w	EN_ANIM,0,4
		dc.w	EN_SEEK,100,176
		dc.w	EN_JUMP,0,0

.ScreenName	dc.b	'Starting...',0
		even
.ScreenColors	dc.w	$0000,$0fff,$0bbb,$0555,$0f00,$05f0,$009f,$0fb0
		dc.w	$0000,$0fff,$0aac,$0446,$05f0,$0160,$0f00,$0222
.ScreenMap	incbin	mission:level1/map2.6
		even

******************** Screen 7 *******************************
Screen7:		dc.l	.ScreenEnemies
		dc.l	.ScreenName
		dc.l	.ScreenColors
		dc.l	.ScreenMap
		dc.w	0

.ScreenEnemies	dc.l	.money1	;Nextenemy
		dc.l	Roofer	;Pointer to gfx
		dc.l	Roofer.mask	;Pointer to mask
		dc.l	.enemy_table	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	0,4,4	;startframe antal speed
		dc.w	0,0	;animation speed, counter
		dc.b	enemy_Type_Hurt,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	8	;Hight in pixels
		dc.w	128,8	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits

.enemy_table	dc.w	EN_ANIM,0,4
		dc.w	EN_WAIT,4*4,0
		dc.w	EN_ANIM,0,0
		dc.w	EN_WAIT,4*32,0
		dc.w	EN_ANIM,0,4
		dc.w	EN_WAIT,4*4,0
		dc.w	EN_ANIM,0,0
		dc.w	EN_WAIT,4*42,0
		dc.w	EN_ANIM,0,4
		dc.w	EN_WAIT,4*4,0
		dc.w	EN_ANIM,0,0
		dc.w	EN_WAIT,4*22,0
		dc.w	EN_ANIM,0,4
		dc.w	EN_WAIT,4*4,0
		dc.w	EN_ANIM,0,0
		dc.w	EN_WAIT,4*62,0
		dc.w	EN_ANIM,0,4
		dc.w	EN_WAIT,4*4,0
		dc.w	EN_ANIM,0,0
		dc.w	EN_WAIT,4*32,0
		dc.w	EN_EXPLODE,0,0
		dc.w	EN_MOVE,320,10
		dc.w	EN_END,0,0

.money1		dc.l	.money2	;Nextenemy
		dc.l	Money	;Pointer to gfx
		dc.l	Money.mask	;Pointer to mask
		dc.l	.money1_move	;ptr to movetable
		dc.w	0	;tablecounter
		dc.w	0,4,4	;animation frames, speed
		dc.w	1,0	;animation
		dc.b	enemy_Type_Coin,200	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	6	;Hight in pixels
		dc.w	320,100	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits

.money1_move	dc.w	EN_WAIT,4*210,0
		dc.w	EN_MOVE,100,186
		dc.w	EN_END,0,0

.money2		dc.l	.money3	;Nextenemy
		dc.l	Money	;Pointer to gfx
		dc.l	Money.mask	;Pointer to mask
		dc.l	.money2_move	;ptr to movetable
		dc.w	0	;tablecounter
		dc.w	0,4,4	;animation frames, speed
		dc.w	2,0	;animation
		dc.b	enemy_Type_Coin,200	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	6	;Hight in pixels
		dc.w	320,100	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits

.money2_move	dc.w	EN_WAIT,4*212,0
		dc.w	EN_MOVE,110,186
		dc.w	EN_END,0,0

.money3		dc.l	.money4	;Nextenemy
		dc.l	Money	;Pointer to gfx
		dc.l	Money.mask	;Pointer to mask
		dc.l	.money3_move	;ptr to movetable
		dc.w	0	;tablecounter
		dc.w	0,4,4	;animation frames, speed
		dc.w	3,0	;animation
		dc.b	enemy_Type_Coin,200	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	6	;Hight in pixels
		dc.w	320,100	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits

.money3_move	dc.w	EN_WAIT,4*214,0
		dc.w	EN_MOVE,120,186
		dc.w	EN_END,0,0

.money4		dc.l	.money5	;Nextenemy
		dc.l	Money	;Pointer to gfx
		dc.l	Money.mask	;Pointer to mask
		dc.l	.money4_move	;ptr to movetable
		dc.w	0	;tablecounter
		dc.w	0,4,4	;animation frames, speed
		dc.w	4,0	;animation
		dc.b	enemy_Type_Coin,200	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	6	;Hight in pixels
		dc.w	320,100	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits

.money4_move	dc.w	EN_WAIT,4*216,0
		dc.w	EN_MOVE,130,186
		dc.w	EN_END,0,0

.money5		dc.l	.money6	;Nextenemy
		dc.l	Money	;Pointer to gfx
		dc.l	Money.mask	;Pointer to mask
		dc.l	.money5_move	;ptr to movetable
		dc.w	0	;tablecounter
		dc.w	0,4,4	;animation frames, speed
		dc.w	1,0	;animation
		dc.b	enemy_Type_Coin,200	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	6	;Hight in pixels
		dc.w	320,100	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits

.money5_move	dc.w	EN_WAIT,4*218,0
		dc.w	EN_MOVE,140,186
		dc.w	EN_END,0,0

.money6		dc.l	.money7	;Nextenemy
		dc.l	Money	;Pointer to gfx
		dc.l	Money.mask	;Pointer to mask
		dc.l	.money6_move	;ptr to movetable
		dc.w	0	;tablecounter
		dc.w	0,4,4	;animation frames, speed
		dc.w	2,0	;animation
		dc.b	enemy_Type_Coin,200	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	6	;Hight in pixels
		dc.w	320,100	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits

.money6_move	dc.w	EN_WAIT,4*220,0
		dc.w	EN_MOVE,150,186
		dc.w	EN_END,0,0

.money7		dc.l	.money8	;Nextenemy
		dc.l	Money	;Pointer to gfx
		dc.l	Money.mask	;Pointer to mask
		dc.l	.money7_move	;ptr to movetable
		dc.w	0	;tablecounter
		dc.w	0,4,4	;animation frames, speed
		dc.w	3,0	;animation
		dc.b	enemy_Type_Coin,200	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	6	;Hight in pixels
		dc.w	320,100	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits

.money7_move	dc.w	EN_WAIT,4*222,0
		dc.w	EN_MOVE,160,186
		dc.w	EN_END,0,0

.money8		dc.l	.money9	;Nextenemy
		dc.l	Money	;Pointer to gfx
		dc.l	Money.mask	;Pointer to mask
		dc.l	.money8_move	;ptr to movetable
		dc.w	0	;tablecounter
		dc.w	0,4,4	;animation frames, speed
		dc.w	4,0	;animation
		dc.b	enemy_Type_Coin,200	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	6	;Hight in pixels
		dc.w	320,100	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits

.money8_move	dc.w	EN_WAIT,4*224,0
		dc.w	EN_MOVE,170,186
		dc.w	EN_END,0,0

.money9		dc.l	.money10	;Nextenemy
		dc.l	Money	;Pointer to gfx
		dc.l	Money.mask	;Pointer to mask
		dc.l	.money9_move	;ptr to movetable
		dc.w	0	;tablecounter
		dc.w	0,4,4	;animation frames, speed
		dc.w	1,0	;animation
		dc.b	enemy_Type_Coin,200	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	6	;Hight in pixels
		dc.w	320,100	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits

.money9_move	dc.w	EN_WAIT,4*226,0
		dc.w	EN_MOVE,180,186
		dc.w	EN_END,0,0
		
.money10		dc.l	.money11	;Nextenemy
		dc.l	Money	;Pointer to gfx
		dc.l	Money.mask	;Pointer to mask
		dc.l	.money10_move	;ptr to movetable
		dc.w	0	;tablecounter
		dc.w	0,4,4	;animation frames, speed
		dc.w	2,0	;animation
		dc.b	enemy_Type_Coin,200	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	6	;Hight in pixels
		dc.w	320,100	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits

.money10_move	dc.w	EN_WAIT,4*228,0
		dc.w	EN_MOVE,190,186
		dc.w	EN_END,0,0

.money11		dc.l	.money12	;Nextenemy
		dc.l	Money	;Pointer to gfx
		dc.l	Money.mask	;Pointer to mask
		dc.l	.money11_move	;ptr to movetable
		dc.w	0	;tablecounter
		dc.w	0,4,4	;animation frames, speed
		dc.w	2,0	;animation
		dc.b	enemy_Type_Coin,200	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	6	;Hight in pixels
		dc.w	320,100	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits

.money11_move	dc.w	EN_WAIT,4*230,0
		dc.w	EN_MOVE,200,186
		dc.w	EN_END,0,0

.money12		dc.l	.money13	;Nextenemy
		dc.l	Money	;Pointer to gfx
		dc.l	Money.mask	;Pointer to mask
		dc.l	.money12_move	;ptr to movetable
		dc.w	0	;tablecounter
		dc.w	0,4,4	;animation frames, speed
		dc.w	2,0	;animation
		dc.b	enemy_Type_Coin,200	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	6	;Hight in pixels
		dc.w	320,100	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits

.money12_move	dc.w	EN_WAIT,4*232,0
		dc.w	EN_MOVE,210,186
		dc.w	EN_END,0,0

.money13		dc.l	.money14	;Nextenemy
		dc.l	Money	;Pointer to gfx
		dc.l	Money.mask	;Pointer to mask
		dc.l	.money13_move	;ptr to movetable
		dc.w	0	;tablecounter
		dc.w	0,4,4	;animation frames, speed
		dc.w	2,0	;animation
		dc.b	enemy_Type_Coin,200	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	6	;Hight in pixels
		dc.w	320,100	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits

.money13_move	dc.w	EN_WAIT,4*234,0
		dc.w	EN_MOVE,220,186
		dc.w	EN_END,0,0

.money14		dc.l	.money15	;Nextenemy
		dc.l	Money	;Pointer to gfx
		dc.l	Money.mask	;Pointer to mask
		dc.l	.money14_move	;ptr to movetable
		dc.w	0	;tablecounter
		dc.w	0,4,4	;animation frames, speed
		dc.w	2,0	;animation
		dc.b	enemy_Type_Coin,200	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	6	;Hight in pixels
		dc.w	320,100	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits

.money14_move	dc.w	EN_WAIT,4*236,0
		dc.w	EN_MOVE,230,186
		dc.w	EN_END,0,0

.money15		dc.l	.money16	;Nextenemy
		dc.l	Money	;Pointer to gfx
		dc.l	Money.mask	;Pointer to mask
		dc.l	.money15_move	;ptr to movetable
		dc.w	0	;tablecounter
		dc.w	0,4,4	;animation frames, speed
		dc.w	2,0	;animation
		dc.b	enemy_Type_Coin,200	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	6	;Hight in pixels
		dc.w	320,100	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits

.money15_move	dc.w	EN_WAIT,4*238,0
		dc.w	EN_MOVE,240,186
		dc.w	EN_END,0,0

.money16		dc.l	.money17	;Nextenemy
		dc.l	Money	;Pointer to gfx
		dc.l	Money.mask	;Pointer to mask
		dc.l	.money16_move	;ptr to movetable
		dc.w	0	;tablecounter
		dc.w	0,4,4	;animation frames, speed
		dc.w	2,0	;animation
		dc.b	enemy_Type_Coin,200	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	6	;Hight in pixels
		dc.w	320,100	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits

.money16_move	dc.w	EN_WAIT,4*240,0
		dc.w	EN_MOVE,250,186
		dc.w	EN_END,0,0

.money17		dc.l	.money18	;Nextenemy
		dc.l	Money	;Pointer to gfx
		dc.l	Money.mask	;Pointer to mask
		dc.l	.money17_move	;ptr to movetable
		dc.w	0	;tablecounter
		dc.w	0,4,4	;animation frames, speed
		dc.w	2,0	;animation
		dc.b	enemy_Type_Coin,200	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	6	;Hight in pixels
		dc.w	320,100	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits

.money17_move	dc.w	EN_WAIT,4*242,0
		dc.w	EN_MOVE,260,186
		dc.w	EN_END,0,0

.money18		dc.l	0	;Nextenemy
		dc.l	Money	;Pointer to gfx
		dc.l	Money.mask	;Pointer to mask
		dc.l	.money18_move	;ptr to movetable
		dc.w	0	;tablecounter
		dc.w	0,4,4	;animation frames, speed
		dc.w	2,0	;animation
		dc.b	enemy_Type_Coin,200	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	6	;Hight in pixels
		dc.w	320,100	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits

.money18_move	dc.w	EN_WAIT,4*244,0
		dc.w	EN_MOVE,270,186
		dc.w	EN_END,0,0


		
.ScreenName	dc.b	'Starting...',0
		even
.ScreenColors	dc.w	$0000,$0fff,$0bbb,$0555,$0f00,$05f0,$009f,$0fb0
		dc.w	$0000,$0fff,$0aac,$0446,$05f0,$0160,$0f00,$0222
.ScreenMap	incbin	mission:level1/map2.7
		even

******************** Screen 8 *******************************
Screen8:		dc.l	.ScreenEnemies
		dc.l	.ScreenName
		dc.l	.ScreenColors
		dc.l	.ScreenMap
		dc.w	0

.ScreenEnemies	dc.l	.enemy1	;Nextenemy
		dc.l	Fallgubb	;Pointer to gfx
		dc.l	Fallgubb.mask	;Pointer to mask
		dc.l	.enemy_table0	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	0,5,2	;startframe, antal, speed
		dc.w	0,0	;animation speed, counter
		dc.b	enemy_Type_Hurt,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	64/16	;Width in words inkl blitword
		dc.w	18	;Hight in pixels
		dc.w	20,20	;XPos,YPos
		dc.w	1,4	;XSpeed,YSpeed
		dc.w	0	;hits

.enemy_table0	dc.w	EN_MOVE,20,20
		dc.w	EN_WAIT,20,0
		dc.w	EN_SEEK,20,176
		dc.w	EN_EXPLODE,0,0
		dc.w	EN_JUMP,0,0

.enemy1		dc.l	.enemy2	;Nextenemy
		dc.l	Fallgubb	;Pointer to gfx
		dc.l	Fallgubb.mask	;Pointer to mask
		dc.l	.enemy_table1	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	0,5,2	;startframe, antal, speed
		dc.w	0,0	;animation speed, counter
		dc.b	enemy_Type_Hurt,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	64/16	;Width in words inkl blitword
		dc.w	18	;Hight in pixels
		dc.w	70,20	;XPos,YPos
		dc.w	1,4	;XSpeed,YSpeed
		dc.w	0	;hits

.enemy_table1	dc.w	EN_MOVE,70,20
		dc.w	EN_WAIT,22,0
		dc.w	EN_SEEK,70,176
		dc.w	EN_EXPLODE,0,0
		dc.w	EN_JUMP,0,0

.enemy2		dc.l	.enemy3	;Nextenemy
		dc.l	Fallgubb	;Pointer to gfx
		dc.l	Fallgubb.mask	;Pointer to mask
		dc.l	.enemy_table2	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	0,5,2	;startframe, antal, speed
		dc.w	0,0	;animation speed, counter
		dc.b	enemy_Type_Hurt,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	64/16	;Width in words inkl blitword
		dc.w	18	;Hight in pixels
		dc.w	130,20	;XPos,YPos
		dc.w	1,4	;XSpeed,YSpeed
		dc.w	0	;hits

.enemy_table2	dc.w	EN_MOVE,130,20
		dc.w	EN_WAIT,30,0
		dc.w	EN_SEEK,130,176
		dc.w	EN_EXPLODE,0,0
		dc.w	EN_JUMP,0,0

.enemy3		dc.l	.enemy4	;Nextenemy
		dc.l	Fallgubb	;Pointer to gfx
		dc.l	Fallgubb.mask	;Pointer to mask
		dc.l	.enemy_table3	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	0,5,2	;startframe, antal, speed
		dc.w	0,0	;animation speed, counter
		dc.b	enemy_Type_Hurt,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	64/16	;Width in words inkl blitword
		dc.w	18	;Hight in pixels
		dc.w	200,20	;XPos,YPos
		dc.w	1,4	;XSpeed,YSpeed
		dc.w	0	;hits

.enemy_table3	dc.w	EN_MOVE,200,20
		dc.w	EN_WAIT,40,0
		dc.w	EN_SEEK,200,176
		dc.w	EN_EXPLODE,0,0
		dc.w	EN_JUMP,0,0

.enemy4		dc.l	0	;Nextenemy
		dc.l	Fallgubb	;Pointer to gfx
		dc.l	Fallgubb.mask	;Pointer to mask
		dc.l	.enemy_table4	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	0,5,2	;startframe, antal, speed
		dc.w	0,0	;animation speed, counter
		dc.b	enemy_Type_Hurt,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	64/16	;Width in words inkl blitword
		dc.w	18	;Hight in pixels
		dc.w	250,20	;XPos,YPos
		dc.w	1,4	;XSpeed,YSpeed
		dc.w	0	;hits

.enemy_table4	dc.w	EN_MOVE,250,20
		dc.w	EN_WAIT,50,0
		dc.w	EN_SEEK,250,176
		dc.w	EN_EXPLODE,0,0
		dc.w	EN_JUMP,0,0


.ScreenName	dc.b	'Starting...',0
		even
.ScreenColors	dc.w	$0000,$0fff,$0bbb,$0555,$0f00,$05f0,$009f,$0fb0
		;dc.w	$0000,$0fff,$0aac,$0446,$05f0,$0160,$0f00,$0222
		dc.w	$0000,$0eec,$0c97,$0974,$004f,$00b0,$0f00,$0222

.ScreenMap	incbin	mission:level1/map2.8
		even

******************** Screen 9 *******************************
Screen9:		dc.l	.ScreenEnemies
		dc.l	.ScreenName
		dc.l	.ScreenColors
		dc.l	.ScreenMap
		dc.w	0

.ScreenEnemies	dc.l	.enemy1	;Nextenemy
		dc.l	Tintinhz	;Pointer to gfx
		dc.l	Tintinhz.mask	;Pointer to mask
		dc.l	.enemy_table0	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	3,3,1	;animation
		dc.w	0,0	;animation speed, counter
		dc.b	enemy_Type_Hurt,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	7	;Hight in pixels
		dc.w	256,64	;XPos,YPos
		dc.w	1,1	;XSpeed,YSpeed
		dc.w	0	;hits

.enemy_table0	dc.w	EN_MOVE,256,64
		dc.w	EN_SEEK,0,64
		dc.w	EN_JUMP,0,0

.enemy1		dc.l	.enemy2	;Nextenemy
		dc.l	Tintinhz	;Pointer to gfx
		dc.l	Tintinhz.mask	;Pointer to mask
		dc.l	.enemy_table1	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	3,3,1	;animation
		dc.w	0,0	;animation speed, counter
		dc.b	enemy_Type_Hurt,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	7	;Hight in pixels
		dc.w	224,80	;XPos,YPos
		dc.w	1,1	;XSpeed,YSpeed
		dc.w	0	;hits

.enemy_table1	dc.w	EN_MOVE,224,80
		dc.w	EN_SEEK,0,80
		dc.w	EN_JUMP,0,0

.enemy2		dc.l	.enemy4	;Nextenemy
		dc.l	Tintinhz	;Pointer to gfx
		dc.l	Tintinhz.mask	;Pointer to mask
		dc.l	.enemy_table2	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	3,3,1	;animation
		dc.w	0,0	;animation speed, counter
		dc.b	enemy_Type_Hurt,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	7	;Hight in pixels
		dc.w	192,96	;XPos,YPos
		dc.w	1,1	;XSpeed,YSpeed
		dc.w	0	;hits

.enemy_table2	dc.w	EN_MOVE,192,96
		dc.w	EN_SEEK,0,96
		dc.w	EN_JUMP,0,0

.enemy3		dc.l	.enemy4	;Nextenemy
		dc.l	Tintinhz	;Pointer to gfx
		dc.l	Tintinhz.mask	;Pointer to mask
		dc.l	.enemy_table3	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	3,3,1	;animation
		dc.w	0,0	;animation speed, counter
		dc.b	enemy_Type_Hurt,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	7	;Hight in pixels
		dc.w	160,112	;XPos,YPos
		dc.w	1,1	;XSpeed,YSpeed
		dc.w	0	;hits

.enemy_table3	dc.w	EN_MOVE,160,112
		dc.w	EN_SEEK,0,112
		dc.w	EN_JUMP,0,0

.enemy4		dc.l	.enemy6	;Nextenemy
		dc.l	Tintinhz	;Pointer to gfx
		dc.l	Tintinhz.mask	;Pointer to mask
		dc.l	.enemy_table4	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	3,3,1	;animation
		dc.w	0,0	;animation speed, counter
		dc.b	enemy_Type_Hurt,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	7	;Hight in pixels
		dc.w	128,128	;XPos,YPos
		dc.w	1,1	;XSpeed,YSpeed
		dc.w	0	;hits

.enemy_table4	dc.w	EN_MOVE,128,128
		dc.w	EN_SEEK,0,128
		dc.w	EN_JUMP,0,0

.enemy5		dc.l	.enemy6	;Nextenemy
		dc.l	Tintinhz	;Pointer to gfx
		dc.l	Tintinhz.mask	;Pointer to mask
		dc.l	.enemy_table5	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	3,3,1	;animation
		dc.w	0,0	;animation speed, counter
		dc.b	enemy_Type_Hurt,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	7	;Hight in pixels
		dc.w	96,144	;XPos,YPos
		dc.w	1,1	;XSpeed,YSpeed
		dc.w	0	;hits

.enemy_table5	dc.w	EN_MOVE,96,144
		dc.w	EN_SEEK,0,144
		dc.w	EN_JUMP,0,0

.enemy6		dc.l	.enemy7	;Nextenemy
		dc.l	Money	;Pointer to gfx
		dc.l	Money.mask	;Pointer to mask
		dc.l	0	;ptr to movetable
		dc.w	0	;tablecounter
		dc.w	0,4,4	;animation frames, speed
		dc.w	1,0	;animation
		dc.b	enemy_Type_Coin,200	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	6	;Hight in pixels
		dc.w	16,41	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits

.enemy7		dc.l	.enemy8	;Nextenemy
		dc.l	Money	;Pointer to gfx
		dc.l	Money.mask	;Pointer to mask
		dc.l	0	;ptr to movetable
		dc.w	0	;tablecounter
		dc.w	0,4,4	;animation frames, speed
		dc.w	1,0	;animation
		dc.b	enemy_Type_Coin,200	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	6	;Hight in pixels
		dc.w	32,41	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits

.enemy8		dc.l	.enemy8b	;Nextenemy
		dc.l	Money	;Pointer to gfx
		dc.l	Money.mask	;Pointer to mask
		dc.l	0	;ptr to movetable
		dc.w	0	;tablecounter
		dc.w	0,4,4	;animation frames, speed
		dc.w	1,0	;animation
		dc.b	enemy_Type_Coin,200	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	6	;Hight in pixels
		dc.w	48,41	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits

.enemy8b		dc.l	.enemy9	;Nextenemy
		dc.l	Money	;Pointer to gfx
		dc.l	Money.mask	;Pointer to mask
		dc.l	0	;ptr to movetable
		dc.w	0	;tablecounter
		dc.w	0,4,4	;animation frames, speed
		dc.w	1,0	;animation
		dc.b	enemy_Type_Coin,200	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	6	;Hight in pixels
		dc.w	64,41	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits

.enemy9		dc.l	.enemy10	;Nextenemy
		dc.l	Money	;Pointer to gfx
		dc.l	Money.mask	;Pointer to mask
		dc.l	0	;ptr to movetable
		dc.w	0	;tablecounter
		dc.w	0,4,4	;animation frames, speed
		dc.w	1,0	;animation
		dc.b	enemy_Type_Coin,200	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	6	;Hight in pixels
		dc.w	148,145	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits


.enemy10		dc.l	.enemy11	;Nextenemy
		dc.l	Money	;Pointer to gfx
		dc.l	Money.mask	;Pointer to mask
		dc.l	0	;ptr to movetable
		dc.w	0	;tablecounter
		dc.w	0,4,4	;animation frames, speed
		dc.w	1,0	;animation
		dc.b	enemy_Type_Coin,200	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	6	;Hight in pixels
		dc.w	40,185	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits

.enemy11		dc.l	.enemy12	;Nextenemy
		dc.l	ElectroLeft	;Pointer to gfx
		dc.l	ElectroLeft.mask	;Pointer to mask
		dc.l	.enemy_move11	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	0,1,2	;animation frames, speed value
		dc.w	0,0	;animation speed, counter
		dc.b	enemy_Type_Hurt,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	3	;Width in words inkl blitword
		dc.w	7	;Hight in pixels
		dc.w	144,151	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits

.enemy_move11	dc.w	EN_WAIT,40,0
		dc.w	EN_ANIM,0,1
		dc.w	EN_WAIT,40,0
		dc.w	EN_ANIM,1,3
		dc.w	EN_JUMP,0,0

.enemy12		dc.l	.enemy13	;Nextenemy
		dc.l	Spike	;Pointer to gfx
		dc.l	Spike.mask	;Pointer to mask
		dc.l	.enemy_move12	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	5,1,4	;animation (startframe,antal,speed)
		dc.w	0,0	;animation
		dc.b	enemy_Type_Hurt,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	6	;Hight in pixels
		dc.w	148,185	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits

.enemy_move12	dc.w	EN_WAIT,40,0
		dc.w	EN_ANIM,0,5
		dc.w	EN_WAIT,20,0
		dc.w	EN_ANIM,4,1
		dc.w	EN_WAIT,60,0		
		dc.w	EN_ANIM,0,1
		dc.w	EN_WAIT,60,0
		dc.w	EN_JUMP,0,0

.enemy13		dc.l	0	;Nextenemy
		dc.l	Rope	;Pointer to gfx
		dc.l	Rope.mask	;Pointer to mask
		dc.l	0	;ptr to movetable
		dc.w	0	;tablecounter
		dc.w	0,0,0	;animation frames, speed
		dc.w	0,0	;animation
		dc.b	enemy_Type_FollowY,-4	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	12	;Hight in pixels
		dc.w	52,172	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits

.ScreenName	dc.b	'Starting...',0
		even
.ScreenColors
		dc.w	$0000,$0fff,$0bbb,$0555,$0f00,$05f0,$009f,$0fb0
		dc.w	$0000,$0fff,$0aac,$0446,$0ff0,$0f70,$0f00,$0222
		;dc.w	$0000,$0fff,$0bbb,$0555,$0f00,$05f0,$009f,$0fb0
		;dc.w	$0000,$0fff,$0aac,$0446,$05f0,$0160,$0f00,$0222
.ScreenMap	incbin	mission:level1/map2.9
		even

******************** Screen 10 *******************************
Screen10:		dc.l	.ScreenEnemies
		dc.l	.ScreenName
		dc.l	.ScreenColors
		dc.l	.ScreenMap
		dc.w	0

.ScreenEnemies	dc.l	.enemy1	;Nextenemy
		dc.l	Kula	;Pointer to gfx
		dc.l	Kula.mask	;Pointer to mask
		dc.l	.enemy_move0	;ptr to movetable
		dc.w	0	;tablecounter
		dc.w	0,10,2	;startframe,antal, speed
		dc.w	0,0	;animation
		dc.b	enemy_Type_Hurt,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	9	;Hight in pixels
		dc.w	150,150	;XPos,YPos
		dc.w	1,1	;XSpeed,YSpeed
		dc.w	10	;hits
.enemy_move0	dc.w	EN_SEEK,150,150
		dc.w	EN_SEEK,176,150
		dc.w	EN_SEEK,176,163
		dc.w	EN_SEEK,150,163
		dc.w	EN_JUMP,0,0

.enemy1		dc.l	.enemy2	;Nextenemy
		dc.l	Kula	;Pointer to gfx
		dc.l	Kula.mask	;Pointer to mask
		dc.l	.enemy_move1	;ptr to movetable
		dc.w	0	;tablecounter
		dc.w	0,10,2	;startframe,antal, speed
		dc.w	0,0	;animation
		dc.b	enemy_Type_Hurt,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	9	;Hight in pixels
		dc.w	46,126	;XPos,YPos
		dc.w	1,1	;XSpeed,YSpeed
		dc.w	10	;hits
.enemy_move1	dc.w	EN_SEEK,46,126
		dc.w	EN_SEEK,72,126
		dc.w	EN_SEEK,72,139
		dc.w	EN_SEEK,46,139
		dc.w	EN_JUMP,0,0

.enemy2		dc.l	.enemy3	;Nextenemy
		dc.l	Kula	;Pointer to gfx
		dc.l	Kula.mask	;Pointer to mask
		dc.l	.enemy_move2	;ptr to movetable
		dc.w	0	;tablecounter
		dc.w	0,10,2	;startframe,antal, speed
		dc.w	0,0	;animation
		dc.b	enemy_Type_Hurt,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	9	;Hight in pixels
		dc.w	262,62	;XPos,YPos
		dc.w	1,1	;XSpeed,YSpeed
		dc.w	10	;hits
.enemy_move2	dc.w	EN_SEEK,262,62
		dc.w	EN_SEEK,288,62
		dc.w	EN_SEEK,288,75
		dc.w	EN_SEEK,262,75
		dc.w	EN_JUMP,0,0

.enemy3		dc.l	.enemy4	;Nextenemy
		dc.l	Spike	;Pointer to gfx
		dc.l	Spike.mask	;Pointer to mask
		dc.l	.enemy_move3	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	5,1,4	;animation (startframe,antal,speed)
		dc.w	0,0	;animation
		dc.b	enemy_Type_Hurt,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	6	;Hight in pixels
		dc.w	154,81	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits

.enemy_move3	dc.w	EN_WAIT,10,0
		dc.w	EN_ANIM,0,5
		dc.w	EN_WAIT,20,0
		dc.w	EN_ANIM,4,1
		dc.w	EN_WAIT,60,0		
		dc.w	EN_ANIM,0,1
		dc.w	EN_WAIT,60,0
		dc.w	EN_JUMP,0,0

.enemy4		dc.l	.enemy5	;Nextenemy
		dc.l	Spike	;Pointer to gfx
		dc.l	Spike.mask	;Pointer to mask
		dc.l	.enemy_move4	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	5,1,4	;animation (startframe,antal,speed)
		dc.w	0,0	;animation
		dc.b	enemy_Type_Hurt,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	6	;Hight in pixels
		dc.w	162,73	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits

.enemy_move4	dc.w	EN_WAIT,12,0
		dc.w	EN_ANIM,0,5
		dc.w	EN_WAIT,20,0
		dc.w	EN_ANIM,4,1
		dc.w	EN_WAIT,60,0		
		dc.w	EN_ANIM,0,1
		dc.w	EN_WAIT,60,0
		dc.w	EN_JUMP,0,0

.enemy5		dc.l	.enemy6	;Nextenemy
		dc.l	Spike	;Pointer to gfx
		dc.l	Spike.mask	;Pointer to mask
		dc.l	.enemy_move5	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	5,1,4	;animation (startframe,antal,speed)
		dc.w	0,0	;animation
		dc.b	enemy_Type_Hurt,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	6	;Hight in pixels
		dc.w	170,73	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits

.enemy_move5	dc.w	EN_WAIT,14,0
		dc.w	EN_ANIM,0,5
		dc.w	EN_WAIT,20,0
		dc.w	EN_ANIM,4,1
		dc.w	EN_WAIT,60,0
		dc.w	EN_ANIM,0,1
		dc.w	EN_WAIT,60,0
		dc.w	EN_JUMP,0,0

.enemy6		dc.l	.enemy7	;Nextenemy
		dc.l	Spike	;Pointer to gfx
		dc.l	Spike.mask	;Pointer to mask
		dc.l	.enemy_move6	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	5,1,4	;animation (startframe,antal,speed)
		dc.w	0,0	;animation
		dc.b	enemy_Type_Hurt,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	6	;Hight in pixels
		dc.w	218,73	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits

.enemy_move6	dc.w	EN_WAIT,16,0
		dc.w	EN_ANIM,0,5
		dc.w	EN_WAIT,20,0
		dc.w	EN_ANIM,4,1
		dc.w	EN_WAIT,60,0
		dc.w	EN_ANIM,0,1
		dc.w	EN_WAIT,60,0
		dc.w	EN_JUMP,0,0

.enemy7		dc.l	.enemy8	;Nextenemy
		dc.l	Spike	;Pointer to gfx
		dc.l	Spike.mask	;Pointer to mask
		dc.l	.enemy_move7	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	5,1,4	;animation (startframe,antal,speed)
		dc.w	0,0	;animation
		dc.b	enemy_Type_Hurt,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	6	;Hight in pixels
		dc.w	224,73	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits

.enemy_move7	dc.w	EN_WAIT,18,0
		dc.w	EN_ANIM,0,5
		dc.w	EN_WAIT,20,0
		dc.w	EN_ANIM,4,1
		dc.w	EN_WAIT,60,0
		dc.w	EN_ANIM,0,1
		dc.w	EN_WAIT,60,0
		dc.w	EN_JUMP,0,0

.enemy8		dc.l	.enemy9	;Nextenemy
		dc.l	Spike	;Pointer to gfx
		dc.l	Spike.mask	;Pointer to mask
		dc.l	.enemy_move8	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	5,1,4	;animation (startframe,antal,speed)
		dc.w	0,0	;animation
		dc.b	enemy_Type_Hurt,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	6	;Hight in pixels
		dc.w	234,81	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits

.enemy_move8	dc.w	EN_WAIT,20,0
		dc.w	EN_ANIM,0,5
		dc.w	EN_WAIT,20,0
		dc.w	EN_ANIM,4,1
		dc.w	EN_WAIT,60,0
		dc.w	EN_ANIM,0,1
		dc.w	EN_WAIT,60,0
		dc.w	EN_JUMP,0,0

.enemy9		dc.l	.enemy10	;Nextenemy
		dc.l	Money	;Pointer to gfx
		dc.l	Money.mask	;Pointer to mask
		dc.l	0	;ptr to movetable
		dc.w	0	;tablecounter
		dc.w	0,4,4	;animation frames, speed
		dc.w	1,0	;animation
		dc.b	enemy_Type_Coin,200	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	6	;Hight in pixels
		dc.w	182,78	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits

.enemy10		dc.l	.enemy11	;Nextenemy
		dc.l	Money	;Pointer to gfx
		dc.l	Money.mask	;Pointer to mask
		dc.l	0	;ptr to movetable
		dc.w	0	;tablecounter
		dc.w	0,4,4	;animation frames, speed
		dc.w	1,0	;animation
		dc.b	enemy_Type_Coin,200	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	6	;Hight in pixels
		dc.w	202,78	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits

.enemy11		dc.l	0	;Nextenemy
		dc.l	PowerUps	;Pointer to gfx
		dc.l	PowerUps.mask	;Pointer to mask
		dc.l	.enemy_move11	;ptr to movetable
		dc.w	0	;tablecounter
		dc.w	0,0,0	;animation frames, speed
		dc.w	0,0	;animation
		dc.b	enemy_Type_Health,1	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	13	;Hight in pixels
		dc.w	190,75	;XPos,YPos
		dc.w	1,1	;XSpeed,YSpeed
		dc.w	0	;hits

.enemy_move11	dc.w	EN_SEEK,188,75
		dc.w	EN_SEEK,188,85
		dc.w	EN_JUMP,0,0

.ScreenName	dc.b	'Starting...',0
		even
.ScreenColors	dc.w	$0000,$0fff,$0bbb,$0555,$0f00,$05f0,$009f,$0fb0
		dc.w	$0000,$0fff,$0aac,$0446,$05f0,$0160,$0f00,$0222
.ScreenMap	incbin	mission:level1/map2.10
		even

******************** Screen 11 *******************************
Screen11:		dc.l	.ScreenEnemies
		dc.l	.ScreenName
		dc.l	.ScreenColors
		dc.l	.ScreenMap
		dc.w	0

.ScreenEnemies	dc.l	.enemy1	;Nextenemy
		dc.l	Kludge	;Pointer to gfx
		dc.l	Kludge.mask	;Pointer to mask
		dc.l	.enemy_table0	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	0,14,2	;animation
		dc.w	0,0	;animation speed, counter
		dc.b	enemy_Type_Enemy,100	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	16	;Hight in pixels
		dc.w	160,96	;XPos,YPos
		dc.w	1,1	;XSpeed,YSpeed
		dc.w	4	;hits

.enemy_table0	dc.w	EN_SETMUSPOS,1,0
		dc.w	EN_SETMUSPOS,2,24

		dc.w	EN_SEEK,160+7,096+3
		dc.w	EN_SEEK,256+6,064+5
		dc.w	EN_SEEK,256+7,128+3
		dc.w	EN_SEEK,064+4,064+4
		dc.w	EN_SEEK,160+3,100+9
		dc.w	EN_SEEK,064+1,128+8
		dc.w	EN_SEEK,256+4,160+6
		dc.w	EN_SEEK,064+7,128+4
		dc.w	EN_SEEK,064+6,128+5
		dc.w	EN_JUMP,12,0

.enemy1		dc.l	.enemy2	;Nextenemy
		dc.l	Kludge	;Pointer to gfx
		dc.l	Kludge.mask	;Pointer to mask
		dc.l	.enemy_table1	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	0,14,2	;animation
		dc.w	1,0	;animation speed, counter
		dc.b	enemy_Type_Enemy,100	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	16	;Hight in pixels
		dc.w	160,96	;XPos,YPos
		dc.w	1,1	;XSpeed,YSpeed
		dc.w	4	;hits

.enemy_table1	dc.w	EN_SEEK,160+15,096+14
		dc.w	EN_SEEK,256+15,064+15
		dc.w	EN_SEEK,256+17,128+16
		dc.w	EN_SEEK,064+13,064+18
		dc.w	EN_SEEK,160+16,100+16
		dc.w	EN_SEEK,064+13,128+17
		dc.w	EN_SEEK,256+16,160+19
		dc.w	EN_SEEK,064+16,128+18
		dc.w	EN_SEEK,064+13,128+13
		dc.w	EN_JUMP,0,0

.enemy2		dc.l	.enemy3	;Nextenemy
		dc.l	Kludge	;Pointer to gfx
		dc.l	Kludge.mask	;Pointer to mask
		dc.l	.enemy_table2	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	0,14,2	;animation
		dc.w	2,0	;animation speed, counter
		dc.b	enemy_Type_Enemy,100	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	16	;Hight in pixels
		dc.w	160,96	;XPos,YPos
		dc.w	1,1	;XSpeed,YSpeed
		dc.w	4	;hits

.enemy_table2	dc.w	EN_SEEK,160-8,096+5
		dc.w	EN_SEEK,256-6,064+7
		dc.w	EN_SEEK,256-7,128+9
		dc.w	EN_SEEK,064-4,064+6
		dc.w	EN_SEEK,160-2,100+4
		dc.w	EN_SEEK,064-7,128+7
		dc.w	EN_SEEK,256-9,160+9
		dc.w	EN_SEEK,064-5,128+0
		dc.w	EN_SEEK,064-6,128+6
		dc.w	EN_JUMP,0,0

.enemy3		dc.l	.enemy4	;Nextenemy
		dc.l	Kludge	;Pointer to gfx
		dc.l	Kludge.mask	;Pointer to mask
		dc.l	.enemy_table3	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	0,14,2	;animation
		dc.w	3,0	;animation speed, counter
		dc.b	enemy_Type_Enemy,100	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	16	;Hight in pixels
		dc.w	160,96	;XPos,YPos
		dc.w	1,1	;XSpeed,YSpeed
		dc.w	4	;hits

.enemy_table3	dc.w	EN_SEEK,160+12,096-9
		dc.w	EN_SEEK,256+22,064-8
		dc.w	EN_SEEK,256+6,128-5
		dc.w	EN_SEEK,064+6,064-10
		dc.w	EN_SEEK,160+6,100-9
		dc.w	EN_SEEK,064+1,128-8
		dc.w	EN_SEEK,256+3,160-6
		dc.w	EN_SEEK,064+4,128-6
		dc.w	EN_SEEK,064+7,128-5
		dc.w	EN_JUMP,0,0

.enemy4		dc.l	.enemy5	;Nextenemy
		dc.l	Kludge	;Pointer to gfx
		dc.l	Kludge.mask	;Pointer to mask
		dc.l	.enemy_table4	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	0,14,2	;animation
		dc.w	4,0	;animation speed, counter
		dc.b	enemy_Type_Enemy,100	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	16	;Hight in pixels
		dc.w	160,96	;XPos,YPos
		dc.w	1,1	;XSpeed,YSpeed
		dc.w	4	;hits

.enemy_table4	dc.w	EN_SEEK,160-2,096-4
		dc.w	EN_SEEK,256-4,064-5
		dc.w	EN_SEEK,256-9,128-7
		dc.w	EN_SEEK,064-7,064-3
		dc.w	EN_SEEK,160-6,100-7
		dc.w	EN_SEEK,064-4,128-5
		dc.w	EN_SEEK,256-7,160-7
		dc.w	EN_SEEK,064-3,128-4
		dc.w	EN_SEEK,064-6,128-5
		dc.w	EN_JUMP,0,0

.enemy5		dc.l	.enemy6	;Nextenemy
		dc.l	Kludge	;Pointer to gfx
		dc.l	Kludge.mask	;Pointer to mask
		dc.l	.enemy_table5	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	0,14,2	;animation
		dc.w	5,0	;animation speed, counter
		dc.b	enemy_Type_Enemy,100	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	16	;Hight in pixels
		dc.w	160,96	;XPos,YPos
		dc.w	1,1	;XSpeed,YSpeed
		dc.w	4	;hits

.enemy_table5	dc.w	EN_SEEK,160,096
		dc.w	EN_SEEK,256,064
		dc.w	EN_SEEK,256,128
		dc.w	EN_SEEK,064,064
		dc.w	EN_SEEK,160,100
		dc.w	EN_SEEK,064,128
		dc.w	EN_SEEK,256,160
		dc.w	EN_SEEK,064,128
		dc.w	EN_SEEK,064,128
		dc.w	EN_JUMP,0,0

.enemy6		dc.l	.enemy7	;Nextenemy
		dc.l	Kludge	;Pointer to gfx
		dc.l	Kludge.mask	;Pointer to mask
		dc.l	.enemy_table6	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	0,14,2	;animation
		dc.w	6,0	;animation speed, counter
		dc.b	enemy_Type_Enemy,100	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	16	;Hight in pixels
		dc.w	160,96	;XPos,YPos
		dc.w	1,1	;XSpeed,YSpeed
		dc.w	4	;hits

.enemy_table6	dc.w	EN_SEEK,160-3,096+3
		dc.w	EN_SEEK,256+5,064-5
		dc.w	EN_SEEK,256-0,128+8
		dc.w	EN_SEEK,064+9,064-6
		dc.w	EN_SEEK,160-8,100+3
		dc.w	EN_SEEK,064+6,128-5
		dc.w	EN_SEEK,256-5,160+7
		dc.w	EN_SEEK,064+4,128-6
		dc.w	EN_SEEK,064-5,128+3
		dc.w	EN_JUMP,0,0

.enemy7		dc.l	.enemy8	;Nextenemy
		dc.l	Kludge	;Pointer to gfx
		dc.l	Kludge.mask	;Pointer to mask
		dc.l	.enemy_table7	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	0,14,2	;animation
		dc.w	7,0	;animation speed, counter
		dc.b	enemy_Type_Enemy,100	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	16	;Hight in pixels
		dc.w	160,96	;XPos,YPos
		dc.w	1,1	;XSpeed,YSpeed
		dc.w	4	;hits

.enemy_table7	dc.w	EN_SEEK,160+3,096-6
		dc.w	EN_SEEK,256-3,064+6
		dc.w	EN_SEEK,256+4,128-8
		dc.w	EN_SEEK,064-8,064+4
		dc.w	EN_SEEK,160+5,100-7
		dc.w	EN_SEEK,064-3,128+4
		dc.w	EN_SEEK,256+7,160-3
		dc.w	EN_SEEK,064-3,128+5
		dc.w	EN_SEEK,064+2,128-8
		dc.w	EN_JUMP,0,0

.enemy8		dc.l	.enemy9	;Nextenemy
		dc.l	Kludge	;Pointer to gfx
		dc.l	Kludge.mask	;Pointer to mask
		dc.l	.enemy_table8	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	0,14,2	;animation
		dc.w	8,0	;animation speed, counter
		dc.b	enemy_Type_Enemy,100	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	16	;Hight in pixels
		dc.w	160,96	;XPos,YPos
		dc.w	1,1	;XSpeed,YSpeed
		dc.w	4	;hits

.enemy_table8	dc.w	EN_SEEK,160-7,096+0
		dc.w	EN_SEEK,256+4,064-8
		dc.w	EN_SEEK,256+5,128-9
		dc.w	EN_SEEK,064-4,064+8
		dc.w	EN_SEEK,160+6,100-8
		dc.w	EN_SEEK,064+5,128-7
		dc.w	EN_SEEK,256-8,160+6
		dc.w	EN_SEEK,064+5,128-3
		dc.w	EN_SEEK,064+5,128-5
		dc.w	EN_JUMP,0,0

.enemy9		dc.l	.enemy10	;Nextenemy
		dc.l	Kludge	;Pointer to gfx
		dc.l	Kludge.mask	;Pointer to mask
		dc.l	.enemy_table9	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	0,14,2	;animation
		dc.w	9,0	;animation speed, counter
		dc.b	enemy_Type_Enemy,100	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	16	;Hight in pixels
		dc.w	160,96	;XPos,YPos
		dc.w	1,1	;XSpeed,YSpeed
		dc.w	4	;hits

.enemy_table9	dc.w	EN_SEEK,160-16,096-12
		dc.w	EN_SEEK,256-17,064-12
		dc.w	EN_SEEK,256-13,128-14
		dc.w	EN_SEEK,064-16,064-14
		dc.w	EN_SEEK,160-17,100-19
		dc.w	EN_SEEK,064-15,128-18
		dc.w	EN_SEEK,256-13,160-17
		dc.w	EN_SEEK,064-14,128-15
		dc.w	EN_SEEK,064-12,128-14
		dc.w	EN_JUMP,0,0

.enemy10		dc.l	.enemy11	;Nextenemy
		dc.l	Kludge	;Pointer to gfx
		dc.l	Kludge.mask	;Pointer to mask
		dc.l	.enemy_table9	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	0,14,2	;animation
		dc.w	0,0	;animation speed, counter
		dc.b	enemy_Type_Enemy,100	;enemytype,enemytypedata
		dc.b	10,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	16	;Hight in pixels
		dc.w	160,96	;XPos,YPos
		dc.w	1,1	;XSpeed,YSpeed
		dc.w	4	;hits

.enemy_table10	dc.w	EN_SEEK,160-24,096+25
		dc.w	EN_SEEK,256-26,064+28
		dc.w	EN_SEEK,256-27,128+25
		dc.w	EN_SEEK,064-23,064+25
		dc.w	EN_SEEK,160-27,100+28
		dc.w	EN_SEEK,064-23,128+25
		dc.w	EN_SEEK,256-24,160+23
		dc.w	EN_SEEK,064-24,128+28
		dc.w	EN_SEEK,064-24,128+25
		dc.w	EN_JUMP,0,0

.enemy11		dc.l	0	;Nextenemy
		dc.l	Door	;Pointer to gfx
		dc.l	Door.mask	;Pointer to mask
		dc.l	.enemy11_move	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	0,2,4	;animationframes, speed
		dc.w	0,0	;animation 
		dc.b	enemy_Type_Hurt,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	24	;Hight in pixels
		dc.w	320-8,200-32	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits

.enemy11_move	dc.w	EN_WAITKILLS,11,0
		dc.w	EN_SETMUSPOS,1,0		******************************************TEST!!!!!
		dc.w	EN_SETMUSPOS,2,39		******************************************TEST!!!!!
		dc.w	EN_KILL,0,0
		dc.w	EN_END,0,0



.ScreenName	dc.b	'Starting...',0
		even
.ScreenColors
		dc.w	$0000,$0fff,$0bbb,$0555,$0f00,$05f0,$009f,$0fb0
		dc.w	$0000,$0ffa,$0dd8,$0bb6,$0994,$0763,$0441,$0222
		;dc.w	$0000,$0fff,$0aac,$0446,$05f0,$0160,$0f00,$0222
.ScreenMap	incbin	mission:level1/map2.11
		even




******************** Screen 12 *******************************
Screen12:		dc.l	.ScreenEnemies
		dc.l	.ScreenName
		dc.l	.ScreenColors
		dc.l	.ScreenMap
		dc.w	0

.ScreenEnemies	dc.l	.tango2	;Nextenemy
		dc.l	Tango	;Pointer to gfx
		dc.l	Tango.mask	;Pointer to mask
		dc.l	.enemy_table1	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	0,5,4	;animation
		dc.w	0,0	;animation speed, counter
		dc.b	enemy_Type_Dummy,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	3	;Width in words inkl blitword
		dc.w	27	;Hight in pixels
		dc.w	200,117	;XPos,YPos
		dc.w	1,1	;XSpeed,YSpeed
		dc.w	0	;hits

.enemy_table1
		dc.w	EN_ANIM,5,5
		dc.w	EN_SEEK,100,117

		dc.w	EN_ANIM,10,4
		dc.w	EN_WAIT,16,0

		dc.w	EN_ANIM,0,5
		dc.w	EN_SEEK,200,117

		dc.w	EN_ANIM,14,4
		dc.w	EN_WAIT,16,0

		dc.w	EN_JUMP,0,0

.tango2		dc.l	.tango3	;Nextenemy
		dc.l	Tango2	;Pointer to gfx
		dc.l	Tango2.mask	;Pointer to mask
		dc.l	0	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	0,2,8	;animation
		dc.w	0,0	;animation speed, counter
		dc.b	enemy_Type_Dummy,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	23	;Hight in pixels
		dc.w	300,64-16	;XPos,YPos
		dc.w	1,1	;XSpeed,YSpeed
		dc.w	0	;hits

.tango3		dc.l	.hooray	;Nextenemy
		dc.l	Tango3	;Pointer to gfx
		dc.l	Tango3.mask	;Pointer to mask
		dc.l	0	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	0,4,4	;animation
		dc.w	0,0	;animation speed, counter
		dc.b	enemy_Type_Dummy,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	3	;Width in words inkl blitword
		dc.w	33	;Hight in pixels
		dc.w	40,112	;XPos,YPos
		dc.w	1,1	;XSpeed,YSpeed
		dc.w	0	;hits

.hooray		dc.l	0	;Nextenemy
		dc.l	Hooray	;Pointer to gfx
		dc.l	Hooray.mask	;Pointer to mask
		dc.l	.kuken	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	0,0,0	;animation
		dc.w	0,0	;animation speed, counter
		dc.b	enemy_Type_Dummy,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	176/16	;Width in words inkl blitword
		dc.w	13	;Hight in pixels
		dc.w	64,24	;XPos,YPos
		dc.w	1,1	;XSpeed,YSpeed
		dc.w	0	;hits

.kuken		dc.w	EN_SEEK,64,14
		dc.w	EN_SEEK,64,24
		dc.w	EN_JUMP,0,0

.ScreenName	dc.b	'Starting...',0
		even
.ScreenColors	dc.w	$0000,$0fff,$0bbb,$0555,$0f00,$05f0,$009f,$0fb0
		dc.w	$0000,$0fff,$099b,$0446,$008f,$0fac,$0f00,$0222
.ScreenMap	incbin	mission:level1/map2.12
		even

Level1_gfx:	incbin	mission:level1/background1.r

		Section	grafik,data_c
Tango:		incbin	mission:level1/tango.r
Tango.mask:	incbin	mission:level1/tango.mask
Tango2:		incbin	mission:level1/tango4.r
Tango2.mask:	incbin	mission:level1/tango4.mask
Tango3:		incbin	mission:level1/tango5.r
Tango3.mask:	incbin	mission:level1/tango5.mask
Hooray:		incbin	mission:level1/hooray.r
Hooray.mask:	incbin	mission:level1/hooray.mask
Elevator:		incbin	mission:level1/elevator.r
Elevator.mask:	incbin	mission:level1/elevator.mask
Drip:		incbin	mission:level1/drip.r
Drip.mask:	incbin	mission:level1/drip.mask
ElectroDown:	incbin	mission:level1/electrodown.r
ElectroDown.mask:	incbin	mission:level1/electrodown.mask
ElectroUp:	incbin	mission:level1/electroup.r
ElectroUp.mask:	incbin	mission:level1/electroup.mask
ElectroLeft:	incbin	mission:level1/electroleft.r
ElectroLeft.mask:	incbin	mission:level1/electroleft.mask
ElectroRight:	incbin	mission:level1/electroright.r
ElectroRight.mask:	incbin	mission:level1/electroright.mask
SpInvader:	incbin	mission:level1/spinvader.r
SpInvader.mask:	incbin	mission:level1/spinvader.mask
Monitor:		incbin	mission:level1/monitor.r
Monitor.mask:	incbin	mission:level1/monitor.mask
Fire:		incbin	mission:level1/fire.r
Fire.mask:	incbin	mission:level1/fire.mask
Sawblade:		incbin	mission:level1/sawblade.r
Sawblade.mask:	incbin	mission:level1/sawblade.mask
Saw:		incbin	mission:level1/saw.r
Saw.mask:		incbin	mission:level1/saw.mask
Tintinhz:		incbin	mission:level1/tintinhz.r
Tintinhz.mask:	incbin	mission:level1/tintinhz.mask
Tintinvt:		incbin	mission:level1/tintinvt.r
Tintinvt.mask:	incbin	mission:level1/tintinvt.mask
Money:		incbin	mission:level1/Money.r
Money.mask:	incbin	mission:level1/Money.mask
Ship:		incbin	mission:level1/ship.r
Ship.mask:	incbin	mission:level1/ship.mask
Spike:		incbin	mission:level1/spike.r
Spike.mask:	incbin	mission:level1/spike.mask
ScubaRob:		incbin	mission:level1/scubarob.r
ScubaRob.mask:	incbin	mission:level1/scubarob.mask
Trollie:		incbin	mission:level1/trollie.r
Trollie.mask:	incbin	mission:level1/trollie.mask
SkruvRob:		incbin	mission:level1/skruvrob.r
SkruvRob.mask:	incbin	mission:level1/skruvrob.mask
Drip2:		incbin	mission:level1/drip2.r
Drip2.mask:	incbin	mission:level1/drip2.mask
Pil:		incbin	mission:level1/pil.r
Pil.mask:		incbin	mission:level1/pil.mask
Stomper:		incbin	mission:level1/stomper.r
Stomper.mask:	incbin	mission:level1/stomper.mask
Roofer:		incbin	mission:level1/roofer.r
Roofer.mask:	incbin	mission:level1/roofer.mask
Fallgubb:		incbin	mission:level1/fallgubb.r
Fallgubb.mask:	incbin	mission:level1/fallgubb.mask
PowerUps:		incbin	mission:level1/powerups.r
PowerUps.mask:	incbin	mission:level1/powerups.mask
Rope:		incbin	mission:level1/rope.r
Rope.mask:	incbin	mission:level1/rope.mask
Guard:		incbin	mission:level1/guard.r
Guard.mask:	incbin	mission:level1/guard.mask
ByggGubb1:	incbin	mission:level1/bygggubb1.r
ByggGubb1.mask:	incbin	mission:level1/bygggubb1.mask
ByggGubb2:	incbin	mission:level1/bygggubb2.r
ByggGubb2.mask:	incbin	mission:level1/bygggubb2.mask
ByggGubb3:	incbin	mission:level1/bygggubb3.r
ByggGubb3.mask:	incbin	mission:level1/bygggubb3.mask
ByggGubb4:	incbin	mission:level1/bygggubb4.r
ByggGubb4.mask:	incbin	mission:level1/bygggubb4.mask
ByggGubb5:	incbin	mission:level1/bygggubb5.r
ByggGubb5.mask:	incbin	mission:level1/bygggubb5.mask
ByggGubb6:	incbin	mission:level1/bygggubb6.r
ByggGubb6.mask:	incbin	mission:level1/bygggubb6.mask
Kula:		incbin	mission:level1/kula.r
Kula.mask:	incbin	mission:level1/kula.mask
Kludge:		incbin	mission:level1/kludge.r
Kludge.mask:	incbin	mission:level1/kludge.mask
Door:		incbin	mission:level1/door.r
Door.mask:	incbin	mission:level1/door.mask


*****************************************************
MusicData:	incbin	mission:p61.level2
MusicSamples:	incbin	mission:smp.level2
