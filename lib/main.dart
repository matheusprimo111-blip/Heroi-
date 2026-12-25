import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

String nomeGlobal = 'HERÓI';
Uint8List? fotoGlobal;
int nivelGlobal = 1;
int xpGlobal = 0;
int xpTotalGlobal = 0;
bool introFeita = false;
bool testeFeito = false;
String objetivoGlobal = 'Força';
String corpoGlobal = 'Masculino';
int idadeGlobal = 16;
int alturaGlobal = 170;
int pesoGlobal = 65;
DateTime prazoGlobal = DateTime.now().add(const Duration(hours: 24));
List<int> metasBase = [30, 40, 30];
int diasAtraso = 0;
int diasCompletos = 0;
int sequenciaDias = 0;
int maiorSequencia = 0;
int forcaGlobal = 10;
int resistenciaGlobal = 10;
int agilidadeGlobal = 10;
int disciplinaGlobal = 10;
List<int> diasTreinoGlobal = [1, 3, 5];

final exerciciosGlobal = [
  {'nome': 'Flexão', 'meta': 30, 'feito': 0, 'xp': 30, 'unidade': ''},
  {'nome': 'Agachamento', 'meta': 40, 'feito': 0, 'xp': 40, 'unidade': ''},
  {'nome': 'Abdominal', 'meta': 30, 'feito': 0, 'xp': 30, 'unidade': ''},
];

const nomesDias = ['Seg', 'Ter', 'Qua', 'Qui', 'Sex', 'Sáb', 'Dom'];

bool hojeEDiaDeTreino() {
  return diasTreinoGlobal.contains(DateTime.now().weekday);
}

String rankAtual() {
  if (nivelGlobal.compareTo(99) == 1) return 'SS';
  if (nivelGlobal.compareTo(79) == 1) return 'S';
  if (nivelGlobal.compareTo(54) == 1) return 'A';
  if (nivelGlobal.compareTo(34) == 1) return 'B';
  if (nivelGlobal.compareTo(19) == 1) return 'C';
  if (nivelGlobal.compareTo(9) == 1) return 'D';
  return 'E';
}

int limitar(int valor, int minimo, int maximo) {
  if (valor.compareTo(minimo) == -1) return minimo;
  if (valor.compareTo(maximo) == 1) return maximo;
  return valor;
}

Future<void> salvarProgresso() async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString('nome', nomeGlobal);
  await prefs.setInt('nivel', nivelGlobal);
  await prefs.setInt('xp', xpGlobal);
  await prefs.setInt('xpTotal', xpTotalGlobal);
  await prefs.setBool('introFeita', introFeita);
  await prefs.setBool('testeFeito', testeFeito);
  await prefs.setString('objetivo', objetivoGlobal);
  await prefs.setString('corpo', corpoGlobal);
  await prefs.setInt('idade', idadeGlobal);
  await prefs.setInt('altura', alturaGlobal);
  await prefs.setInt('peso', pesoGlobal);
  await prefs.setString('prazo', prazoGlobal.toIso8601String());
  await prefs.setString('metasBase', jsonEncode(metasBase));
  await prefs.setInt('diasAtraso', diasAtraso);
  await prefs.setInt('diasCompletos', diasCompletos);
  await prefs.setInt('sequenciaDias', sequenciaDias);
  await prefs.setInt('maiorSequencia', maiorSequencia);
  await prefs.setInt('forca', forcaGlobal);
  await prefs.setInt('resistencia', resistenciaGlobal);
  await prefs.setInt('agilidade', agilidadeGlobal);
  await prefs.setInt('disciplina', disciplinaGlobal);
  await prefs.setString('diasTreino', jsonEncode(diasTreinoGlobal));
  await prefs.setString('exercicios', jsonEncode(exerciciosGlobal));
  if (fotoGlobal != null) {
    await prefs.setString('foto', base64Encode(fotoGlobal!));
  }
  salvarNaNuvem();
}

Future<void> carregarProgresso() async {
  final prefs = await SharedPreferences.getInstance();
  nomeGlobal = prefs.getString('nome') ?? nomeGlobal;
  nivelGlobal = prefs.getInt('nivel') ?? nivelGlobal;
  xpGlobal = prefs.getInt('xp') ?? xpGlobal;
  xpTotalGlobal = prefs.getInt('xpTotal') ?? xpTotalGlobal;
  introFeita = prefs.getBool('introFeita') ?? false;
  testeFeito = prefs.getBool('testeFeito') ?? false;
  objetivoGlobal = prefs.getString('objetivo') ?? objetivoGlobal;
  corpoGlobal = prefs.getString('corpo') ?? corpoGlobal;
  idadeGlobal = prefs.getInt('idade') ?? idadeGlobal;
  alturaGlobal = prefs.getInt('altura') ?? alturaGlobal;
  pesoGlobal = prefs.getInt('peso') ?? pesoGlobal;
  final prazo = prefs.getString('prazo');
  if (prazo != null) prazoGlobal = DateTime.parse(prazo);
  final metas = prefs.getString('metasBase');
  if (metas != null) metasBase = List<int>.from(jsonDecode(metas));
  diasAtraso = prefs.getInt('diasAtraso') ?? 0;
  diasCompletos = prefs.getInt('diasCompletos') ?? 0;
  sequenciaDias = prefs.getInt('sequenciaDias') ?? 0;
  maiorSequencia = prefs.getInt('maiorSequencia') ?? 0;
  forcaGlobal = prefs.getInt('forca') ?? 10;
  resistenciaGlobal = prefs.getInt('resistencia') ?? 10;
  agilidadeGlobal = prefs.getInt('agilidade') ?? 10;
  disciplinaGlobal = prefs.getInt('disciplina') ?? 10;
  final diasTreino = prefs.getString('diasTreino');
  if (diasTreino != null) diasTreinoGlobal = List<int>.from(jsonDecode(diasTreino));
  final exercicios = prefs.getString('exercicios');
  if (exercicios != null) {
    final lista = jsonDecode(exercicios) as List;
    for (int i = 0; i < exerciciosGlobal.length; i++) {
      exerciciosGlobal[i]['nome'] = lista[i]['nome'];
      exerciciosGlobal[i]['meta'] = lista[i]['meta'];
      exerciciosGlobal[i]['feito'] = lista[i]['feito'];
      exerciciosGlobal[i]['xp'] = lista[i]['xp'];
      exerciciosGlobal[i]['unidade'] = lista[i]['unidade'] ?? '';
    }
  }
  final foto = prefs.getString('foto');
  if (foto != null) fotoGlobal = base64Decode(foto);
}

Future<void> salvarNaNuvem() async {
  final usuario = FirebaseAuth.instance.currentUser;
  if (usuario == null) return;
  final fotoTexto = fotoGlobal == null ? null : base64Encode(fotoGlobal!);
  await FirebaseFirestore.instance.collection('usuarios').doc(usuario.uid).set({
    'nome': nomeGlobal,
    'nivel': nivelGlobal,
    'xp': xpGlobal,
    'xpTotal': xpTotalGlobal,
    'introFeita': introFeita,
    'testeFeito': testeFeito,
    'objetivo': objetivoGlobal,
    'corpo': corpoGlobal,
    'idade': idadeGlobal,
    'altura': alturaGlobal,
    'peso': pesoGlobal,
    'prazo': prazoGlobal.toIso8601String(),
    'metasBase': metasBase,
    'diasAtraso': diasAtraso,
    'diasCompletos': diasCompletos,
    'sequenciaDias': sequenciaDias,
    'maiorSequencia': maiorSequencia,
    'forca': forcaGlobal,
    'resistencia': resistenciaGlobal,
    'agilidade': agilidadeGlobal,
    'disciplina': disciplinaGlobal,
    'diasTreino': diasTreinoGlobal,
    'exercicios': exerciciosGlobal,
    'foto': fotoTexto,
  }, SetOptions(merge: true));
  await FirebaseFirestore.instance.collection('ranking').doc(usuario.uid).set({
    'nome': nomeGlobal,
    'nivel': nivelGlobal,
    'xpTotal': xpTotalGlobal,
    'rank': rankAtual(),
    'corpo': corpoGlobal,
    'foto': fotoTexto,
    'objetivo': objetivoGlobal,
    'sequenciaDias': sequenciaDias,
    'maiorSequencia': maiorSequencia,
    'diasCompletos': diasCompletos,
    'forca': forcaGlobal,
    'resistencia': resistenciaGlobal,
    'agilidade': agilidadeGlobal,
    'disciplina': disciplinaGlobal,
  }, SetOptions(merge: true));
}

Future<void> carregarDaNuvem() async {
  final usuario = FirebaseAuth.instance.currentUser;
  if (usuario == null) return;
  final doc = await FirebaseFirestore.instance.collection('usuarios').doc(usuario.uid).get();
  if (!doc.exists) {
    await salvarNaNuvem();
    return;
  }
  final dados = doc.data()!;
  nomeGlobal = dados['nome'] ?? nomeGlobal;
  nivelGlobal = dados['nivel'] ?? nivelGlobal;
  xpGlobal = dados['xp'] ?? xpGlobal;
  xpTotalGlobal = dados['xpTotal'] ?? xpTotalGlobal;
  introFeita = dados['introFeita'] ?? introFeita;
  testeFeito = dados['testeFeito'] ?? testeFeito;
  objetivoGlobal = dados['objetivo'] ?? objetivoGlobal;
  corpoGlobal = dados['corpo'] ?? corpoGlobal;
  idadeGlobal = dados['idade'] ?? idadeGlobal;
  alturaGlobal = dados['altura'] ?? alturaGlobal;
  pesoGlobal = dados['peso'] ?? pesoGlobal;
  if (dados['prazo'] != null) prazoGlobal = DateTime.parse(dados['prazo']);
  if (dados['metasBase'] != null) metasBase = List<int>.from(dados['metasBase']);
  diasAtraso = dados['diasAtraso'] ?? 0;
  diasCompletos = dados['diasCompletos'] ?? 0;
  sequenciaDias = dados['sequenciaDias'] ?? 0;
  maiorSequencia = dados['maiorSequencia'] ?? 0;
  forcaGlobal = dados['forca'] ?? 10;
  resistenciaGlobal = dados['resistencia'] ?? 10;
  agilidadeGlobal = dados['agilidade'] ?? 10;
  disciplinaGlobal = dados['disciplina'] ?? 10;
  if (dados['diasTreino'] != null) diasTreinoGlobal = List<int>.from(dados['diasTreino']);
  if (dados['exercicios'] != null) {
    final lista = dados['exercicios'] as List;
    for (int i = 0; i < exerciciosGlobal.length && i < lista.length; i++) {
      exerciciosGlobal[i]['nome'] = lista[i]['nome'];
      exerciciosGlobal[i]['meta'] = lista[i]['meta'];
      exerciciosGlobal[i]['feito'] = lista[i]['feito'];
      exerciciosGlobal[i]['xp'] = lista[i]['xp'];
      exerciciosGlobal[i]['unidade'] = lista[i]['unidade'] ?? '';
    }
  }
  if (dados['foto'] != null) fotoGlobal = base64Decode(dados['foto']);
  await salvarProgresso();
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    if (kIsWeb) {
      await Firebase.initializeApp(
        options: const FirebaseOptions(
          apiKey: 'AIzaSyA08gOM_E1QINlc2bBhK3ssMOB6Cigyqmc',
          authDomain: 'heroi-afde5.firebaseapp.com',
          projectId: 'heroi-afde5',
          storageBucket: 'heroi-afde5.firebasestorage.app',
          messagingSenderId: '830644997875',
          appId: '1:830644997875:web:7b5c1df65e4f771c11b186',
        ),
      );
    } else {
      await Firebase.initializeApp();
    }
  } catch (e) {
    debugPrint('Erro no Firebase: $e');
  }
  await carregarProgresso();
  if (FirebaseAuth.instance.currentUser != null) {
    await carregarDaNuvem();
  }
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int aba = 0;
  bool analiseFeita = testeFeito;
  @override
  Widget build(BuildContext context) {
    if (FirebaseAuth.instance.currentUser == null) {
      return LoginPage(aoEntrar: () => setState(() => analiseFeita = testeFeito));
    }
    if (!introFeita) return IntroPage(aoTerminar: () => setState(() {}));
    if (!analiseFeita) {
      return AnalisePage(aoTerminar: () => setState(() => analiseFeita = true));
    }
    if (!testeFeito) return TestePage(aoTerminar: () => setState(() {}));
    final telas = [const MissaoPage(), const RankingPage(), const SeguindoPage(), const PerfilPage()];
    return Scaffold(
      body: telas[aba],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: aba,
        onTap: (i) => setState(() => aba = i),
        backgroundColor: const Color(0xFF0D0D1A),
        selectedItemColor: Colors.purpleAccent,
        unselectedItemColor: Colors.white54,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.bolt), label: 'Missão'),
          BottomNavigationBarItem(icon: Icon(Icons.emoji_events), label: 'Ranking'),
          BottomNavigationBarItem(icon: Icon(Icons.people), label: 'Seguindo'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Perfil'),
        ],
      ),
    );
  }
}

class LoginPage extends StatefulWidget {
  final VoidCallback aoEntrar;
  const LoginPage({super.key, required this.aoEntrar});
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final emailCtrl = TextEditingController();
  final senhaCtrl = TextEditingController();
  bool criandoConta = false;
  bool carregando = false;
  String erro = '';

  Future<void> entrar() async {
    setState(() { carregando = true; erro = ''; });
    try {
      if (criandoConta) {
        await FirebaseAuth.instance.createUserWithEmailAndPassword(
          email: emailCtrl.text.trim(),
          password: senhaCtrl.text.trim(),
        );
      } else {
        await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: emailCtrl.text.trim(),
          password: senhaCtrl.text.trim(),
        );
      }
      await carregarDaNuvem();
      widget.aoEntrar();
    } on FirebaseAuthException catch (e) {
      setState(() {
        if (e.code == 'email-already-in-use') erro = 'Esse email já tem conta. Aperta em Já tenho conta.';
        else if (e.code == 'weak-password') erro = 'Senha fraca. Usa pelo menos 6 letras/números.';
        else if (e.code == 'invalid-email') erro = 'Email inválido.';
        else erro = 'Email ou senha errados.';
      });
    } catch (e) {
      setState(() => erro = 'Deu erro: $e');
    }
    if (mounted) setState(() => carregando = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D1A),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(children: [
            const Spacer(),
            const Icon(Icons.bolt, size: 70, color: Colors.purpleAccent),
            const SizedBox(height: 16),
            const Text('HERÓI', style: TextStyle(fontSize: 34, fontWeight: FontWeight.bold, letterSpacing: 4)),
            const SizedBox(height: 8),
            Text(criandoConta ? 'Cria sua conta pra salvar seu progresso' : 'Entra pra continuar sua missão',
                style: const TextStyle(color: Colors.white54)),
            const SizedBox(height: 32),
            TextField(
              controller: emailCtrl,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(labelText: 'Email', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: senhaCtrl,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Senha', border: OutlineInputBorder()),
            ),
            if (erro.isNotEmpty) ...[
              const SizedBox(height: 14),
              Text(erro, style: const TextStyle(color: Colors.redAccent)),
            ],
            const SizedBox(height: 24),
            SizedBox(width: double.infinity, height: 54, child: ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.purple),
              onPressed: carregando ? null : entrar,
              child: Text(carregando ? 'AGUARDA...' : (criandoConta ? 'CRIAR CONTA' : 'ENTRAR'),
                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
            )),
            TextButton(
              onPressed: () => setState(() { criandoConta = !criandoConta; erro = ''; }),
              child: Text(criandoConta ? 'Já tenho conta' : 'Não tenho conta, criar uma'),
            ),
            const Spacer(),
          ]),
        ),
      ),
    );
  }
}

class IntroPage extends StatefulWidget {
  final VoidCallback aoTerminar;
  const IntroPage({super.key, required this.aoTerminar});
  @override
  State<IntroPage> createState() => _IntroPageState();
}

class _IntroPageState extends State<IntroPage> {
  int passo = 0;
  final textos = [
    'Olá, Jogador.\n\nEu sou o Sistema.',
    'Vou analisar seu corpo,\nsua força e seu limite.',
    'Com isso, vou criar missões\nfeitas só pra você.\n\nComplete, ganhe XP\ne suba de Rank.',
    'Está pronto\npara começar?',
  ];

  void avancar() {
    if (passo == textos.length - 1) {
      introFeita = true;
      salvarProgresso();
      widget.aoTerminar();
    } else {
      setState(() => passo++);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ultimo = passo == textos.length - 1;
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D1A),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(children: [
            const Spacer(),
            Container(
              width: 110, height: 110,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.purpleAccent, width: 3),
                boxShadow: [BoxShadow(color: Colors.purple.withOpacity(0.6), blurRadius: 40, spreadRadius: 8)],
              ),
              child: const Icon(Icons.bolt, size: 60, color: Colors.purpleAccent),
            ),
            const SizedBox(height: 36),
            Text(textos[passo], textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold, height: 1.4)),
            const Spacer(),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(textos.length, (i) {
                return Container(
                  width: i == passo ? 24 : 8, height: 8,
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  decoration: BoxDecoration(
                    color: i == passo ? Colors.purpleAccent : Colors.white24,
                    borderRadius: BorderRadius.circular(10),
                  ),
                );
              }),
            ),
            const SizedBox(height: 24),
            SizedBox(width: double.infinity, height: 54, child: ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.purple),
              onPressed: avancar,
              child: Text(ultimo ? 'COMEÇAR A ANÁLISE' : 'CONTINUAR',
                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
            )),
          ]),
        ),
      ),
    );
  }
}

class AnalisePage extends StatefulWidget {
  final VoidCallback aoTerminar;
  const AnalisePage({super.key, required this.aoTerminar});
  @override
  State<AnalisePage> createState() => _AnalisePageState();
}

class _AnalisePageState extends State<AnalisePage> {
  Widget pergunta(String texto) {
    return Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 10),
      child: Text(texto, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
    );
  }

  Widget contador(int valor, String unidade, VoidCallback menos, VoidCallback mais) {
    return Row(children: [
      IconButton(onPressed: menos, icon: const Icon(Icons.remove_circle, color: Colors.purpleAccent, size: 32)),
      Text('$valor $unidade', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
      IconButton(onPressed: mais, icon: const Icon(Icons.add_circle, color: Colors.purpleAccent, size: 32)),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final corpos = ['Masculino', 'Feminino'];
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D1A),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Icon(Icons.bolt, size: 50, color: Colors.purpleAccent),
            const SizedBox(height: 10),
            const Text('ANÁLISE DO JOGADOR', style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, letterSpacing: 2)),
            const SizedBox(height: 6),
            const Text('O Sistema precisa conhecer seu corpo para criar suas missões.', style: TextStyle(color: Colors.white54)),
            pergunta('Seu corpo é:'),
            Wrap(spacing: 10, children: List.generate(corpos.length, (i) {
              final item = corpos[i];
              return ChoiceChip(label: Text(item), selected: corpoGlobal == item, selectedColor: Colors.purple,
                  onSelected: (v) => setState(() => corpoGlobal = item));
            })),
            pergunta('Qual sua idade?'),
            contador(idadeGlobal, 'anos',
                     () => setState(() => idadeGlobal = limitar(idadeGlobal - 1, 10, 90)),
              () => setState(() => idadeGlobal = limitar(idadeGlobal + 1, 10, 90))),
            pergunta('Qual sua altura?'),
            contador(alturaGlobal, 'cm',
              () => setState(() => alturaGlobal = limitar(alturaGlobal - 1, 120, 220)),
              () => setState(() => alturaGlobal = limitar(alturaGlobal + 1, 120, 220))),
            pergunta('Qual seu peso?'),
            contador(pesoGlobal, 'kg',
              () => setState(() => pesoGlobal = limitar(pesoGlobal - 1, 30, 200)),
              () => setState(() => pesoGlobal = limitar(pesoGlobal + 1, 30, 200))),
            pergunta('Qual seu objetivo?'),
            Wrap(spacing: 10, children: ['Força', 'Resistência', 'Emagrecer', 'Músculo'].map((item) {
              return ChoiceChip(label: Text(item), selected: objetivoGlobal == item, selectedColor: Colors.purple,
                  onSelected: (v) => setState(() => objetivoGlobal = item));
            }).toList()),
            pergunta('Quais dias você treina?'),
            Wrap(spacing: 8, children: List.generate(7, (i) {
              final dia = i + 1;
              return FilterChip(label: Text(nomesDias[i]), selected: diasTreinoGlobal.contains(dia), selectedColor: Colors.purple,
                  onSelected: (v) => setState(() {
                    if (v) { diasTreinoGlobal.add(dia); } else { diasTreinoGlobal.remove(dia); }
                    diasTreinoGlobal.sort();
                  }));
            })),
            const SizedBox(height: 36),
            SizedBox(width: double.infinity, height: 54, child: ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.purple),
              onPressed: () { salvarProgresso(); widget.aoTerminar(); },
              child: const Text('CONTINUAR', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
            )),
          ]),
        ),
      ),
    );
  }
}

class TestePage extends StatefulWidget {
  final VoidCallback aoTerminar;
  const TestePage({super.key, required this.aoTerminar});
  @override
  State<TestePage> createState() => _TestePageState();
}

class _TestePageState extends State<TestePage> {
  int flexoes = 10;
  int agachamentos = 15;
  int abdominais = 10;

  Widget linha(String nome, int valor, VoidCallback menos, VoidCallback mais) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text(nome, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        Row(children: [
          IconButton(onPressed: menos, icon: const Icon(Icons.remove_circle, color: Colors.purpleAccent, size: 32)),
          Text('$valor', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          IconButton(onPressed: mais, icon: const Icon(Icons.add_circle, color: Colors.purpleAccent, size: 32)),
        ]),
      ]),
    );
  }

  void concluir() {
    metasBase = [
      limitar((flexoes * 1.5).round(), 5, 100),
      limitar((agachamentos * 1.5).round(), 5, 120),
      limitar((abdominais * 1.5).round(), 5, 100),
    ];
    for (int i = 0; i < 3; i++) {
      exerciciosGlobal[i]['meta'] = metasBase[i];
      exerciciosGlobal[i]['feito'] = 0;
      exerciciosGlobal[i]['xp'] = metasBase[i];
    }
    forcaGlobal = limitar(10 + flexoes, 10, 100);
    resistenciaGlobal = limitar(10 + agachamentos, 10, 100);
    agilidadeGlobal = limitar(10 + abdominais, 10, 100);
    disciplinaGlobal = 10;
    testeFeito = true;
    prazoGlobal = DateTime.now().add(const Duration(hours: 24));
    salvarProgresso();
    widget.aoTerminar();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D1A),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Icon(Icons.fitness_center, size: 50, color: Colors.purpleAccent),
            const SizedBox(height: 10),
            const Text('TESTE DE FORÇA', style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, letterSpacing: 2)),
            const SizedBox(height: 6),
            const Text('Faz o máximo que conseguir de cada um e coloca aqui. O Sistema cria suas missões a partir disso.',
                style: TextStyle(color: Colors.white54)),
            const SizedBox(height: 24),
            linha('Flexões', flexoes,
              () => setState(() => flexoes = limitar(flexoes - 1, 0, 100)),
              () => setState(() => flexoes = limitar(flexoes + 1, 0, 100))),
            linha('Agachamentos', agachamentos,
              () => setState(() => agachamentos = limitar(agachamentos - 1, 0, 150)),
              () => setState(() => agachamentos = limitar(agachamentos + 1, 0, 150))),
            linha('Abdominais', abdominais,
              () => setState(() => abdominais = limitar(abdominais - 1, 0, 100)),
              () => setState(() => abdominais = limitar(abdominais + 1, 0, 100))),
            const SizedBox(height: 36),
            SizedBox(width: double.infinity, height: 54, child: ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.purple),
              onPressed: concluir,
              child: const Text('CRIAR MINHAS MISSÕES', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
            )),
          ]),
        ),
      ),
    );
  }
}

class MissaoPage extends StatefulWidget {
  const MissaoPage({super.key});
  @override
  State<MissaoPage> createState() => _MissaoPageState();
}

class _MissaoPageState extends State<MissaoPage> {
  Timer? relogio;

  @override
  void initState() {
    super.initState();
    relogio = Timer.periodic(const Duration(seconds: 1), (t) {
      if (mounted) setState(() {});
      verificarPrazo();
    });
  }

  @override
  void dispose() {
    relogio?.cancel();
    super.dispose();
  }

  bool get tudoFeito {
    for (final e in exerciciosGlobal) {
      if ((e['feito'] as int) < (e['meta'] as int)) return false;
    }
    return true;
  }

  void verificarPrazo() {
    if (DateTime.now().isBefore(prazoGlobal)) return;
    if (!tudoFeito && hojeEDiaDeTreino()) {
      diasAtraso++;
      sequenciaDias = 0;
    }
    for (final e in exerciciosGlobal) { e['feito'] = 0; }
    prazoGlobal = DateTime.now().add(const Duration(hours: 24));
    salvarProgresso();
  }

  void adicionar(int i, int qtd) {
    setState(() {
      final meta = exerciciosGlobal[i]['meta'] as int;
      final feito = exerciciosGlobal[i]['feito'] as int;
      exerciciosGlobal[i]['feito'] = limitar(feito + qtd, 0, meta);
    });
    salvarProgresso();
  }

  void concluirMissao() {
    int ganho = 0;
    for (final e in exerciciosGlobal) { ganho += e['xp'] as int; }
    xpGlobal += ganho;
    xpTotalGlobal += ganho;
    while (xpGlobal >= nivelGlobal * 100) {
      xpGlobal -= nivelGlobal * 100;
      nivelGlobal++;
      forcaGlobal += 2;
      resistenciaGlobal += 2;
      agilidadeGlobal += 2;
      disciplinaGlobal += 2;
    }
    diasCompletos++;
    sequenciaDias++;
    if (sequenciaDias > maiorSequencia) maiorSequencia = sequenciaDias;
    for (int i = 0; i < 3; i++) {
      metasBase[i] = limitar((metasBase[i] * 1.1).round(), 5, 200);
      exerciciosGlobal[i]['meta'] = metasBase[i];
      exerciciosGlobal[i]['xp'] = metasBase[i];
      exerciciosGlobal[i]['feito'] = 0;
    }
    prazoGlobal = DateTime.now().add(const Duration(hours: 24));
    salvarProgresso();
    setState(() {});
    showDialog(
      context: context,
      builder: (c) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A2E),
        title: const Text('⚡ MISSÃO COMPLETA'),
        content: Text('Você ganhou $ganho XP!\nNível $nivelGlobal • Rank ${rankAtual()}'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: const Text('BOA!')),
        ],
      ),
    );
  }

  String tempoRestante() {
    final falta = prazoGlobal.difference(DateTime.now());
    if (falta.isNegative) return '00:00:00';
    final h = falta.inHours.toString().padLeft(2, '0');
    final m = (falta.inMinutes % 60).toString().padLeft(2, '0');
    final s = (falta.inSeconds % 60).toString().padLeft(2, '0');
    return '$h:$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final precisa = nivelGlobal * 100;
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D1A),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(nomeGlobal, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                Text('Nível $nivelGlobal • Rank ${rankAtual()}', style: const TextStyle(color: Colors.purpleAccent)),
              ]),
              Column(children: [
                const Icon(Icons.local_fire_department, color: Colors.orange, size: 30),
                Text('$sequenciaDias dias', style: const TextStyle(fontWeight: FontWeight.bold)),
              ]),
            ]),
            const SizedBox(height: 16),
            LinearProgressIndicator(
              value: precisa == 0 ? 0 : xpGlobal / precisa,
              minHeight: 12,
              backgroundColor: Colors.white12,
              color: Colors.purpleAccent,
            ),
            const SizedBox(height: 6),
            Text('$xpGlobal / $precisa XP', style: const TextStyle(color: Colors.white54)),
            const SizedBox(height: 24),
            Text(hojeEDiaDeTreino() ? '⚡ MISSÃO DE HOJE' : '😴 HOJE É DESCANSO',
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, letterSpacing: 1)),
            const SizedBox(height: 6),
            Text('Tempo restante: ${tempoRestante()}', style: const TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            ...List.generate(exerciciosGlobal.length, (i) {
              final e = exerciciosGlobal[i];
              final feito = e['feito'] as int;
              final meta = e['meta'] as int;
              final completo = feito >= meta;
              return Card(
                color: const Color(0xFF1A1A2E),
                margin: const EdgeInsets.only(bottom: 12),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                      Text('${completo ? '✅' : '⬜'} ${e['nome']}',
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      Text('$feito / $meta', style: const TextStyle(fontSize: 18, color: Colors.purpleAccent)),
                    ]),
                    const SizedBox(height: 10),
                    LinearProgressIndicator(
                      value: meta == 0 ? 0 : feito / meta,
                      minHeight: 8,
                      backgroundColor: Colors.white12,
                      color: completo ? Colors.greenAccent : Colors.purpleAccent,
                    ),
                    const SizedBox(height: 10),
                    Row(children: [
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.purple),
                        onPressed: completo ? null : () => adicionar(i, 1),
                        child: const Text('+1'),
                      ),
                      const SizedBox(width: 10),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.deepPurple),
                        onPressed: completo ? null : () => adicionar(i, 5),
                        child: const Text('+5'),
                      ),
                      const Spacer(),
                      Text('+${e['xp']} XP', style: const TextStyle(color: Colors.amber)),
                    ]),
                  ]),
                ),
              );
            }),
            const SizedBox(height: 12),
            SizedBox(width: double.infinity, height: 54, child: ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: tudoFeito ? Colors.green : Colors.grey),
              onPressed: tudoFeito ? concluirMissao : null,
              child: const Text('CONCLUIR MISSÃO', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
            )),
          ]),
        ),
      ),
    );
  }
}

class RankingPage extends StatelessWidget {
  const RankingPage({super.key});

  Future<void> seguir(BuildContext context, String uid, String nome) async {
    final eu = FirebaseAuth.instance.currentUser;
    if (eu == null || eu.uid == uid) return;
    await FirebaseFirestore.instance
        .collection('usuarios').doc(eu.uid)
        .collection('seguindo').doc(uid)
        .set({'nome': nome});
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Agora você segue $nome')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final eu = FirebaseAuth.instance.currentUser;
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D1A),
      body: SafeArea(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Padding(
            padding: EdgeInsets.all(20),
            child: Text('🏆 RANKING', style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, letterSpacing: 2)),
          ),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('ranking')
                  .orderBy('xpTotal', descending: true)
                  .limit(50)
                  .snapshots(),
              builder: (context, snap) {
                if (snap.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (!snap.hasData || snap.data!.docs.isEmpty) {
                  return const Center(child: Text('Ninguém no ranking ainda'));
                }
                final docs = snap.data!.docs;
                return ListView.builder(
                  itemCount: docs.length,
                  itemBuilder: (context, i) {
                    final d = docs[i].data() as Map<String, dynamic>;
                    final foto = d['foto'] as String?;
                    final souEu = eu != null && docs[i].id == eu.uid;
                    return Card(
                      color: souEu ? Colors.purple.shade900 : const Color(0xFF1A1A2E),
                      margin: const EdgeInsets.symmetric(horizontal

