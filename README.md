# MyLedger

Aplicação móvel de "ledger" ou "livro razão", criado para servir como registro de pagamentos e dívidas.

## Demonstração

<details open>
  <summary><strong>Tema claro</strong></summary>
  <br>
  <table>
    <tr>
      <td align="center"><img src="assets/screens/home.png" width="240" alt="Tela inicial no tema claro"><br><strong>Lista de contatos</strong></td>
      <td align="center"><img src="assets/screens/createcontact.png" width="240" alt="Criação de contato no tema claro"><br><strong>Criar contato</strong></td>
      <td align="center"><img src="assets/screens/createpayment.png" width="240" alt="Registro de pagamento no tema claro"><br><strong>Registrar pagamento</strong></td>
    </tr>
    <tr>
      <td align="center"><img src="assets/screens/contact.png" width="240" alt="Contato e pagamentos no modo claro"><br><strong>Contato e pagamentos</strong></td>
      <td align="center"><img src="assets/screens/payment.png" width="240" alt="Detalhes do pagamento no modo claro"><br><strong>Detalhes do pagamento</strong></td>
      <td align="center"><img src="assets/screens/preferences.png" width="240" alt="Preferências no modo claro"><br><strong>Preferências</strong></td>
    </tr>
  </table>
</details>

<details>
  <summary><strong>Tema escuro</strong></summary>
  <br>
  <table>
    <tr>
      <td align="center"><img src="assets/screens/homedark.png" width="240" alt="Tela inicial no tema escuro"><br><strong>Lista de contatos</strong></td>
      <td align="center"><img src="assets/screens/createcontactdark.png" width="240" alt="Criação de contato no tema escuro"><br><strong>Criar contato</strong></td>
      <td align="center"><img src="assets/screens/createpaymentdark.png" width="240" alt="Registro de pagamento no tema escuro"><br><strong>Registrar pagamento</strong></td>
    </tr>
    <tr>
      <td align="center"><img src="assets/screens/contactdark.png" width="240" alt="Contato e pagamentos no tema escuro"><br><strong>Contato e pagamentos</strong></td>
      <td align="center"><img src="assets/screens/paymentdark.png" width="240" alt="Detalhes do pagamento no tema escuro"><br><strong>Detalhes do pagamento</strong></td>
      <td align="center"><img src="assets/screens/preferencesdark.png" width="240" alt="Preferências no tema escuro"><br><strong>Preferências</strong></td>
    </tr>
  </table>
</details>

## Informações técnicas

Linguagem: Dart

Framework: Flutter

Banco de dados: SQLite

## Arquitetura do projeto

O aplicativo utiliza MVVM, separando a apresentação visual, os dados e a comunicação entre essas camadas.

### View
- `lib/views`: telas da aplicação
- `lib/components`: componentes reutilizáveis
- `lib/routing`: configuração de rotas
- `assets`: arquivos estáticos

### ViewModel
- `lib/viewmodels`: gerenciamento de estado das telas

### Model
- `lib/repositories`: acesso aos dados
- `lib/services`: serviços de banco de dados e preferências
- `lib/models`: modelos de dados


## Funcionalidades

- Cadastro e organização de contatos
- Registro de pagamentos
- Visualização dos valores a receber e a pagar
- Histórico de pagamentos por contato
- Modo claro e modo noturno
- Opção de uso dos contatos locais
- Armazenamento local dos dados

## Depuração

### Passo 1: Transferir o código

Clone o repositório com o comando `git clone https://github.com/Daniel-Lage/myledger.git` ou [baixe o conteúdo compactado em ZIP](https://github.com/Daniel-Lage/myledger/archive/refs/heads/main.zip).

### Passo 2: Verificar requisitos do flutter

[Instale o flutter](https://docs.flutter.dev/install/with-vs-code) e execute o comando `flutter doctor`, seguindo as etapas recomendadas.

### Passo 3: Instalar dependencias e executar

Execute `flutter pub get` antes da primeira execução e sempre que adicionar uma dependência. Execute a aplicação em modo depuração pela extensão no VSCode ou com o comando `flutter run`.

## Instalação

Além da da depuração local, a instalação do aplicativo tambem está disponivel na página de [Releases](https://github.com/Daniel-Lage/myledger/releases) (atualmente limitado para android).
