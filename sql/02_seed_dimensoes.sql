-- =====================================================================
-- 02_seed_dimensoes.sql  |  Carga inicial das dimensões
-- Principais municípios do RJ (código IBGE de 6 dígitos).
-- Para cobertura completa, carregue a tabela de municípios do IBGE.
-- =====================================================================

INSERT INTO dim_municipio (cod_municipio, nome) VALUES
 ('330455', 'Rio de Janeiro'),
 ('330330', 'Niterói'),
 ('330190', 'Itaboraí'),
 ('330170', 'Duque de Caxias'),
 ('330350', 'Nova Iguaçu'),
 ('330490', 'São Gonçalo'),
 ('330100', 'Campos dos Goytacazes'),
 ('330390', 'Petrópolis'),
 ('330630', 'Volta Redonda'),
 ('330045', 'Belford Roxo'),
 ('330240', 'Macaé'),
 ('330070', 'Cabo Frio');

INSERT INTO dim_cid10 (cod_cid3, descricao) VALUES
 ('J18', 'Pneumonia por microorganismo não especificado'),
 ('I10', 'Hipertensão essencial (primária)'),
 ('O80', 'Parto único espontâneo'),
 ('A09', 'Diarreia e gastroenterite de origem infecciosa presumível'),
 ('E11', 'Diabetes mellitus não-insulino-dependente'),
 ('I21', 'Infarto agudo do miocárdio'),
 ('J44', 'Outras doenças pulmonares obstrutivas crônicas'),
 ('N39', 'Outros transtornos do trato urinário'),
 ('I50', 'Insuficiência cardíaca'),
 ('A41', 'Outras septicemias'),
 ('O60', 'Trabalho de parto prematuro'),
 ('S72', 'Fratura do fêmur'),
 ('I63', 'Infarto cerebral'),
 ('K35', 'Apendicite aguda');
