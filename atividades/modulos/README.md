# Módulos

Aqui ficarão os módulos reutilizáveis criados ao longo do curso. Um módulo é uma pasta com `.tf` que funciona como uma **função**: recebe variáveis (entradas), cria recursos e devolve outputs (saídas).

Estrutura padrão de cada módulo (convenção oficial da HashiCorp):

```
modulos/<nome>/
├── README.md      ← o que faz, entradas e saídas
├── versions.tf    ← versões exigidas
├── variables.tf   ← entradas
├── main.tf        ← recursos
├── outputs.tf     ← saídas
└── tests/         ← testes com `terraform test`
```
