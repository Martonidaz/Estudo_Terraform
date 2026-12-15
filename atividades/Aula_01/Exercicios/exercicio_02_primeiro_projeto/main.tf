# =====================================================================
# main.tf: um único recurso, para praticar os quatro comandos do curso
# (init, plan, apply, destroy) sem nuvem e sem custo.
# =====================================================================

# Cria o arquivo saida/ola.txt com o texto da variável.
resource "local_file" "ola" {
  # path.module = a pasta deste exercício, onde quer que ela esteja.
  filename = "${path.module}/saida/ola.txt"

  # O conteúdo vem da variável. Mudou a variável, muda o estado desejado.
  content = "${var.mensagem}\n"
}
