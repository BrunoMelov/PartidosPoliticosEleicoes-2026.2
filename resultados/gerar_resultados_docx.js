const fs = require('fs');
const { Document, Packer, Paragraph, TextRun, ImageRun, Table, TableRow, TableCell, WidthType,
  AlignmentType, HeadingLevel, BorderStyle, ShadingType } = require('docx');

const FONT = 'Times New Roman';
const W = 9071; // largura útil A4 com margens 3 cm / 2 cm

// *texto* vira itálico
function runs(t, opts = {}) {
  return t.split(/(\*[^*]+\*)/).filter(Boolean).map(s =>
    s.startsWith('*') ? new TextRun({ text: s.slice(1, -1), italics: true, ...opts }) : new TextRun({ text: s, ...opts }));
}
const P = t => new Paragraph({ children: runs(t), alignment: AlignmentType.JUSTIFIED,
  indent: { firstLine: 709 }, spacing: { line: 360, after: 0 } });
const H1 = t => new Paragraph({ heading: HeadingLevel.HEADING_1, children: [new TextRun(t)] });
const H2 = t => new Paragraph({ heading: HeadingLevel.HEADING_2, children: [new TextRun(t)] });
const CAP = t => new Paragraph({ children: runs(t, { size: 20 }), alignment: AlignmentType.CENTER,
  spacing: { before: 240, after: 60, line: 240 }, keepNext: true });
const FONTE = t => new Paragraph({ children: runs(t, { size: 20 }), alignment: AlignmentType.LEFT,
  spacing: { before: 60, after: 240, line: 240 } });
function FIG(file, w, h) {
  const width = 560, height = Math.round(560 * h / w);
  return new Paragraph({ alignment: AlignmentType.CENTER,
    children: [new ImageRun({ type: 'png', data: fs.readFileSync(file), transformation: { width, height } })] });
}
const line = { style: BorderStyle.SINGLE, size: 6, color: '000000' };
const none = { style: BorderStyle.NONE, size: 0, color: 'FFFFFF' };
function TAB(header, rows, widths, alignLeft = [0]) {
  const total = widths.reduce((a, b) => a + b, 0);
  const mk = (cells, i, n) => new TableRow({ cantSplit: true, children: cells.map((c, j) => new TableCell({
    width: { size: widths[j], type: WidthType.DXA },
    margins: { top: 40, bottom: 40, left: 80, right: 80 },
    borders: { top: i === 0 ? line : none, bottom: (i === 0 || i === n - 1) ? line : none, left: none, right: none },
    children: [new Paragraph({ alignment: alignLeft.includes(j) ? AlignmentType.LEFT : AlignmentType.CENTER,
      spacing: { line: 240 }, children: [new TextRun({ text: String(c), size: 20, bold: i === 0 })] })] })) });
  const all = [header, ...rows];
  return new Table({ width: { size: total, type: WidthType.DXA }, columnWidths: widths,
    alignment: AlignmentType.CENTER, rows: all.map((r, i) => mk(r, i, all.length)) });
}

const body = [
  H1('4. O contexto político da eleição de 2018'),
  P('Antes de apresentarmos os resultados, situamos a eleição no seu contexto histórico, descrevendo o predomínio do PSB no estado, as trajetórias dos candidatos, a formação das coligações e as origens dos principais partidos que as compuseram.'),

  H2('4.1 O PSB como principal força política de Pernambuco'),
  P('A eleição de 2018 não pode ser compreendida sem considerarmos o peso do Partido Socialista Brasileiro (PSB), a maior força política de Pernambuco nas décadas recentes. Fundado em 1947 e refundado em 1985, após a redemocratização, o partido tem a sua trajetória no estado ligada à figura de Miguel Arraes. Eleito governador em 1962, Arraes foi deposto pelo golpe de 1964, preso, inclusive em Fernando de Noronha, e viveu 14 anos exilado na Argélia, de onde voltou em 1979. Governou o estado novamente entre 1987 e 1990 e, já filiado ao PSB, ao qual aderiu em 1990, entre 1995 e 1998. Derrotado em 1998 por Jarbas Vasconcelos (PMDB), que se reelegeu em 2002, Arraes deixou ao partido um capital político que seria retomado pelo seu neto, Eduardo Campos.'),
  P('Presidente nacional do PSB, Eduardo Campos venceu a eleição para governador em 2006, no segundo turno, contra Mendonça Filho (PFL), e foi reeleito em 2010 com 82,84% dos votos válidos, contra 14,06% de Jarbas Vasconcelos, a maior votação proporcional entre os governadores eleitos naquele ano, segundo Vermelho (2010). A partir de então, o PSB passou a controlar não apenas o governo do estado, mas também a Prefeitura do Recife, com Geraldo Julio (2013-2020), e a liderar a Frente Popular, uma coligação ampla que reunia desde partidos de esquerda até legendas de centro e de direita. A morte de Eduardo Campos, em agosto de 2014, durante a sua campanha à Presidência da República, não interrompeu esse ciclo: o seu sucessor, Paulo Câmara, venceu naquele ano no primeiro turno. Assim, em 2018 o PSB disputava a eleição depois de 12 anos consecutivos no governo, com o controle da máquina estadual e uma tradição que associava o partido à herança arraesista. Esse predomínio ajuda a explicar a assimetria partidária observada por Guarnieri (2015), segundo a qual poucas legendas concentram as candidaturas competitivas, bem como a capacidade do PSB de atrair 12 partidos para a sua coligação, inclusive o PT, que abriu mão de uma candidatura própria.'),

  H2('4.2 As candidaturas e as trajetórias dos candidatos'),
  P('Seis candidaturas disputaram o primeiro turno de 7 de outubro de 2018, já que Ana Patrícia Alves (PCO) renunciou antes do pleito. A disputa principal repetiu a de 2014 e opôs o governador Paulo Câmara (PSB), candidato à reeleição, ao senador Armando Monteiro (PTB). Paulo Câmara, nascido no Recife em 1972, construiu a sua carreira na gestão pública, como secretário de Administração, de Turismo e da Fazenda nos governos de Eduardo Campos (2007-2014). Disputou a sua primeira eleição em 2014, como herdeiro político de Campos, morto em acidente aéreo durante a campanha presidencial daquele ano, e venceu no primeiro turno com 68,1% dos votos válidos, contra 31,1% de Armando Monteiro, que na ocasião contava com o apoio do PT. Armando Monteiro Neto, nascido no Recife em 1952 e filho de Armando Monteiro Filho, ministro da Agricultura no governo João Goulart, vem da elite empresarial do estado: presidiu a Confederação Nacional da Indústria (2002-2010), foi deputado federal (1999-2011), senador (2011-2019) e ministro do Desenvolvimento, Indústria e Comércio Exterior de Dilma Rousseff (2015-2016).'),
  P('As trajetórias dos dois candidatos mostram que, em 2018, ambos disputaram o mesmo eleitorado. Segundo Brasil de Fato (2018b) e Poder360 (2018), Armando Monteiro se apresentava como lulista e chegou a visitar Lula na prisão, mas declarou apoio a Geraldo Alckmin (PSDB) para manter os tucanos na sua aliança, que também incluía o PSL de Jair Bolsonaro. Paulo Câmara, por sua vez, havia apoiado o *impeachment* de Dilma Rousseff, mas declarou-se arrependido durante a campanha e fez campanha para Lula e, depois, para Fernando Haddad. Completaram a disputa Júlio Lóssio (REDE), ex-prefeito de Petrolina (2009-2016), Dani Portela (PSOL), à esquerda da Frente Popular, Maurício Rands (PROS), ex-deputado federal, e Simone Fontana (PSTU).'),

  H2('4.3 A formação das coligações e as origens dos partidos'),
  P('A formação das chapas confirma a atuação das elites na coordenação eleitoral descrita por Cox (1997) e Guarnieri (2015). Dos 34 partidos que participaram da eleição para governador, 26 integraram uma das duas coligações líderes, com 13 partidos cada. A Frente Popular de Pernambuco, segundo Brasil de Fato (2018a), foi recomposta a partir de um acordo nacional entre PSB e PT, que levou à retirada da pré-candidatura de Marília Arraes (PT) ao governo, à indicação de Luciana Santos (PCdoB) como vice e à formação de uma chapa ao Senado com Humberto Costa (PT) e Jarbas Vasconcelos (MDB), tradicional adversário dos petistas no estado. A coligação Pernambuco Vai Mudar reuniu, ao lado do PTB, o PSDB e o DEM, representados por Bruno Araújo e Mendonça Filho, ex-ministros do governo Temer e candidatos ao Senado, além do PSC do vice Fred Ferreira e do PSL.'),
  P('Enquanto o PSB construiu a sua força estadual em torno da tradição de Arraes, como vimos, o PTB, criado por Getúlio Vargas em 1945 como partido do trabalhismo e refundado em 1980 sob o comando de Ivete Vargas, afastou-se dessa origem e migrou para a centro-direita. Em ambas as chapas convivem partidos de origens opostas. Na Frente Popular, PT e PCdoB, nascidos na esquerda, aliaram-se ao PP, herdeiro da ARENA, partido de sustentação do regime militar. Em Pernambuco Vai Mudar, o PPS, sucessor do antigo PCB, aliou-se ao DEM, herdeiro do PFL e, também, da ARENA. Assim, cada uma das duas forças trazia, dentro da própria chapa, representantes do campo ideológico associado à outra.'),

  H1('5. Resultados e Discussão'),
  P('Apresentamos nossos resultados em quatro etapas. Começamos pela posição ideológica das coligações e, em seguida, descemos na escala territorial do voto, do estado para os municípios, as mesorregiões e as dez maiores cidades, de modo que cada mapa responde a uma pergunta deixada pelo anterior.'),

  H2('5.1 A distância ideológica entre as coligações'),
  P('A Tabela 1 resume a composição oficial das coligações registradas no TSE e a posição dos seus partidos na escala de Bolognesi, Ribeiro e Codato (2023).'),
  CAP('Tabela 1 – Coligações e posição ideológica dos partidos (escala de 0 a 10)'),
  TAB(['Candidatura', 'Coligação', 'Partidos', 'Partido do candidato', 'Média', 'Mín.-máx.'], [
    ['Simone Fontana', '(isolada)', '1', 'PSTU 0,51', '0,51', '–'],
    ['Dani Portela', 'A Esperança Não Tem Medo', '2', 'PSOL 1,28', '1,10', '0,91-1,28'],
    ['Paulo Câmara', 'Frente Popular de Pernambuco', '13', 'PSB 4,05', '6,44', '1,92-8,55'],
    ['Júlio Lóssio', '(isolada)', '1', 'REDE 4,77', '4,77', '–'],
    ['Armando Monteiro', 'Pernambuco Vai Mudar', '13', 'PTB 6,10', '7,14', '4,92-8,57'],
    ['Maurício Rands', 'O Pernambuco que Você Quer', '3', 'PROS 7,47', '5,90', '3,92-7,47'],
  ], [1700, 2471, 900, 1600, 900, 1500], [0, 1]),
  FONTE('Fonte: elaboração própria a partir de TSE (2018) e Bolognesi, Ribeiro e Codato (2023). Frente Popular: PSB, PCdoB, PT, MDB, PP, PR, PMN, PTC, PRP, Patriota, PSD, PPL e SD. Pernambuco Vai Mudar: PTB, PPS, PSDB, DEM, PSC, PRB, PV, Podemos, PRTB, PSL, PHS, DC e PMB.'),
  P('Pelo partido do candidato, a distância entre as duas forças principais foi de 2,05 pontos, entre o PSB (4,05), na faixa de centro-esquerda, e o PTB (6,10), na de centro-direita. Os dois partidos estão, portanto, em lados opostos, mas vizinhos ao centro, e longe dos polos da escala. Quando consideramos a média das coligações, a distância cai para 0,71 ponto (6,44 contra 7,14), porque a Frente Popular, embora encabeçada pelo PSB, era composta majoritariamente por partidos à direita do próprio PTB: dez dos seus treze partidos têm nota superior a 6,10. Além disso, as amplitudes das duas chapas se sobrepõem quase por completo e terminam praticamente no mesmo ponto à direita, com o Patriota (8,55) de um lado e o DEM (8,57) do outro. A diferença entre elas está no limite esquerdo, já que só a Frente Popular abrigava partidos de esquerda, como PT (2,97) e PCdoB (1,92). Esse resultado é coerente com as origens partidárias descritas na seção anterior, já que ambas as chapas reuniam legendas de origens opostas. À luz de Sartori (1976), não encontramos nas chapas líderes partidos antissistema nem oposições bilaterais, porque os partidos mais extremos, PSTU (0,51) e PSOL (1,28), concorreram isolados e somaram cerca de 5% dos votos.'),

  H2('5.2 A concentração da competição no estado e nos municípios'),
  P('Os resultados do primeiro turno mostram que essa disputa entre forças próximas foi também bastante concentrada. Paulo Câmara foi reeleito sem segundo turno, com 50,7% dos votos válidos, e Armando Monteiro obteve 36,0% (Tabela 2). Juntos, os dois somaram 86,7% dos votos válidos, com margem de 14,7 pontos percentuais entre eles.'),
  CAP('Tabela 2 – Resultado do primeiro turno para governador de Pernambuco, 2018'),
  TAB(['Candidatura', 'Partido', 'Votos', '% dos válidos'], [
    ['Paulo Câmara', 'PSB', '1.917.342', '50,70'],
    ['Armando Monteiro', 'PTB', '1.361.168', '35,99'],
    ['Dani Portela', 'PSOL', '188.010', '4,97'],
    ['Júlio Lóssio', 'REDE', '176.452', '4,67'],
    ['Maurício Rands', 'PROS', '129.679', '3,43'],
    ['Simone Fontana', 'PSTU', '9.064', '0,24'],
    ['Total', '', '3.781.715', '100,00'],
  ], [3000, 1500, 2271, 2300]),
  FONTE('Fonte: elaboração própria a partir de TSE (2018). NEC = 2,55; razão SF = 0,14.'),
  P('O número efetivo de candidatos foi de 2,55, valor muito próximo da média de cerca de 2,6 que Guarnieri (2015) encontrou para as eleições estaduais brasileiras. A razão SF de 0,14 indica que o terceiro colocado, Dani Portela, recebeu apenas 14% dos votos do segundo, o que caracteriza um equilíbrio duvergeriano, conforme Cox (1997).'),
  P('Como esse padrão estadual poderia esconder realidades locais diferentes, passamos à escala municipal. A Figura 1 mostra o candidato mais votado em cada município: Paulo Câmara venceu em 149 dos 185 municípios e Armando Monteiro, em 36, sem que nenhum outro candidato vencesse em qualquer município. A concentração também se repete no interior de cada município, onde o NEC mediano foi de 2,11 e a razão SF mediana, de 0,08, com razão SF inferior a 0,2 em cerca de 80% dos municípios.'),
  CAP('Figura 1 – Candidato mais votado por município, governador de Pernambuco, 2018 (1º turno)'),
  FIG(require('path').join(__dirname, '..', 'mapas_governador_PE_2018', 'figuras', 'mapa_final_artigo.png'), 2400, 1560),
  FONTE('Fonte: elaboração própria a partir de TSE (2018) e IBGE (malha municipal).'),
  P('O mapa revela, porém, que as vitórias de Armando Monteiro não estão espalhadas ao acaso. Elas se agrupam no Agreste, onde estão 23 dos seus 36 municípios, e em alguns pontos do Sertão, enquanto a faixa litorânea e a Zona da Mata são quase inteiramente amarelas. Para compreender esse padrão, é preciso agregar os municípios por região.'),

  H2('5.3 A dispersão regional do voto'),
  P('A Figura 2 apresenta, para cada mesorregião, os percentuais dos três candidatos mais votados, e a Tabela 3 acrescenta os indicadores de concentração. Paulo Câmara venceu nas cinco mesorregiões, mas com intensidades muito diferentes. Na Mata, obteve 61,5% dos votos válidos e venceu em 41 dos 43 municípios, e na Metropolitana do Recife venceu em todos os 15. No Agreste, ao contrário, a disputa foi a mais equilibrada do estado, com 48,1% contra 44,2%.'),
  CAP('Figura 2 – Votos válidos dos três candidatos mais votados por mesorregião, governador de Pernambuco, 2018 (1º turno)'),
  FIG(require('path').join(__dirname, '..', 'mapas_governador_PE_2018', 'figuras', 'mapa_mesorregioes.png'), 3000, 1500),
  FONTE('Fonte: elaboração própria a partir de TSE (2018) e IBGE (mesorregiões e malha municipal).'),
  CAP('Tabela 3 – Resultado e indicadores de concentração por mesorregião'),
  TAB(['Mesorregião', 'Municípios (PSB/PTB)', 'Paulo (%)', 'Armando (%)', 'Lóssio (%)', 'NEC', 'Razão SF'], [
    ['Metropolitana do Recife', '15/0', '47,9', '32,7', '5,1', '2,87', '0,27'],
    ['Mata', '41/2', '61,5', '30,4', '2,9', '2,12', '0,09'],
    ['Agreste', '48/23', '48,1', '44,2', '3,0', '2,34', '0,07'],
    ['Sertão', '32/9', '54,1', '40,2', '3,3', '2,20', '0,08'],
    ['São Francisco', '13/2', '49,9', '32,2', '14,4', '2,67', '0,45'],
  ], [2271, 1500, 1000, 1100, 1000, 1000, 1200]),
  FONTE('Fonte: elaboração própria a partir de TSE (2018) e IBGE. Fernando de Noronha incluído na Metropolitana do Recife.'),
  P('Vale ressaltar que a base eleitoral de Armando Monteiro no Agreste se mostrou coerente com as alianças locais da sua candidatura. Garanhuns era governada por Izaías Régis, do próprio PTB, e foi nessa cidade que, em 22 de setembro de 2018, 61 vereadores e ex-prefeitos do Agreste Meridional ligados a Marília Arraes anunciaram o abandono da Frente Popular e o apoio a Armando, em reação à retirada da pré-candidatura da petista, conforme noticiou o Portal de Prefeitura (2018). Não por acaso, Armando venceu em Garanhuns com 54,1% e superou 60% em municípios vizinhos, como Lajedo e Canhotinho. Caruaru, por sua vez, era governada por Raquel Lyra, do PSDB, partido da sua coligação. Da mesma forma, vale ressaltar que a base eleitoral de Júlio Lóssio é Petrolina, cidade que governou por dois mandatos, e isso se mostrou coerente com o seu desempenho no São Francisco, a única mesorregião onde superou 10% dos votos (14,4%) e onde a razão SF chegou a 0,45. Já a força de Paulo Câmara na Mata e na Metropolitana do Recife coincide com regiões historicamente associadas ao PSB de Miguel Arraes e com a base dos seus aliados, como Luciana Santos, ex-prefeita de Olinda.'),
  P('Essas variações, contudo, não indicam polarização ideológica: em todas as mesorregiões o NEC ficou entre 2,1 e 2,9, e as diferenças acompanham redutos pessoais e alianças locais, não uma divisão entre esquerda e direita. Por se tratar de dados agregados, lemos essas relações como coerências territoriais, e não como prova do comportamento individual dos eleitores.'),

  H2('5.4 As dez maiores cidades'),
  P('Por fim, examinamos as dez cidades mais populosas do estado, que concentram 46% da população e 57% do PIB pernambucano (Figura 3). Paulo Câmara venceu em oito delas, mas ultrapassou 50% dos votos válidos apenas no Cabo de Santo Agostinho (56,0%) e em Vitória de Santo Antão (52,1%). Nas cidades da Região Metropolitana, a disputa foi menos concentrada: no Recife, Paulo Câmara obteve 43,4%, Armando Monteiro 33,3% e Dani Portela 10,6%, e em Olinda o PSOL chegou a 11,0%. Assim, a maioria absoluta de Paulo Câmara foi construída sobretudo nos municípios menores do interior e da Mata.'),
  CAP('Figura 3 – As dez cidades mais populosas de Pernambuco na eleição para governador, 2018 (1º turno)'),
  FIG(require('path').join(__dirname, '..', 'mapas_governador_PE_2018', 'figuras', 'mapa_principais_cidades.png'), 3600, 3150),
  FONTE('Fonte: elaboração própria a partir de TSE (2018) e IBGE (malha municipal, população e PIB dos municípios de 2018).'),
  P('As duas cidades vencidas por Armando Monteiro, Caruaru (46,4%) e Garanhuns (54,1%), são justamente os centros do Agreste identificados na escala regional, e Petrolina confirma o reduto de Júlio Lóssio, que ali obteve 21,5%, a sua maior votação entre as grandes cidades. Desse modo, as três escalas apontam na mesma direção: a competição concentrou-se em duas forças em todo o território. Combinados à pequena distância ideológica entre as coligações e à sobreposição das suas composições, esses resultados aproximam o caso pernambucano da competição estratégica descrita por Cox (1997) e Guarnieri (2015) e do pluralismo moderado de Sartori (1976), o que discutimos na conclusão.'),

  H2('Referências a acrescentar'),
  ...[
    'BRASIL DE FATO (2018a). Conheça as chapas majoritárias ao governo de Pernambuco. Recife, 21 ago. 2018. Disponível em: https://www.brasildefato.com.br/2018/08/21/conheca-as-chapas-majoritarias-ao-governo-de-pernambuco/.',
    'BRASIL DE FATO (2018b). Com apoio de Lula, Paulo Câmara é reeleito no 1º turno em Pernambuco. Recife, 7 out. 2018. Disponível em: https://www.brasildefato.com.br/2018/10/07/com-apoio-de-lula-paulo-camara-e-reeleito-no-1o-turno-em-pernambuco/.',
    'VERMELHO. Com 82,84%, Eduardo é o governador mais votado do Brasil. 4 out. 2010. Disponível em: https://vermelho.org.br/?p=207670.',
    'PODER360. Pernambuco: Paulo Câmara (PSB) é reeleito governador no 1º turno. 7 out. 2018. Disponível em: https://www.poder360.com.br/eleicoes/pernambuco-paulo-camara-psb-e-reeleito-governador-no-1o-turno.',
    'PORTAL DE PREFEITURA. Grupo de 61 lideranças ligadas a Marília Arraes migra para Armando. 22 set. 2018. Disponível em: https://portaldeprefeitura.com.br/destaques/grupo-de-61-liderancas-ligadas-a-marilia-arraes-migra-para-armando/8617/.',
    'TRIBUNAL SUPERIOR ELEITORAL (TSE). Resultados das eleições de 2018: Pernambuco. Brasília: TSE, 2018. Dados obtidos via Base dos Dados.',
  ].map(t => new Paragraph({ children: [new TextRun(t)], spacing: { line: 240, after: 120 } })),
];

const doc = new Document({
  styles: {
    default: { document: { run: { font: FONT, size: 24 } } },
    paragraphStyles: [
      { id: 'Heading1', name: 'Heading 1', basedOn: 'Normal', next: 'Normal', quickFormat: true,
        run: { font: FONT, size: 24, bold: true, color: '000000' },
        paragraph: { spacing: { before: 240, after: 240 }, keepNext: true, outlineLevel: 0 } },
      { id: 'Heading2', name: 'Heading 2', basedOn: 'Normal', next: 'Normal', quickFormat: true,
        run: { font: FONT, size: 24, bold: true, color: '000000' },
        paragraph: { spacing: { before: 240, after: 120 }, keepNext: true, outlineLevel: 1 } },
    ],
  },
  sections: [{ properties: { page: { size: { width: 11906, height: 16838 },
    margin: { top: 1701, left: 1701, bottom: 1134, right: 1134 } } }, children: body }],
});
Packer.toBuffer(doc).then(b => fs.writeFileSync(process.argv[2] || 'resultados_governador_PE_2018.docx', b));
