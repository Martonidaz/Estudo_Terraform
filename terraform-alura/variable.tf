variable "region"{
    description = "Região onde os arquivos serão criados"
    type = string
    default = "us-east-2"
}

variable "bucket_name"{
    description = "Nome do bucket S3"
    type = string
}