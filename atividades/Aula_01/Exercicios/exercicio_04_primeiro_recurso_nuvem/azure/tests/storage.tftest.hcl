# =====================================================================
# Testes sem assinatura da Azure, com provider falso (mock_provider).
# =====================================================================

mock_provider "azurerm" {
  # O provider falso inventa valores aleatórios para atributos
  # calculados. Mas o container precisa de um `id` com formato de ID da
  # Azure, então fixamos um valor plausível para a Storage Account.
  mock_resource "azurerm_storage_account" {
    defaults = {
      id = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-teste/providers/Microsoft.Storage/storageAccounts/stteste"
    }
  }
}

variables {
  projeto = "cursoalura"
}

run "nome_da_storage_account_respeita_as_regras" {
  command = apply

  assert {
    # Só minúsculas e números, de 3 a 24 caracteres.
    condition     = can(regex("^[a-z0-9]{3,24}$", azurerm_storage_account.dados.name))
    error_message = "Nome inválido para Storage Account."
  }
}

run "seguranca_minima_ligada" {
  command = apply

  assert {
    condition     = azurerm_storage_account.dados.min_tls_version == "TLS1_2" && !azurerm_storage_account.dados.allow_nested_items_to_be_public
    error_message = "TLS 1.2 e bloqueio de acesso público deveriam estar ligados."
  }

  assert {
    condition     = azurerm_storage_container.primeiro.container_access_type == "private"
    error_message = "O container deveria ser privado."
  }
}

run "recusa_projeto_com_hifen" {
  command = plan

  variables {
    projeto = "curso-alura"
  }

  expect_failures = [var.projeto]
}
