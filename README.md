# Copiar Rapido Seguro Win

Aplicativo simples em PowerShell para copiar arquivos e pastas no Windows com acompanhamento visual do progresso.

## Em termos simples

O programa permite escolher uma pasta ou arquivo de origem, informar o destino e acompanhar a cópia em uma janela. Ele mostra o arquivo atual, percentual, quantidade copiada, velocidade, tempo decorrido e estimativa de tempo restante.

Também é possível colar diretamente o caminho completo. O botão principal muda de função conforme o estado: iniciar, pausar ou continuar. O cancelamento pede confirmação.

## Como executar

Abra o PowerShell e execute:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File ".\copiar-com-progresso.ps1"
```

## Funcionamento técnico

- Interface gráfica criada com Windows Forms.
- Origem aceita arquivo individual ou pasta inteira.
- Origem e destino podem ser selecionados por diálogo ou informados colando o caminho completo.
- Pastas de destino são criadas automaticamente quando necessário.
- O PowerShell inicia `rclone copy` como processo separado.
- O rclone controla a cópia, transferências paralelas, verificações, estatísticas e logs.
- A interface acompanha as linhas de estatística emitidas pelo rclone.
- O botão único usa estados `Ready`, `Copying`, `Paused`, `Completed`, `Cancelled` e `Error`.
- Pausar suspende o processo do rclone e Continuar o retoma.
- Cancelar encerra o processo do rclone depois de confirmação.
- O script evita caracteres acentuados no código para permanecer compatível com o Windows PowerShell 5.1 e evitar problemas de codificação.

## Segurança e comportamento

O programa copia e substitui arquivos existentes no destino, mas não apaga arquivos extras. Portanto, ele não funciona como uma sincronização destrutiva e não usa `/MIR`.

O botão Cancelar pede confirmação. Arquivos já concluídos permanecem no destino; a operação não é revertida automaticamente.

## Sobre rclone e o Windows Explorer

Esta versão executa rclone de verdade. O PowerShell funciona como uma interface gráfica e inicia `rclone copy` em segundo plano, com progresso, logs do processo e controle de pausa, retomada e cancelamento.

O Windows Explorer é adequado para cópias simples e ocasionais. Porém, ele oferece menos controle técnico sobre retomada, automação, logs e validação detalhada.

O rclone pode ser melhor quando a necessidade é uma cópia ou sincronização robusta e automatizada, especialmente entre discos, servidores, redes e serviços de nuvem. Entre os recursos relevantes estão cópia incremental, retomada, filtros, verificações, logs e comandos como:

```powershell
rclone copy "Z:\Jogos\Steam2\steamapps\common\Crimson Desert" "Z:\Jogos\Steam\steamapps\common\Crimson Desert" --progress --stats-one-line
```

Para usar o programa, o rclone precisa estar instalado e disponível no `PATH`. Se ele não for encontrado, a interface informa o problema antes de iniciar a cópia.

## Requisitos

- Windows 10 ou Windows 11.
- Windows PowerShell 5.1 ou PowerShell 7 com suporte a Windows Forms.
- Permissão de leitura na origem e escrita no destino.
