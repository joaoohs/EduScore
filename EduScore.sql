-- ==================================================
-- Projeto: EduScore - Banco de Dados Acadêmico
-- Arquivo: eduscore.sql
-- Objetivo: Criação, população e manipulação de dados
-- SGBD: MySQL / MariaDB
-- ==================================================

-- Criar banco de dados
CREATE DATABASE IF NOT EXISTS eduscore_db
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE eduscore_db;

-- ================================
-- Tabelas
-- ================================

-- Responsável
CREATE TABLE responsavel (
  cod_responsavel INT AUTO_INCREMENT PRIMARY KEY,
  nome VARCHAR(150) NOT NULL,
  email VARCHAR(150)
) ENGINE=InnoDB;

-- Professor
CREATE TABLE professor (
  cod_professor INT AUTO_INCREMENT PRIMARY KEY,
  nome VARCHAR(150) NOT NULL,
  email VARCHAR(150)
) ENGINE=InnoDB;

-- Turma
CREATE TABLE turma (
  cod_turma INT AUTO_INCREMENT PRIMARY KEY,
  nome_turma VARCHAR(80) NOT NULL,
  ano SMALLINT,
  cod_professor INT,
  CONSTRAINT fk_turma_professor FOREIGN KEY (cod_professor)
    REFERENCES professor(cod_professor)
    ON DELETE SET NULL
    ON UPDATE CASCADE
) ENGINE=InnoDB;

-- Disciplina
CREATE TABLE disciplina (
  cod_disciplina INT AUTO_INCREMENT PRIMARY KEY,
  nome_disciplina VARCHAR(120) NOT NULL,
  cod_turma INT,
  CONSTRAINT fk_disciplina_turma FOREIGN KEY (cod_turma)
    REFERENCES turma(cod_turma)
    ON DELETE SET NULL
    ON UPDATE CASCADE
) ENGINE=InnoDB;

-- Aluno
CREATE TABLE aluno (
  cod_aluno INT AUTO_INCREMENT PRIMARY KEY,
  nome VARCHAR(150) NOT NULL,
  data_nascimento DATE,
  cod_responsavel INT,
  CONSTRAINT fk_aluno_responsavel FOREIGN KEY (cod_responsavel)
    REFERENCES responsavel(cod_responsavel)
    ON DELETE SET NULL
    ON UPDATE CASCADE
) ENGINE=InnoDB;

-- Matrícula (associativa ALUNO ↔ TURMA)
CREATE TABLE matricula (
  id_matricula INT AUTO_INCREMENT PRIMARY KEY,
  cod_aluno INT NOT NULL,
  cod_turma INT NOT NULL,
  data_matricula DATE NOT NULL,
  status ENUM('ativa','trancada','concluida') DEFAULT 'ativa',
  CONSTRAINT fk_matricula_aluno FOREIGN KEY (cod_aluno)
    REFERENCES aluno(cod_aluno)
    ON DELETE CASCADE
    ON UPDATE CASCADE,
  CONSTRAINT fk_matricula_turma FOREIGN KEY (cod_turma)
    REFERENCES turma(cod_turma)
    ON DELETE CASCADE
    ON UPDATE CASCADE,
  UNIQUE KEY uq_aluno_turma (cod_aluno, cod_turma)
) ENGINE=InnoDB;

-- Desempenho
CREATE TABLE desempenho (
  cod_desempenho INT AUTO_INCREMENT PRIMARY KEY,
  cod_aluno INT NOT NULL,
  cod_disciplina INT,
  nota DECIMAL(5,2),
  frequencia DECIMAL(5,2),
  data_registro DATE,
  CONSTRAINT fk_desempenho_aluno FOREIGN KEY (cod_aluno)
    REFERENCES aluno(cod_aluno)
    ON DELETE CASCADE
    ON UPDATE CASCADE,
  CONSTRAINT fk_desempenho_disciplina FOREIGN KEY (cod_disciplina)
    REFERENCES disciplina(cod_disciplina)
    ON DELETE SET NULL
    ON UPDATE CASCADE
) ENGINE=InnoDB;

-- Meta
CREATE TABLE meta (
  cod_meta INT AUTO_INCREMENT PRIMARY KEY,
  cod_aluno INT NOT NULL,
  descricao TEXT,
  status ENUM('ativa','concluida','cancelada') DEFAULT 'ativa',
  data_inicio DATE,
  data_fim DATE,
  CONSTRAINT fk_meta_aluno FOREIGN KEY (cod_aluno)
    REFERENCES aluno(cod_aluno)
    ON DELETE CASCADE
    ON UPDATE CASCADE
) ENGINE=InnoDB;

-- Pontuação
CREATE TABLE pontuacao (
  cod_pontuacao INT AUTO_INCREMENT PRIMARY KEY,
  cod_aluno INT NOT NULL UNIQUE,
  pontos INT DEFAULT 0,
  nivel VARCHAR(50),
  CONSTRAINT fk_pontuacao_aluno FOREIGN KEY (cod_aluno)
    REFERENCES aluno(cod_aluno)
    ON DELETE CASCADE
    ON UPDATE CASCADE
) ENGINE=InnoDB;

-- Relatório
CREATE TABLE relatorio (
  cod_relatorio INT AUTO_INCREMENT PRIMARY KEY,
  cod_aluno INT NOT NULL,
  mes_referencia CHAR(7) NOT NULL, -- formato YYYY-MM
  observacoes TEXT,
  CONSTRAINT fk_relatorio_aluno FOREIGN KEY (cod_aluno)
    REFERENCES aluno(cod_aluno)
    ON DELETE CASCADE
    ON UPDATE CASCADE
) ENGINE=InnoDB;

-- ================================
-- Inserts de exemplo
-- ================================

-- Responsáveis
INSERT INTO responsavel (nome, email) VALUES
('Miguel Silva', 'miguel@example.com'),
('Erika Santos', 'erika@example.com');

-- Professores
INSERT INTO professor (nome, email) VALUES
('Ana Pereira', 'ana@escola.edu'),
('Rafael Costa', 'rafael@escola.edu');

-- Turmas
INSERT INTO turma (nome_turma, ano, cod_professor) VALUES
('1A', 2025, 1),
('2B', 2025, 2);

-- Disciplinas
INSERT INTO disciplina (nome_disciplina, cod_turma) VALUES
('Matemática', 1),
('Português', 1),
('Física', 2);

-- Alunos
INSERT INTO aluno (nome, data_nascimento, cod_responsavel) VALUES
('João Silva', '2007-05-12', 1),
('Mariana Souza', '2008-09-20', 2),
('Lucas Oliveira', '2006-11-03', 1);

-- Matrículas
INSERT INTO matricula (cod_aluno, cod_turma, data_matricula, status) VALUES
(1, 1, '2025-02-15', 'ativa'),
(2, 1, '2025-02-16', 'ativa'),
(3, 2, '2025-02-18', 'ativa');

-- Desempenho
INSERT INTO desempenho (cod_aluno, cod_disciplina, nota, frequencia, data_registro) VALUES
(1, 1, 8.50, 95.00, '2025-04-10'),
(2, 1, 6.75, 88.00, '2025-04-10'),
(3, 3, 9.00, 98.00, '2025-04-11');

-- Metas
INSERT INTO meta (cod_aluno, descricao, status, data_inicio, data_fim) VALUES
(1, 'Melhorar nota em Matemática para >= 9.0', 'ativa', '2025-03-01', '2025-06-30'),
(2, 'Aumentar presença para >= 90%', 'ativa', '2025-03-01', '2025-06-30');

-- Pontuação
INSERT INTO pontuacao (cod_aluno, pontos, nivel) VALUES
(1, 120, 'Bronze'),
(2, 80, 'Bronze'),
(3, 200, 'Prata');

-- Relatórios
INSERT INTO relatorio (cod_aluno, mes_referencia, observacoes) VALUES
(1, '2025-04', 'Boa evolução, atenção em exercícios de casa'),
(2, '2025-04', 'Frequência correta, reforçar matemática');

-- ================================
-- SELECTs de consulta
-- ================================

-- 1) Relatório resumido do aluno (nome, pontos, média das notas)
SELECT a.cod_aluno, a.nome,
       p.pontos, p.nivel,
       AVG(d.nota) AS media_notas
FROM aluno a
LEFT JOIN pontuacao p ON p.cod_aluno = a.cod_aluno
LEFT JOIN desempenho d ON d.cod_aluno = a.cod_aluno
GROUP BY a.cod_aluno, a.nome, p.pontos, p.nivel;

-- 2) Desempenho por disciplina na turma 1
SELECT di.nome_disciplina, AVG(d.nota) AS media_nota
FROM desempenho d
JOIN disciplina di ON di.cod_disciplina = d.cod_disciplina
JOIN matricula m ON m.cod_aluno = d.cod_aluno
WHERE m.cod_turma = 1
GROUP BY di.nome_disciplina;

-- 3) Metas ativas por aluno
SELECT a.nome, m.descricao, m.status, m.data_inicio, m.data_fim
FROM meta m
JOIN aluno a ON a.cod_aluno = m.cod_aluno
WHERE m.status = 'ativa';

-- 4) Relatórios mensais de um aluno
SELECT a.nome, r.mes_referencia, r.observacoes
FROM relatorio r
JOIN aluno a ON a.cod_aluno = r.cod_aluno
WHERE r.cod_aluno = 1
ORDER BY r.mes_referencia DESC;

-- ================================
-- UPDATEs de atualização
-- ================================

-- Aumentar pontos de um aluno
UPDATE pontuacao SET pontos = pontos + 10 WHERE cod_aluno = 1;

-- Atualizar nota de desempenho
UPDATE desempenho SET nota = 9.00 WHERE cod_desempenho = 2;

-- Marcar meta como concluída
UPDATE meta SET status = 'concluida' WHERE cod_meta = 1;

