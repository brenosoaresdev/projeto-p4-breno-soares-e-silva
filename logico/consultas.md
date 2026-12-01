# [P4-ETAPA-07] Consultas da implementação lógica

**Aluno:** Breno Soares e Silva  
**Projeto:** Sistema de Controle e Análise de Fluxo de Caixa para Microempresas

As consultas abaixo devem ser executadas no SWI-Prolog após carregar o arquivo `fluxo_caixa.pl`.

## 1. Movimentações de setembro de 2026

**Consulta:**

```prolog
?- movimentacao_periodo(9, 2026, Id, Descricao, Tipo, Categoria, Valor).
```

**Resultado esperado:** quatro respostas, correspondentes a `l001`, `l002`, `l003` e `l004`.

**Explicação:** o Prolog unifica as variáveis com cada fato do período e encontra as respostas por backtracking.

## 2. Total de receitas de setembro de 2026

**Consulta:**

```prolog
?- total_receitas(9, 2026, Total).
```

**Resultado esperado:** `Total = 2000`.

**Explicação:** a regra encontra todas as receitas do período e soma seus valores recursivamente.

## 3. Total de despesas de setembro de 2026

**Consulta:**

```prolog
?- total_despesas(9, 2026, Total).
```

**Resultado esperado:** `Total = 1100`.

**Explicação:** são somadas as despesas de fornecedores e marketing registradas no período.

## 4. Saldo de setembro de 2026

**Consulta:**

```prolog
?- saldo(9, 2026, Saldo).
```

**Resultado esperado:** `Saldo = 900`.

**Explicação:** o saldo é a relação entre o total de receitas e o total de despesas.

## 5. Classificação de setembro de 2026

**Consulta:**

```prolog
?- classificacao(9, 2026, Classificacao).
```

**Resultado esperado:** `Classificacao = positivo`.

**Explicação:** como o saldo é maior que zero, a regra de resultado positivo é satisfeita.

## 6. Total de marketing em setembro de 2026

**Consulta:**

```prolog
?- total_categoria(marketing, 9, 2026, Total).
```

**Resultado esperado:** `Total = 300`.

**Explicação:** a consulta relaciona período, categoria e movimentações do tipo despesa.

## 7. Maior categoria de despesa em março de 2027

**Consulta:**

```prolog
?- maior_categoria_despesa(3, 2027, Categoria, Total).
```

**Resultado esperado:** `Categoria = aluguel, Total = 900`.

**Explicação:** a regra calcula os totais das categorias e procura aquela que possui o maior valor.

## 8. Despesa abaixo do limite

**Consulta:**

```prolog
?- resultado_limite(transporte, 4, 2027, Total, Limite, Situacao, Diferenca).
```

**Resultado esperado:** `Total = 350, Limite = 500, Situacao = dentro_do_limite, Diferenca = 150`.

**Explicação:** as despesas de transporte são menores que o limite definido para o período.

## 9. Limite ultrapassado

**Consulta:**

```prolog
?- resultado_limite(marketing, 5, 2027, Total, Limite, Situacao, Diferenca).
```

**Resultado esperado:** `Total = 300, Limite = 250, Situacao = ultrapassado, Diferenca = 50`.

**Explicação:** o total de marketing supera o limite em cinquenta reais.

## 10. Período sem movimentação

**Consulta:**

```prolog
?- classificacao(6, 2027, Classificacao).
```

**Resultado esperado:** `Classificacao = sem_movimentacao`.

**Explicação:** a negação por falha confirma que não existe movimentação nesse período.

## 11. Despesa igual ao limite

**Consulta:**

```prolog
?- resultado_limite(aluguel, 7, 2027, Total, Limite, Situacao, Diferenca).
```

**Resultado esperado:** `Total = 800, Limite = 800, Situacao = atingido, Diferenca = 0`.

**Explicação:** o total é exatamente igual ao limite e, por isso, ele foi atingido, mas não ultrapassado.

## 12. Empate entre maiores categorias

**Consulta:**

```prolog
?- maior_categoria_despesa(8, 2027, Categoria, Total).
```

**Resultado esperado:** primeiro `Categoria = fornecedores, Total = 900` e, ao solicitar outra resposta, `Categoria = aluguel, Total = 900`.

**Explicação:** o backtracking permite obter todas as categorias empatadas no maior valor.

## 13. Entrada inválida

**Consulta:**

```prolog
?- movimentacao_valida(teste, 'Pagamento de aluguel', despesa, aluguel, -800, 9, 2027).
```

**Resultado esperado:** `false`.

**Explicação:** a relação não pode ser satisfeita porque o valor informado não é maior que zero.
