	data segment
		mode0 db 80H;从上往下的流水灯
		mode1 db 01H;从下往上的流水灯
		PORTA EQU 60H
		PORTB EQU 62H
		PORTC EQU 64H
		CS8255 EQU 66H;控制端口
		REGIS EQU 10010000B;控制字，A口输入，B口输出
	data ends

	stack segment 	;堆栈段
	stapn db 100 dup(00H)		;定义100字节空间
	top equ length stapn
	stack ends

	code segment
		main proc FAR;过程定义字段
				;说明四个段寄存器分别与那些段有关
	assume cs:code,ds:data,ss:stack
		start:
		mov ax,data
		mov ds,ax

		mov ax,stack
		mov ss,ax

		;写入控制字
		mov dx,CS8255;控制端口
		mov al,REGIS;控制字
		out dx,al

	m_loop:;模式检索
		mov dx,PORTA
		in al,dx;从A口获取按钮的外部信号，然后查找相关的模式
		mov bl,al;bl寄存al中的数据,直接使用al会改变其中的值

	ror bl,1;从上网下流水灯
	jnc mod_0
	mov bl,al

	mov cl,2;从下往上
	ror bl,cl
	jnc mod_1
	mov bl,al

	mov cl,3;先上后下
	ror bl,cl
	jnc mod_2
	mov bl,al

	mov cl,4;红绿灯
	ror bl,cl
	jnc mod_3
	mov bl,al

	mov cl,5;一个个灭到一个个亮
	ror bl,cl
	jnc mod_4
	mov bl,al

	mov cl,6
	ror bl,cl
	jnc mod_5
	mov bl,al


	mov cl,8
	ror bl,cl
	jnc mod_7;变速开关


	mov dx,PORTB
	mov al,00000000B;没有输出就归零
	out dx,al
	jmp m_loop

	mod_0:;模式0循环输出
	mov dx,PORTB;对灯泡进行一个输出
		mov bl,mode0;接收的模式字递给ax
		mov al,bl
		mov cx,8
	RIGHT:
		out dx,al
		ror al,1;右循环
		call DEALY1;流水灯启用后的延迟
	loop right

		mov dx,PORTA
		in al,dx;从A口获取按钮的外部信号，然后查找相关的模式
		mov bl,al
		ror bl,1;信号不变继续进行模式0

		jnc mod_0
		jmp m_loop;返回检索

	mod_1:;模式1循环输出
		mov dx,PORTB;对灯泡进行一个输出
		mov bl,mode1
		mov al,bl
		mov cx,8
		left:
		out dx,al;输出
		rol al,1;左循环
		call DEALY1;流水灯启用后的延迟
		loop left

		mov dx,PORTA
		in al,dx;从A口获取按钮的外部信号，然后查找相关的模式
		mov bl,al
		mov cl,2
		ror bl,cl;信号不变继续进行模式1
		jnc mod_1
		jmp m_loop

	mod_2:;先右循环后左循环
		mov dx,PORTB;对灯泡进行一个输出
		mov bl,mode0;接收的模式字递给ax
		mov al,bl

		mov cx,8
		right2:
			out dx,al
			ror al,1;右循环
			call DEALY1;流水灯启用后的延迟输出
			loop right2

		mov bl,mode1
		mov al,bl
		mov cx,8
		left2:
			out dx,al;输出
			rol al,1;左循环
			call DEALY1;流水灯启用后的延迟
			loop left2

		mov dx,PORTA
		in al,dx;从A口获取按钮的外部信号，然后查找相关的模式
		mov bl,al
		mov cl,3
		ror bl,cl;信号不变继续进行模式2
		jnc mod_2

		jmp m_loop;信号改变则，返回检测程序

	mod_3:;彩灯交替变换
		mov dx,PORTB

		mov al,10101010B;红灯亮
		out dx,al
		call DEALY1

		not al

		mov al,01010101B;绿灯亮
		out dx,al
		call DEALY1
		
		mov dx,PORTA
		in al,dx;从A口获取按钮的外部信号，然后查找相关的模式
		mov bl,al
		mov cl,4
		ror bl,cl;信号不变继续进行模式3
		jnc mod_3

		jmp m_loop


	mod_4:;一个个灭到一个个亮
		mov dx,PORTB;对灯泡进行一个输出
		mov al,11111111B
		mov cx,8
		dark:;一个个熄灭
		out dx,al
		call DEALY1
		shr al,1
		loop dark

		mov cx,8
		bright:;一个个点亮
		inc al
		out dx,al
		call DEALY1   
		shl al,1
		loop bright

		mov dx,PORTA
		in al,dx;从A口获取按钮的外部信号，然后查找相关的模式
		mov bl,al
		mov cl,5
		rol bl,cl;信号不变继续进行模式4
		jnc mod_4

		jmp m_loop
	
	mod_5:;随机闪烁,未完成，可改为乐谱灯

	mov dx,PORTA
		in al,dx;从A口获取按钮的外部信号，然后查找相关的模式
		mov bl,al
		mov cl,6
		ror bl,cl;信号不变继续进行模式4

		jmp m_loop


	mod_7:;变速
		mov dx,PORTA
		in al,dx;从A口获取按钮的外部信号，然后查找相关的模式
		mov bl,al
		mov cl,8
		ror bl,cl;确认信号
		jnc conqure

		conqure:
		mov dx,PORTB
		mov al,10000000B
		out dx,al
		call DEALY1

		mov al,00000000B
		out dx,al
		OUT DX,al
		CALL DEALY1
		
		jmp m_loop

	ret
	main endP

	DEALY PROC;无可变速的延迟
	push cx
	mov cx,0FFFFH
    DE:LOOP   DE 
	pop cx
	ret
	DEALY ENDP


	DEALY1 PROC;有可变速的延迟
	push cx
	push ax
	push bx
	push dx

	mov dx,PORTA
		in al,dx;从A口获取按钮的外部信号，然后查找相关的模式
		mov bl,al
		mov cl,8
		ror bl,cl;确认信号
		JNC speed

	mov cx,0FFFFH;不打开开关就使用原速度
    DE1:LOOP   DE1 

	speed:
	mov cx,8FFFH
    DE2:LOOP   DE2
	pop dx
	pop bx
	pop ax
	pop cx
	ret
	DEALY1 ENDP

	code ends
	end start




