# Estudo de Terraform

Meus exercícios de infraestrutura como código: criar recursos de nuvem por arquivos de texto, com
histórico e revisão, em vez de cliques no portal.

## Por onde começar

| Pasta | O que tem |
|---|---|
| [`atividades`](atividades/README.md) | exercícios por aula, comentados linha a linha |
| [`terraform-alura`](terraform-alura) | projeto do curso: buckets S3 na AWS |
| [`terraform-alura-foreach`](terraform-alura-foreach) | o mesmo projeto, com um bucket por item de uma lista (`for_each`) |

O primeiro exercício, em `atividades/Aula_01`, roda no seu computador, sem conta em nuvem e sem custo.

## Como rodar um exercício

Dentro da pasta do exercício:

```
terraform init      # baixa o que o projeto precisa
terraform plan      # mostra o que vai mudar, sem mudar nada
terraform apply     # aplica, depois de você confirmar
terraform destroy   # apaga tudo o que foi criado
```

Os projetos da AWS criam recursos reais. Leia o `plan` antes do `apply` e termine com o `destroy`.

A instalação está no [guia das atividades](atividades/README.md).
