; Letícia Ribeiro Pinto - 2024010070
; Paulo Vinicius Garcia Barbosa Rodrigues - 2024004081

; Registradores !!!
; Registros do modulo RCC (0x40021000 - 0x400213FF)
RCC_BASE    EQU 0x40021000
RCC_CFGR    EQU RCC_BASE+0x04
RCC_APB2ENR EQU RCC_BASE+0x18
RCC_APB1ENR EQU RCC_BASE+0x1C

; Registros do modulo AFIO (0x40010000 - 0x400103FF)
AFIO_BASE   EQU 0x40010000
AFIO_MAPR   EQU AFIO_BASE+0x04

; Registros da GPIOA (0x40010800 - 0x40010BFF)
GPIOA_BASE  EQU 0x40010800
GPIOA_CRL   EQU GPIOA_BASE+0x00
GPIOA_CRH   EQU GPIOA_BASE+0x04
GPIOA_IDR   EQU GPIOA_BASE+0x08
GPIOA_ODR   EQU GPIOA_BASE+0x0C

; Registros da GPIOB (0x40010C00 - 0x40010FFF)
GPIOB_BASE  EQU 0x40010C00
GPIOB_CRL   EQU GPIOB_BASE+0x00
GPIOB_CRH   EQU GPIOB_BASE+0x04
GPIOB_IDR   EQU GPIOB_BASE+0x08

; Registros da GPIOC (0x40011000 - 0x400113FF)
GPIOC_BASE  EQU 0x40011000
GPIOC_CRH   EQU GPIOC_BASE+0x04
GPIOC_IDR   EQU GPIOC_BASE+0x08

;Registros do TIM2 (0x40000000 - 0x400003FF)
TIM2_BASE   EQU 0x40000000
TIM2_CR1    EQU TIM2_BASE+0x00
TIM2_SR     EQU TIM2_BASE+0x10
TIM2_EGR    EQU TIM2_BASE+0x14
TIM2_PSC    EQU TIM2_BASE+0x28
TIM2_ARR    EQU TIM2_BASE+0x2C

;Registros do TIM3 (0x40000400 - 0x400007FF)
TIM3_BASE   EQU 0x40000400
TIM3_CR1    EQU TIM3_BASE+0x00
TIM3_EGR    EQU TIM3_BASE+0x14
TIM3_CCMR2  EQU TIM3_BASE+0x1C
TIM3_CCER   EQU TIM3_BASE+0x20
TIM3_PSC    EQU TIM3_BASE+0x28
TIM3_ARR    EQU TIM3_BASE+0x2C
TIM3_CCR3   EQU TIM3_BASE+0x3C

;Registros do ADC1 (0x40012400 - 0x400127FF)
ADC1_BASE   EQU 0x40012400
ADC1_SR     EQU ADC1_BASE+0x00
ADC1_CR2    EQU ADC1_BASE+0x08
ADC1_SMPR2  EQU ADC1_BASE+0x10
ADC1_SQR3   EQU ADC1_BASE+0x34
ADC1_DR     EQU ADC1_BASE+0x4C

; LCD !!!
LCD_EN      EQU 0x1000             
LCD_RS      EQU 0x8000              

; Constantes !!!
SW12_MASK   EQU (1<<11)            
BEND_K      EQU 447                 
DUTY_INI    EQU 10                 
ADC_ZONA    EQU 80                  

NUM_MELODIAS EQU 3

        EXPORT __main
        AREA    teclado_musical, CODE, READONLY
        THUMB

; config inical 
__main
        ;habilitando clocks
        LDR R0, =RCC_APB1ENR
        LDR R1, [R0]
        ORR R1, R1, #0x03              
        STR R1, [R0]

        LDR R0, =RCC_APB2ENR
        LDR R1, [R0]
        LDR R2, =0x021D
        ORR R1, R1, R2
        STR R1, [R0]

        ;clock do ADC 
        LDR R0, =RCC_CFGR
        LDR R1, [R0]
        BIC R1, R1, #0xC000             
        ORR R1, R1, #0x8000             
        STR R1, [R0]

        ;JTAG desligado, SWD mantido 
        LDR R0, =AFIO_MAPR
        LDR R1, =0x02000000
        STR R1, [R0]

        ;GPIOA: saidas do LCD / entradas das teclas (PA3, PA4, PA7)
        LDR R0, =GPIOA_CRL
        LDR R1, =0x43344333
        STR R1, [R0]
        LDR R0, =GPIOA_CRH
        LDR R1, =0x34433443
        STR R1, [R0]

        ;GPIOB: PB0 = saida alternada push-pull (PWM), PB1 = analogica, resto entrada
        LDR R0, =GPIOB_CRL
        LDR R1, =0x4444440A
        STR R1, [R0]
        LDR R0, =GPIOB_CRH
        LDR R1, =0x44444444
        STR R1, [R0]

        ;GPIOC: PC13..PC15 entradas
        LDR R0, =GPIOC_CRH
        LDR R1, =0x44444444
        STR R1, [R0]

        ;TIM3 canal 3: ARR = 99, duty inicial, saida habilitada
        LDR R0, =TIM3_ARR
        MOV R1, #99
        STR R1, [R0]
        LDR R0, =TIM3_CCR3
        MOV R1, #DUTY_INI
        STR R1, [R0]
        LDR R0, =TIM3_CCMR2
        MOV R1, #0x48                   
        STR R1, [R0]
        LDR R0, =TIM3_CCER
        LDR R1, =0x0100                 
        STR R1, [R0]

        ;TIM2(1 contagem = 1 us)
        LDR R0, =TIM2_PSC
        MOV R1, #71
        STR R1, [R0]
        LDR R0, =TIM2_EGR
        MOV R1, #0x01                   
        STR R1, [R0]

        ;ADC1
        LDR R0, =ADC1_SQR3
        MOV R1, #9                      
        STR R1, [R0]
        LDR R0, =ADC1_SMPR2
        LDR R1, =0x38000000             
        STR R1, [R0]
        LDR R0, =ADC1_CR2
        MOV R1, #0x03                   
        STR R1, [R0]
        MOV R0, #5
        BL  delay_us                   
        LDR R0, =ADC1_CR2
        MOV R1, #0x03
        STR R1, [R0]                    

        ;Estado inicial
        MOV R6, #DUTY_INI              
        MOV R7, #0                     
        MOV R9, #0
        MOV R10, #0
        MOV R11, #1                     

        ; primeira melodia 
        MOV R5, #0                     

        BL  lcd_init
        BL  atualiza_lcd

        B   principal
        LTORG                          

; loop principal 
principal
        CMP R11, #0                     
        BEQ pr_tecla
        BL  atualiza_lcd

pr_tecla
        BL  identifica_tecla            

        CMP R12, #0
        BEQ pr_nota
        BL  atualiza_escala_timbre     

pr_nota
        CMP R8, #0
        BEQ pr_silencio
        CMP R8, #12
        BEQ pr_melodia

        BL  toca_nota                  
        CMP R9, #0
        BNE pr_tocando                 
        BL  liga_pwm                    
pr_tocando
        MOV R9, R8
        B   principal

pr_melodia
        CMP R11, #0
        BEQ pr_reproduz
        BL  atualiza_lcd
pr_reproduz
        BL  toca_melodia                
        MOV R9, #0
        B   principal

pr_silencio
        CMP R9, #0
        BEQ principal
        MOV R9, #0
        BL  silencia_pwm
        B   principal

        LTORG

; identificação de teclas 
identifica_tecla
        PUSH {R0-R3, LR}

        ;SW1..SW4 (PB12..PB15) 
        LDR R1, =GPIOB_IDR
        LDR R0, [R1]
        MVN R0, R0
        LSR R0, R0, #12
        AND R0, R0, #0x0F               
        MOV R12, #0
        CMP R0, R10
        BEQ id_notas                    

        MOV R0, #80
        BL  delay_ms                    
        LDR R0, [R1]                    
        MVN R0, R0
        LSR R0, R0, #12
        AND R0, R0, #0x0F
        BIC R2, R0, R10                 
        MOV R10, R0                     

        ; detecta combinacao antes de eventos individuais.
        AND R3, R0, #3
        CMP R3, #3
        BNE id_individual
        TST R2, #3
        BEQ id_notas
        MOV R12, #5
        B id_notas

id_individual
        MOV R12, #4
        TST R2, #8
        BNE id_notas
        MOV R12, #3
        TST R2, #4
        BNE id_notas
        MOV R12, #2
        TST R2, #2
        BNE id_notas
        MOV R12, #1
        TST R2, #1
        BNE id_notas
        MOV R12, #0

;Teclas de nota
id_notas
        LDR R0, =GPIOA_IDR
        LDR R1, [R0]
        MVN R1, R1                      
        LDR R0, =GPIOB_IDR
        LDR R2, [R0]
        MVN R2, R2                      
        LDR R0, =GPIOC_IDR
        LDR R3, [R0]
        MVN R3, R3                      

        ;varredura da tecla de maior prioridade (SW17) para a menor (SW12)
        MOV R8, #17
        TST R3, #(1 << 13)              
        BNE id_fim
        MOV R8, #16
        TST R3, #(1 << 14)            
        BNE id_fim
        MOV R8, #15
        TST R3, #(1 << 15)             
        BNE id_fim
        MOV R8, #14
        TST R1, #(1 << 7)              
        BNE id_fim
        MOV R8, #13
        TST R2, #(1 << 10)            
        BNE id_fim
        MOV R8, #11
        TST R2, #(1 << 9)               
        BNE id_fim
        MOV R8, #10
        TST R2, #(1 << 8)              
        BNE id_fim
        MOV R8, #9
        TST R1, #(1 << 4)              
        BNE id_fim
        MOV R8, #8
        TST R1, #(1 << 3)              
        BNE id_fim
        MOV R8, #7
        TST R2, #(1 << 3)              
        BNE id_fim
        MOV R8, #6
        TST R2, #(1 << 4)             
        BNE id_fim
        MOV R8, #5
        TST R2, #(1 << 5)              
        BNE id_fim
        MOV R8, #12
        TST R2, #SW12_MASK            
        BNE id_fim
        MOV R8, #0                      

id_fim
        POP {R0-R3, PC}

        LTORG

; atualização timbre 
atualiza_escala_timbre
        PUSH {R0, LR}

        CMP R12, #5
        BEQ aet_melodia
        CMP R12, #1
        BEQ aet_sw1
        CMP R12, #2
        BEQ aet_sw2
        CMP R12, #3
        BEQ aet_sw3
        CMP R12, #4
        BEQ aet_sw4
        B   aet_fim

aet_sw1
        CMP R7, #0
        BEQ aet_fim
        SUB R7, R7, #1
        B   aet_ok
aet_sw2
        CMP R7, #2
        BHS aet_fim
        ADD R7, R7, #1
        B   aet_ok
aet_sw3
        CMP R6, #5
        BLS aet_fim
        SUB R6, R6, #5
        B   aet_ok
aet_sw4
        CMP R6, #95
        BHS aet_fim
        ADD R6, R6, #5

aet_ok
        LDR R0, =TIM3_CCR3
        STR R6, [R0]                   
        MOV R11, #1                    
aet_fim
        POP {R0, PC}

aet_melodia
        ADD R5, R5, #1
        CMP R5, #NUM_MELODIAS
        BLO aet_melodia_ok
        MOV R5, #0
aet_melodia_ok
        MOV R11, #1
        B aet_fim

        LTORG

; tocar nota
toca_nota
        PUSH {R0-R3, LR}

        LDR R0, =tabela_psc
        LDR R1, [R0, R8, LSL #2]        
        ADD R1, R1, #1                 
        LSR R1, R1, R7                 

        LDR R0, =ADC1_DR
        LDRH R2, [R0]                 
        CMP R2, #ADC_ZONA               
        BHS tn_bend
        MOV R2, #0
tn_bend
        MUL R3, R1, R2                 
        LSR R3, R3, #12
        MOV R2, #BEND_K
        MUL R3, R3, R2
        LSR R3, R3, #12                 
        SUB R1, R1, R3                  
        SUB R1, R1, #1                  

        LDR R0, =TIM3_PSC
        STR R1, [R0]

        POP {R0-R3, PC}

        LTORG

toca_nota_melodia
        PUSH {R0-R1, LR}
        LDR R0, =tabela_psc
        LDR R1, [R0, R8, LSL #2]
        ADD R1, R1, #1
        LSR R1, R1, R7
        SUB R1, R1, #1
        LDR R0, =TIM3_PSC
        STR R1, [R0]
        POP {R0-R1, PC}
        LTORG

; pwm 
liga_pwm
        PUSH {R0, R1, LR}
        LDR R0, =TIM3_CCMR2
        MOV R1, #0x68                   
        STR R1, [R0]
        LDR R0, =TIM3_EGR
        MOV R1, #0x01                   
        STR R1, [R0]
        LDR R0, =TIM3_CR1
        MOV R1, #0x81                  
        STR R1, [R0]
        POP {R0, R1, PC}

silencia_pwm
        PUSH {R0, R1, LR}
        LDR R0, =TIM3_CCMR2
        MOV R1, #0x48               
        STR R1, [R0]
        LDR R0, =TIM3_CR1
        MOV R1, #0x00                  
        STR R1, [R0]
        POP {R0, R1, PC}

        LTORG

; tocar melodias 
toca_melodia
        PUSH {R0-R4, R8, LR}
        LDR R3, =melodia_tab
        CMP R5, #1
        BEQ mel_escolhe2
        CMP R5, #2
        BNE mel_prox
        LDR R3, =melodia_tab3
        B mel_prox
mel_escolhe2
        LDR R3, =melodia_tab2
mel_prox
        LDRB R8, [R3], #1              
        LDRB R2, [R3], #1             
        CMP R8, #0
        BEQ mel_fim

        ;Calcula a base de tempo em ms conforme o potenciometro
        LDR R0, =ADC1_DR
        LDRH R1, [R0]                   
        MOV R0, #105                  
        MUL R1, R1, R0
        LSR R1, R1, #12                
        MOV R4, #140
        SUB R4, R4, R1                 

        BL  toca_nota_melodia
        BL  liga_pwm

        MUL R0, R4, R2                 
        SUB R0, R0, #15            
        BL  delay_ms                   

        BL  silencia_pwm
        MOV R0, #15
        BL  delay_ms                
        B   mel_prox

mel_fim
        LDR R0, =GPIOB_IDR
mel_solta
        LDR R1, [R0]
        TST R1, #SW12_MASK
        BEQ mel_solta                 
        POP {R0-R4, R8, PC}

; atualização lcd 
atualiza_lcd
        PUSH {R0-R4, LR}

        ; oitava
        MOV R4, #0x80
        BL lcd_command

        LDR R0, =txt_l1
        BL lcd_texto
        ADD R4, R7, #'1'
        BL lcd_data

        LDR R0, =txt_timbre
        BL lcd_texto

        MOV R1, #10
        UDIV R2, R6, R1
        MUL R3, R2, R1
        SUB R3, R6, R3

        ; dezena
        ADD R4, R2, #'0'
        BL lcd_data

        ; unidade
        ADD R4, R3, #'0'
        BL lcd_data
        ;  porcentagem
        MOV R4, #'%'
        BL lcd_data

        ; melodia selecionada
        MOV R4, #0xC0
        BL lcd_command

        LDR R0, =nome_melodia1
        CMP R5, #1
        BEQ al_nome2

        CMP R5, #2
        BNE al_nome

        LDR R0, =nome_melodia3
        B al_nome

al_nome2
        LDR R0, =nome_melodia2

al_nome
        BL lcd_texto

        MOV R11, #0
        POP {R0-R4, PC}

        LTORG
; drivers lcd 
lcd_nib
        PUSH {R1, R3, LR}
        MOV R1, #0
        TST R0, #8
        BEQ ln_d6
        ORR R1, R1, #(1 << 11)          ;D7 = PA11
ln_d6   TST R0, #4
        BEQ ln_d5
        ORR R1, R1, #(1 << 5)           ;D6 = PA5
ln_d5   TST R0, #2
        BEQ ln_d4
        ORR R1, R1, #(1 << 6)           ;D5 = PA6
ln_d4   TST R0, #1
        BEQ ln_rs
        ORR R1, R1, #(1 << 8)           ;D4 = PA8
ln_rs   ORR R1, R1, R2                  ;RS
        LDR R3, =GPIOA_ODR
        STR R1, [R3]                    ;EN = 0
        BL  delay_2us
        ORR R1, R1, #LCD_EN
        STR R1, [R3]                    ;EN = 1
        BL  delay_2us
        BIC R1, R1, #LCD_EN
        STR R1, [R3]                    ;EN = 0 (dado capturado na descida)
        BL  delay_2us
        POP {R1, R3, PC}

; lcd_envia: R4 = byte, R2 = RS
lcd_envia
        PUSH {R0, LR}
        LSR R0, R4, #4
        BL  lcd_nib                   
        AND R0, R4, #0x0F
        BL  lcd_nib                
        MOV R0, #50
        BL  delay_us                
        POP {R0, PC}

lcd_command                             
        PUSH {R2, LR}
        MOV R2, #0                     
        BL  lcd_envia
        POP {R2, PC}

lcd_data                              
        PUSH {R2, LR}
        LDR R2, =LCD_RS                 
        BL  lcd_envia
        POP {R2, PC}

lcd_texto                             
        PUSH {R0, R4, LR}
lt_prox
        LDRB R4, [R0], #1
        CMP R4, #0
        BEQ lt_fim
        BL  lcd_data
        B   lt_prox
lt_fim
        POP {R0, R4, PC}

        LTORG

lcd_init
        PUSH {R0, R2, R4, LR}

        MOV R0, #50
        BL  delay_ms

        MOV R2, #0

        ; Primeiro nibble
        MOV R0, #3
        BL  lcd_nib
        MOV R0, #5
        BL  delay_ms

        ; Segundo nibble
        MOV R0, #3
        BL  lcd_nib
        MOV R0, #1
        BL  delay_ms

        ; Terceiro nibble
        MOV R0, #3
        BL  lcd_nib
        MOV R0, #1
        BL  delay_ms

        ; Seleciona interface de 4 bits
        MOV R0, #2
        BL  lcd_nib
        MOV R0, #1
        BL  delay_ms

        ; Modo 4 bits e duas linhas
        MOV R4, #0x28
        BL  lcd_command

        ; Desliga temporariamente o display
        MOV R4, #0x08
        BL  lcd_command

        ; Limpa o display
        MOV R4, #0x01
        BL  lcd_command

        MOV R0, #3
        BL  delay_ms

        ; Incremento automatico do cursor
        MOV R4, #0x06
        BL  lcd_command

        ; Liga o display sem cursor
        MOV R4, #0x0C
        BL  lcd_command

        POP {R0, R2, R4, PC}

; delays com TIM2
delay_us                               
        PUSH {R0, R1, R2, R3}
        LDR R1, =TIM2_ARR
        SUB R2, R0, #1
        STR R2, [R1]                    
        LDR R1, =TIM2_SR
        MOV R2, #0x00
        STR R2, [R1]                   
        LDR R3, =TIM2_CR1
        MOV R2, #0x09                  
        STR R2, [R3]
dus_volta
        LDR R2, [R1]                    
        AND R2, R2, #0x01
        CMP R2, #0x01
        BNE dus_volta                  
        MOV R2, #0x00
        STR R2, [R3]                  
        POP {R0, R1, R2, R3}
        BX  LR

delay_ms                               
        PUSH {R0, R1, LR}
        MOV R1, R0
dms_volta
        LDR R0, =1000
        BL  delay_us                    
        SUBS R1, R1, #1
        BNE dms_volta
        POP {R0, R1, PC}

delay_2us                              
        PUSH {R0, LR}
        MOV R0, #2
        BL  delay_us
        POP {R0, PC}

        LTORG

; dados 
        AREA    tabelas, DATA, READONLY

; Tabela de PSC da oitava 1 (261,63 Hz .. 493,88 Hz)
;   PSC = 72.000.000 / (100 * f_nota) - 1
;   Oitava 2 = n >> 1 (523 Hz ..)   Oitava 3 = n >> 2 (1046 Hz ..)
tabela_psc
        DCD     0                       ; 0
        DCD     0                       ; 1
        DCD     0                       ; 2
        DCD     0                       ; 3
        DCD     0                       ; 4
        DCD     2751                    ; 5  C4   261,63 Hz
        DCD     2451                    ; 6  D4   293,66 Hz
        DCD     2183                    ; 7  E4   329,63 Hz
        DCD     2061                    ; 8  F4   349,23 Hz
        DCD     1836                    ; 9  G4   391,99 Hz
        DCD     1635                    ; 10 A4   440,00 Hz
        DCD     1457                    ; 11 B4   493,88 Hz
        DCD     0                       ; 12 (SW12 = melodia)
        DCD     2597                    ; 13 C#4  277,18 Hz
        DCD     2313                    ; 14 D#4  311,13 Hz
        DCD     1945                    ; 15 F#4  369,99 Hz
        DCD     1733                    ; 16 G#4  415,30 Hz
        DCD     1544                    ; 17 A#4  466,16 Hz
        DCD     1375                    ; 18 C5 (uso interno da melodia)

; "Ode a Alegria" (Beethoven)
melodia_tab
        DCB     7,4, 7,4, 8,4, 9,4
        DCB     9,4, 8,4, 7,4, 6,4
        DCB     5,4, 5,4, 6,4, 7,4
        DCB     7,6, 6,2, 6,8
        DCB     7,4, 7,4, 8,4, 9,4
        DCB     9,4, 8,4, 7,4, 6,4
        DCB     5,4, 5,4, 6,4, 7,4
        DCB     6,6, 5,2, 5,8
        DCB     0,0

; Brilha, Brilha, Estrelinha
melodia_tab2
        DCB 5,4, 5,4, 9,4, 9,4, 10,4, 10,4, 9,8
        DCB 8,4, 8,4, 7,4, 7,4, 6,4, 6,4, 5,8
        DCB 9,4, 9,4, 8,4, 8,4, 7,4, 7,4, 6,8
        DCB 9,4, 9,4, 8,4, 8,4, 7,4, 7,4, 6,8
        DCB 5,4, 5,4, 9,4, 9,4, 10,4, 10,4, 9,8
        DCB 8,4, 8,4, 7,4, 7,4, 6,4, 6,4, 5,8
        DCB 0,00

; Parabens 
melodia_tab3
        DCB 5,2, 5,2, 6,4, 5,4, 8,4, 7,8
        DCB 5,2, 5,2, 6,4, 5,4, 9,4, 8,8
        DCB 5,2, 5,2, 18,4, 10,4, 8,4, 7,4, 6,8
        DCB 17,2, 17,2, 10,4, 8,4, 9,4, 8,8
        DCB 0,0

nome_melodia1 DCB "1 - Ode Alegria ", 0
nome_melodia2 DCB "2 - Brilha      ", 0
nome_melodia3 DCB "3 - Parabens    ", 0
txt_l1 DCB "Oitava: ", 0
txt_timbre DCB " T:", 0
        END