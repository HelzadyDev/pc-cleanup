# Meus Scripts Windows

Coleção de scripts PowerShell para automação, limpeza e manutenção do Windows 10. Cada ferramenta é independente e pode ser executada com um único comando, direto do terminal.

---

## ⚠️ Aviso de segurança

Os scripts abaixo pedem **elevação de administrador (UAC)** e alteram arquivos e configurações do sistema. Antes de rodar qualquer comando:

1. Leia o código-fonte do script (link disponível em cada seção abaixo)
2. Entenda o que ele faz antes de executar
3. Só então rode o comando de instalação

Nunca execute scripts de fontes que você não revisou, mesmo que pareçam confiáveis.

---

## 🛠️ Ferramentas disponíveis

### 🧹 Limpeza Total do PC

Limpa arquivos temporários, cache do sistema, lixeira, cache de DNS, prefetch, logs de erro e histórico de eventos. Ao final, verifica a integridade dos arquivos do sistema e oferece a opção de reiniciar o PC.

**O que o script faz:**
- Limpa arquivos temporários do usuário e do sistema
- Esvazia a Lixeira (todos os drives)
- Limpa cache do Windows Update
- Limpa cache DNS
- Limpa cache de miniaturas e prefetch
- Limpa logs de erro (CBS) e histórico do Visualizador de Eventos
- Executa Limpeza de Disco e verificação de arquivos do sistema (SFC)
- Desativa hibernação/Fast Startup
- Pede confirmação antes de reiniciar o PC

**Como usar:**

Abra o PowerShell e execute:

```powershell
irm https://raw.githubusercontent.com/HelzadyDev/pc-cleanup/main/clean/CleanWin10.ps1 | iex
```

O script pedirá elevação de administrador (UAC) automaticamente.

[📄 Ver código-fonte](./clean/CleanWin10.ps1)

---

## 📋 Requisitos

- Windows 10
- PowerShell 5.1 ou superior (já vem instalado por padrão no Windows 10)
- Conexão com a internet para baixar os scripts

---

## 🤝 Contribuindo

Sugestões, correções e melhorias são bem-vindas. Sinta-se à vontade para abrir uma *issue* ou enviar um *pull request*.

---

## 📄 Licença

Este projeto está sob a licença MIT — veja o arquivo [LICENSE](./LICENSE) para mais detalhes.