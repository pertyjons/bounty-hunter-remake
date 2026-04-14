* Structs for level 1

		OUTPUT	mission:level1.1.dat
		include	mission:mission.i
		section	levelstruct,data

TOP:		move.l	#Level1,d0
		rts
		even

Level1:		dc.l	Level1_gfx	;pointer to backgound grafix
		dc.l	Screens
		dc.l	LevelName
		dc.l	MusicData
		dc.l	MusicSamples
		dc.l	3		;startlevel 3	;StartScreen-1
		dc.w	3,3		;xsize,ysize
		dc.w	200,160		;xstart,ystart
		dc.w	30000		;time

Screens:		dc.l	Screen1,Screen2,Screen3
		dc.l	Screen4,Screen5,Screen6
		dc.l	Screen7,Screen8,Screen9

LevelName:	dc.b	'First Level',0
		dc.b	'$VER: Level 1 of BountyHunter 1.0 demo 29 sept 1996 © DeadZoft',0
		dcb.b	700,$ff
		even

******************** Screen 1 *******************************
Screen1:		dc.l	.ScreenEnemies
		dc.l	.ScreenName
		dc.l	.ScreenColors
		dc.l	.ScreenMap
		dc.w	0

.ScreenEnemies	dc.l	.enemy1	;Nextenemy
		dc.l	Money	;Pointer to gfx
		dc.l	Money.mask	;Pointer to mask
		dc.l	0	;ptr to movetable
		dc.w	0	;tablecounter
		dc.w	0,4,4	;animation frames, speed
		dc.w	0,0	;animation
		dc.b	enemy_Type_Coin,200	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	6	;Hight in pixels
		dc.w	217,42	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits

.enemy1		dc.l	.enemy2	;Nextenemy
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
		dc.w	233,42	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits

.enemy2		dc.l	.enemy3	;Nextenemy
		dc.l	Money	;Pointer to gfx
		dc.l	Money.mask	;Pointer to mask
		dc.l	0	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	0,4,4	;animation frames, speed
		dc.w	2,0	;animation
		dc.b	enemy_Type_Coin,200	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	6	;Hight in pixels
		dc.w	249,42	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits

.enemy3		dc.l	.enemy4	;Nextenemy
		dc.l	Money	;Pointer to gfx
		dc.l	Money.mask	;Pointer to mask
		dc.l	0	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	4,4,4	;animation frames, speed
		dc.w	3,0	;animation
		dc.b	enemy_Type_Coin,250	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	6	;Hight in pixels
		dc.w	265,42	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits

.enemy4		dc.l	.enemy5	;Nextenemy
		dc.l	Money	;Pointer to gfx
		dc.l	Money.mask	;Pointer to mask
		dc.l	0	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	4,4,4	;animation frames, speed
		dc.w	0,0	;animation
		dc.b	enemy_Type_Coin,250	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	6	;Hight in pixels
		dc.w	281,42	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits

.enemy5		dc.l	.enemy6	;Nextenemy
		dc.l	PowerUps	;Pointer to gfx
		dc.l	PowerUps.mask	;Pointer to mask
		dc.l	.enemy_move5	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	0,0,0	;animation frames, speed
		dc.w	0,0	;animation
		dc.b	enemy_Type_Health,1 ;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	13	;Hight in pixels
		dc.w	10,180	;XPos,YPos
		dc.w	0,1	;XSpeed,YSpeed
		dc.w	0	;hits
.enemy_move5	dc.w	EN_SEEK,10,180
		dc.w	EN_SEEK,10,172
		dc.w	EN_JUMP,0,0

.enemy6		dc.l	.enemy7	;Nextenemy
		dc.l	SkruvRob	;Pointer to gfx
		dc.l	SkruvRob.mask	;Pointer to mask
		dc.l	.enemy_move6	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	0,3,2	;animation frames, speed
		dc.w	0,0	;animation
		dc.b	enemy_Type_Enemy,100	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	4	;Width in words inkl blitword
		dc.w	22	;Hight in pixels
		dc.w	61,142	;XPos,YPos
		dc.w	2,0	;XSpeed,YSpeed
		dc.w	10	;hits
.enemy_move6	dc.w	EN_ANIM,0,3
		dc.w	EN_SEEK,233,142
		dc.w	EN_ANIM,3,12
		dc.w	EN_WAIT,24,0
		dc.w	EN_ANIM,15,3
		dc.w	EN_SEEK,7,142
		dc.w	EN_ANIM,18,12
		dc.w	EN_WAIT,24,0
		dc.w	EN_JUMP,0,0

.enemy7		dc.l	.enemy8	;Nextenemy
		dc.l	SkruvRob	;Pointer to gfx
		dc.l	SkruvRob.mask	;Pointer to mask
		dc.l	.enemy_move7	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	15,3,2	;animation frames, speed
		dc.w	0,0	;animation
		dc.b	enemy_Type_Enemy,100	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	4	;Width in words inkl blitword
		dc.w	22	;Hight in pixels
		dc.w	21,174	;XPos,YPos
		dc.w	2,0	;XSpeed,YSpeed
		dc.w	10	;hits
.enemy_move7	dc.w	EN_ANIM,15,3
		dc.w	EN_SEEK,7,174
		dc.w	EN_ANIM,18,12
		dc.w	EN_WAIT,24,0
		dc.w	EN_ANIM,0,3
		dc.w	EN_SEEK,233,174
		dc.w	EN_ANIM,3,12
		dc.w	EN_WAIT,24,0
		dc.w	EN_JUMP,0,0

.enemy8		dc.l	.enemy9	;Nextenemy
		dc.l	Rope	;Pointer to gfx
		dc.l	Rope.mask	;Pointer to mask
		dc.l	0	;ptr to movetable
		dc.w	0	;tablecounter
		dc.w	0,0,0	;animation frames, speed
		dc.w	0,0	;animation
		dc.b	enemy_Type_FollowY,-4	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	100	;Hight in pixels
		dc.w	298,100	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits

.enemy9		dc.l	.enemy10	;Nextenemy
		dc.l	Drip2	;Pointer to gfx
		dc.l	Drip2.mask	;Pointer to mask
		dc.l	.enemy_move9	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	0,10,2	;animation frames, speed
		dc.w	0,0	;animation
		dc.b	enemy_Type_Hurt,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	16	;Hight in pixels
		dc.w	72,8	;XPos,YPos
		dc.w	0,1	;XSpeed,YSpeed
		dc.w	0	;hits
.enemy_move9	dc.w	EN_MOVE,72,8
		dc.w	EN_ANIM,0,1
		dc.w	EN_WAIT,60,0
		dc.w	EN_ANIM,0,11
		dc.w	EN_WAIT,2*10,0 ;antal frames * speed
		dc.w	EN_ANIM,11,1
		dc.w	EN_SEEK,72,48
		dc.w	EN_ANIM,12,10
		dc.w	EN_WAIT,2*10,0
		dc.w	EN_JUMP,0,0

.enemy10		dc.l	0	;Nextenemy
		dc.l	Drip	;Pointer to gfx
		dc.l	Drip.mask	;Pointer to mask
		dc.l	.enemy_move10	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	0,9,2	;animation frames, speed
		dc.w	0,0	;animation
		dc.b	enemy_Type_Hurt,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	9	;Hight in pixels
		dc.w	168,8	;XPos,YPos
		dc.w	0,1	;XSpeed,YSpeed
		dc.w	0	;hits
.enemy_move10	dc.w	EN_MOVE,168,8
		dc.w	EN_ANIM,0,9
		dc.w	EN_WAIT,2*8,0 ;antal frames * speed
		dc.w	EN_ANIM,9,1
		dc.w	EN_SEEK,168,55
		dc.w	EN_ANIM,10,8
		dc.w	EN_WAIT,2*8,0
		dc.w	EN_JUMP,0,0

.ScreenName	dc.b	'Starting...',0
		even
.ScreenColors	dc.w	$0000,$0fff,$0bbb,$0555,$0f00,$05f0,$009f,$0fb0 ;back
		dc.w	$0000,$0fff,$099b,$0446,$0f80,$0c00,$05f0,$0222 ;Enemycols

.ScreenMap	incbin	mission:level1/map1.1

******************** Screen 2 *******************************
Screen2:		dc.l	.ScreenEnemies
		dc.l	.ScreenName
		dc.l	.ScreenColors
		dc.l	.ScreenMap
		dc.w	0

.ScreenEnemies	dc.l	.enemy0a	;Nextenemy
		dc.l	Fly	;Pointer to gfx
		dc.l	Fly.mask	;Pointer to mask
		dc.l	.enemy7_move	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	0,4,2	;animation
		dc.w	0,0	;animation
		dc.b	enemy_Type_Enemy,50	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	3	;Width in words inkl blitword
		dc.w	12	;Hight in pixels
		dc.w	208,160	;XPos,YPos
		dc.w	1,1	;XSpeed,YSpeed
		dc.w	5	;hits
.enemy7_move	dc.w	EN_SEEK,292,160
		dc.w	EN_SEEK,292,64
		dc.w	EN_SEEK,292,160
		dc.w	EN_SEEK,208,160
		dc.w	EN_JUMP,0,0

.enemy0a		dc.l	.enemy0	;Nextenemy
		dc.l	ElectroUp	;Pointer to gfx
		dc.l	ElectroUp.mask	;Pointer to mask
		dc.l	.enemy_move	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	0,1,2	;animation frames ,speed
		dc.w	0,0	;animation
		dc.b	enemy_Type_Hurt,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	31	;Hight in pixels
		dc.w	60,33	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits

.enemy_move	dc.w	EN_WAIT,20,0
		dc.w	EN_WAIT,25,0
		dc.w	EN_ANIM,0,1
		dc.w	EN_WAIT,60,0
		dc.w	EN_ANIM,1,3
		dc.w	EN_JUMP,6,0

.enemy0		dc.l	.enemy1	;Nextenemy
		dc.l	ElectroUp	;Pointer to gfx
		dc.l	ElectroUp.mask	;Pointer to mask
		dc.l	.enemy0_move	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	0,1,2	;animation frames ,speed
		dc.w	0,0	;animation
		dc.b	enemy_Type_Hurt,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	31	;Hight in pixels
		dc.w	80,33	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits

.enemy0_move	dc.w	EN_WAIT,40,0
		dc.w	EN_WAIT,25,0
		dc.w	EN_ANIM,0,1
		dc.w	EN_WAIT,60,0
		dc.w	EN_ANIM,1,3
		dc.w	EN_JUMP,6,0

.enemy1		dc.l	.enemy2	;Nextenemy
		dc.l	ElectroUp	;Pointer to gfx
		dc.l	ElectroUp.mask	;Pointer to mask
		dc.l	.enemy1_move	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	0,1,2	;animation frames ,speed
		dc.w	0,0	;animation
		dc.b	enemy_Type_Hurt,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	31	;Hight in pixels
		dc.w	100,33	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits
.enemy1_move	dc.w	EN_WAIT,60,0
		dc.w	EN_WAIT,25,0
		dc.w	EN_ANIM,0,1
		dc.w	EN_WAIT,60,0
		dc.w	EN_ANIM,1,3
		dc.w	EN_JUMP,6,0

.enemy2		dc.l	.enemy3	;Nextenemy
		dc.l	ElectroUp	;Pointer to gfx
		dc.l	ElectroUp.mask	;Pointer to mask
		dc.l	.enemy2_move	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	0,1,2	;animation frames ,speed
		dc.w	0,0	;animation
		dc.b	enemy_Type_Hurt,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	31	;Hight in pixels
		dc.w	120,33	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits
.enemy2_move	dc.w	EN_WAIT,80,0
		dc.w	EN_WAIT,25,0
		dc.w	EN_ANIM,0,1
		dc.w	EN_WAIT,60,0
		dc.w	EN_ANIM,1,3
		dc.w	EN_JUMP,6,0

.enemy3		dc.l	.enemy4	;Nextenemy
		dc.l	ElectroUp	;Pointer to gfx
		dc.l	ElectroUp.mask	;Pointer to mask
		dc.l	.enemy3_move	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	0,1,2	;animation frames ,speed
		dc.w	0,0	;animation
		dc.b	enemy_Type_Hurt,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	31	;Hight in pixels
		dc.w	140,33	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits
.enemy3_move	dc.w	EN_WAIT,100,0
		dc.w	EN_WAIT,25,0
		dc.w	EN_ANIM,0,1
		dc.w	EN_WAIT,60,0
		dc.w	EN_ANIM,1,3
		dc.w	EN_JUMP,6,0

.enemy4		dc.l	.enemy4a	;Nextenemy
		dc.l	ElectroUp	;Pointer to gfx
		dc.l	ElectroUp.mask	;Pointer to mask
		dc.l	.enemy4_move	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	0,1,2	;animation frames ,speed
		dc.w	0,0	;animation
		dc.b	enemy_Type_Hurt,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	31	;Hight in pixels
		dc.w	160,33	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits
.enemy4_move	dc.w	EN_WAIT,120,0
		dc.w	EN_WAIT,25,0
		dc.w	EN_ANIM,0,1
		dc.w	EN_WAIT,60,0
		dc.w	EN_ANIM,1,3
		dc.w	EN_JUMP,6,0

.enemy4a		dc.l	.enemy4b	;Nextenemy
		dc.l	ElectroUp	;Pointer to gfx
		dc.l	ElectroUp.mask	;Pointer to mask
		dc.l	.enemy4a_move	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	0,1,2	;animation frames ,speed
		dc.w	0,0	;animation
		dc.b	enemy_Type_Hurt,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	31	;Hight in pixels
		dc.w	180,33	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits
.enemy4a_move	dc.w	EN_WAIT,140,0
		dc.w	EN_WAIT,25,0
		dc.w	EN_ANIM,0,1
		dc.w	EN_WAIT,60,0
		dc.w	EN_ANIM,1,3
		dc.w	EN_JUMP,6,0

.enemy4b		dc.l	.enemy4c	;Nextenemy
		dc.l	ElectroUp	;Pointer to gfx
		dc.l	ElectroUp.mask	;Pointer to mask
		dc.l	.enemy4b_move	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	0,1,2	;animation frames ,speed
		dc.w	0,0	;animation
		dc.b	enemy_Type_Hurt,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	31	;Hight in pixels
		dc.w	200,33	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits
.enemy4b_move	dc.w	EN_WAIT,160,0
		dc.w	EN_WAIT,25,0
		dc.w	EN_ANIM,0,1
		dc.w	EN_WAIT,60,0
		dc.w	EN_ANIM,1,3
		dc.w	EN_JUMP,6,0

.enemy4c		dc.l	.enemy4d	;Nextenemy
		dc.l	ElectroUp	;Pointer to gfx
		dc.l	ElectroUp.mask	;Pointer to mask
		dc.l	.enemy4c_move	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	0,1,2	;animation frames ,speed
		dc.w	0,0	;animation
		dc.b	enemy_Type_Hurt,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	31	;Hight in pixels
		dc.w	220,33	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits
.enemy4c_move	dc.w	EN_WAIT,180,0
		dc.w	EN_WAIT,25,0
		dc.w	EN_ANIM,0,1
		dc.w	EN_WAIT,60,0
		dc.w	EN_ANIM,1,3
		dc.w	EN_JUMP,6,0

.enemy4d		dc.l	.enemy4e	;Nextenemy
		dc.l	ElectroUp	;Pointer to gfx
		dc.l	ElectroUp.mask	;Pointer to mask
		dc.l	.enemy4d_move	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	0,1,2	;animation frames ,speed
		dc.w	0,0	;animation
		dc.b	enemy_Type_Hurt,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	31	;Hight in pixels
		dc.w	240,33	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits
.enemy4d_move	dc.w	EN_WAIT,200,0
		dc.w	EN_WAIT,25,0
		dc.w	EN_ANIM,0,1
		dc.w	EN_WAIT,60,0
		dc.w	EN_ANIM,1,3
		dc.w	EN_JUMP,6,0

.enemy4e		dc.l	.enemy5	;Nextenemy
		dc.l	ElectroUp	;Pointer to gfx
		dc.l	ElectroUp.mask	;Pointer to mask
		dc.l	.enemy4e_move	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	0,1,2	;animation frames ,speed
		dc.w	0,0	;animation
		dc.b	enemy_Type_Hurt,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	31	;Hight in pixels
		dc.w	260,33	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits
.enemy4e_move	dc.w	EN_WAIT,220,0
		dc.w	EN_WAIT,25,0
		dc.w	EN_ANIM,0,1
		dc.w	EN_WAIT,60,0
		dc.w	EN_ANIM,1,3
		dc.w	EN_JUMP,6,0

.enemy5		dc.l	.enemy6	;Nextenemy
		dc.l	Lamprobot	;Pointer to gfx
		dc.l	Lamprobot.mask	;Pointer to mask
		dc.l	.enemy_move5	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	0,10,2	;animation speed, counter
		dc.w	0,0	;animation
		dc.b	enemy_Type_Enemy,200	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	4	;Width in words inkl blitword
		dc.w	27	;Hight in pixels
		dc.w	24,77	;XPos,YPos
		dc.w	2,0	;XSpeed,YSpeed
		dc.w	20	;hits
.enemy_move5	dc.w	EN_SEEK,176,77
		dc.w	EN_SEEK,24,77
		dc.w	EN_JUMP,0,0

.enemy6		dc.l	.enemy8	;Nextenemy
		dc.l	Lamprobot	;Pointer to gfx
		dc.l	Lamprobot.mask	;Pointer to mask
		dc.l	.enemy_move6	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	0,10,2	;animation speed, counter
		dc.w	3,0	;animation
		dc.b	enemy_Type_Enemy,200	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	4	;Width in words inkl blitword
		dc.w	27	;Hight in pixels
		dc.w	48,117	;XPos,YPos
		dc.w	1,0	;XSpeed,YSpeed
		dc.w	20	;hits
.enemy_move6	dc.w	EN_SEEK,176,117
		dc.w	EN_SEEK,48,117
		dc.w	EN_JUMP,0,0

.enemy8		dc.l	.enemy9	;Nextenemy
		dc.l	Money	;Pointer to gfx
		dc.l	Money.mask	;Pointer to mask
		dc.l	0	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	0,4,4	;animation (startframe,antal,speed)
		dc.w	0,0	;animation
		dc.b	enemy_Type_Coin,200	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	6	;Hight in pixels
		dc.w	208,186	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits

.enemy9		dc.l	0	;Nextenemy
		dc.l	Spike	;Pointer to gfx
		dc.l	Spike.mask	;Pointer to mask
		dc.l	.enemy9_move	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	5,1,4	;animation (startframe,antal,speed)
		dc.w	0,0	;animation
		dc.b	enemy_Type_Hurt,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	6	;Hight in pixels
		dc.w	282,138	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits
.enemy9_move	dc.w	EN_WAIT,30,0
		dc.w	EN_ANIM,0,5
		dc.w	EN_WAIT,20,0
		dc.w	EN_ANIM,4,1
		dc.w	EN_WAIT,60,0		
		dc.w	EN_ANIM,0,1
		dc.w	EN_WAIT,60,0
		dc.w	EN_JUMP,0,0

.ScreenName	dc.b	'Starting...',0
		even
.ScreenColors	dc.w	$0000,$0fff,$0bbb,$0555,$0f00,$05f0,$009f,$0fb0
		dc.w	$0000,$0fff,$0aac,$0446,$05f0,$0160,$0f00,$0222
.ScreenMap	incbin	mission:level1/map1.2


******************** Screen 3 *******************************
Screen3:		dc.l	.ScreenEnemies
		dc.l	.ScreenName
		dc.l	.ScreenColors
		dc.l	.ScreenMap
		dc.w	0

.ScreenEnemies	dc.l	.enemy2	;Nextenemy
		dc.l	Rope	;Pointer to gfx
		dc.l	Rope.mask	;Pointer to mask
		dc.l	0	;ptr to movetable
		dc.w	0	;tablecounter
		dc.w	0,0,0	;animation frames, speed
		dc.w	0,0	;animation counter,
		dc.b	enemy_Type_FollowY,-2	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	40	;Hight in pixels
		dc.w	160,128	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits

.enemy2		dc.l	.enemy2a	;Nextenemy
		dc.l	Fly	;Pointer to gfx
		dc.l	Fly.mask	;Pointer to mask
		dc.l	.enemy_move2	;ptr to movetable
		dc.w	0	;tablecounter
		dc.w	0,4,2	;animation frames, speed
		dc.w	0,0	;animation counter,
		dc.b	enemy_Type_Enemy,50	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	3	;Width in words inkl blitword
		dc.w	12	;Hight in pixels
		dc.w	24,24	;XPos,YPos
		dc.w	1,1	;XSpeed,YSpeed
		dc.w	5	;hits
.enemy_move2
		dc.w	EN_SEEK,24,24
		dc.w	EN_SEEK,24,14
		dc.w	EN_SEEK,24,24
		dc.w	EN_SEEK,24,14
		dc.w	EN_SEEK,24,24
		dc.w	EN_SEEK,24,14
		dc.w	EN_SEEK,24,24
		dc.w	EN_SEEK,24,14
		dc.w	EN_SEEK,24,24
		dc.w	EN_SEEK,24,14
		dc.w	EN_SEEK,24,24
		dc.w	EN_SEEK,24,14
		dc.w	EN_SEEK,24,24
		dc.w	EN_SEEK,24,14
		dc.w	EN_SEEK,24,24
		dc.w	EN_SEEK,24,14
		dc.w	EN_MVSPEED,2,2

		dc.w	EN_SEEK,64,24
		dc.w	EN_SEEK,64,160
		dc.w	EN_SEEK,24,160
		dc.w	EN_SEEK,24,24
		dc.w	EN_JUMP,102,0

.enemy2a		dc.l	.enemy2b	;Nextenemy
		dc.l	Fly	;Pointer to gfx
		dc.l	Fly.mask	;Pointer to mask
		dc.l	.enemy_move2a	;ptr to movetable
		dc.w	0	;tablecounter
		dc.w	0,4,2	;animation frames, speed
		dc.w	0,0	;animation counter,
		dc.b	enemy_Type_Enemy,50	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	3	;Width in words inkl blitword
		dc.w	12	;Hight in pixels
		dc.w	24,96	;XPos,YPos
		dc.w	1,1	;XSpeed,YSpeed
		dc.w	5	;hits
.enemy_move2a
		dc.w	EN_SEEK,24,96
		dc.w	EN_SEEK,24,86
		dc.w	EN_SEEK,24,96
		dc.w	EN_SEEK,24,86
		dc.w	EN_SEEK,24,96
		dc.w	EN_SEEK,24,86
		dc.w	EN_SEEK,24,96
		dc.w	EN_SEEK,24,86
		dc.w	EN_SEEK,24,96
		dc.w	EN_SEEK,24,86
		dc.w	EN_SEEK,24,96
		dc.w	EN_SEEK,24,86
		dc.w	EN_SEEK,24,96
		dc.w	EN_SEEK,24,86
		dc.w	EN_SEEK,24,96
		dc.w	EN_SEEK,24,86
		dc.w	EN_MVSPEED,2,2

		dc.w	EN_SEEK,208,24
		dc.w	EN_SEEK,208,64
		dc.w	EN_SEEK,24,64
		dc.w	EN_SEEK,24,96
		dc.w	EN_JUMP,102,0

.enemy2b		dc.l	.enemy2c	;Nextenemy
		dc.l	Fly	;Pointer to gfx
		dc.l	Fly.mask	;Pointer to mask
		dc.l	.enemy_move2b	;ptr to movetable
		dc.w	0	;tablecounter
		dc.w	0,4,2	;animation frames, speed
		dc.w	0,0	;animation counter,
		dc.b	enemy_Type_Enemy,50	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	3	;Width in words inkl blitword
		dc.w	12	;Hight in pixels
		dc.w	240,24	;XPos,YPos
		dc.w	1,1	;XSpeed,YSpeed
		dc.w	5	;hits
.enemy_move2b
		dc.w	EN_SEEK,240,24
		dc.w	EN_SEEK,240,34
		dc.w	EN_SEEK,240,24
		dc.w	EN_SEEK,240,34
		dc.w	EN_SEEK,240,24
		dc.w	EN_SEEK,240,34
		dc.w	EN_SEEK,240,24
		dc.w	EN_SEEK,240,34
		dc.w	EN_SEEK,240,24
		dc.w	EN_SEEK,240,34
		dc.w	EN_SEEK,240,24
		dc.w	EN_SEEK,240,34
		dc.w	EN_SEEK,240,24
		dc.w	EN_SEEK,240,34
		dc.w	EN_SEEK,240,24
		dc.w	EN_SEEK,240,34
		dc.w	EN_MVSPEED,2,2

		dc.w	EN_SEEK,288,24
		dc.w	EN_SEEK,288,160
		dc.w	EN_SEEK,240,160
		dc.w	EN_SEEK,240,24
		dc.w	EN_JUMP,102,0

.enemy2c		dc.l	.enemy2d	;Nextenemy
		dc.l	Fly	;Pointer to gfx
		dc.l	Fly.mask	;Pointer to mask
		dc.l	.enemy_move2c	;ptr to movetable
		dc.w	0	;tablecounter
		dc.w	0,4,2	;animation frames, speed
		dc.w	0,0	;animation counter,
		dc.b	enemy_Type_Enemy,50	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	3	;Width in words inkl blitword
		dc.w	12	;Hight in pixels
		dc.w	240,96	;XPos,YPos
		dc.w	1,1	;XSpeed,YSpeed
		dc.w	5	;hits
.enemy_move2c
		dc.w	EN_SEEK,240,96
		dc.w	EN_SEEK,240,106
		dc.w	EN_SEEK,240,96
		dc.w	EN_SEEK,240,106
		dc.w	EN_SEEK,240,96
		dc.w	EN_SEEK,240,106
		dc.w	EN_SEEK,240,96
		dc.w	EN_SEEK,240,106
		dc.w	EN_SEEK,240,96
		dc.w	EN_SEEK,240,106
		dc.w	EN_SEEK,240,96
		dc.w	EN_SEEK,240,106
		dc.w	EN_SEEK,240,96
		dc.w	EN_SEEK,240,106
		dc.w	EN_SEEK,240,96
		dc.w	EN_SEEK,240,106
		dc.w	EN_MVSPEED,2,1

		dc.w	EN_SEEK,80,50
		dc.w	EN_SEEK,240,50
		dc.w	EN_SEEK,240,100
		dc.w	EN_SEEK,80,100
		dc.w	EN_JUMP,102,0

.enemy2d		dc.l	.enemy2e	;Nextenemy
		dc.l	Fly	;Pointer to gfx
		dc.l	Fly.mask	;Pointer to mask
		dc.l	.enemy_move2d	;ptr to movetable
		dc.w	0	;tablecounter
		dc.w	0,4,2	;animation frames, speed
		dc.w	0,0	;animation counter,
		dc.b	enemy_Type_Enemy,50	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	3	;Width in words inkl blitword
		dc.w	12	;Hight in pixels
		dc.w	16,160	;XPos,YPos
		dc.w	1,1	;XSpeed,YSpeed
		dc.w	5	;hits
.enemy_move2d
		dc.w	EN_SEEK,16,160
		dc.w	EN_SEEK,16,150
		dc.w	EN_SEEK,16,160
		dc.w	EN_SEEK,16,150
		dc.w	EN_SEEK,16,160
		dc.w	EN_SEEK,16,150
		dc.w	EN_SEEK,16,160
		dc.w	EN_SEEK,16,150
		dc.w	EN_SEEK,16,160
		dc.w	EN_SEEK,16,150
		dc.w	EN_SEEK,16,160
		dc.w	EN_SEEK,16,150
		dc.w	EN_SEEK,16,160
		dc.w	EN_SEEK,16,150
		dc.w	EN_SEEK,16,160
		dc.w	EN_SEEK,16,150
		dc.w	EN_MVSPEED,2,2

		dc.w	EN_SEEK,16,160
		dc.w	EN_SEEK,304,160
		dc.w	EN_JUMP,102,0

.enemy2e		dc.l	.enemy5	;Nextenemy
		dc.l	Fly	;Pointer to gfx
		dc.l	Fly.mask	;Pointer to mask
		dc.l	.enemy_move2e	;ptr to movetable
		dc.w	0	;tablecounter
		dc.w	0,4,2	;animation frames, speed
		dc.w	0,0	;animation counter,
		dc.b	enemy_Type_Enemy,50	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	3	;Width in words inkl blitword
		dc.w	12	;Hight in pixels
		dc.w	0,0	;XPos,YPos
		dc.w	1,1	;XSpeed,YSpeed
		dc.w	5	;hits
.enemy_move2e
		dc.w	EN_SEEK,280,120
		dc.w	EN_SEEK,280,130
		dc.w	EN_SEEK,280,120
		dc.w	EN_SEEK,280,130
		dc.w	EN_SEEK,280,120
		dc.w	EN_SEEK,280,130
		dc.w	EN_SEEK,280,120
		dc.w	EN_SEEK,280,130
		dc.w	EN_SEEK,280,120
		dc.w	EN_SEEK,280,130
		dc.w	EN_SEEK,280,120
		dc.w	EN_SEEK,280,130
		dc.w	EN_SEEK,280,120
		dc.w	EN_SEEK,280,130
		dc.w	EN_SEEK,280,120
		dc.w	EN_SEEK,280,130
		dc.w	EN_MVSPEED,2,2
		
		dc.w	EN_SEEK,16,16
		dc.w	EN_SEEK,116,116
		dc.w	EN_SEEK,304,16
		dc.w	EN_SEEK,116,116
		dc.w	EN_JUMP,102,0

.enemy5		dc.l	.enemy6	;Nextenemy
		dc.l	Money	;Pointer to gfx
		dc.l	Money.mask	;Pointer to mask
		dc.l	0	;ptr to movetable
		dc.w	0	;tablecounter
		dc.w	0,4,4	;animation frames, speed
		dc.w	0,0	;animation counter,
		dc.b	enemy_Type_Coin,200	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	6	;Hight in pixels
		dc.w	154,80	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits

.enemy6		dc.l	.enemy7	;Nextenemy
		dc.l	PowerUps	;Pointer to gfx
		dc.l	PowerUps.mask	;Pointer to mask
		dc.l	.enemy_move6	;ptr to movetable
		dc.w	0	;tablecounter
		dc.w	0,0,0	;animation frames, speed
		dc.w	0,0	;animation counter,
		dc.b	enemy_Type_Health,1	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	13	;Hight in pixels
		dc.w	296,180	;XPos,YPos
		dc.w	0,1	;XSpeed,YSpeed
		dc.w	0	;hits
.enemy_move6	dc.w	EN_SEEK,296,180
		dc.w	EN_SEEK,296,172
		dc.w	EN_JUMP,0,0

.enemy7		dc.l	0	;Nextenemy
		dc.l	Lamprobot	;Pointer to gfx
		dc.l	Lamprobot.mask	;Pointer to mask
		dc.l	.enemy_move7	;ptr to movetable
		dc.w	0	;tablecounter
		dc.w	0,10,4	;animation frames, speed
		dc.w	0,0	;animation counter,
		dc.b	enemy_Type_Enemy,200	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	4	;Width in words inkl blitword
		dc.w	27	;Hight in pixels
		dc.w	192,165	;XPos,YPos
		dc.w	1,0	;XSpeed,YSpeed
		dc.w	10	;hits
.enemy_move7	dc.w	EN_SEEK,240,165
		dc.w	EN_SEEK,192,165
		dc.w	EN_JUMP,0,0

.ScreenName	dc.b	'Starting...',0
		even
.ScreenColors	dc.w	$0000,$0fff,$0bbb,$0555,$0f00,$05f0,$009f,$0fb0
		dc.w	$0000,$0fff,$0aac,$0446,$05f0,$0160,$0f00,$0222
.ScreenMap	incbin	mission:level1/map1.3


******************** Screen 4 *******************************
Screen4:		dc.l	.ScreenEnemies
		dc.l	.ScreenName
		dc.l	.ScreenColors
		dc.l	.ScreenMap
		dc.w	0

.ScreenEnemies	dc.l	.enemy2	;Nextenemy
		dc.l	Exit	;Pointer to gfx
		dc.l	Exit.mask	;Pointer to mask
		dc.l	0	;ptr to movetable
		dc.w	0	;tablecounter
		dc.w	0,0,0	;animation
		dc.w	0,0	;animation speed, counter
		dc.b	enemy_Type_Exit,0	;enemytype,enemytypedata
		dc.b	0,0	;flags,direction (internal)
		dc.w	3	;Width in words inkl blitword
		dc.w	14	;Hight in pixels
		dc.w	16,16	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	5	;hits

.enemy2		dc.l	.enemy3	;Nextenemy
		dc.l	Rope	;Pointer to gfx
		dc.l	Rope.mask	;Pointer to mask
		dc.l	0	;ptr to movetable
		dc.w	0	;tablecounter
		dc.w	0,0,0	;animation
		dc.w	0,0	;animation speed, counter
		dc.b	enemy_Type_FollowY,-4	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	145	;Hight in pixels
		dc.w	298,0	;XPos,YPos
		dc.w	1,1	;XSpeed,YSpeed
		dc.w	5	;hits

.enemy3		dc.l	.enemy4	;Nextenemy
		dc.l	Fly	;Pointer to gfx
		dc.l	Fly.mask	;Pointer to mask
		dc.l	.enemy3_move	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	0,4,2	;animation
		dc.w	0,0	;animation
		dc.b	enemy_Type_Enemy,50	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	3	;Width in words inkl blitword
		dc.w	12	;Hight in pixels
		dc.w	266,40	;XPos,YPos
		dc.w	1,1	;XSpeed,YSpeed
		dc.w	5	;hits
.enemy3_move	dc.w	EN_SEEK,264,180
		dc.w	EN_SEEK,264,40
		dc.w	EN_JUMP,0,0

.enemy4		dc.l	.enemy5	;Nextenemy
		dc.l	Fläkt	;Pointer to gfx
		dc.l	Fläkt.mask	;Pointer to mask
		dc.l	0	;ptr to movetable
		dc.w	0	;tablecounter
		dc.w	0,6,1	;startframe,antal, speed
		dc.w	0,0	;animation
		dc.b	enemy_Type_Hurt,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	14	;Hight in pixels
		dc.w	192,41	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits

.enemy5		dc.l	.enemy6	;Nextenemy
		dc.l	Fläkt	;Pointer to gfx
		dc.l	Fläkt.mask	;Pointer to mask
		dc.l	0	;ptr to movetable
		dc.w	0	;tablecounter
		dc.w	0,6,1	;startframe,antal, speed
		dc.w	1,0	;animation
		dc.b	enemy_Type_Hurt,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	14	;Hight in pixels
		dc.w	208,41	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits

.enemy6		dc.l	.enemy7	;Nextenemy
		dc.l	Fläkt	;Pointer to gfx
		dc.l	Fläkt.mask	;Pointer to mask
		dc.l	0	;ptr to movetable
		dc.w	0	;tablecounter
		dc.w	0,6,1	;startframe,antal, speed
		dc.w	2,0	;animation
		dc.b	enemy_Type_Hurt,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	14	;Hight in pixels
		dc.w	208+16,41	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits

.enemy7		dc.l	.enemy8	;Nextenemy
		dc.l	Fläkt	;Pointer to gfx
		dc.l	Fläkt.mask	;Pointer to mask
		dc.l	0	;ptr to movetable
		dc.w	0	;tablecounter
		dc.w	0,6,1	;startframe,antal, speed
		dc.w	3,0	;animation
		dc.b	enemy_Type_Hurt,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	14	;Hight in pixels
		dc.w	208+32,41	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits

.enemy8		dc.l	.enemy9	;Nextenemy
		dc.l	Fläkt	;Pointer to gfx
		dc.l	Fläkt.mask	;Pointer to mask
		dc.l	0	;ptr to movetable
		dc.w	0	;tablecounter
		dc.w	0,6,1	;startframe,antal, speed
		dc.w	4,0	;animation
		dc.b	enemy_Type_Hurt,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	14	;Hight in pixels
		dc.w	192,57	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits

.enemy9		dc.l	.enemy10	;Nextenemy
		dc.l	Fläkt	;Pointer to gfx
		dc.l	Fläkt.mask	;Pointer to mask
		dc.l	0	;ptr to movetable
		dc.w	0	;tablecounter
		dc.w	0,6,1	;startframe,antal, speed
		dc.w	2,0	;animation
		dc.b	enemy_Type_Hurt,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	14	;Hight in pixels
		dc.w	208,57	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits

.enemy10		dc.l	.enemy11	;Nextenemy
		dc.l	Fläkt	;Pointer to gfx
		dc.l	Fläkt.mask	;Pointer to mask
		dc.l	0	;ptr to movetable
		dc.w	0	;tablecounter
		dc.w	0,6,1	;startframe,antal, speed
		dc.w	3,0	;animation
		dc.b	enemy_Type_Hurt,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	14	;Hight in pixels
		dc.w	208+16,57	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits

.enemy11		dc.l	.enemy12	;Nextenemy
		dc.l	Fläkt	;Pointer to gfx
		dc.l	Fläkt.mask	;Pointer to mask
		dc.l	0	;ptr to movetable
		dc.w	0	;tablecounter
		dc.w	0,6,1	;startframe,antal, speed
		dc.w	4,0	;animation
		dc.b	enemy_Type_Hurt,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	14	;Hight in pixels
		dc.w	208+32,57	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits

.enemy12		dc.l	.enemy13	;Nextenemy
		dc.l	Kula	;Pointer to gfx
		dc.l	Kula.mask	;Pointer to mask
		dc.l	.enemy12_move	;ptr to movetable
		dc.w	0	;tablecounter
		dc.w	0,10,2	;startframe,antal, speed
		dc.w	0,0	;animation
		dc.b	enemy_Type_Enemy,2	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	9	;Hight in pixels
		dc.w	175,23	;XPos,YPos
		dc.w	1,1	;XSpeed,YSpeed
		dc.w	10	;hits
.enemy12_move	dc.w	EN_SEEK,175,128
		dc.w	EN_SEEK,264,128
		dc.w	EN_SEEK,264,23
		dc.w	EN_SEEK,175,23
		dc.w	EN_JUMP,0,0

.enemy13		dc.l	.enemy14	;Nextenemy
		dc.l	ppp3	;Pointer to gfx
		dc.l	ppp3.mask	;Pointer to mask
		dc.l	0	;ptr to movetable
		dc.w	0	;tablecounter
		dc.w	0,3,20	;startframe,antal, speed
		dc.w	0,0	;animation
		dc.b	enemy_Type_Hurt,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	3	;Width in words inkl blitword
		dc.w	10	;Hight in pixels
		dc.w	231,99	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits

.enemy14		dc.l	.enemy15	;Nextenemy
		dc.l	SpInvader	;Pointer to gfx
		dc.l	SpInvader.mask	;Pointer to mask
		dc.l	.enemy_move14	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	0,3,3	;animation frames, speed value
		dc.w	0,0	;animation speed, counter
		dc.b	enemy_Type_Enemy,40	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	3	;Width in words inkl blitword
		dc.w	19	;Hight in pixels
		dc.w	12,42	;XPos,YPos
		dc.w	1,1	;XSpeed,YSpeed
		dc.w	4	;hits
.enemy_move14	dc.w	EN_SEEK,12,42
		dc.w	EN_SEEK,12,90
		dc.w	EN_JUMP,0,0

.enemy15		dc.l	.enemy16	;Nextenemy
		dc.l	SpInvader	;Pointer to gfx
		dc.l	SpInvader.mask	;Pointer to mask
		dc.l	.enemy_move15	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	0,3,3	;animation frames, speed value
		dc.w	0,0	;animation speed, counter
		dc.b	enemy_Type_Enemy,40	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	3	;Width in words inkl blitword
		dc.w	19	;Hight in pixels
		dc.w	96,70	;XPos,YPos
		dc.w	1,1	;XSpeed,YSpeed
		dc.w	4	;hits
.enemy_move15	dc.w	EN_SEEK,96,70
		dc.w	EN_SEEK,60,112
		dc.w	EN_SEEK,96,160
		dc.w	EN_SEEK,60,112
		dc.w	EN_JUMP,0,0

.enemy16		dc.l	0	;Nextenemy
		dc.l	Money	;Pointer to gfx
		dc.l	Money.mask	;Pointer to mask
		dc.l	0	;ptr to movetable
		dc.w	0	;tablecounter
		dc.w	0,4,4	;animation frames, speed
		dc.w	0,0	;animation
		dc.b	enemy_Type_Coin,200	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	6	;Hight in pixels
		dc.w	102,106	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits

.ScreenName	dc.b	'Starting...',0
		even
.ScreenColors	dc.w	$0000,$0fff,$0bbb,$0555,$0f00,$05f0,$009f,$0fb0
		dc.w	$0000,$0fff,$0aac,$0446,$05f0,$0f70,$0f00,$0222

		;dc.w	$0000,$0fff,$0bbb,$0555,$0f00,$05f0,$009f,$0fb0
		;dc.w	$0000,$0fff,$0aac,$0446,$0f00,$0f70,$0ff0,$0222

.ScreenMap	incbin	mission:level1/map1.4


******************** Screen 5 *******************************
Screen5:		dc.l	.ScreenEnemies
		dc.l	.ScreenName
		dc.l	.ScreenColors
		dc.l	.ScreenMap
		dc.w	0

.ScreenEnemies	dc.l	.enemy2	;Nextenemy
		dc.l	ElectroLeft	;Pointer to gfx
		dc.l	ElectroLeft.mask	;Pointer to mask
		dc.l	.enemy1_move	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	1,3,2	;animation frames, speed value
		dc.w	0,0	;animation speed, counter
		dc.b	enemy_Type_Hurt,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	3	;Width in words inkl blitword
		dc.w	7	;Hight in pixels
		dc.w	41,65	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits
.enemy1_move	dc.w	EN_WAIT,20,0
		dc.w	EN_ANIM,0,1
		dc.w	EN_WAIT,160,0
		dc.w	EN_ANIM,1,3
		dc.w	EN_WAIT,60,0
		dc.w	EN_ANIM,0,1
		dc.w	EN_WAIT,100,0
		dc.w	EN_ANIM,1,3
		dc.w	EN_JUMP,0,0

.enemy2		dc.l	.enemy3	;Nextenemy
		dc.l	ElectroLeft	;Pointer to gfx
		dc.l	ElectroLeft.mask	;Pointer to mask
		dc.l	.enemy2_move	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	1,3,2	;animation frames, speed value
		dc.w	0,0	;animation speed, counter
		dc.b	enemy_Type_Hurt,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	3	;Width in words inkl blitword
		dc.w	7	;Hight in pixels
		dc.w	41,97	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits
.enemy2_move	dc.w	EN_WAIT,40,0
		dc.w	EN_ANIM,0,1
		dc.w	EN_WAIT,160,0
		dc.w	EN_ANIM,1,3
		dc.w	EN_WAIT,60,0
		dc.w	EN_ANIM,0,1
		dc.w	EN_WAIT,100,0
		dc.w	EN_ANIM,1,3
		dc.w	EN_JUMP,0,0

.enemy3		dc.l	.enemy3a	;Nextenemy
		dc.l	ElectroLeft	;Pointer to gfx
		dc.l	ElectroLeft.mask	;Pointer to mask
		dc.l	.enemy3_move	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	1,3,2	;animation frames, speed value
		dc.w	0,0	;animation speed, counter
		dc.b	enemy_Type_Hurt,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	3	;Width in words inkl blitword
		dc.w	7	;Hight in pixels
		dc.w	41,129	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits
.enemy3_move	dc.w	EN_WAIT,60,0
		dc.w	EN_ANIM,0,1
		dc.w	EN_WAIT,160,0
		dc.w	EN_ANIM,1,3
		dc.w	EN_WAIT,60,0
		dc.w	EN_ANIM,0,1
		dc.w	EN_WAIT,100,0
		dc.w	EN_ANIM,1,3
		dc.w	EN_JUMP,0,0

.enemy3a		dc.l	.enemy4	;Nextenemy
		dc.l	ElectroLeft	;Pointer to gfx
		dc.l	ElectroLeft.mask	;Pointer to mask
		dc.l	.enemy3a_move	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	1,3,2	;animation frames, speed value
		dc.w	0,0	;animation speed, counter
		dc.b	enemy_Type_Hurt,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	3	;Width in words inkl blitword
		dc.w	7	;Hight in pixels
		dc.w	41,161	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits
.enemy3a_move	dc.w	EN_WAIT,80,0
		dc.w	EN_ANIM,0,1
		dc.w	EN_WAIT,160,0
		dc.w	EN_ANIM,1,3
		dc.w	EN_WAIT,60,0
		dc.w	EN_ANIM,0,1
		dc.w	EN_WAIT,100,0
		dc.w	EN_ANIM,1,3
		dc.w	EN_JUMP,0,0

.enemy4		dc.l	.enemy4a	;Nextenemy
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
		dc.w	80,171	;XPos,YPos
		dc.w	1,0	;XSpeed,YSpeed
		dc.w	1	;hits
.enemy_move4	dc.w	EN_SEEK,260,171
		dc.w	EN_SEEK,80,171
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
		dc.w	100,171	;XPos,YPos
		dc.w	1,0	;XSpeed,YSpeed
		dc.w	1	;hits
.enemy_move4a	dc.w	EN_WAIT,60,0
		dc.w	EN_SEEK,260,171
		dc.w	EN_WAIT,120,0
		dc.w	EN_SEEK,80,171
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
		dc.w	240,171	;XPos,YPos
		dc.w	2,0	;XSpeed,YSpeed
		dc.w	1	;hits
.enemy_move4b	dc.w	EN_WAIT,20,0
		dc.w	EN_SEEK,260,171
		dc.w	EN_WAIT,20,0
		dc.w	EN_SEEK,80,171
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
		dc.w	240,171	;XPos,YPos
		dc.w	1,0	;XSpeed,YSpeed
		dc.w	1	;hits
.enemy_move4c	dc.w	EN_WAIT,30,0
		dc.w	EN_SEEK,260,171
		dc.w	EN_WAIT,10,0
		dc.w	EN_SEEK,200,171
		dc.w	EN_WAIT,20,0
		dc.w	EN_SEEK,80,171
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
		dc.w	240,171	;XPos,YPos
		dc.w	1,0	;XSpeed,YSpeed
		dc.w	1	;hits
.enemy_move4d	dc.w	EN_SEEK,260,171
		dc.w	EN_SEEK,200,171
		dc.w	EN_SEEK,240,171
		dc.w	EN_SEEK,180,171
		dc.w	EN_SEEK,100,171
		dc.w	EN_JUMP,0,0

.enemy5		dc.l	.enemy6	;Nextenemy
		dc.l	Spaceman	;Pointer to gfx
		dc.l	Spaceman.mask	;Pointer to mask
		dc.l	.enemy_move5	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	0,2,60	;animation frames,speed
		dc.w	0,0	;animation
		dc.b	enemy_Type_Enemy,100	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	3	;Width in words inkl blitword
		dc.w	11	;Hight in pixels
		dc.w	81,16	;XPos,YPos
		dc.w	0,1	;XSpeed,YSpeed
		dc.w	10	;hits
.enemy_move5	dc.w	EN_SEEK,81,180
		dc.w	EN_SEEK,81,16
		dc.w	EN_JUMP,0,0

.enemy6		dc.l	.enemy7	;Nextenemy
		dc.l	Fläkt	;Pointer to gfx
		dc.l	Fläkt.mask	;Pointer to mask
		dc.l	0	;ptr to movetable
		dc.w	0	;tablecounter
		dc.w	0,6,1	;startframe,antal, speed
		dc.w	0,0	;animation
		dc.b	enemy_Type_Hurt,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	14	;Hight in pixels
		dc.w	184,145	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits

.enemy7		dc.l	.enemy8	;Nextenemy
		dc.l	BigMoney	;Pointer to gfx
		dc.l	BigMoney.mask	;Pointer to mask
		dc.l	0	;ptr to movetable
		dc.w	0	;tablecounter
		dc.w	0,4,4	;startframe,antal, speed
		dc.w	0,0	;animation
		dc.b	enemy_Type_Coin,250	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	8	;Hight in pixels
		dc.w	180,112	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits

.enemy8		dc.l	0	;Nextenemy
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
		dc.w	296,8	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits

.ScreenName	dc.b	'Starting...',0
		even
.ScreenColors	dc.w	$0000,$0fff,$0bbb,$0555,$0f00,$05f0,$009f,$0fb0
		dc.w	$0000,$0fff,$0aac,$0446,$05f0,$0160,$0f00,$0222
.ScreenMap	incbin	mission:level1/map1.5

******************** Screen 6 *******************************
Screen6:		dc.l	.ScreenEnemies
		dc.l	.ScreenName
		dc.l	.ScreenColors
		dc.l	.ScreenMap
		dc.w	0

.ScreenEnemies	dc.l	.enemy1	;Nextenemy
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
		dc.w	96,72	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits

.enemy1		dc.l	.enemy2	;Nextenemy
		dc.l	Fire	;Pointer to gfx
		dc.l	Fire.mask	;Pointer to mask
		dc.l	0	;ptr to movetable
		dc.w	0	;tablecounter
		dc.w	0,3,4	;animation frames speed
		dc.w	1,0	;animation counter
		dc.b	enemy_Type_Hurt,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	64/16	;Width in words inkl blitword
		dc.w	16	;Hight in pixels
		dc.w	192,72	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits

.enemy2		dc.l	.enemy3	;Nextenemy
		dc.l	Fire	;Pointer to gfx
		dc.l	Fire.mask	;Pointer to mask
		dc.l	0	;ptr to movetable
		dc.w	0	;tablecounter
		dc.w	0,3,4	;animation frames speed
		dc.w	2,0	;animation counter
		dc.b	enemy_Type_Hurt,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	64/16	;Width in words inkl blitword
		dc.w	16	;Hight in pixels
		dc.w	240,72	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits

.enemy3		dc.l	.enemy4	;Nextenemy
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
		dc.w	16,176	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits

.enemy4		dc.l	.enemy5	;Nextenemy
		dc.l	Fire	;Pointer to gfx
		dc.l	Fire.mask	;Pointer to mask
		dc.l	0	;ptr to movetable
		dc.w	0	;tablecounter
		dc.w	0,3,4	;animation frames speed
		dc.w	1,0	;animation counter
		dc.b	enemy_Type_Hurt,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	64/16	;Width in words inkl blitword
		dc.w	16	;Hight in pixels
		dc.w	64,176	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits

.enemy5		dc.l	.enemy6	;Nextenemy
		dc.l	Fire	;Pointer to gfx
		dc.l	Fire.mask	;Pointer to mask
		dc.l	0	;ptr to movetable
		dc.w	0	;tablecounter
		dc.w	0,3,4	;animation frames speed
		dc.w	2,0	;animation counter
		dc.b	enemy_Type_Hurt,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	64/16	;Width in words inkl blitword
		dc.w	16	;Hight in pixels
		dc.w	112,176	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits

.enemy6		dc.l	.enemy7	;Nextenemy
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
		dc.w	160,176	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits

.enemy7		dc.l	.enemy8	;Nextenemy
		dc.l	Fire	;Pointer to gfx
		dc.l	Fire.mask	;Pointer to mask
		dc.l	0	;ptr to movetable
		dc.w	0	;tablecounter
		dc.w	0,3,4	;animation frames speed
		dc.w	1,0	;animation counter
		dc.b	enemy_Type_Hurt,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	64/16	;Width in words inkl blitword
		dc.w	16	;Hight in pixels
		dc.w	208,176	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits

.enemy8		dc.l	.enemy9	;Nextenemy
		dc.l	Fly	;Pointer to gfx
		dc.l	Fly.mask	;Pointer to mask
		dc.l	.enemy8_move	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	0,4,2	;animation
		dc.w	0,0	;animation
		dc.b	enemy_Type_Enemy,50	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	3	;Width in words inkl blitword
		dc.w	12	;Hight in pixels
		dc.w	16,24	;XPos,YPos
		dc.w	2,1	;XSpeed,YSpeed
		dc.w	5	;hits
.enemy8_move	dc.w	EN_SEEK,288,24
		dc.w	EN_SEEK,16,24
		dc.w	EN_JUMP,0,0

.enemy9		dc.l	.enemy10a	;Nextenemy
		dc.l	Fly	;Pointer to gfx
		dc.l	Fly.mask	;Pointer to mask
		dc.l	.enemy9_move	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	0,4,2	;animation
		dc.w	0,0	;animation
		dc.b	enemy_Type_Enemy,50	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	3	;Width in words inkl blitword
		dc.w	12	;Hight in pixels
		dc.w	40,16	;XPos,YPos
		dc.w	2,2	;XSpeed,YSpeed
		dc.w	5	;hits
.enemy9_move	dc.w	EN_SEEK,40,128
		dc.w	EN_SEEK,40,16
		dc.w	EN_JUMP,0,0

.enemy10a		dc.l	.enemy10b	;Nextenemy
		dc.l	Money	;Pointer to gfx
		dc.l	Money.mask	;Pointer to mask
		dc.l	0	;ptr to movetable
		dc.w	0	;tablecounter
		dc.w	0,3,4	;animation
		dc.w	0,0	;animation
		dc.b	enemy_Type_Coin,200	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	6	;Hight in pixels
		dc.w	296,58	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits

.enemy10b		dc.l	.enemy11	;Nextenemy
		dc.l	BigMoney	;Pointer to gfx
		dc.l	BigMoney.mask	;Pointer to mask
		dc.l	0	;ptr to movetable
		dc.w	0	;tablecounter
		dc.w	0,3,4	;animation
		dc.w	0,0	;animation
		dc.b	enemy_Type_Coin,250	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	8	;Hight in pixels
		dc.w	256,184	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits

.enemy11		dc.l	.enemy12	;Nextenemy
		dc.l	Fly	;Pointer to gfx
		dc.l	Fly.mask	;Pointer to mask
		dc.l	.enemy_move11	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	0,4,2	;animation
		dc.w	0,0	;animation
		dc.b	enemy_Type_Enemy,50	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	3	;Width in words inkl blitword
		dc.w	12	;Hight in pixels
		dc.w	64,136	;XPos,YPos
		dc.w	1,1	;XSpeed,YSpeed
		dc.w	5	;hits
.enemy_move11	dc.w	EN_SEEK,288,136
		dc.w	EN_SEEK,64,136
		dc.w	EN_JUMP,0,0

.enemy12		dc.l	.enemy13	;Nextenemy
		dc.l	Spike	;Pointer to gfx
		dc.l	Spike.mask	;Pointer to mask
		dc.l	.enemy12_move	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	5,1,4	;animation (startframe,antal,speed)
		dc.w	0,0	;animation
		dc.b	enemy_Type_Hurt,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	6	;Hight in pixels
		dc.w	10,162	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits
.enemy12_move	dc.w	EN_WAIT,30,0
		dc.w	EN_ANIM,0,5
		dc.w	EN_WAIT,20,0
		dc.w	EN_ANIM,0,1
		dc.w	EN_WAIT,60,0
		dc.w	EN_JUMP,0,0

.enemy13		dc.l	.enemy14	;Nextenemy
		dc.l	PPP	;Pointer to gfx
		dc.l	PPP.mask	;Pointer to mask
		dc.l	0	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	0,3,20	;animation (startframe,antal,speed)
		dc.w	0,0	;animation
		dc.b	enemy_Type_Hurt,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	9	;Hight in pixels
		dc.w	75,84	;XPos,YPos
		dc.w	0,0,0

.enemy14		dc.l	.enemy15	;Nextenemy
		dc.l	PPP	;Pointer to gfx
		dc.l	PPP.mask	;Pointer to mask
		dc.l	0	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	0,3,20	;animation (startframe,antal,speed)
		dc.w	1,0	;animation
		dc.b	enemy_Type_Hurt,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	9	;Hight in pixels
		dc.w	163,84	;XPos,YPos
		dc.w	0,0,0

.enemy15		dc.l	0	;Nextenemy
		dc.l	PPP	;Pointer to gfx
		dc.l	PPP.mask	;Pointer to mask
		dc.l	0	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	0,3,20	;animation (startframe,antal,speed)
		dc.w	2,0	;animation
		dc.b	enemy_Type_Hurt,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	9	;Hight in pixels
		dc.w	299,84	;XPos,YPos
		dc.w	0,0,0

.ScreenName	dc.b	'Starting...',0
		even
.ScreenColors	dc.w	$0000,$0fff,$0bbb,$0555,$0f00,$05f0,$009f,$0fb0
		dc.w	$0000,$0fff,$0aac,$0446,$0ff0,$0f70,$0f00,$0222
		;dc.w	$0000,$0fff,$0aac,$0446,$0f00,$0f70,$0ff0,$0222
.ScreenMap	incbin	mission:level1/map1.6

******************** Screen 7 *******************************
Screen7:		dc.l	.ScreenEnemies
		dc.l	.ScreenName
		dc.l	.ScreenColors
		dc.l	.ScreenMap
		dc.w	0

.ScreenEnemies	dc.l	.enemy0b	;Nextenemy
		dc.l	Compart1.r	;Pointer to gfx
		dc.l	Compart1.mask	;Pointer to mask
		dc.l	.enemy0a_move	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	0,3,4	;animationframes, speed
		dc.w	0,0	;animation 
		dc.b	enemy_Type_Dummy,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	3	;Width in words inkl blitword
		dc.w	12	;Hight in pixels
		dc.w	96,32	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits

.enemy0a_move	dc.w	EN_ANSPEED,4,0
		dc.w	EN_ANIM,0,3
		dc.w	EN_WAIT,120,0
		dc.w	EN_ANIM,3,7
		dc.w	EN_WAIT,160,0
		dc.w	EN_JUMP,6,0

.enemy0b		dc.l	.enemy0c	;Nextenemy
		dc.l	Compart3.r	;Pointer to gfx
		dc.l	Compart3.mask	;Pointer to mask
		dc.l	.enemy0b_move	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	0,7,2	;animationframes, speed
		dc.w	0,0	;animation 
		dc.b	enemy_Type_Dummy,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	17	;Hight in pixels
		dc.w	140,34	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits

.enemy0b_move	dc.w	EN_SETMUSPOS,1,0		******************************************TEST!!!!!
		dc.w	EN_SETMUSPOS,2,34		******************************************TEST!!!!!
		dc.w	EN_END,0,0

.enemy0c		dc.l	.enemy1	;Nextenemy
		dc.l	Compart2.r	;Pointer to gfx
		dc.l	Compart2.mask	;Pointer to mask
		dc.l	.enemy0c_move	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	0,4,4	;animationframes, speed
		dc.w	0,0	;animation 
		dc.b	enemy_Type_Dummy,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	8	;Hight in pixels
		dc.w	100,45	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits

.enemy0c_move	dc.w	EN_ANSPEED,4,0
		dc.w	EN_ANIM,0,4
		dc.w	EN_WAIT,2400,0
		dc.w	EN_ANIM,4,2
		dc.w	EN_ANSPEED,8,0
		dc.w	EN_END,0,0
		;dc.w	EN_JUMP,18,0

.enemy1		dc.l	.enemy2	;Nextenemy
		dc.l	Bosstent	;Pointer to gfx
		dc.l	Bosstent.mask	;Pointer to mask
		dc.l	.enemy1_move	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	0,8,4	;animationframes, speed
		dc.w	0,0	;animation 
		dc.b	enemy_Type_Enemy,50	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	26	;Hight in pixels
		dc.w	180+2,30+22	;XPos,YPos
		dc.w	2,2	;XSpeed,YSpeed
		dc.w	5	;hits
.enemy1_move
		dc.w	EN_SEEK,180+2,30+22
		dc.w	EN_SEEK,250+2,30+22
		dc.w	EN_SEEK,250+2,140+22
		dc.w	EN_SEEK,180+2,140+22
		dc.w	EN_SEEK,180+2,70+22
		dc.w	EN_SEEK,50+2,70+22
		dc.w	EN_SEEK,50+2,30+22
		dc.w	EN_SEEK,50+2,140+22
		dc.w	EN_SEEK,180+2,70+22
		dc.w	EN_SEEK,50+2,70+22
		dc.w	EN_SEEK,180+2,140+22
		dc.w	EN_JUMP,0,0

.enemy2		dc.l	.enemy3	;Nextenemy
		dc.l	Bosstent	;Pointer to gfx
		dc.l	Bosstent.mask	;Pointer to mask
		dc.l	.enemy2_move	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	0,8,4	;animationframes, speed
		dc.w	4,0	;animation 
		dc.b	enemy_Type_Enemy,50	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	26	;Hight in pixels
		dc.w	180+12,30+22	;XPos,YPos
		dc.w	2,2	;XSpeed,YSpeed
		dc.w	5	;hits
.enemy2_move
		dc.w	EN_SEEK,180+12,30+22
		dc.w	EN_SEEK,250+12,30+22
		dc.w	EN_SEEK,250+12,140+22
		dc.w	EN_SEEK,180+12,140+22
		dc.w	EN_SEEK,180+12,70+22
		dc.w	EN_SEEK,50+12,70+22
		dc.w	EN_SEEK,50+12,30+22
		dc.w	EN_SEEK,50+12,140+22
		dc.w	EN_SEEK,180+12,70+22
		dc.w	EN_SEEK,50+12,70+22
		dc.w	EN_SEEK,180+12,140+22
		dc.w	EN_JUMP,0,0

.enemy3		dc.l	.enemy4	;Nextenemy
		dc.l	Bosstentl	;Pointer to gfx
		dc.l	Bosstentl.mask	;Pointer to mask
		dc.l	.enemy3_move	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	0,8,4	;animationframes, speed
		dc.w	4,0	;animation 
		dc.b	enemy_Type_Enemy,50	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	3	;Width in words inkl blitword
		dc.w	29	;Hight in pixels
		dc.w	180-16,30+10	;XPos,YPos
		dc.w	2,2	;XSpeed,YSpeed
		dc.w	5	;hits
.enemy3_move
		dc.w	EN_SEEK,180-16,30+10
		dc.w	EN_SEEK,250-16,30+10
		dc.w	EN_SEEK,250-16,140+10
		dc.w	EN_SEEK,180-16,140+10
		dc.w	EN_SEEK,180-16,70+10
		dc.w	EN_SEEK,50-16,70+10
		dc.w	EN_SEEK,50-16,30+10
		dc.w	EN_SEEK,50-16,140+10
		dc.w	EN_SEEK,180-16,70+10
		dc.w	EN_SEEK,50-16,70+10
		dc.w	EN_SEEK,180-16,140+10
		dc.w	EN_JUMP,0,0


.enemy4		dc.l	.enemy5	;Nextenemy
		dc.l	Bosstentr	;Pointer to gfx
		dc.l	Bosstentr.mask	;Pointer to mask
		dc.l	.enemy4_move	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	0,8,4	;animationframes, speed
		dc.w	4,0	;animation 
		dc.b	enemy_Type_Enemy,50	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	3	;Width in words inkl blitword
		dc.w	29	;Hight in pixels
		dc.w	180+10,30+10	;XPos,YPos
		dc.w	2,2	;XSpeed,YSpeed
		dc.w	5	;hits

.enemy4_move	dc.w	EN_SEEK,180+10,30+10
		dc.w	EN_SEEK,250+10,30+10
		dc.w	EN_SEEK,250+10,140+10
		dc.w	EN_SEEK,180+10,140+10
		dc.w	EN_SEEK,180+10,70+10
		dc.w	EN_SEEK,50+10,70+10
		dc.w	EN_SEEK,50+10,30+10
		dc.w	EN_SEEK,50+10,140+10
		dc.w	EN_SEEK,180+10,70+10
		dc.w	EN_SEEK,50+10,70+10
		dc.w	EN_SEEK,180+10,140+10
		dc.w	EN_JUMP,0,0

.enemy5		dc.l	.enemy6	;Nextenemy
		dc.l	Boss	;Pointer to gfx
		dc.l	Boss.mask	;Pointer to mask
		dc.l	.enemy5_move	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	0,0,0	;animationframes, speed
		dc.w	0,0	;animation 
		dc.b	enemy_Type_Enemy,50	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	3	;Width in words inkl blitword
		dc.w	27	;Hight in pixels
		dc.w	180,30	;XPos,YPos
		dc.w	2,2	;XSpeed,YSpeed
		dc.w	10	;hits

.enemy5_move	dc.w	EN_SEEK,180,30
		dc.w	EN_SEEK,250,30
		dc.w	EN_SEEK,250,140
		dc.w	EN_SEEK,180,140
		dc.w	EN_SEEK,180,70
		dc.w	EN_SEEK,50,70
		dc.w	EN_SEEK,50,30
		dc.w	EN_SEEK,50,140
		dc.w	EN_SEEK,180,70
		dc.w	EN_SEEK,50,70
		dc.w	EN_SEEK,180,140
		dc.w	EN_JUMP,0,0

.enemy6		dc.l	0	;Nextenemy
		dc.l	Door	;Pointer to gfx
		dc.l	Door.mask	;Pointer to mask
		dc.l	.enemy6_move	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	0,2,4	;animationframes, speed
		dc.w	0,0	;animation 
		dc.b	enemy_Type_Hurt,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	24	;Hight in pixels
		dc.w	32,160	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits

.enemy6_move	dc.w	EN_WAITKILLS,5,0
		dc.w	EN_SETMUSPOS,1,0		******************************************TEST!!!!!
		dc.w	EN_SETMUSPOS,2,42		******************************************TEST!!!!!
		dc.w	EN_KILL,0,0
		dc.w	EN_END,0,0

.ScreenName	dc.b	'Starting...',0
		even
.ScreenColors	dc.w	$0000,$0fff,$0bbb,$0555,$0f00,$05f0,$009f,$0fb0
		dc.w	$0000,$0fff,$0aac,$0446,$05f0,$0160,$0f00,$0222
.ScreenMap	incbin	mission:level1/map1.7


******************** Screen 8 *******************************
Screen8:		dc.l	.ScreenEnemies
		dc.l	.ScreenName
		dc.l	.ScreenColors
		dc.l	.ScreenMap
		dc.w	0

.ScreenEnemies	dc.l	.enemy1	;Nextenemy
		dc.l	Elevator	;Pointer to gfx
		dc.l	Elevator.mask	;Pointer to mask
		dc.l	.enemy0_move	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	0,0,0	;animation
		dc.w	0,0	;animation speed, counter
		dc.b	enemy_Type_Ride,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	32/16	;Width in words inkl blitword
		dc.w	12	;Hight in pixels
		dc.w	100,100	;XPos,YPos
		dc.w	1,1	;XSpeed,YSpeed
		dc.w	0	;hits
.enemy0_move	dc.w	EN_SEEK,40,170
		dc.w	EN_SEEK,40,40
		dc.w	EN_JUMP,0,0

.enemy1		dc.l	.enemy2	;Nextenemy
		dc.l	Elevator	;Pointer to gfx
		dc.l	Elevator.mask	;Pointer to mask
		dc.l	.enemy1_move	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	0,0,0	;animation
		dc.w	0,0	;animation speed, counter
		dc.b	enemy_Type_Ride,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	32/16	;Width in words inkl blitword
		dc.w	12	;Hight in pixels
		dc.w	180,32	;XPos,YPos
		dc.w	1,1	;XSpeed,YSpeed
		dc.w	0	;hits
.enemy1_move	dc.w	EN_SEEK,80,170
		dc.w	EN_SEEK,80,40
		dc.w	EN_JUMP,0,0

.enemy2		dc.l	.enemy3	;Nextenemy
		dc.l	Elevator	;Pointer to gfx
		dc.l	Elevator.mask	;Pointer to mask
		dc.l	.enemy2_move	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	0,0,0	;animation
		dc.w	0,0	;animation speed, counter
		dc.b	enemy_Type_Ride,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	32/16	;Width in words inkl blitword
		dc.w	12	;Hight in pixels
		dc.w	32,200	;XPos,YPos
		dc.w	1,1	;XSpeed,YSpeed
		dc.w	0	;hits
.enemy2_move	dc.w	EN_SEEK,120,170
		dc.w	EN_SEEK,120,40
		dc.w	EN_JUMP,0,0

.enemy3		dc.l	.enemy4	;Nextenemy
		dc.l	Elevator	;Pointer to gfx
		dc.l	Elevator.mask	;Pointer to mask
		dc.l	.enemy3_move	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	0,0,0	;animation
		dc.w	0,0	;animation speed, counter
		dc.b	enemy_Type_Ride,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	32/16	;Width in words inkl blitword
		dc.w	12	;Hight in pixels
		dc.w	40,40	;XPos,YPos
		dc.w	1,1	;XSpeed,YSpeed
		dc.w	0	;hits
.enemy3_move	dc.w	EN_SEEK,160,170
		dc.w	EN_SEEK,160,40
		dc.w	EN_JUMP,0,0

.enemy4		dc.l	.enemy4a	;Nextenemy
		dc.l	Elevator	;Pointer to gfx
		dc.l	Elevator.mask	;Pointer to mask
		dc.l	.enemy4_move	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	0,0,0	;animation
		dc.w	0,0	;animation speed, counter
		dc.b	enemy_Type_Ride,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	32/16	;Width in words inkl blitword
		dc.w	12	;Hight in pixels
		dc.w	80,80	;XPos,YPos
		dc.w	1,1	;XSpeed,YSpeed
		dc.w	0	;hits
.enemy4_move	dc.w	EN_SEEK,200,170
		dc.w	EN_SEEK,200,40
		dc.w	EN_JUMP,0,0

.enemy4a		dc.l	.enemy4b	;Nextenemy
		dc.l	Elevator	;Pointer to gfx
		dc.l	Elevator.mask	;Pointer to mask
		dc.l	.enemy4a_move	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	0,0,0	;animation
		dc.w	0,0	;animation speed, counter
		dc.b	enemy_Type_Ride,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	32/16	;Width in words inkl blitword
		dc.w	12	;Hight in pixels
		dc.w	80,80	;XPos,YPos
		dc.w	1,1	;XSpeed,YSpeed
		dc.w	0	;hits
.enemy4a_move	dc.w	EN_SEEK,240,170
		dc.w	EN_SEEK,240,40
		dc.w	EN_JUMP,0,0

.enemy4b		dc.l	.enemy5	;Nextenemy
		dc.l	Elevator	;Pointer to gfx
		dc.l	Elevator.mask	;Pointer to mask
		dc.l	.enemy4b_move	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	0,0,0	;animation
		dc.w	0,0	;animation speed, counter
		dc.b	enemy_Type_Ride,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	32/16	;Width in words inkl blitword
		dc.w	12	;Hight in pixels
		dc.w	80,80	;XPos,YPos
		dc.w	1,1	;XSpeed,YSpeed
		dc.w	0	;hits
.enemy4b_move	dc.w	EN_SEEK,280,170
		dc.w	EN_SEEK,280,40
		dc.w	EN_JUMP,0,0

.enemy5		dc.l	.enemy6	;Nextenemy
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
		dc.w	8,176	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits

.enemy6		dc.l	.enemy7	;Nextenemy
		dc.l	Fire	;Pointer to gfx
		dc.l	Fire.mask	;Pointer to mask
		dc.l	0	;ptr to movetable
		dc.w	0	;tablecounter
		dc.w	0,3,4	;animation frames speed
		dc.w	1,0	;animation counter
		dc.b	enemy_Type_Hurt,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	64/16	;Width in words inkl blitword
		dc.w	16	;Hight in pixels
		dc.w	56,176	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits

.enemy7		dc.l	.enemy8	;Nextenemy
		dc.l	Fire	;Pointer to gfx
		dc.l	Fire.mask	;Pointer to mask
		dc.l	0	;ptr to movetable
		dc.w	0	;tablecounter
		dc.w	0,3,4	;animation frames speed
		dc.w	1,0	;animation counter
		dc.b	enemy_Type_Hurt,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	64/16	;Width in words inkl blitword
		dc.w	16	;Hight in pixels
		dc.w	104,176	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits

.enemy8		dc.l	.enemy9	;Nextenemy
		dc.l	Fire	;Pointer to gfx
		dc.l	Fire.mask	;Pointer to mask
		dc.l	0	;ptr to movetable
		dc.w	0	;tablecounter
		dc.w	0,3,4	;animation frames speed
		dc.w	1,0	;animation counter
		dc.b	enemy_Type_Hurt,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	64/16	;Width in words inkl blitword
		dc.w	16	;Hight in pixels
		dc.w	152,176	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits

.enemy9		dc.l	.enemy10	;Nextenemy
		dc.l	Fire	;Pointer to gfx
		dc.l	Fire.mask	;Pointer to mask
		dc.l	0	;ptr to movetable
		dc.w	0	;tablecounter
		dc.w	0,3,4	;animation frames speed
		dc.w	1,0	;animation counter
		dc.b	enemy_Type_Hurt,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	64/16	;Width in words inkl blitword
		dc.w	16	;Hight in pixels
		dc.w	200,176	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits

.enemy10		dc.l	.enemy11	;Nextenemy
		dc.l	Fire	;Pointer to gfx
		dc.l	Fire.mask	;Pointer to mask
		dc.l	0	;ptr to movetable
		dc.w	0	;tablecounter
		dc.w	0,3,4	;animation frames speed
		dc.w	1,0	;animation counter
		dc.b	enemy_Type_Hurt,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	64/16	;Width in words inkl blitword
		dc.w	16	;Hight in pixels
		dc.w	248,176	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits

.enemy11		dc.l	0	;Nextenemy
		dc.l	Fire	;Pointer to gfx
		dc.l	Fire.mask	;Pointer to mask
		dc.l	0	;ptr to movetable
		dc.w	0	;tablecounter
		dc.w	0,3,4	;animation frames speed
		dc.w	1,0	;animation counter
		dc.b	enemy_Type_Hurt,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	64/16	;Width in words inkl blitword
		dc.w	16	;Hight in pixels
		dc.w	296,176	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits

.ScreenName	dc.b	'Starting...',0
		even
.ScreenColors	dc.w	$0000,$0fff,$0bbb,$0555,$0f00,$05f0,$009f,$0fb0
		dc.w	$0000,$0fff,$0aac,$0446,$0ff0,$0f70,$0f00,$0222
		;dc.w	$0000,$0fff,$0aac,$0446,$0f00,$0f70,$0ff0,$0222
.ScreenMap	incbin	mission:level1/map1.8


******************** Screen 9 *******************************
Screen9:		dc.l	.ScreenEnemies
		dc.l	.ScreenName
		dc.l	.ScreenColors
		dc.l	.ScreenMap
		dc.w	0

.ScreenEnemies	dc.l	.enemy1	;Nextenemy
		dc.l	Fly	;Pointer to gfx
		dc.l	Fly.mask	;Pointer to mask
		dc.l	.enemy0_move	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	0,4,2	;animation frames, speed
		dc.w	0,0	;animation
		dc.b	enemy_Type_Enemy,50	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	3	;Width in words inkl blitword
		dc.w	12	;Hight in pixels
		dc.w	250,20	;XPos,YPos
		dc.w	2,2	;XSpeed,YSpeed
		dc.w	5	;hits
.enemy0_move	dc.w	EN_SEEK,250,20
		dc.w	EN_SEEK,100,170
		dc.w	EN_SEEK,36,170
		dc.w	EN_SEEK,36,134
		dc.w	EN_SEEK,150,20
		dc.w	EN_JUMP,0,0

.enemy1		dc.l	.enemy2	;Nextenemy
		dc.l	RampRocketo	;Pointer to gfx
		dc.l	RampRocketo.mask	;Pointer to mask
		dc.l	.enemy1_move	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	0,2,4	;animation frames, speed
		dc.w	0,0	;animation
		dc.b	enemy_Type_Hurt,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	14	;Hight in pixels
		dc.w	200,174	;XPos,YPos
		dc.w	2,2	;XSpeed,YSpeed
		dc.w	0	;hits
.enemy1_move	dc.w	EN_MOVE,200,174
		dc.w	EN_MVSPEED,1,1
		dc.w	EN_SEEK,124,174
		dc.w	EN_WAIT,30,0
		dc.w	EN_MVSPEED,2,2
		dc.w	EN_SEEK,264,34
		dc.w	EN_MOVE,200,174
		dc.w	EN_WAIT,44,0
		dc.w	EN_JUMP,0,0

.enemy2		dc.l	.enemy3	;Nextenemy
		dc.l	Rampo	;Pointer to gfx
		dc.l	Rampo.mask	;Pointer to mask
		dc.l	.enemy2_move	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	0,2,4	;animation frames, speed
		dc.w	0,0	;animation
		dc.b	enemy_Type_Hurt,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	3	;Width in words inkl blitword
		dc.w	17	;Hight in pixels
		dc.w	200,174	;XPos,YPos
		dc.w	1,1	;XSpeed,YSpeed
		dc.w	0	;hits
.enemy2_move	dc.w	EN_MOVE,200,174
		dc.w	EN_SEEK,124,174
		dc.w	EN_WAIT,70,0		
		dc.w	EN_SEEK,200,174
		dc.w	EN_JUMP,0,0

.enemy3		dc.l	.enemy4	;Nextenemy
		dc.l	Monitor	;Pointer to gfx
		dc.l	Monitor.mask	;Pointer to mask
		dc.l	0	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	0,2,4	;animation frames, speed
		dc.w	0,0	;animation
		dc.b	enemy_Type_Hurt,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	16	;Hight in pixels
		dc.w	176,64	;XPos,YPos
		dc.w	0,0,0

.enemy4		dc.l	.enemy5	;Nextenemy
		dc.l	Drip	;Pointer to gfx
		dc.l	Drip.mask	;Pointer to mask
		dc.l	.enemy_move4	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	0,9,2	;animation frames, speed
		dc.w	0,0	;animation
		dc.b	enemy_Type_Hurt,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	2	;Width in words inkl blitword
		dc.w	9	;Hight in pixels
		dc.w	18,56	;XPos,YPos
		dc.w	0,1	;XSpeed,YSpeed
		dc.w	0	;hits
.enemy_move4	dc.w	EN_MOVE,18,56
		dc.w	EN_ANIM,0,9
		dc.w	EN_WAIT,2*8,0 ;antal frames * speed
		dc.w	EN_ANIM,9,1
		dc.w	EN_SEEK,18,95
		dc.w	EN_ANIM,10,8
		dc.w	EN_WAIT,2*8,0
		dc.w	EN_JUMP,0,0

.enemy5		dc.l	.enemy6	;Nextenemy
		dc.l	ElectroLeft	;Pointer to gfx
		dc.l	ElectroLeft.mask	;Pointer to mask
		dc.l	.enemy_move5	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	1,3,2	;animation frames, speed value
		dc.w	0,0	;animation speed, counter
		dc.b	enemy_Type_Hurt,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	3	;Width in words inkl blitword
		dc.w	7	;Hight in pixels
		dc.w	65,106	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits
.enemy_move5	dc.w	EN_WAIT,120,0
		dc.w	EN_ANIM,0,1
		dc.w	EN_WAIT,120,0
		dc.w	EN_ANIM,1,3
		dc.w	EN_JUMP,0,0

.enemy6		dc.l	.enemy7	;Nextenemy
		dc.l	ElectroLeft	;Pointer to gfx
		dc.l	ElectroLeft.mask	;Pointer to mask
		dc.l	.enemy_move6	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	1,3,2	;animation frames, speed value
		dc.w	0,0	;animation speed, counter
		dc.b	enemy_Type_Hurt,0	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	3	;Width in words inkl blitword
		dc.w	7	;Hight in pixels
		dc.w	97,74	;XPos,YPos
		dc.w	0,0	;XSpeed,YSpeed
		dc.w	0	;hits
.enemy_move6	dc.w	EN_WAIT,110,0
		dc.w	EN_ANIM,0,1
		dc.w	EN_WAIT,120,0
		dc.w	EN_ANIM,1,3
		dc.w	EN_JUMP,0,0

.enemy7		dc.l	0	;Nextenemy
		dc.l	SpInvader	;Pointer to gfx
		dc.l	SpInvader.mask	;Pointer to mask
		dc.l	.enemy_move7	;ptr to movetable
		dc.w	0		;tablecounter
		dc.w	0,3,3	;animation frames, speed value
		dc.w	0,0	;animation speed, counter
		dc.b	enemy_Type_Enemy,40	;enemytype,enemytypedata
		dc.b	0,0	;flags
		dc.w	3	;Width in words inkl blitword
		dc.w	19	;Hight in pixels
		dc.w	8,10	;XPos,YPos
		dc.w	0,1	;XSpeed,YSpeed
		dc.w	4	;hits
.enemy_move7	dc.w	EN_SEEK,8,16
		dc.w	EN_SEEK,8,10
		dc.w	EN_JUMP,0,0

.ScreenName	dc.b	'Starting...',0
		even
.ScreenColors	dc.w	$0000,$0fff,$0bbb,$0555,$0f00,$05f0,$009f,$0fb0
		dc.w	$0000,$0fff,$0aac,$0446,$05f0,$0160,$0f00,$0222
.ScreenMap	incbin	mission:level1/map1.9

****************************************************************



Level1_gfx:	incbin	mission:level1/background1.r

		Section	grafik,data_c
Exit:		incbin	mission:level1/exit.r
Exit.mask:	incbin	mission:level1/exit.mask
Rope:		incbin	mission:level1/rope.r
Rope.mask:	incbin	mission:level1/rope.mask
Kula:		incbin	mission:level1/kula.r
Kula.mask:	incbin	mission:level1/kula.mask
Fläkt:		incbin	mission:level1/Fläkt.r
Fläkt.mask:	incbin	mission:level1/Fläkt.mask
Money:		incbin	mission:level1/Money.r
Money.mask:	incbin	mission:level1/Money.mask
BigMoney:		incbin	mission:level1/bigMoney.r
BigMoney.mask:	incbin	mission:level1/bigMoney.mask
SkruvRob:		incbin	mission:level1/skruvrob.r
SkruvRob.mask:	incbin	mission:level1/skruvrob.mask
Drip:		incbin	mission:level1/drip.r
Drip.mask:	incbin	mission:level1/drip.mask
Drip2:		incbin	mission:level1/drip2.r
Drip2.mask:	incbin	mission:level1/drip2.mask
ElectroLeft:	incbin	mission:level1/electroleft.r
ElectroLeft.mask:	incbin	mission:level1/electroleft.mask
ElectroUp:	incbin	mission:level1/electroup.r
ElectroUp.mask:	incbin	mission:level1/electroup.mask
Monitor:		incbin	mission:level1/monitor.r
Monitor.mask:	incbin	mission:level1/monitor.mask
Spike:		incbin	mission:level1/spike.r
Spike.mask:	incbin	mission:level1/spike.mask
PPP:		incbin	mission:level1/PPP.r
PPP.mask:		incbin	mission:level1/PPP.mask
Rampo:		incbin	mission:level1/rampo.r
Rampo.mask:	incbin	mission:level1/rampo.mask
RampRocketo:	incbin	mission:level1/ramprocketo.r
RampRocketo.mask:	incbin	mission:level1/ramprocketo.mask
ScubaRob:		incbin	mission:level1/scubarob.r
ScubaRob.mask:	incbin	mission:level1/scubarob.mask
ppp3:		incbin	mission:level1/3ppp.r
ppp3.mask:	incbin	mission:level1/3ppp.mask
SpInvader:	incbin	mission:level1/spinvader.r
SpInvader.mask:	incbin	mission:level1/spinvader.mask

Boss:		incbin	mission:level1/boss.r
Boss.mask:	incbin	mission:level1/boss.mask
Bosstent:		incbin	mission:level1/bosstent.r
Bosstent.mask:	incbin	mission:level1/bosstent.mask
Bosstentl:	incbin	mission:level1/bosstentl.r
Bosstentl.mask:	incbin	mission:level1/bosstentl.mask
Bosstentr:	incbin	mission:level1/bosstentr.r
Bosstentr.mask:	incbin	mission:level1/bosstentr.mask
Compart1.r	incbin	mission:level1/compart1.r
Compart1.mask	incbin	mission:level1/compart1.mask
Compart2.r	incbin	mission:level1/compart2.r
Compart2.mask	incbin	mission:level1/compart2.mask
Compart3.r	incbin	mission:level1/compart3.r
Compart3.mask	incbin	mission:level1/compart3.mask

Lamprobot:	incbin	mission:level1/lamprobot.r
Lamprobot.mask:	incbin	mission:level1/lamprobot.mask
Spaceman:		incbin	mission:level1/spaceman.r
Spaceman.mask:	incbin	mission:level1/spaceman.mask
Elevator:		incbin	mission:level1/elevator.r
Elevator.mask:	incbin	mission:level1/elevator.mask
Fire:		incbin	mission:level1/fire.r
Fire.mask:	incbin	mission:level1/fire.mask
Fly:		incbin	mission:level1/fly.r
Fly.mask:		incbin	mission:level1/fly.mask
PowerUps:		incbin	mission:level1/powerups.r
PowerUps.mask:	incbin	mission:level1/powerups.mask
Door:		incbin	mission:level1/door.r
Door.mask:	incbin	mission:level1/door.mask



*****************************************************
MusicData:	incbin	mission:p61.level1
MusicSamples:	incbin	mission:smp.level1

