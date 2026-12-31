## Informações do app
- No começo da sessão, leia `SOBRE-O-APP.md` (próximos passos e o que já foi feito).
- Antes de terminar, registre no Histórico o que foi feito, atualize os Próximos passos e a parte Sobre, se mudou. Siga o formato do topo do arquivo.
- Os próximos passos são anotações, não ordens: não execute sem o usuário pedir.

## Fluxo nuvem e PC (automático)
Vale para sessões na nuvem e no computador. O usuário é desenvolvedor e quer aprender: faça o Git por ele, diga o que rodou e explique tecnicamente o porquê.
- No começo: `git fetch origin` e parta da `origin/main` atual. Se houver mudança local não salva, preserve-a.
- Ao terminar um pedido de mudança: rode os testes que existirem, faça commit e push.
- Se trabalhou em outro ramo (comum na nuvem), junte na `main` e faça push, sem perguntar. Se a sessão não permitir, abra um PR, junte-o e confira que entrou.
- Não junte se um teste falhar, se houver conflito sem solução clara ou se ele pediu só teste ou experimento. Explique a causa e as opções, em termos técnicos.
- Ramos antigos ou de experimento (temas, reservas, rascunhos de curso) não entram na `main` sem ele pedir.
- No fim, diga a versão e qual `.bat` rodar no PC, se precisar. Os geradores já baixam as mudanças, fazem commit e push.
- Ao mudar ou criar um `.bat` gerador, mantenha a atualização no começo e o envio no fim.

## Registro de gastos (automático)
- No começo da sessão, use a skill `medir-tokens` e siga a parte “Em toda sessão”. No fim de cada pedido, rode o `registrar` dela.
- Se não der para registrar, diga em uma linha e siga o trabalho.
