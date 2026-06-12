-- =========================================================
-- DDL - CRIAÇÃO DAS TABELAS
-- =========================================================

CREATE TABLE FORNECEDOR (
    CNPJ VARCHAR(14) PRIMARY KEY UNIQUE NOT NULL,
    Nome VARCHAR(100) NOT NULL,
    Contato VARCHAR(20)
);

CREATE TABLE SERVICO (
    ID_Servico INT PRIMARY KEY AUTO_INCREMENT,
    Descricao VARCHAR(255) NOT NULL,
    Categoria VARCHAR(50),
    CNPJ_Fornecedor VARCHAR(14) NOT NULL,
    CONSTRAINT FK_Servico_Fornecedor FOREIGN KEY (CNPJ_Fornecedor)
        REFERENCES FORNECEDOR(CNPJ) ON DELETE RESTRICT
);

CREATE TABLE PACOTE (
    ID_Pacote INT PRIMARY KEY AUTO_INCREMENT,
    Nome VARCHAR(100) NOT NULL
);

CREATE TABLE ITEM_PACOTE (
    ID_Pacote INT NOT NULL,
    ID_Servico INT NOT NULL,
    PRIMARY KEY (ID_Pacote, ID_Servico),
    CONSTRAINT FK_ItemPacote_Pacote FOREIGN KEY (ID_Pacote)
        REFERENCES PACOTE(ID_Pacote) ON DELETE CASCADE,
    CONSTRAINT FK_ItemPacote_Servico FOREIGN KEY (ID_Servico)
        REFERENCES SERVICO(ID_Servico) ON DELETE CASCADE
);

CREATE TABLE VENDEDOR (
    Matricula VARCHAR(10) PRIMARY KEY UNIQUE NOT NULL,
    Nome VARCHAR(100) NOT NULL
);

CREATE TABLE VENDA (
    ID_Venda INT PRIMARY KEY AUTO_INCREMENT,
    Data DATE NOT NULL,
    Valor_Total DECIMAL(10,2) NOT NULL,
    Nome_Cliente VARCHAR(100) NOT NULL,
    Matricula_Vendedor VARCHAR(10) NOT NULL,
    ID_Pacote INT NOT NULL,
    CONSTRAINT FK_Venda_Vendedor FOREIGN KEY (Matricula_Vendedor)
        REFERENCES VENDEDOR(Matricula) ON DELETE RESTRICT,
    CONSTRAINT FK_Venda_Pacote FOREIGN KEY (ID_Pacote)
        REFERENCES PACOTE(ID_Pacote) ON DELETE RESTRICT
);

CREATE TABLE RECEBIMENTO (
    ID_Recebimento INT PRIMARY KEY AUTO_INCREMENT,
    Forma_Pagamento VARCHAR(30) NOT NULL,
    Valor DECIMAL(10,2) NOT NULL,
    Status VARCHAR(20) NOT NULL,
    ID_Venda INT NOT NULL UNIQUE,
    CONSTRAINT FK_Recebimento_Venda FOREIGN KEY (ID_Venda)
        REFERENCES VENDA(ID_Venda) ON DELETE CASCADE
);

CREATE TABLE ACERTO_FORNECEDOR (
    ID_Acerto INT PRIMARY KEY AUTO_INCREMENT,
    Valor_Custo DECIMAL(10,2) NOT NULL,
    Data_Limite DATE NOT NULL,
    ID_Venda INT NOT NULL UNIQUE,
    CONSTRAINT FK_Acerto_Venda FOREIGN KEY (ID_Venda)
        REFERENCES VENDA(ID_Venda) ON DELETE CASCADE
);

CREATE TABLE COMISSAO (
    ID_Comissao INT PRIMARY KEY AUTO_INCREMENT,
    Valor_Liquido DECIMAL(10,2) NOT NULL,
    ID_Venda INT NOT NULL UNIQUE,
    CONSTRAINT FK_Comissao_Venda FOREIGN KEY (ID_Venda)
        REFERENCES VENDA(ID_Venda) ON DELETE CASCADE
);

-- =========================================================
-- DML - CARGA DE DADOS FICTÍCIOS
-- =========================================================

INSERT INTO FORNECEDOR (CNPJ, Nome, Contato) VALUES
('12345678000190', 'Hotel Sol Nascente', '(11) 4000-1111'),
('98765432000110', 'Cia Aerea VoaBem', '(11) 4000-2222');

INSERT INTO SERVICO (Descricao, Categoria, CNPJ_Fornecedor) VALUES
('Hospedagem 5 noites - Suite', 'Hospedagem', '12345678000190'),
('Passagem aerea ida e volta', 'Transporte', '98765432000110');

INSERT INTO PACOTE (Nome) VALUES
('Pacote Praia Completo');

INSERT INTO ITEM_PACOTE (ID_Pacote, ID_Servico) VALUES
(1, 1),
(1, 2);

INSERT INTO VENDEDOR (Matricula, Nome) VALUES
('V1001', 'Carlos Andrade');

INSERT INTO VENDA (Data, Valor_Total, Nome_Cliente, Matricula_Vendedor, ID_Pacote) VALUES
('2026-06-10', 3500.00, 'Marina Souza', 'V1001', 1);

INSERT INTO RECEBIMENTO (Forma_Pagamento, Valor, Status, ID_Venda) VALUES
('Cartao de Credito', 3500.00, 'Pago', 1);

INSERT INTO ACERTO_FORNECEDOR (Valor_Custo, Data_Limite, ID_Venda) VALUES
(2200.00, '2026-06-20', 1);

INSERT INTO COMISSAO (Valor_Liquido, ID_Venda) VALUES
(350.00, 1);

-- =========================================================
-- DQL - RELATÓRIO DE RASTREABILIDADE FINANCEIRA
-- =========================================================

SELECT
    v.Data AS Data_da_Venda,
    vd.Nome AS Nome_Vendedor,
    v.Nome_Cliente AS Nome_Cliente,
    r.Valor AS Valor_Pago_Cliente,
    af.Valor_Custo AS Valor_Custo_Fornecedor,
    c.Valor_Liquido AS Valor_Comissao
FROM VENDA v
JOIN VENDEDOR vd ON v.Matricula_Vendedor = vd.Matricula
JOIN RECEBIMENTO r ON r.ID_Venda = v.ID_Venda
JOIN ACERTO_FORNECEDOR af ON af.ID_Venda = v.ID_Venda
JOIN COMISSAO c ON c.ID_Venda = v.ID_Venda;
