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
- A cópia preserva a data de modificação dos arquivos.
- O progresso total é calculado usando o tamanho em bytes, e não apenas a quantidade de arquivos.
- A velocidade e o tempo restante são calculados com base no volume copiado e no tempo decorrido.
- O botão único usa estados `Ready`, `Copying`, `Paused`, `Completed`, `Cancelled` e `Error`.
- A pausa é verificada entre os arquivos; um arquivo grande em execução termina antes de pausar.
- Erros são acumulados e gravados em `%TEMP%\copia-erros.log`.
- O script evita caracteres acentuados no código para permanecer compatível com o Windows PowerShell 5.1 e evitar problemas de codificação.

## Segurança e comportamento

O programa copia e substitui arquivos existentes no destino, mas não apaga arquivos extras. Portanto, ele não funciona como uma sincronização destrutiva e não usa `/MIR`.

O botão Cancelar pede confirmação. Arquivos já concluídos permanecem no destino; a operação não é revertida automaticamente.

## Sobre rclone e o Windows Explorer

Esta versão não executa rclone. A cópia é feita pelo próprio PowerShell usando `System.IO.File.Copy`, com uma interface para seleção, pausa, cancelamento e acompanhamento do progresso.

O Windows Explorer é adequado para cópias simples e ocasionais. Porém, ele oferece menos controle técnico sobre retomada, automação, logs e validação detalhada.

O rclone pode ser melhor quando a necessidade é uma cópia ou sincronização robusta e automatizada, especialmente entre discos, servidores, redes e serviços de nuvem. Entre os recursos relevantes estão cópia incremental, retomada, filtros, verificações, logs e comandos como:

```powershell
rclone copy "Z:\Jogos\Steam2\steamapps\common\Crimson Desert" "Z:\Jogos\Steam\steamapps\common\Crimson Desert" --progress --stats-one-line
```

Para usar rclone de verdade, ele precisa estar instalado e disponível no `PATH`. Uma futura versão pode chamar rclone pelo PowerShell, mas isso mudaria o requisito do programa e a forma de calcular pausa e progresso. Portanto, este repositório não afirma usar rclone enquanto o código continuar baseado em `System.IO.File.Copy`.

## Requisitos

- Windows 10 ou Windows 11.
- Windows PowerShell 5.1 ou PowerShell 7 com suporte a Windows Forms.
- Permissão de leitura na origem e escrita no destino.
