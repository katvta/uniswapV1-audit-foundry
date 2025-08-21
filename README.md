# TSwap – Protocolo de Market Maker Automatizado (AMM) Simples

## Visão Geral do Projeto

TSwap é um protocolo de Market Maker Automatizado (AMM) inspirado no Uniswap V1, projetado para permitir trocas descentralizadas e permissionless entre tokens ERC20 e WETH. Diferente de exchanges tradicionais que utilizam order books, o TSwap implementa um modelo baseado em pools de liquidez, onde o preço é determinado algoritmicamente pela proporção de tokens no pool.

O protocolo é composto por dois componentes principais:

1. **PoolFactory**: Contrato responsável pela criação e gerenciamento de pools de liquidez
2. **TSwapPool**: Contrato que implementa a lógica de troca e o invariante de mercado

Este projeto demonstra os princípios fundamentais dos AMMs, com foco em simplicidade e segurança, tornando-o ideal para compreensão dos conceitos básicos de DeFi antes de explorar implementações mais complexas.

---

## Fluxo Operacional Detalhado

### Criação de um Pool
1. Um usuário chama `createPool(tokenA, tokenB)` no contrato `PoolFactory`
2. O `PoolFactory` verifica se o pool já existe
3. Se não existir, um novo contrato `TSwapPool` é implantado
4. O `PoolFactory` registra o endereço do novo pool
5. O pool inicialmente está vazio e não pode ser usado para trocas

### Fornecimento de Liquidez
1. Um provedor de liquidez chama `addLiquidity()` no contrato do pool
2. O provedor envia montantes equivalentes de ambos os tokens (ex: USDC e WETH)
3. O contrato calcula a proporção com base no invariante `x * y = k`
4. O provedor recebe tokens LP (Liquidity Provider) representando sua participação
5. Os tokens LP são ERC20, permitindo transferência e uso em outros protocolos

### Realização de Swap
1. Um usuário chama `swapExactInput()` ou `swapExactOutput()`
2. O contrato calcula a quantidade de saída com base no invariante e taxas
3. O usuário envia os tokens de entrada para o pool
4. O pool envia os tokens de saída para o usuário
5. A taxa de 0.3% é adicionada ao pool, aumentando o valor dos tokens LP

### Remoção de Liquidez
1. Um provedor de liquidez chama `removeLiquidity()`
2. O provedor queima seus tokens LP
3. O contrato calcula a proporção de tokens a serem devolvidos
4. O pool envia os tokens de volta ao provedor
5. A proporção de tokens é calculada com base no invariante atual

---

## Mecanismos de Segurança Implementados

### Invariante de Mercado
- Implementação precisa do invariante `x * y = k` com ajustes para taxas
- Cálculos matemáticos protegidos contra underflow/overflow
- Arredondamento controlado para minimizar perdas
- Verificação rigorosa de proporções durante swaps

### Proteção contra Reentrância
- Uso de `ReentrancyGuard` do OpenZeppelin
- Padrão Checks-Effects-Interactions em todas as funções críticas
- Validações de estado antes de transferências
- Limites de gas configuráveis para evitar ataques

### Validação Rigorosa de Tokens
- Verificação de suporte a transferências
- Proteção contra tokens com taxas de transferência não detectadas
- Validação de saldos antes de operações
- Proteção contra tokens que restringem transferências

### Gestão Segura de Liquidez
- Proporção precisa de tokens durante adição/remoção
- Cálculo correto de tokens LP
- Proteção contra manipulação de preços durante fornecimento inicial
- Validação de equivalência de valor durante fornecimento

---

## Detalhes Técnicos da Implementação

### Contratos Principais
- **PoolFactory.sol**: Fábrica de pools de liquidez
  - Registra todos os pools criados
  - Garante unicidade de pares de tokens
  - Fornece interface para localização de pools
- **TSwapPool.sol**: Contrato principal do AMM
  - Implementa o invariante `x * y = k`
  - Processa swaps com taxas de 0.3%
  - Gerencia tokens LP para provedores de liquidez
  - Calcula proporções de tokens com precisão

### Funções Principais
- **swapExactInput()**: Permite especificar quantidade exata de entrada
- **swapExactOutput()**: Permite especificar quantidade exata de saída
- **addLiquidity()**: Adiciona liquidez ao pool
- **removeLiquidity()**: Remove liquidez do pool
- **getInputAmountBasedOnOutput()**: Calcula quantidade de entrada necessária
- **getOutputAmountBasedOnInput()**: Calcula quantidade de saída esperada

### Invariante Central
O protocolo implementa uma versão modificada do invariante `x * y = k`:

```
x * y = k
```

Onde:
- `x` = Saldo do token X no pool
- `y` = Saldo do token Y no pool
- `k` = Constante que representa o produto dos saldos

Com taxas de swap (0.3%), o invariante efetivo se torna:

```
(x + 0.997 * Δx) * (y - Δy) = k
```

Isso garante que o valor total do pool aumenta ligeiramente com cada swap, beneficiando os provedores de liquidez.

**Versão do Solidity:** 0.8.20  
**Modo de Otimização:** Ativado (200 rodadas)

---

# Configuração do Ambiente

## 1. Git

Necessário para clonar o repositório e gerenciar submódulos.

**Instalação (Linux - Debian/Ubuntu):**
```bash
sudo apt update && sudo apt install git -y
```

**Verificação:**
```bash
git --version
# Deve retornar algo como: git version 2.34.1
```

## 2. Foundry (Forge, Anvil, Cast)

Kit de desenvolvimento profissional para Solidity.

**Instalação:**
```bash
curl -L https://foundry.paradigm.xyz | bash
```

**Carregar no shell:**
```bash
source ~/.bashrc  # Para bash
# OU
source ~/.zshrc   # Para zsh
```

**Instalar Foundry:**
```bash
foundryup
```

**Verificação:**
```bash
forge --version
# Deve retornar algo como: forge 0.10.0 (a12bc3d 2023-09-15T12:30:45.123456Z)
```

## 3. Python 3.11+

Usado para análise de segurança com Slither e Aderyn.

**Instalação (Debian/Ubuntu):**
```bash
sudo apt install python3.11 python3.11-venv python3.11-dev -y
```

**Verificação:**
```bash
python3.11 --version
# Deve retornar algo como: Python 3.11.4
```

---

# Inicialização do Projeto

```bash
git clone https://github.com/Cyfrin/5-t-swap-audit
cd 5-t-swap-audit
make
```

O comando `make` executa sequencialmente:
1. Remoção segura de submódulos existentes
2. Instalação de dependências (forge-std, OpenZeppelin)
3. Compilação do projeto
4. Execução de testes unitários
5. Análise estática com Slither
6. Análise estática com Aderyn

Este é o fluxo padrão recomendado para validação completa do projeto após o clone.

---

# Comandos Principais

## Testes
```bash
make test
```

Para testes específicos:
```bash
make test ARGS="--match-test testSwapExactInput"
```

## Cobertura de código
```bash
forge coverage
forge coverage --report debug
```

## Formatação de código
```bash
make format
```

## Estrutura do projeto
```bash
make scope
```

Exporta a estrutura para um arquivo:
```bash
make scopefile
```

## Nó local (Anvil)
```bash
make anvil
```

Inicia um nó local com:
- 10 contas pré-carregadas
- Tempo de bloco de 1s
- 1000 ETH em cada conta

---

# Análise de Segurança

### Configurar ambiente
```bash
make setup-security-tools
```

Este comando:
1. Cria um ambiente virtual isolado
2. Instala Slither e Aderyn
3. Configura dependências necessárias

### Executar Slither
```bash
make slither
```

Analisa o projeto com foco em:
- Vulnerabilidades críticas
- Problemas de lógica
- Padrões inseguros
- Precisão de cálculos matemáticos

### Executar Aderyn
```bash
make aderyn
```

Realiza análise mais profunda com foco em:
- Fluxo de controle
- Precisão de cálculos
- Vulnerabilidades específicas de AMM
- Verificação de invariantes

---

# Arquitetura Detalhada

## Contratos (`./src/`)

### Fábrica de Pools
- `PoolFactory.sol`: Contrato central de criação de pools
  - Registra todos os pools criados
  - Garante unicidade de pares de tokens
  - Fornece interface para localização de pools

### Pools de Liquidez
- `TSwapPool.sol`: Contrato principal do AMM
  - Implementa o invariante `x * y = k`
  - Processa swaps com taxas de 0.3%
  - Gerencia tokens LP para provedores de liquidez
  - Calcula proporções de tokens com precisão

**Versão do Solidity:** 0.8.20  
**Modo de Otimização:** Ativado (200 rodadas)

---

# Limitações Técnicas Conhecidas

### Slippage (Deslizamento de Preço)
- Grandes swaps podem causar desvio significativo do preço esperado
- **Mitigação**: Implementar limites de preço ou usar oráculos externos

### Impermanent Loss
- Provedores de liquidez podem sofrer perdas em relação à simples holding
- **Mitigação**: Taxas de swap compensam parcialmente essa perda

### Precisão de Cálculos
- Cálculos matemáticos podem ter pequenos erros de arredondamento
- **Mitigação**: Testes rigorosos para limites de precisão

### Tokens Especiais
- Tokens com taxas de transferência não detectadas podem causar problemas
- **Mitigação**: Documentação clara de tokens compatíveis

---

# Escopo Completo da Auditoria

| Categoria | Detalhes |
|-----------|----------|
| **Commit Hash** | e643a8d4c2c802490976b538dd009b351b1c8dda |
| **Rede Alvo** | Ethereum (mainnet) |
| **Tokens Suportados** | Qualquer ERC20 compatível com WETH |
| **Contratos em Escopo** | <pre>src/<br>  ├── PoolFactory.sol<br>  └── TSwapPool.sol</pre> |
| **Versão do Solidity** | 0.8.20 |
| **Modo de Otimização** | Ativado (200 rodadas) |
| **Testes Incluídos** | <pre>test/unit/<br>  ├── PoolFactoryTest.t.sol<br>  └── TSwapPool.t.sol</pre> |

---

# Fluxo de Auditoria Recomendado

Para uma auditoria completa, siga esta sequência:

1. **Análise Estática Inicial**
   ```bash
   make slither
   make aderyn
   ```

2. **Testes Unitários**
   ```bash
   make test
   ```

3. **Testes de Invariância**
   ```bash
   forge test --match-path test/invariant/ -vvv
   ```

4. **Análise de Cobertura**
   ```bash
   forge coverage --report debug
   ```