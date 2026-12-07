# [P4-ETAPA-08] Comparação entre as implementações funcional e lógica

**Aluno:** Breno Soares e Silva  
**Projeto:** Sistema de Controle e Análise de Fluxo de Caixa para Microempresas

## Introdução

As duas implementações resolvem o mesmo problema, mas foram construídas com formas diferentes de pensar. Na versão funcional, feita em JavaScript, organizei a solução como transformações aplicadas sobre dados. Na versão lógica, feita em Prolog, representei as movimentações como fatos e descrevi relações que precisam ser satisfeitas para responder às consultas.

Mesmo mantendo as regras de receitas, despesas, saldo, categorias e limites, a estrutura interna mudou bastante. Na programação funcional, o resultado é produzido pelo encadeamento de funções. Na programação lógica, o resultado é encontrado pelo mecanismo de inferência do Prolog a partir dos fatos e das regras disponíveis.

## 1. Representação

Na implementação funcional, os dados são representados por objetos e listas do JavaScript. O estado possui uma lista de movimentações e uma lista de limites:

```javascript
{
  movimentacoes: [],
  limites: []
}
```

Cada movimentação também é um objeto. Os valores financeiros são armazenados como números inteiros em centavos. Usei `Object.freeze` para reduzir alterações acidentais e, quando uma movimentação é cadastrada, a função devolve um novo estado em vez de modificar o anterior.

Na implementação lógica, os dados principais são fatos. Uma movimentação é representada por uma relação com sete argumentos:

```prolog
movimentacao(l001, 'Venda de camisetas', receita, vendas, 1500, 9, 2026).
```

Os limites também são fatos:

```prolog
limite(marketing, 250, 5, 2027).
```

Os cálculos e classificações são descritos por regras. Assim, a versão funcional representa o sistema como dados que passam por funções, enquanto a versão lógica representa o domínio como conhecimento formado por fatos e relações.

## 2. Controle

Na programação funcional, o programador controla quais transformações serão aplicadas e em qual combinação. Por exemplo, `consultarMovimentacoes` combina filtros de período, tipo e categoria usando a função `compor`. Já `resumoMensal` chama consultas, separa receitas e despesas, soma valores, agrupa categorias e monta um novo objeto com o resultado.

Portanto, mesmo evitando alterações diretas de estado, a implementação funcional ainda define de maneira clara o caminho usado para transformar a entrada em saída.

Na implementação lógica, o programador não descreve toda a sequência de busca. Ele informa fatos e regras e faz uma consulta. Por exemplo:

```prolog
?- saldo(9, 2026, Saldo).
```

Para responder, o Prolog procura uma regra para `saldo`, resolve as relações de total de receitas e despesas e unifica a variável `Saldo` com o resultado encontrado. O mecanismo da linguagem decide quais fatos e regras tentar para satisfazer a consulta.

Assim, na versão funcional o foco está em **como transformar os dados**. Na versão lógica, o foco está em **quais relações precisam ser verdadeiras**.

## 3. Busca

Na solução funcional, a busca é indicada diretamente pelas funções usadas. `filter` percorre as movimentações e devolve as que atendem ao predicado. `find` procura o primeiro limite correspondente e `some` verifica se já existe um identificador. O programador define os critérios e também define se deseja uma lista, apenas o primeiro resultado ou uma resposta booleana.

Na solução lógica, a busca faz parte do funcionamento do Prolog. Uma consulta pode deixar variáveis livres:

```prolog
?- movimentacao_periodo(9, 2026, Id, Descricao, Tipo, Categoria, Valor).
```

O Prolog unifica essas variáveis com os fatos compatíveis. Quando existem outras possibilidades, o backtracking permite pedir a próxima resposta. Isso também aparece em `maior_categoria_despesa`: se duas categorias empatarem, a mesma consulta pode produzir as duas soluções.

Na implementação funcional, os empates são reunidos em uma única lista por `encontrarMaioresCategorias`. Na lógica, eles podem aparecer como respostas sucessivas da mesma relação.

## 4. Recursão

Na implementação funcional, não escrevi uma função recursiva manualmente. Os percursos sobre coleções foram feitos principalmente com `filter`, `map` e `reduce`. Essas funções escondem os detalhes da repetição e permitem expressar a transformação de forma mais direta.

Na implementação lógica, a recursão aparece de forma explícita na soma de listas:

```prolog
soma_lista([], 0).
soma_lista([Valor | Resto], Total) :-
    soma_lista(Resto, Parcial),
    Total is Valor + Parcial.
```

A primeira regra é o caso-base, quando a lista está vazia. A segunda separa o primeiro valor do restante da lista e chama a mesma relação até chegar ao caso-base.

Neste projeto, a versão funcional ficou mais legível com as funções prontas de coleção. Na versão lógica, a recursão combina com a forma como listas são separadas em cabeça e cauda no Prolog.

## 5. Determinismo

As funções puras do núcleo funcional são determinísticas: a mesma entrada produz a mesma saída. `resumoMensal`, por exemplo, sempre devolve um único resumo para o mesmo estado, mês e ano. Mesmo quando existe empate entre categorias, `encontrarMaioresCategorias` devolve uma única lista contendo todas as categorias empatadas.

Na implementação lógica, algumas relações também foram feitas para produzir uma resposta determinada. `total_receitas`, `total_despesas` e `saldo` usam os fatos do período para chegar a um valor. A classificação utiliza condições e corte (`!`) para impedir que, depois de encontrar a classificação correta, o Prolog continue tentando outras regras.

Outras consultas podem produzir várias soluções. `movimentacao_periodo` encontra cada movimentação compatível por backtracking. `maior_categoria_despesa` também pode produzir mais de uma categoria quando existe empate. Esse comportamento não representa erro: ele faz parte da ideia de uma relação que possui várias respostas verdadeiras.

## 6. Legibilidade

A implementação funcional expressa melhor os cálculos e as transformações de coleções. Operações como filtrar um período, somar valores, agrupar despesas e gerar um novo estado aparecem de maneira organizada em funções pequenas. A separação entre o núcleo puro e o `main.js`, que realiza entrada e saída, também deixa claro onde estão os efeitos colaterais.

A implementação lógica expressa melhor as relações do domínio e as perguntas feitas sobre os dados. Fatos como `movimentacao` e `limite` são fáceis de reconhecer. Consultas como `saldo(9, 2026, Saldo)` e `maior_categoria_despesa(8, 2027, Categoria, Total)` ficam próximas da pergunta que se deseja responder.

Por outro lado, quem não conhece backtracking, unificação e negação por falha pode ter mais dificuldade para entender como o Prolog encontra os resultados. Da mesma forma, a composição e as funções de alta ordem do JavaScript podem ser menos claras para quem está acostumado apenas com comandos sequenciais.

## 7. Manutenção

Para uma aplicação com cadastro interativo, menu e atualização de estado durante a execução, a implementação funcional é mais fácil de continuar desenvolvendo. É possível criar novas transformações que recebem o estado e devolvem uma nova versão. Os testes automatizados com `node --test` também ajudam a verificar se uma mudança preservou o comportamento anterior.

A implementação lógica é simples de estender quando a mudança envolve novos fatos, relações ou formas de consultar o conhecimento. Para adicionar uma nova movimentação à base atual, basta acrescentar outro fato. Para criar uma pergunta diferente, pode ser suficiente definir uma nova regra usando as relações existentes.

Entretanto, a base Prolog atual é estática e não possui o mesmo menu de cadastro da versão funcional. Se o sistema precisasse de persistência, interface com usuário ou muitas atualizações de dados, seria necessário acrescentar outra camada. Por isso, a versão lógica é mais adequada para inferência e consultas, enquanto a funcional é mais conveniente para o fluxo completo da aplicação atual.

## 8. Expressividade

A programação funcional foi mais expressiva nas operações de transformação. O cadastro sem mutação é representado pela criação de um novo objeto com o operador de espalhamento. Os filtros podem ser combinados, e `reduce` expressa bem somas e agrupamentos. A imutabilidade também deixa explícito que o estado anterior deve continuar preservado.

A programação lógica foi mais expressiva nas buscas relacionais. Para encontrar movimentações de um período, não é necessário escrever um laço. Basta formular uma consulta com algumas informações conhecidas e deixar outras posições como variáveis. A unificação encontra os fatos compatíveis, e o backtracking apresenta outras soluções verdadeiras.

A regra de período sem movimentação também mostra uma característica própria do paradigma lógico:

```prolog
sem_movimentacao(Mes, Ano) :-
    \+ movimentacao(_, _, _, _, _, Mes, Ano).
```

Nesse caso, a negação por falha considera o período vazio quando não é possível provar que existe uma movimentação correspondente.

## 9. Conclusão

Nenhuma das duas implementações é melhor em todos os aspectos. A versão funcional se mostrou mais adequada para transformar coleções, calcular resumos e manter versões imutáveis do estado. Ela também se integra de forma mais simples ao menu e aos testes automatizados do projeto.

A versão lógica se mostrou mais adequada para representar conhecimento e responder perguntas sobre relações entre movimentações, períodos, categorias e limites. Unificação e backtracking permitem obter respostas sem escrever manualmente todo o procedimento de busca.

Para manter uma aplicação interativa e acrescentar novas operações de transformação, eu escolheria a solução funcional. Para criar uma base de conhecimento com consultas variadas e possibilidade de múltiplas respostas, a lógica seria mais expressiva. A comparação mostrou que a escolha depende principalmente do tipo de problema: transformação de dados favorece a programação funcional, enquanto inferência e busca relacional favorecem a programação lógica.
