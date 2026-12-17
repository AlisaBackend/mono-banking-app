CREATE TABLE clients (
    id          BIGSERIAL PRIMARY KEY,
    full_name   VARCHAR(255) NOT NULL,
    email       VARCHAR(255) NOT NULL UNIQUE,
    created_at  TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

COMMENT ON TABLE clients IS 'Клиенты банка';

CREATE TABLE accounts (
    id              BIGSERIAL PRIMARY KEY,
    client_id       NOT NULL REFERENCES clients(id) ON DELETE RESTRICT,
    balence         DECIMAL(19, 2) NOT NULL DEFAULT 0,
    currency        VARCHAR(3) NOT NULL DEFAULT 'RUB', 
    status          VARCHAR(20) NOT NULL DEFAULT 'ACTIVE',
    created_at      TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT chk_balance_non_negative CHECK (balance >= 0),
    CONSTRAINT chk_currency CHECK (currency IN ('RUB', 'USD', 'EUR'))
);

COMMENT ON TABLE accounts IS 'Счета клиентов';
COMMENT ON COLUMN accounts.balance IS 'Текущий баланс счёта; не может быть отрицательным';

-- Индекс по client_id: часто ищем счета клиента
CREATE INDEX idx_accounts_client_id ON accounts(client_id);

-- Индекс по currency + status: аналитические запросы
CREATE INDEX idx_accounts_currency_status ON accounts(currency, status);

CREATE TABLE ledger (
    id              BIGSERIAL PRIMARY KEY,
    account_id      BIGINT NOT NULL REFERENCES accounts(id) ON DELETE RESTRICT,
    amount          DECIMAL(19, 2) NOT NULL,
    operation_type  VARCHAR(20) NOT NULL, -- 'DEBIT' или 'CREDIT'
    transfer_id     BIGINT,
    CREATED_at      TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

COMMENT ON TABLE ledger IS 'Исторя операций по счетам (ledger)';

CREATE INDEX idx_ledger_account_id ON ledger(account_id);
CREATE INDEX idx_ledger_created_at ON ledger(created_at);