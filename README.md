Perguntas legais para fazer para os alunos que apresentaram o projeto de:

L1. Como a frequência de cada nota é gerada? Por que o ARR é 99 e a nota muda pelo
PSC? Esperado: f = 72 MHz / (100 × (PSC+1)). Com ARR = 99 o período tem 100 contagens,
então CCR3 já é o duty em % e SW3/SW4 só somam 5 e gravam, sem conta de escala.
Exemplo: Lá 440 Hz pede PSC+1 = 720000/440 ≈ 1636, logo PSC = 1635 (tabela, linha 730).
Aprofundamento: qual a limitação disso? A frequência fica discretizada e sobra um erro
de alguns cents nas oitavas altas.


P1. Como o código diferencia tecla pressionada de tecla mantida? Como é o debounce?
Esperado: R10 guarda o estado anterior de SW1–SW4. Se nada mudou, R12 = 0 e não há
evento. Se mudou, espera 80 ms, lê de novo e calcula BIC R2, R0, R10 , que isola só as
bordas de subida. Cada aperto vira exatamente um passo (5% ou uma oitava), sem
repetição. O MVN existe porque as teclas são ativas em nível baixo. Observação: o atraso
de 80 ms também ocorre na soltura.


A1. Sigam um aperto de ponta a ponta: Lá na oitava 2, potenciômetro no meio. Do pino
até a onda em PB0. Esperado: identifica_tecla dá R8 = 10. principal chama
toca_nota : tabela_psc[10] = 1635, +1 = 1636, >>1 = 818, desconta o bending, grava o
PSC. Se R9 = 0, liga_pwm . Depois R9 = 10. A onda é gerada pelo hardware, sem CPU, em ≈
880 Hz mais o bending. Ao soltar, R8 = 0 e silencia_pwm .