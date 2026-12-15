# =====================================================================
# main.tf: o primeiro recurso na nuvem, o bucket S3 da aula, com três
# melhorias de boas práticas.
# =====================================================================

# Melhoria 1: sufixo aleatório. O nome de um bucket precisa ser único no
# MUNDO inteiro. Em vez de inventar "alura-1-primeiro-bucket-1" e torcer,
# geramos 4 bytes aleatórios = 8 dígitos hexadecimais = 16^8 ≈ 4,3 bilhões
# de combinações. A chance de colisão fica desprezível.
resource "random_id" "sufixo" {
  byte_length = 4
}

resource "aws_s3_bucket" "primeiro_bucket" {
  # Ex.: "curso-alura-3f9a1c2b". Regras do S3: 3 a 63 caracteres,
  # minúsculas, números, hífen e ponto. Nada de "_", maiúscula ou espaço.
  bucket = "${var.projeto}-${random_id.sufixo.hex}"

  # Melhoria 2: proteção contra perda de dados. Com false, o Terraform se
  # RECUSA a destruir o bucket se ele tiver arquivos dentro.
  force_destroy = false
}

# Melhoria 3: bloqueio explícito de acesso público. A AWS já liga isso
# por padrão em buckets novos, mas declarar no código deixa a intenção
# documentada e impede que alguém desligue pelo console sem o Terraform
# perceber (o próximo plan mostraria a diferença).
resource "aws_s3_bucket_public_access_block" "primeiro_bucket" {
  bucket = aws_s3_bucket.primeiro_bucket.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}
