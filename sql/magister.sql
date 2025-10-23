-- Cria um banco de dados
CREATE DATABASE escola_db;
USE escola_db;
-- 1. Tabela Professor (Não depende de ninguém)
CREATE TABLE Professor (
    id_professor INT PRIMARY KEY AUTO_INCREMENT,
    nome VARCHAR(100) NOT NULL,
    rua VARCHAR(255),
    numero VARCHAR(20),
    bairro VARCHAR(100),
    cidade VARCHAR(100),
    estado CHAR(2),
    telefone VARCHAR(30)
);
-- 2. Tabela Aluno (Não depende de ninguém)
CREATE TABLE Aluno (
    id_aluno INT PRIMARY KEY AUTO_INCREMENT,
    nome VARCHAR(100) NOT NULL,
    rua VARCHAR(255),
    numero VARCHAR(20),
    bairro VARCHAR(100),
    cidade VARCHAR(100),
    estado CHAR(2),
    telefone VARCHAR(30)
);
-- 3. Tabela Disciplina (Depende de Professor)
-- "Uma disciplina é ministrada por apenas um professor."
CREATE TABLE Disciplina (
    id_disciplina INT PRIMARY KEY AUTO_INCREMENT,
    nome VARCHAR(100) NOT NULL,
    horario VARCHAR(100),
    -- Chave estrangeira que implementa o relacionamento 1:N
    id_professor_ministrante INT,
    FOREIGN KEY (id_professor_ministrante) REFERENCES Professor(id_professor) ON DELETE
    SET NULL -- Se o professor for demitido, a disciplina fica "sem professor"
        ON UPDATE CASCADE -- Se o ID do professor mudar (raro), atualiza aqui
);
-- 4. Tabela Matricula (Tabela Associativa N:M)
-- Implementa o relacionamento "Aluno cursa Disciplina" (N:M)
-- E armazena as notas, que são atributos desse relacionamento.
CREATE TABLE Matricula (
    id_aluno INT,
    id_disciplina INT,
    -- Atributos do relacionamento (as 4 notas)
    nota1 DECIMAL(4, 2),
    -- Permite notas como 7.50, 10.00
    nota2 DECIMAL(4, 2),
    nota3 DECIMAL(4, 2),
    nota4 DECIMAL(4, 2),
    -- Chave primária composta: Garante que um aluno não pode 
    -- se matricular na mesma disciplina mais de uma vez.
    PRIMARY KEY (id_aluno, id_disciplina),
    -- Chaves estrangeiras
    FOREIGN KEY (id_aluno) REFERENCES Aluno(id_aluno) ON DELETE CASCADE,
    -- Se o aluno for excluído, sua matrícula some
    FOREIGN KEY (id_disciplina) REFERENCES Disciplina(id_disciplina) ON DELETE CASCADE -- Se a disciplina for excluída, as matrículas nela somem
);
-- 1. Inserindo Professores (Executar primeiro)
-- (Assumindo que os IDs auto-incrementados serão 1, 2, 3...)
INSERT INTO Professor (
        nome,
        rua,
        numero,
        bairro,
        cidade,
        estado,
        telefone
    )
VALUES (
        'Dr. Carlos Xavier',
        'Rua das Flores',
        '123',
        'Centro',
        'São Paulo',
        'SP',
        '1199991111'
    ),
    (
        'Dra. Ana Beatriz',
        'Av. Paulista',
        '456',
        'Bela Vista',
        'São Paulo',
        'SP',
        '1199992222'
    ),
    (
        'Msc. Ricardo Lima',
        'Rua da Consolação',
        '789',
        'Jardins',
        'São Paulo',
        'SP',
        '1199993333'
    );
-- 2. Inserindo Alunos (Executar segundo)
-- (Assumindo que os IDs auto-incrementados serão 1, 2, 3, 4, 5...)
INSERT INTO Aluno (
        nome,
        rua,
        numero,
        bairro,
        cidade,
        estado,
        telefone
    )
VALUES (
        'Bruno Silva',
        'Rua A',
        '10',
        'Lapa',
        'Rio de Janeiro',
        'RJ',
        '2188881111'
    ),
    (
        'Mariana Costa',
        'Rua B',
        '20',
        'Tijuca',
        'Rio de Janeiro',
        'RJ',
        '2188882222'
    ),
    (
        'Felipe Souza',
        'Rua C',
        '30',
        'Copacabana',
        'Rio de Janeiro',
        'RJ',
        '2188883333'
    ),
    (
        'Juliana Oliveira',
        'Rua D',
        '40',
        'Botafogo',
        'Rio de Janeiro',
        'RJ',
        '2188884444'
    ),
    (
        'Lucas Martins',
        'Rua E',
        '50',
        'Flamengo',
        'Rio de Janeiro',
        'RJ',
        '2188885555'
    );
-- 3. Inserindo Disciplinas (Executar terceiro)
-- Agora, usamos os IDs dos professores que acabamos de criar.
-- (ID 1 = Carlos, ID 2 = Ana, ID 3 = Ricardo)
INSERT INTO Disciplina (nome, horario, id_professor_ministrante)
VALUES ('Matemática Discreta', 'Seg 08h-10h', 1),
    -- Professor Carlos
    ('Banco de Dados I', 'Ter 10h-12h', 2),
    -- Professora Ana
    (
        'Programação Orientada a Objetos',
        'Qua 14h-16h',
        1
    ),
    -- Professor Carlos
    ('Engenharia de Software', 'Qui 08h-10h', 3);
-- Professor Ricardo
-- 4. Inserindo Matrículas e Notas (Executar por último)
-- Esta é a tabela N:M. Ligamos Alunos (IDs 1-5) a Disciplinas (IDs 1-4).
-- (ID Disciplina 1 = Mat, ID 2 = BD, ID 3 = POO, ID 4 = Eng. Soft)
INSERT INTO Matricula (
        id_aluno,
        id_disciplina,
        nota1,
        nota2,
        nota3,
        nota4
    )
VALUES -- Bruno (ID 1)
    (1, 1, 8.00, 7.50, 9.00, 8.50),
    -- Bruno em Matemática
    (1, 2, 9.00, 9.50, 10.0, 9.00),
    -- Bruno em Banco de Dados
    -- Mariana (ID 2)
    (2, 2, 7.00, 8.00, 7.50, 7.00),
    -- Mariana em Banco de Dados
    (2, 4, 10.0, 9.50, 9.00, 10.0),
    -- Mariana em Eng. Software
    -- Felipe (ID 3)
    (3, 1, 5.00, 6.50, 7.00, 6.00),
    -- Felipe em Matemática
    (3, 3, 8.00, 8.50, 9.00, 8.00),
    -- Felipe em POO
    -- Juliana (ID 4)
    (4, 1, 9.50, 9.00, 10.0, 9.00),
    -- Juliana em Matemática
    (4, 2, 9.00, 8.50, 8.00, 9.00),
    -- Juliana em Banco de Dados
    (4, 3, 7.50, 8.00, 8.50, 7.00),
    -- Juliana em POO
    (4, 4, 6.00, 7.00, 6.50, NULL),
    -- Juliana em Eng. Software (Nota 4 ainda NULA)
    -- Lucas (ID 5)
    (5, 3, NULL, NULL, NULL, NULL);
-- Lucas em POO (Notas ainda não lançadas)
SELECT a.nome AS Nome_Aluno,
    d.nome AS Disciplina,
    p.nome AS Professor_Disciplina,
    m.nota1,
    m.nota2,
    m.nota3,
    m.nota4
FROM Matricula AS m
    JOIN Aluno AS a ON m.id_aluno = a.id_aluno
    JOIN Disciplina AS d ON m.id_disciplina = d.id_disciplina
    JOIN Professor AS p ON d.id_professor_ministrante = p.id_professor
ORDER BY Nome_Aluno,
    Disciplina;
-- Criar Tabela de Usuários e popular com os dados do arquivo users.txt
CREATE TABLE Users (
    user VARCHAR(50) PRIMARY KEY,
    senha_hash VARCHAR(255) NOT NULL
);
-- O hash abaixo corresponde à senha "admin"
INSERT INTO Users (user, senha_hash)
VALUES ('admin', '21232f297a57a5a743894a0e4a801fc3');
-- O hash abaixo corresponde à senha "igor"
INSERT INTO Users (user, senha_hash)
VALUES ('igor', 'dd97813dd40be87559aaefed642c3fbb');
-- O hash abaixo corresponde à senha "judiy"
INSERT INTO Users (user, senha_hash)
VALUES ('judiy', 'd3123d3f70618c63b46d7a66444499de');