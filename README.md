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

## Requisitos

- Windows 10 ou Windows 11.
- Windows PowerShell 5.1 ou PowerShell 7 com suporte a Windows Forms.
- Permissão de leitura na origem e escrita no destino.
