# 📱 App de Controle de Gasto Pessoal (Orçamento de Viagem)

Um aplicativo mobile desenvolvido em Flutter para auxiliar no controle de gastos durante viagens, com funcionalidade offline-first usando Shared Preferences e SQLite.

## 🎯 Funcionalidades

### ✨ Preferências do Usuário
- **Moeda Padrão**: Escolha entre R$, € ou $
- **Limite Diário**: Defina um valor máximo para gastos diários
- **Persistência**: Configurações salvas localmente e mantidas após fechar o app

### 💰 Gerenciamento de Despesas
- **Adicionar Despesas**: Registre valor, descrição e data
- **Lista de Despesas**: Visualize todas as despesas organizadas por data
- **Resumo Diário**: Acompanhe gastos do dia e orçamento restante
- **Armazenamento Local**: Dados salvos no dispositivo para acesso offline

## 🏗️ Arquitetura

### Estrutura do Projeto
```
lib/
├── models/
│   └── expense.dart          # Modelo de dados para despesas
├── services/
│   ├── database_service.dart # Serviço SQLite para despesas
│   └── preferences_service.dart # Serviço SharedPreferences
├── screens/
│   ├── expenses_screen.dart  # Tela principal de despesas
│   └── settings_screen.dart  # Tela de configurações
└── main.dart                 # Arquivo principal do app
```

### Tecnologias Utilizadas
- **Flutter**: Framework de desenvolvimento mobile
- **SQLite**: Banco de dados local para despesas
- **SharedPreferences**: Armazenamento de configurações
- **Material Design**: Interface moderna e responsiva

## 🚀 Como Executar

### Pré-requisitos
- Flutter SDK 3.9.0 ou superior
- Android Studio / VS Code
- Emulador Android ou dispositivo físico

### Instalação
1. Clone o repositório
2. Execute `flutter pub get` para instalar dependências
3. Execute `flutter run` para iniciar o aplicativo

### Dependências
```yaml
dependencies:
  flutter:
    sdk: flutter
  cupertino_icons: ^1.0.8
  shared_preferences: ^2.2.2
  sqflite: ^2.3.0
  path: ^1.8.3
```

## 📱 Telas do Aplicativo

### 1. Tela Principal (ExpensesScreen)
- **Resumo do Orçamento**: Mostra gastos do dia e valor restante
- **Lista de Despesas**: Exibe todas as despesas com ListView.builder
- **Botão Flutuante**: Adiciona novas despesas
- **Ícone de Configurações**: Acesso rápido às preferências

### 2. Tela de Configurações (SettingsScreen)
- **Seleção de Moeda**: Dropdown com opções R$, €, $
- **Limite Diário**: Campo numérico para definir orçamento
- **Botão Salvar**: Persiste as configurações localmente

## 💾 Armazenamento de Dados

### SharedPreferences
- **Moeda Selecionada**: String persistida localmente
- **Limite Diário**: Double persistido localmente
- **Carregamento Automático**: Valores carregados na inicialização

### SQLite
- **Tabela expenses**: Armazena id, description, value, date
- **Operações CRUD**: Create, Read, Update, Delete
- **Ordenação**: Despesas ordenadas por data (mais recente primeiro)

## 🔄 Estratégia de Sincronização

### Cenário de Conflito
- Usuário edita despesa offline (R$25 → R$50)
- Mesma despesa é excluída em outro dispositivo online
- Aplicativo local tenta sincronizar com a nuvem

### Estratégia Escolhida: "Última Modificação Vence"
- **Simplicidade**: Implementação direta e eficiente
- **Automação**: Resolução sem intervenção do usuário
- **Consistência**: Garante sincronização entre dispositivos
- **Metadados**: Timestamps e device_id para controle

### Implementação Futura
1. Campos de sincronização (last_modified, device_id, sync_status)
2. Algoritmo de resolução baseado em timestamps
3. Notificações de conflitos resolvidos
4. Dashboard de status de sincronização

## 🎨 Interface do Usuário

### Design System
- **Cores**: Tema azul com Material Design 3
- **Tipografia**: Hierarquia clara de textos
- **Componentes**: Cards, botões e campos padronizados
- **Responsividade**: Adaptável a diferentes tamanhos de tela

### Experiência do Usuário
- **Navegação Intuitiva**: Rotas bem definidas entre telas
- **Feedback Visual**: SnackBars para confirmações
- **Estados Vazios**: Mensagens amigáveis quando não há dados
- **Validação**: Campos obrigatórios e formatação adequada

## 🔧 Funcionalidades Técnicas

### Gerenciamento de Estado
- **StatefulWidget**: Para telas que precisam de estado
- **setState**: Para atualizações de interface
- **Async/Await**: Para operações de banco de dados

### Tratamento de Erros
- **Validação de Entrada**: Verificação de campos obrigatórios
- **Try/Catch**: Para operações de banco de dados
- **Feedback ao Usuário**: Mensagens de sucesso e erro

### Performance
- **ListView.builder**: Renderização eficiente de listas
- **Lazy Loading**: Carregamento sob demanda
- **Cache Local**: Dados persistidos para acesso rápido

## 📊 Métricas e Monitoramento

### Indicadores de Uso
- **Total de Despesas**: Contagem de registros
- **Gasto Diário**: Soma das despesas do dia
- **Orçamento Restante**: Diferença entre limite e gastos
- **Status de Orçamento**: Verde (dentro) ou Vermelho (acima)

### Logs e Debug
- **Operações de Banco**: Inserções, atualizações e exclusões
- **Preferências**: Carregamento e salvamento de configurações
- **Navegação**: Mudanças entre telas

## 🚧 Melhorias Futuras

### Funcionalidades Planejadas
1. **Categorização**: Agrupar despesas por tipo
2. **Relatórios**: Gráficos e estatísticas mensais
3. **Backup**: Exportação/importação de dados
4. **Notificações**: Lembretes de limite diário
5. **Sincronização**: Integração com serviços em nuvem

### Otimizações Técnicas
1. **Cache Inteligente**: Estratégias de armazenamento
2. **Compressão**: Redução do tamanho dos dados
3. **Offline First**: Melhorias na experiência offline
4. **Testes**: Cobertura de testes unitários e de widget

## 📝 Licença

Este projeto foi desenvolvido como parte de uma atividade acadêmica para demonstrar conceitos de armazenamento local em aplicações Flutter.

## 👥 Desenvolvimento

- **Framework**: Flutter
- **Linguagem**: Dart
- **Arquitetura**: Offline-First
- **Armazenamento**: SQLite + SharedPreferences
- **Padrão**: Service Layer + Screen Layer

---

**Desenvolvido com ❤️ usando Flutter**
