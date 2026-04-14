
		RSRESET
level_Dummy	rs.l	3
level_Graphics	rs.l	1	;pointer to graphicdata
level_Screens	rs.l	1	;pointer to stagedata
level_Name	rs.l	1	;pointer to levelname
level_MusicData	rs.l	1	;pointer to musicdata
level_MusicSamples	rs.l	1	;pointer to musicsamples
level_StartScreen	rs.l	1	;pointer to startscreen
level_XSize	rs.w	1
level_YSize	rs.w	1
level_XStart	rs.w	1	;start x pos for hero on first screen
level_YStart	rs.w	1	;start y pos for hero on first screen
level_Time	rs.w	1	;Time in level for bonus
		RSRESET
screen_Enemies	rs.l	1	;Pointer to enemystruct
screen_Name	rs.l	1	;pointer to screenname
screen_Colors	rs.l	1	;pointer to screencolors
screen_Map	rs.l	1	;pointer to screenmap
screen_Kills	rs.w	1	;Antal kills on this screen

		RSRESET
spr_Left		rs.l	1	;pointer to leftwalkanim
spr_Right		rs.l	1	;pointer to rightwalkanim
spr_LeftFire	rs.l	1	;pointer to anim
spr_RightFire	rs.l	1	;pointer to anim
spr_DuckLeft	rs.l	1	;pointer to duckgfxdata
spr_DuckRight	rs.l	1	;pointer to duckgfxdata
spr_FirePtr	rs.l	1	;pointer to firestruct
spr_Colors	rs.l	1	;pointer to colors
spr_JumpTable	rs.l	1	;pointer to jump table
spr_FallTable	rs.l	1	;pointer to Fall table
spr_CurSprite	rs.l	1	;pointer to current sprite
spr_FeetMasks	rs.l	1	;pointer to feetmasks
spr_Hight		rs.w	1	;sprite hight
spr_JumpAntal	rs.w	1	;antal values in jumptable
spr_FallAntal	rs.w	1	;antal values in Falltable
spr_Speed		rs.w	1	;horizontal speed
spr_FineAdjust	rs.w	1	;Adjustment in Yposition
spr_Direction	rs.w	1	;Sprite direktion 0 or -1 /left/right
spr_XPos		rs.w	1	;Xposition
spr_YPos		rs.w	1	;Yposition
spr_XAdd		rs.w	1	;Xadder internal use
spr_SpriteCnt	rs.w	1	;sprite counter internal
spr_CurFeetMask	rs.l	1	;curent mask counter		****************
		RSRESET
fire_Left		rs.l	1	;pointer to firespriteleft
fire_Right	rs.l	1	;pointer to firespriteright
fire_Colors	rs.l	1	;pointer to firespritecolors
fire_MoveTable	rs.l	1	;pointer to movetable
fire_MoveCount	rs.w	1	;counter on moves in table
fire_TableAntal	rs.w	1	;antal moves in table
fire_AnimAntal	rs.w	1	;antal animationframes
fire_AnimSpeed	rs.w	1	;animationspeed
fire_AnimCnt	rs.w	1	;animationcounter (internal)
fire_AnimSpeedCnt	rs.w	1	;animationspeedcounter (internal)
fire_XPos		rs.w	1	;Xpos of fire
fire_YPos		rs.w	1	;Ypos of fire
fire_Hight	rs.w	1	;firespritehight
fire_RelX		rs.w	1	;xpos relative to mainsprite
fire_RelY		rs.w	1	;ypos relative to mainsprite
fire_Direction	rs.w	1	;Direction of skott 0 left/-1 right 

		RSRESET
enemy_Next	rs.l	1	;pointer to next struct
enemy_Gfx		rs.l	1	;Pointer to gfx
enemy_Mask	rs.l	1	;Pointer to mask
enemy_Movetable	rs.l	1	;Pointer to movetable
enemy_TableCnt	rs.w	1	;Movetable counter
enemy_StartFrame	rs.w	1	;startframe when more anims in same gfx
enemy_Frames	rs.w	1	;Antal frames
enemy_SpeedAnim	rs.w	1	;Speed on animation
enemy_CurrFrame	rs.w	1	;Current animation frame
enemy_SpeedCnt	rs.w	1	;Speed counter
enemy_Type	rs.b	1	;Se below for types
enemy_TypeData	rs.b	1	;databyte for enemy_Type
enemy_Flags	rs.b	1	;Flags
enemy_Direction	rs.b	1	;Direction %1000;addx %0100;subx %0010;addy %0001;suby
enemy_Width	rs.w	1	;Width in words inkl blitword
enemy_Hight	rs.w	1	;Hight in pixels
enemy_XPos	rs.w	1	;XPos
enemy_YPos	rs.w	1	;YPos
enemy_AddX	rs.w	1	;XSpeed
enemy_AddY	rs.w	1	;YSpeed
enemy_Hits	rs.w	1	;Antal hits
enemy_Points	rs.w	1	;Points

;use this in structs
enemy_Flag_Hit		equ	%00000001	;Does it damage?
enemy_Flag_Item		equ	%00000010	;Is it an pickeble item?
enemy_Flag_Points		equ	%00000100	;Get Points?
enemy_Flag_Ride		equ	%00001000	;Rideble on top? 
enemy_Flag_Dead		equ	%00010000	;Dead? 
enemy_Flag_Follow		equ	%00100000 ;Follow
enemy_Flag_Exit		equ	%01000000 ;Exit

;use this for bittesting
enemy_BFlag_Hit		equ	0	;Does it damage?
enemy_BFlag_Item		equ	1	;Is it an pickeble item?
enemy_BFlag_Points		equ	2	;Get Points?
enemy_BFlag_Ride		equ	3	;Rideble on top? 
enemy_BFlag_Dead		equ	4	;Dead? 
enemy_BFlag_Follow		equ	5	;Follow 
enemy_BFlag_Exit		equ	6	;Exit

; different types of enemies (enemytype,databyte)
enemy_Type_Enemy		equ	1	;An ordinary enemy
enemy_Type_Hurt		equ	2	;An enemy wich can't be destroyed
enemy_Type_FollowX		equ	3	;An bob wich makes the sprite folow in xpos
enemy_Type_FollowY		equ	4	;An bob wich makes the sprite folow in ypos
enemy_Type_Ride		equ	5	;Bob wich sprite can ride on top
enemy_Type_Exit		equ	6	;Exit to next level
enemy_Type_Jump		equ	7	;bob makes sprite jump
enemy_Type_Coin		equ	8	;get money
enemy_Type_Health		equ	9	;get health
enemy_Type_Shield		equ	10	;get shield
enemy_Type_Firepower	equ	11	;get firepower
enemy_Type_ThiefMoney	equ	12	;picks pockets, (credits)
enemy_Type_ThiefPoint	equ	13	;picks pockets, (points)
enemy_Type_ThiefWeapon	equ	14	;picks pockets, (weapons)
enemy_Type_Dummy		equ	15	;nothing
enemy_Type_Ridenfollow	equ	16	;Bob wich sprite can ride on top

;Soundstruct.. A short one :-)

			RSRESET
sound_Pointer		rs.l	1
sound_Length		rs.w	1
sound_Period		rs.w	1
sound_Volume		rs.w	1
sound_Wait		rs.w	1

B_BountyDie		equ	%00000010
B_DieEnemy		equ	%00000001
B_GetCoin			equ	%00000100
B_GetHealth		equ	%00001000
B_Shot			equ	%00010000
B_Step			equ	%00100000
B_Jump			equ	%01000000
B_WallShoot		equ	%10000000


;Enemy /tags/values in movetable	;movetable dc.w 3 (command, dat1, dat2)

EN_SEEK			equ	-1	;seek,xpos,ypos
EN_MVSPEED		equ	-2	;speed,xspeed,yspeed	;direkt
EN_MOVE			equ	-3	;move,xpos,ypos		;direkt
EN_ANIM			equ	-4	;anim,startframe,antal	;direkt
EN_ANSPEED		equ	-5	;anspeed,animspeed,count	;direkt
EN_WAIT			equ	-6	;wait,frames,nul
;EN_SEEKSPRITE		equ	-7	;seekpos,addx,addy (relative to sprite)
EN_EXPLODE		equ	-8	;none			;direkt
EN_WAITKILLS		equ	-9	;antal kills to wait for, killcount
EN_KILL			equ	-10	;KILL ENEMY null,null
EN_SETMUSPOS		equ	-11	;set position in module longword. dc.l	muspos
					;1=music of/2=music on/0=patternpos
EN_JUMP			equ	-29	;jump,counter,nul
EN_END			equ	-30	;end,nul,nul

;Direction Equals	Direct.	%1000;addx %0100;subx
;		%0010;addy %0001;suby
DIR_RIGHT		equ	%1000
DIR_LEFT		equ	%0100
DIR_DOWN		equ	%0010
DIR_UP		equ	%0001


