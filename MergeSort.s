main:
# Reserva 32 bytes na pilha, 28 para o vetor e 4 para guardar o $fp antigo.
        addi    $sp, $sp, -32
        sw      $fp, 28($sp)
# $fp passa a apontar para onde o $fp antigo foi guardado
        addi    $fp, $sp, 28            

# Monta o vetor v = {38, 27, 43, 3, 9, 82, 10} na pilha
# v[0] fica em -28($fp) e v[6] em -4($fp).
        addi    $t0, $zero, 38
        sw      $t0, -28($fp)
        addi    $t0, $zero, 27
        sw      $t0, -24($fp)
        addi    $t0, $zero, 43
        sw      $t0, -20($fp)
        addi    $t0, $zero, 3
        sw      $t0, -16($fp)
        addi    $t0, $zero, 9
        sw      $t0, -12($fp)
        addi    $t0, $zero, 82
        sw      $t0, -8($fp)
        addi    $t0, $zero, 10
        sw      $t0, -4($fp)

# argumentos do merge sort

# $a0 = endereco do primeiro elemento do vetor
        addi    $a0, $fp, -28
 # $a1 = esq = 0 (primeira posicao)           
        addi    $a1, $zero, 0
# $a2 = dir = 6 (ultima posicao, tamanho 7 - 1)          
        addi    $a2, $zero, 6           
        jal     merge_sort
# guarda em $s7 o endereco do vetor ja ordenado
        addi    $s7, $fp, -28           
        j       fim

merge_sort:
# salva na pilha os dados que precisam serem salvos para não serem perdidos
        addi    $sp, $sp, -24
        sw      $fp, 20($sp)
        addi    $fp, $sp, 20
        sw      $ra, -20($fp)
        sw      $a0, -16($fp)
        sw      $a1, -12($fp)
        sw      $a2, -8($fp)
        sw      $s0, -4($fp)

# se esq >= dir, o trecho tem 0 ou 1 elemento
# se slt for igual a 0, vai pro retorno
        slt     $t9, $a1, $a2
        beq     $t9, $zero, retorna

# calcula o meio
        add     $t0, $a1, $a2
        sra     $s0, $t0, 1

# ordena a metade da esquerda

# recupera o vetor da pilha
        lw      $a0, -16($fp)           
        lw      $a1, -12($fp)
 # dir passa a ser o meio
        add     $a2, $s0, $zero        
        jal     merge_sort

# ordena a metade da direita
        lw      $a0, -16($fp)
# esq passa a ser meio + 1
        addi    $a1, $s0, 1             
        lw      $a2, -8($fp)
        jal     merge_sort

 # junta as duas metades ordenadas
        lw      $a0, -16($fp)
        lw      $a1, -12($fp)
        add     $a2, $s0, $zero
        lw      $a3, -8($fp)
        jal     merge

retorna:
# desfaz as inicializações, liberando a pilha.
        lw      $ra, -20($fp)
        lw      $a0, -16($fp)
        lw      $a1, -12($fp)
        lw      $a2, -8($fp)
        lw      $s0, -4($fp)
        addi    $sp, $fp, 4
        lw      $fp, 0($fp)
        jr      $ra

merge:
# Junta de forma ordenada
# $t0 = i, aponta pro primeiro elemento da metade a esquerda
# $t1 = j, aponta pro primeiro elemento da metade a direita
        add     $t0, $a1, $zero
        addi    $t1, $a2, 1

loop:
# Termina quando i passou do meio ou j passou de dir.
# Se uma das metades acabou, o que sobrou da outra ja esta na posicao certa.

# meio < i
        slt     $t9, $a2, $t0           
        bne     $t9, $zero, sai
 # dir < j
        slt     $t9, $a3, $t1          
        bne     $t9, $zero, sai

# Le v[i] em $t4 e v[j] em $t5.
# O endereco e vetor + posicao * 4.

 # posicao * 4
        sll     $t4, $t0, 2
# mais vetor, que aponta pro primeiro elemento            
        add     $t4, $t4, $a0           
        lw      $t4, 0($t4)
        sll     $t5, $t1, 2
        add     $t5, $t5, $a0
        lw      $t5, 0($t5)

 # se v[j] < v[i], v[j] precisa ir para a posicao i.
        slt     $t9, $t5, $t4

# Se vai trocar, a metade esquerda ganha um elemento, logo o meio aumenta 1, e j anda.
# Somar $t9 faz isso, soma 1 se vai trocar e 0 se nao vai.
# $t2 é posicao atual de v[j], chamamos de k.
        add     $t2, $t1, $zero
        add     $a2, $a2, $t9
        add     $t1, $t1, $t9
# se v[i] ja era menor ou igual, nao troca nada
        beq     $t9, $zero, prox

troca:
# Leva v[k] para a posicao i trocando com o vizinho da esquerda.
# igual a 1 se i < posicao[k], ou seja, ainda nao chegou na posicao i
        slt     $t3, $t0, $t2
 # chegou
        beq     $t3, $zero, prox       
        sll     $t6, $t2, 2
# endereco de v[k], t2 contem o indice
        add     $t6, $t6, $a0         

# troca
        lw      $t7, 0($t6)
        lw      $t8, -4($t6)
        sw      $t8, 0($t6)
        sw      $t7, -4($t6)
        addi    $t2, $t2, -1
# repete ate chegar na posicao i
        j       troca

prox:

# a posicao i esta certa, passa para a proxima
        addi    $t0, $t0, 1         
        j       loop

sai:
        jr      $ra

fim: