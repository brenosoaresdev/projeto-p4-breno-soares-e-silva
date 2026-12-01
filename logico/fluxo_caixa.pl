:- encoding(utf8).

% Categorias aceitas pelo sistema.
categoria(vendas).
categoria(servicos).
categoria(fornecedores).
categoria(aluguel).
categoria(marketing).
categoria(transporte).
categoria(outros).

tipo(receita).
tipo(despesa).

% movimentacao(Id, Descricao, Tipo, Categoria, Valor, Mes, Ano).
movimentacao(l001, 'Venda de camisetas', receita, vendas, 1500, 9, 2026).
movimentacao(l002, 'Servico realizado', receita, servicos, 500, 9, 2026).
movimentacao(l003, 'Compra de materiais', despesa, fornecedores, 800, 9, 2026).
movimentacao(l004, 'Anuncio em rede social', despesa, marketing, 300, 9, 2026).
movimentacao(l005, 'Servico realizado', receita, servicos, 1200, 10, 2026).
movimentacao(l006, 'Compra de mercadorias', despesa, fornecedores, 1500, 10, 2026).
movimentacao(l007, 'Venda de produtos', receita, vendas, 2000, 11, 2026).
movimentacao(l008, 'Pagamento a fornecedor', despesa, fornecedores, 2000, 11, 2026).
movimentacao(l009, 'Fornecedor A', despesa, fornecedores, 600, 3, 2027).
movimentacao(l010, 'Fornecedor B', despesa, fornecedores, 200, 3, 2027).
movimentacao(l011, 'Aluguel da empresa', despesa, aluguel, 900, 3, 2027).
movimentacao(l012, 'Transporte local', despesa, transporte, 100, 3, 2027).
movimentacao(l013, 'Combustivel', despesa, transporte, 150, 4, 2027).
movimentacao(l014, 'Frete', despesa, transporte, 200, 4, 2027).
movimentacao(l015, 'Anuncio A', despesa, marketing, 200, 5, 2027).
movimentacao(l016, 'Anuncio B', despesa, marketing, 100, 5, 2027).
movimentacao(l017, 'Aluguel da empresa', despesa, aluguel, 800, 7, 2027).
movimentacao(l018, 'Compra de estoque', despesa, fornecedores, 900, 8, 2027).
movimentacao(l019, 'Aluguel da empresa', despesa, aluguel, 900, 8, 2027).
movimentacao(l020, 'Campanha de marketing', despesa, marketing, 300, 8, 2027).

% limite(Categoria, Valor, Mes, Ano).
limite(transporte, 500, 4, 2027).
limite(marketing, 250, 5, 2027).
limite(aluguel, 800, 7, 2027).

% Uma movimentacao e valida quando satisfaz todas as regras abaixo.
movimentacao_valida(Id, Descricao, Tipo, Categoria, Valor, Mes, Ano) :-
    nonvar(Id),
    nonvar(Descricao),
    tipo(Tipo),
    categoria(Categoria),
    number(Valor),
    Valor > 0,
    integer(Mes),
    Mes >= 1,
    Mes =< 12,
    integer(Ano),
    Ano > 0.

% Consultas relacionais por periodo, tipo e categoria.
movimentacao_periodo(Mes, Ano, Id, Descricao, Tipo, Categoria, Valor) :-
    movimentacao(Id, Descricao, Tipo, Categoria, Valor, Mes, Ano).

receita_periodo(Mes, Ano, Id, Descricao, Categoria, Valor) :-
    movimentacao(Id, Descricao, receita, Categoria, Valor, Mes, Ano).

despesa_periodo(Mes, Ano, Id, Descricao, Categoria, Valor) :-
    movimentacao(Id, Descricao, despesa, Categoria, Valor, Mes, Ano).

% Soma recursiva de uma lista.
soma_lista([], 0).
soma_lista([Valor | Resto], Total) :-
    soma_lista(Resto, Parcial),
    Total is Valor + Parcial.

total_receitas(Mes, Ano, Total) :-
    findall(Valor,
            receita_periodo(Mes, Ano, _, _, _, Valor),
            Valores),
    soma_lista(Valores, Total).

total_despesas(Mes, Ano, Total) :-
    findall(Valor,
            despesa_periodo(Mes, Ano, _, _, _, Valor),
            Valores),
    soma_lista(Valores, Total).

saldo(Mes, Ano, Saldo) :-
    total_receitas(Mes, Ano, Receitas),
    total_despesas(Mes, Ano, Despesas),
    Saldo is Receitas - Despesas.

% Negacao por falha: o periodo e vazio quando nao existe movimentacao.
sem_movimentacao(Mes, Ano) :-
    \+ movimentacao(_, _, _, _, _, Mes, Ano).

% O corte impede que outra classificacao seja buscada depois da correta.
classificacao(Mes, Ano, sem_movimentacao) :-
    sem_movimentacao(Mes, Ano), !.
classificacao(Mes, Ano, positivo) :-
    saldo(Mes, Ano, Saldo),
    Saldo > 0, !.
classificacao(Mes, Ano, negativo) :-
    saldo(Mes, Ano, Saldo),
    Saldo < 0, !.
classificacao(_, _, equilibrio).

total_categoria(Categoria, Mes, Ano, Total) :-
    categoria(Categoria),
    findall(Valor,
            despesa_periodo(Mes, Ano, _, _, Categoria, Valor),
            Valores),
    soma_lista(Valores, Total).

% Pode produzir mais de uma resposta por backtracking quando houver empate.
maior_categoria_despesa(Mes, Ano, Categoria, Total) :-
    findall(Valor-Cat,
            (categoria(Cat),
             total_categoria(Cat, Mes, Ano, Valor),
             Valor > 0),
            Pares),
    max_member(Total-_, Pares),
    member(Total-Categoria, Pares).

comparar_limite(Total, Limite, ultrapassado, Diferenca) :-
    Total > Limite,
    Diferenca is Total - Limite, !.
comparar_limite(Total, Limite, atingido, 0) :-
    Total =:= Limite, !.
comparar_limite(Total, Limite, dentro_do_limite, Diferenca) :-
    Total < Limite,
    Diferenca is Limite - Total.

resultado_limite(Categoria, Mes, Ano, Total, Limite, Situacao, Diferenca) :-
    limite(Categoria, Limite, Mes, Ano),
    total_categoria(Categoria, Mes, Ano, Total),
    comparar_limite(Total, Limite, Situacao, Diferenca).

sem_limite_definido(Categoria, Mes, Ano) :-
    categoria(Categoria),
    \+ limite(Categoria, _, Mes, Ano).

identificador_unico(Id) :-
    findall(Id, movimentacao(Id, _, _, _, _, _, _), Ocorrencias),
    length(Ocorrencias, 1).
