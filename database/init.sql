-- Trading System Database Schema
CREATE EXTENSION IF NOT EXISTS timescaledb;

-- Symbols table
CREATE TABLE symbols (
    symbol VARCHAR(20) PRIMARY KEY,
    asset_class VARCHAR(20) NOT NULL,
    exchange VARCHAR(20) NOT NULL,
    active BOOLEAN DEFAULT true,
    meta JSONB DEFAULT '{}'
);

-- Bars table (TimescaleDB hypertable)
CREATE TABLE bars (
    symbol VARCHAR(20) NOT NULL,
    ts TIMESTAMPTZ NOT NULL,
    timeframe VARCHAR(10) NOT NULL,
    open DECIMAL(12,4) NOT NULL,
    high DECIMAL(12,4) NOT NULL,
    low DECIMAL(12,4) NOT NULL,
    close DECIMAL(12,4) NOT NULL,
    volume BIGINT NOT NULL,
    PRIMARY KEY (symbol, ts, timeframe)
);

SELECT create_hypertable('bars', 'ts');

-- Indicators table
CREATE TABLE indicators (
    symbol VARCHAR(20) NOT NULL,
    ts TIMESTAMPTZ NOT NULL,
    indicator VARCHAR(50) NOT NULL,
    params JSONB NOT NULL,
    value DECIMAL(12,6) NOT NULL,
    PRIMARY KEY (symbol, ts, indicator, params)
);

-- Signals table
CREATE TABLE signals (
    id SERIAL PRIMARY KEY,
    signal_id UUID UNIQUE NOT NULL,
    symbol VARCHAR(20) NOT NULL,
    ts TIMESTAMPTZ NOT NULL,
    strategy VARCHAR(50) NOT NULL,
    side VARCHAR(10) NOT NULL,
    entry DECIMAL(12,4) NOT NULL,
    stop_loss DECIMAL(12,4),
    take_profits JSONB,
    position_size JSONB NOT NULL,
    confidence DECIMAL(3,2),
    reason JSONB,
    params JSONB,
    dedupe_key VARCHAR(200),
    bedrock_analysis JSONB,
    status VARCHAR(20) DEFAULT 'active',
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Alerts table
CREATE TABLE alerts (
    id SERIAL PRIMARY KEY,
    user_id VARCHAR(100),
    channel VARCHAR(50) NOT NULL,
    signal_id UUID REFERENCES signals(signal_id),
    status VARCHAR(20) DEFAULT 'pending',
    sent_ts TIMESTAMPTZ,
    payload JSONB NOT NULL,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Trades table (for paper trading)
CREATE TABLE trades (
    id SERIAL PRIMARY KEY,
    signal_id UUID REFERENCES signals(signal_id),
    ts TIMESTAMPTZ NOT NULL,
    broker_order_id VARCHAR(100),
    side VARCHAR(10) NOT NULL,
    qty DECIMAL(12,4) NOT NULL,
    price DECIMAL(12,4) NOT NULL,
    status VARCHAR(20) DEFAULT 'filled',
    slippage DECIMAL(8,4) DEFAULT 0,
    pnl DECIMAL(12,4),
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Indexes
CREATE INDEX idx_bars_symbol_ts ON bars (symbol, ts DESC);
CREATE INDEX idx_signals_symbol_ts ON signals (symbol, ts DESC);
CREATE INDEX idx_signals_dedupe ON signals (dedupe_key, ts DESC);
CREATE INDEX idx_alerts_status ON alerts (status, created_at);

-- Insert sample symbols
INSERT INTO symbols (symbol, asset_class, exchange) VALUES
('AAPL', 'equity', 'NASDAQ'),
('MSFT', 'equity', 'NASDAQ'),
('GOOGL', 'equity', 'NASDAQ'),
('TSLA', 'equity', 'NASDAQ'),
('SPY', 'etf', 'NYSE');