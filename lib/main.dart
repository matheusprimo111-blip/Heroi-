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
                () { if (idadeGlobal.compareTo(5) == 1) setState(() => idadeGlobal--); },
                () { if (idadeGlobal.compareTo(99) == -1) setState(() => idadeGlobal++); }),
            pergunta('Qual sua altura?'),
            contador(alturaGlobal, 'cm',
                () { if (alturaGlobal.compareTo(100) == 1) setState(() => alturaGlobal--); },
                () { if (alturaGlobal.compareTo(220) == -1) setState(() => alturaGlobal++); }),
            pergunta('Qual seu peso?'),
            contador(pesoGlobal, 'kg',
                () { if (pesoGlobal.compareTo(30) == 1) setState(() => pesoGlobal--); },
                () { if (pesoGlobal.compareTo(200) == -1) setState(() => pesoGlobal++); }),
            const SizedBox(height: 32),
            SizedBox(width: double.infinity, height: 54, child: ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.purple),
              onPressed: () {
                salvarProgresso();
                widget.aoTerminar();
              },
              child: const Text('CONTINUAR A ANÁLISE', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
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
  String objetivo = 'Força';
  int flexoes = 5;
  int agachamentos = 10;
  int prancha = 20;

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

  int ajustar(int valor, double fator, int minimo, int maximo) {
    return limitar((valor * fator).round(), minimo, maximo);
  }

  void gerarTreino() {
    objetivoGlobal = objetivo;
    final dias = diasTreinoGlobal.length;
    double fator = 1.0;
    if (dias <= 2) fator = fator * 1.3;
    if (dias == 3) fator = fator * 1.15;
    if (dias == 5) fator = fator * 0.9;
    if (dias == 6) fator = fator * 0.8;
    if (dias == 7) fator = fator * 0.7;
    if (idadeGlobal < 14) fator = fator * 0.8;
    if (idadeGlobal > 40) fator = fator * 0.8;
    if (idadeGlobal > 60) fator = fator * 0.8;
    final alturaMetros = alturaGlobal / 100;
    final imc = pesoGlobal / (alturaMetros * alturaMetros);
    final acimaDoPeso = imc > 30;
    if (acimaDoPeso) fator = fator * 0.9;
    double fatorFlexao = fator;
    if (corpoGlobal == 'Feminino') fatorFlexao = fatorFlexao * 0.85;
    if (objetivo == 'Força') {
      exerciciosGlobal[0] = {'nome': 'Flexão', 'meta': ajustar(flexoes * 2, fatorFlexao, 10, 60), 'feito': 0, 'xp': 40, 'unidade': ''};
      exerciciosGlobal[1] = {'nome': 'Agachamento', 'meta': ajustar(agachamentos * 2, fator, 15, 80), 'feito': 0, 'xp': 40, 'unidade': ''};
      exerciciosGlobal[2] = {'nome': 'Prancha', 'meta': ajustar(prancha, fator, 10, 90), 'feito': 0, 'xp': 30, 'unidade': 'seg'};
    } else if (objetivo == 'Emagrecer') {
      exerciciosGlobal[0] = {
        'nome': acimaDoPeso ? 'Marcha no lugar' : 'Polichinelo',
        'meta': ajustar(agachamentos * 4, fator, 30, 150),
        'feito': 0, 'xp': 30, 'unidade': ''
      };
      exerciciosGlobal[1] = {'nome': 'Agachamento', 'meta': ajustar(agachamentos * 3, fator, 20, 120), 'feito': 0, 'xp': 30, 'unidade': ''};
      exerciciosGlobal[2] = {'nome': 'Abdominal', 'meta': ajustar(prancha * 2, fator, 20, 100), 'feito': 0, 'xp': 30, 'unidade': ''};
    } else {
      exerciciosGlobal[0] = {'nome': 'Flexão', 'meta': ajustar(flexoes * 4, fatorFlexao, 20, 120), 'feito': 0, 'xp': 30, 'unidade': ''};
      exerciciosGlobal[1] = {'nome': 'Agachamento', 'meta': ajustar(agachamentos * 4, fator, 30, 160), 'feito': 0, 'xp': 30, 'unidade': ''};
      exerciciosGlobal[2] = {'nome': 'Prancha', 'meta': ajustar(prancha * 2, fator, 20, 180), 'feito': 0, 'xp': 30, 'unidade': 'seg'};
    }
    metasBase = [
      exerciciosGlobal[0]['meta'] as int,
      exerciciosGlobal[1]['meta'] as int,
      exerciciosGlobal[2]['meta'] as int,
    ];
    prazoGlobal = DateTime.now().add(const Duration(hours: 24));
    testeFeito = true;
    salvarProgresso();
    widget.aoTerminar();
  }

  @override
  Widget build(BuildContext context) {
    final objetivos = ['Força', 'Emagrecer', 'Resistência'];
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D1A),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Icon(Icons.bolt, size: 50, color: Colors.purpleAccent),
            const SizedBox(height: 10),
            const Text('TESTE DO JOGADOR', style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, letterSpacing: 2)),
            const SizedBox(height: 6),
            const Text('Responde aí que o Sistema vai analisar sua força e criar sua primeira missão. Você terá 24h para completar.', style: TextStyle(color: Colors.white54)),
            pergunta('Qual seu objetivo?'),
            Wrap(spacing: 10, children: List.generate(objetivos.length, (i) {
              final item = objetivos[i];
              return ChoiceChip(label: Text(item), selected: objetivo == item, selectedColor: Colors.purple, onSelected: (v) => setState(() => objetivo = item));
            })),
            pergunta('Quantas flexões você aguenta de uma vez?'),
            contador(flexoes, '', () { if (flexoes.compareTo(0) == 1) setState(() => flexoes--); }, () => setState(() => flexoes++)),
            pergunta('Quantos agachamentos você aguenta?'),
            contador(agachamentos, '', () { if (agachamentos.compareTo(0) == 1) setState(() => agachamentos--); }, () => setState(() => agachamentos++)),
            pergunta('Quanto tempo aguenta na prancha?'),
            contador(prancha, 'seg', () { if (prancha.compareTo(5) == 1) setState(() => prancha = prancha - 5); }, () => setState(() => prancha = prancha + 5)),
            pergunta('Quais dias da semana você vai treinar?'),
            Wrap(spacing: 8, runSpacing: 8, children: List.generate(7, (i) {
              final dia = i + 1;
              final marcado = diasTreinoGlobal.contains(dia);
              return ChoiceChip(
                label: Text(nomesDias[i]),
                selected: marcado,
                selectedColor: Colors.purple,
                onSelected: (v) => setState(() {
                  if (marcado) {
                    diasTreinoGlobal.remove(dia);
                  } else {
                    diasTreinoGlobal.add(dia);
                    diasTreinoGlobal.sort();
                  }
                }),
              );
            })),
            const SizedBox(height: 8),
            Text(
              diasTreinoGlobal.isEmpty
                  ? 'Marca pelo menos 1 dia pra continuar.'
                  : '${diasTreinoGlobal.length} dia(s) por semana. Nos outros, é descanso sem penalidade.',
              style: TextStyle(color: diasTreinoGlobal.isEmpty ? Colors.redAccent : Colors.white54),
            ),
            const SizedBox(height: 32),
            SizedBox(width: double.infinity, height: 54, child: ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.purple),
              onPressed: diasTreinoGlobal.isEmpty ? null : gerarTreino,
              child: const Text('CRIAR MINHA MISSÃO', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
            )),
          ]),
        ),
      ),
    );
  }
}

class SeguindoPage extends StatefulWidget {
  const SeguindoPage({super.key});
  @override
  State<SeguindoPage> createState() => _SeguindoPageState();
}

class _SeguindoPageState extends State<SeguindoPage> {
  List<Map<String, dynamic>> herois = [];
  List<String> seguindoIds = [];
  bool carregando = true;
  String erro = '';

  @override
  void initState() {
    super.initState();
    carregar();
  }

  Future<void> carregar() async {
    setState(() { carregando = true; erro = ''; });
    try {
      final meuId = FirebaseAuth.instance.currentUser!.uid;
      final meuDoc = await FirebaseFirestore.instance.collection('usuarios').doc(meuId).get();
      final lista = meuDoc.data()?['seguindo'] as List?;
      seguindoIds = lista == null ? [] : List<String>.from(lista);
      final busca = await FirebaseFirestore.instance
          .collection('ranking')
          .orderBy('xpTotal', descending: true)
          .limit(50)
          .get();
      herois = busca.docs
          .where((doc) => doc.id != meuId)
          .map((doc) {
            final dados = doc.data();
            dados['id'] = doc.id;
            return dados;
          })
          .toList();
    } catch (e) {
      erro = 'Deu erro: $e';
    }
    if (mounted) setState(() => carregando = false);
  }

  Future<void> alternarSeguir(String id) async {
    setState(() {
      if (seguindoIds.contains(id)) {
        seguindoIds.remove(id);
      } else {
        seguindoIds.add(id);
      }
    });
    final meuId = FirebaseAuth.instance.currentUser!.uid;
    await FirebaseFirestore.instance
        .collection('usuarios')
        .doc(meuId)
        .set({'seguindo': seguindoIds}, SetOptions(merge: true));
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF0D0D1A),
      child: SafeArea(child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(children: [
            const Expanded(child: Text('SEGUINDO', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, letterSpacing: 2))),
            IconButton(onPressed: carregando ? null : carregar, icon: const Icon(Icons.refresh, color: Colors.purpleAccent)),
          ]),
          const SizedBox(height: 6),
          Text(
            carregando ? 'Buscando heróis...' : 'Você segue ${seguindoIds.length} heróis  •  Toque numa pessoa pra ver o perfil',
            style: const TextStyle(color: Colors.white54),
          ),
          const SizedBox(height: 16),
          if (carregando) const Center(child: CircularProgressIndicator(color: Colors.purpleAccent)),
          if (erro.isNotEmpty) Text(erro, style: const TextStyle(color: Colors.redAccent)),
          if (!carregando && herois.isEmpty)
            const Text('Ainda não tem outro jogador no app. Chama um amigo pra criar conta!', style: TextStyle(color: Colors.white54)),
          ...List.generate(herois.length, (i) {
            final h = herois[i];
            final seguindo = seguindoIds.contains(h['id']);
            final simbolo = h['corpo'] == 'Feminino' ? '♀' : '♂';
            return Card(
              color: const Color(0xFF1A1A2E),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: seguindo ? Colors.purpleAccent : Colors.white12)),
              child: ListTile(
                onTap: () async {
                  await Navigator.push(context, MaterialPageRoute(builder: (context) => JogadorPage(jogador: h)));
                  carregar();
                },
                leading: CircleAvatar(
                  radius: 26,
                  backgroundColor: Colors.purple,
                  backgroundImage: h['foto'] != null
                      ? MemoryImage(base64Decode(h['foto']))
                      : const AssetImage('Assets/IMG-20261225-WA0132.webp') as ImageProvider,
                ),
                title: Text('${h['nome']} $simbolo', style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text('Nível ${h['nivel']}  •  Rank ${h['rank']}  •  ${h['xpTotal']} XP'),
                trailing: ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: seguindo ? Colors.white24 : Colors.purple),
                  onPressed: () => alternarSeguir(h['id'] as String),
                  child: Text(seguindo ? 'Seguindo' : 'Seguir'),
                ),
              ),
            );
          }),
        ],
      )),
    );
  }
}

class JogadorPage extends StatefulWidget {
  final Map<String, dynamic> jogador;
  const JogadorPage({super.key, required this.jogador});
  @override
  State<JogadorPage> createState() => _JogadorPageState();
}

class _JogadorPageState extends State<JogadorPage> {
  List<String> seguindoIds = [];
  bool carregando = true;

  bool get souEu => widget.jogador['id'] == FirebaseAuth.instance.currentUser?.uid;
  bool get seguindo => seguindoIds.contains(widget.jogador['id']);

  @override
  void initState() {
    super.initState();
    carregarSeguindo();
  }

  Future<void> carregarSeguindo() async {
    final meuId = FirebaseAuth.instance.currentUser!.uid;
    final meuDoc = await FirebaseFirestore.instance.collection('usuarios').doc(meuId).get();
    final lista = meuDoc.data()?['seguindo'] as List?;
    seguindoIds = lista == null ? [] : List<String>.from(lista);
    if (mounted) setState(() => carregando = false);
  }

  Future<void> alternarSeguir() async {
    final id = widget.jogador['id'] as String;
    setState(() {
      if (seguindoIds.contains(id)) {
        seguindoIds.remove(id);
      } else {
        seguindoIds.add(id);
      }
    });
    final meuId = FirebaseAuth.instance.currentUser!.uid;
    await FirebaseFirestore.instance
        .collection('usuarios')
        .doc(meuId)
        .set({'seguindo': seguindoIds}, SetOptions(merge: true));
  }

  Widget atributo(String nome, int valor, IconData icone) {
    return Card(
      color: const Color(0xFF1A1A2E),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: const BorderSide(color: Colors.white12)),
      child: ListTile(
        leading: Icon(icone, color: Colors.purpleAccent),
        title: Text(nome),
        subtitle: LinearProgressIndicator(value: limitar(valor, 0, 100) / 100, minHeight: 8, color: Colors.purpleAccent, backgroundColor: Colors.white24),
        trailing: Text('$valor', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.purpleAccent)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final jogador = widget.jogador;
    final simbolo = jogador['corpo'] == 'Feminino' ? '♀' : '♂';
    final nivel = jogador['nivel'] ?? 1;
    final xpTotal = jogador['xpTotal'] ?? 0;
    final maiorSequencia = jogador['maiorSequencia'] ?? 0;
    final diasCompletos = jogador['diasCompletos'] ?? 0;
    final forca = jogador['forca'] ?? 10;
    final resistencia = jogador['resistencia'] ?? 10;

    final conquistas = <String>[];
    conquistas.add('⚡ Despertar');
    if (diasCompletos >= 1) conquistas.add('💪 Primeira Missão');
    if (maiorSequencia >= 3) conquistas.add('🔥 Em Chamas');
    if (maiorSequencia >= 7) conquistas.add('🌋 Imparável');
    if (nivel >= 5) conquistas.add('⭐ Nível 5');
    if (nivel >= 10) conquistas.add('🌟 Nível 10');
    if (nivel >= 20) conquistas.add('🏆 Rank C');
    if (nivel >= 35) conquistas.add('👑 Rank B');
    if (nivel >= 55) conquistas.add('💎 Rank A');
    if (nivel >= 80) conquistas.add('🐉 Rank S');
    if (xpTotal >= 100) conquistas.add('🎯 100 XP');
    if (xpTotal >= 1000) conquistas.add('🚀 1.000 XP');
    if (forca >= 25) conquistas.add('🦾 Força 25');
    if (resistencia >= 25) conquistas.add('❤️ Resistência 25');

    return Scaffold(
      backgroundColor: const Color(0xFF0D0D1A),
      appBar: AppBar(backgroundColor: const Color(0xFF0D0D1A), title: const Text('PERFIL DO JOGADOR')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(child: Column(children: [
            CircleAvatar(
              radius: 55,
              backgroundColor: Colors.purple,
              backgroundImage: jogador['foto'] != null
                  ? MemoryImage(base64Decode(jogador['foto']))
                  : const AssetImage('Assets/IMG-20261225-WA0132.webp') as ImageProvider,
            ),
            const SizedBox(height: 14),
            Text('${jogador['nome']} $simbolo${souEu ? ' (você)' : ''}', style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
            Text('Rank ${jogador['rank']}  •  Nível $nivel  •  ${jogador['objetivo'] ?? ''}', style: const TextStyle(color: Colors.purpleAccent)),
            const SizedBox(height: 6),
            Text('${jogador['corpo'] ?? ''}  •  $xpTotal XP no total', style: const TextStyle(color: Colors.white54)),
            const SizedBox(height: 8),
            Text('🔥 ${jogador['sequenciaDias'] ?? 0} dias seguidos  •  Recorde: $maiorSequencia', style: const TextStyle(color: Colors.orangeAccent)),
            if (!souEu) ...[
              const SizedBox(height: 16),
              SizedBox(width: 220, height: 48, child: ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: seguindo ? Colors.white24 : Colors.purple),
                onPressed: carregando ? null : alternarSeguir,
                child: Text(
                  carregando ? 'AGUARDA...' : (seguindo ? '✓ SEGUINDO' : '+ ADICIONAR AMIGO'),
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              )),
            ],
          ])),
          const SizedBox(height: 24),
          const Text('ATRIBUTOS', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 2, color: Colors.white70)),
          const SizedBox(height: 12),
          atributo('Força', forca, Icons.fitness_center),
          atributo('Resistência', resistencia, Icons.favorite),
          atributo('Agilidade', jogador['agilidade'] ?? 10, Icons.speed),
          atributo('Disciplina', jogador['disciplina'] ?? 10, Icons.local_fire_department),
          const SizedBox(height: 24),
          Text('CONQUISTAS  ${conquistas.length}/14', style: const TextStyle(fontWeight: FontWeight.bold, letterSpacing: 2, color: Colors.white70)),
          const SizedBox(height: 12),
          Wrap(spacing: 8, runSpacing: 8, children: conquistas.map((c) {
            return Chip(
              label: Text(c),
              backgroundColor: Colors.purple.withOpacity(0.3),
              side: const BorderSide(color: Colors.amber),
            );
          }).toList()),
        ],
      ),
    );
  }
}

class PerfilPage extends StatefulWidget {
  const PerfilPage({super.key});
  @override
  State<PerfilPage> createState() => _PerfilPageState();
}

class _PerfilPageState extends State<PerfilPage> {
  Future<void> escolherFoto() async {
    final imagem = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 300,
      maxHeight: 300,
      imageQuality: 70,
    );
    if (imagem != null) {
      final bytes = await imagem.readAsBytes();
      setState(() => fotoGlobal = bytes);
      salvarProgresso();
    }
  }

  void trocarNome() {
    final controle = TextEditingController(text: nomeGlobal);
    showDialog(context: context, builder: (context) {
      return AlertDialog(
        backgroundColor: const Color(0xFF1A1A2E),
        title: const Text('Seu nome de herói'),
        content: TextField(controller: controle, autofocus: true, decoration: const InputDecoration(hintText: 'Ex: ShadowMatheus')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.purple),
            onPressed: () {
              if (controle.text.trim().isNotEmpty) {
                setState(() => nomeGlobal = controle.text.trim());
                salvarProgresso();
              }
              Navigator.pop(context);
            },
            child: const Text('Salvar'),
          ),
        ],
      );
    });
  }

  Widget atributo(String nome, int valor, IconData icone) {
    return Card(
      color: const Color(0xFF1A1A2E),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: const BorderSide(color: Colors.white12)),
      child: ListTile(
        leading: Icon(icone, color: Colors.purpleAccent),
        title: Text(nome),
        subtitle: LinearProgressIndicator(value: limitar(valor, 0, 100) / 100, minHeight: 8, color: Colors.purpleAccent, backgroundColor: Colors.white24),
        trailing: Text('$valor', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.purpleAccent)),
      ),
    );
  }

  Widget conquista(String emoji, String nome, String descricao, bool desbloqueada) {
    return Card(
      color: desbloqueada ? Colors.purple.withOpacity(0.3) : const Color(0xFF1A1A2E),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: desbloqueada ? Colors.amber : Colors.white12),
      ),
      child: ListTile(
        leading: Text(desbloqueada ? emoji : '🔒', style: const TextStyle(fontSize: 26)),
        title: Text(nome, style: TextStyle(fontWeight: FontWeight.bold, color: desbloqueada ? Colors.white : Colors.white54)),
        subtitle: Text(descricao),
        trailing: desbloqueada ? const Icon(Icons.check_circle, color: Colors.amber) : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final conquistas = [
      conquista('⚡', 'Despertar', 'Entrar no Sistema', true),
      conquista('💪', 'Primeira Missão', 'Completar 1 dia de missão', diasCompletos >= 1),
      conquista('🔥', 'Em Chamas', '3 dias seguidos de missão', maiorSequencia >= 3),
      conquista('🌋', 'Imparável', '7 dias seguidos de missão', maiorSequencia >= 7),
      conquista('⭐', 'Nível 5', 'Chegar ao nível 5', nivelGlobal >= 5),
      conquista('🌟', 'Nível 10', 'Chegar ao nível 10 e virar Rank D', nivelGlobal >= 10),
      conquista('🏆', 'Rank C', 'Chegar ao nível 20', nivelGlobal >= 20),
      conquista('👑', 'Rank B', 'Chegar ao nível 35', nivelGlobal >= 35),
      conquista('💎', 'Rank A', 'Chegar ao nível 55', nivelGlobal >= 55),
      conquista('🐉', 'Rank S', 'Chegar ao nível 80', nivelGlobal >= 80),
      conquista('🎯', '100 XP', 'Juntar 100 XP no total', xpTotalGlobal >= 100),
      conquista('🚀', '1.000 XP', 'Juntar 1.000 XP no total', xpTotalGlobal >= 1000),
      conquista('🦾', 'Força 25', 'Chegar a 25 de Força', forcaGlobal >= 25),
      conquista('❤️', 'Resistência 25', 'Chegar a 25 de Resistência', resistenciaGlobal >= 25),
    ];
    final totalDesbloqueadas = [
      true, diasCompletos >= 1, maiorSequencia >= 3, maiorSequencia >= 7,
      nivelGlobal >= 5, nivelGlobal >= 10, nivelGlobal >= 20, nivelGlobal >= 35,
      nivelGlobal >= 55, nivelGlobal >= 80, xpTotalGlobal >= 100, xpTotalGlobal >= 1000,
      forcaGlobal >= 25, resistenciaGlobal >= 25,
    ].where((c) => c).length;

    return Container(
      color: const Color(0xFF0D0D1A),
      child: SafeArea(child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('PERFIL', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, letterSpacing: 2)),
          const SizedBox(height: 20),
          Center(child: Column(children: [
            GestureDetector(
              onTap: escolherFoto,
              child: Stack(children: [
                Container(
                  width: 110, height: 110,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.purpleAccent, width: 3),
                    image: DecorationImage(
                      image: fotoGlobal != null ? MemoryImage(fotoGlobal!) : const AssetImage('Assets/IMG-20261225-WA0132.webp') as ImageProvider,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                Positioned(right: 0, bottom: 0, child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: const BoxDecoration(color: Colors.purple, shape: BoxShape.circle),
                  child: const Icon(Icons.camera_alt, size: 18, color: Colors.white),
                )),
              ]),
            ),
            const SizedBox(height: 8),
            const Text('Toque na foto para trocar', style: TextStyle(color: Colors.white54, fontSize: 12)),
            const SizedBox(height: 12),
            GestureDetector(
              onTap: trocarNome,
              child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                Text(nomeGlobal, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                const SizedBox(width: 8),
                const Icon(Icons.edit, size: 18, color: Colors.purpleAccent),
              ]),
            ),
            Text('Rank ${rankAtual()}  •  Nível $nivelGlobal  •  $objetivoGlobal', style: const TextStyle(color: Colors.purpleAccent)),
            const SizedBox(height: 6),
            Text('$corpoGlobal  •  $idadeGlobal anos  •  $alturaGlobal cm  •  $pesoGlobal kg', style: const TextStyle(color: Colors.white54)),
            const SizedBox(height: 8),
            Text('🔥 $sequenciaDias dias seguidos  •  Recorde: $maiorSequencia', style: const TextStyle(color: Colors.orangeAccent)),
          ])),
          const SizedBox(height: 24),
          const Text('DIAS DE TREINO', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 2, color: Colors.white70)),
          const SizedBox(height: 12),
          Wrap(spacing: 8, runSpacing: 8, children: List.generate(7, (i) {
            final dia = i + 1;
            final marcado = diasTreinoGlobal.contains(dia);
            return ChoiceChip(
              label: Text(nomesDias[i]),
              selected: marcado,
              selectedColor: Colors.purple,
              onSelected: (v) {
                setState(() {
                  if (marcado) {
                    if (diasTreinoGlobal.length.compareTo(1) == 1) diasTreinoGlobal.remove(dia);
                  } else {
                    diasTreinoGlobal.add(dia);
                    diasTreinoGlobal.sort();
                  }
                });
                salvarProgresso();
              },
            );
          })),
          const SizedBox(height: 24),
          const Text('ATRIBUTOS', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 2, color: Colors.white70)),
          const SizedBox(height: 12),
          atributo('Força', forcaGlobal, Icons.fitness_center),
          atributo('Resistência', resistenciaGlobal, Icons.favorite),
          atributo('Agilidade', agilidadeGlobal, Icons.speed),
          atributo('Disciplina', disciplinaGlobal, Icons.local_fire_department),
          const SizedBox(height: 24),
          Text('CONQUISTAS  $totalDesbloqueadas/${conquistas.length}', style: const TextStyle(fontWeight: FontWeight.bold, letterSpacing: 2, color: Colors.white70)),
          const SizedBox(height: 12),
          ...conquistas,
          const SizedBox(height: 24),
          SizedBox(width: double.infinity, height: 50, child: OutlinedButton(
            style: OutlinedButton.styleFrom(foregroundColor: Colors.redAccent, side: const BorderSide(color: Colors.redAccent)),
            onPressed: () async {
              await salvarNaNuvem();
              await FirebaseAuth.instance.signOut();
              if (mounted) {
                Navigator.pushAndRemoveUntil(context,
                    MaterialPageRoute(builder: (context) => const HomePage()), (rota) => false);
              }
            },
            child: const Text('SAIR DA CONTA'),
          )),
        ],
      )),
    );
  }
}

class RankingPage extends StatefulWidget {
  const RankingPage({super.key});
  @override
  State<RankingPage> createState() => _RankingPageState();
}

class _RankingPageState extends State<RankingPage> {
  List<Map<String, dynamic>> jogadores = [];
  bool carregando = true;
  String erro = '';

  @override
  void initState() {
    super.initState();
    carregarRanking();
  }

  Future<void> carregarRanking() async {
    setState(() { carregando = true; erro = ''; });
    try {
      await salvarNaNuvem();
      final busca = await FirebaseFirestore.instance
          .collection('ranking')
          .orderBy('xpTotal', descending: true)
          .limit(50)
          .get();
      final meuId = FirebaseAuth.instance.currentUser?.uid;
      jogadores = busca.docs.map((doc) {
        final dados = doc.data();
        dados['id'] = doc.id;
        dados['eu'] = doc.id == meuId;
        return dados;
      }).toList();
    } catch (e) {
      erro = 'Deu erro: $e';
    }
    if (mounted) setState(() => carregando = false);
  }

  @override
  Widget build(BuildContext context) {
    final minhaPosicao = jogadores.indexWhere((j) => j['eu'] == true) + 1;
    return Container(
      color: const Color(0xFF0D0D1A),
      child: SafeArea(child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(children: [
            const Expanded(child: Text('RANKING', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, letterSpacing: 2))),
            IconButton(onPressed: carregando ? null : carregarRanking, icon: const Icon(Icons.refresh, color: Colors.purpleAccent)),
          ]),
          const SizedBox(height: 6),
          Text(
            carregando
                ? 'Buscando jogadores...'
                : 'Top ${jogadores.length} jogadores reais  •  Você está em ${minhaPosicao}º  •  Toque pra ver o perfil',
            style: const TextStyle(color: Colors.white54),
          ),
          const SizedBox(height: 16),
          if (carregando) const Center(child: CircularProgressIndicator(color: Colors.purpleAccent)),
          if (erro.isNotEmpty) Text(erro, style: const TextStyle(color: Colors.redAccent)),
          ...List.generate(jogadores.length, (i) {
            final j = jogadores[i];
            final eu = j['eu'] == true;
            final simbolo = j['corpo'] == 'Feminino' ? '♀' : '♂';
            final medalha = i == 0 ? '🥇' : i == 1 ? '🥈' : i == 2 ? '🥉' : '${i + 1}º';
            return Card(
              color: eu ? Colors.purple.withOpacity(0.35) : const Color(0xFF1A1A2E),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: eu ? Colors.purpleAccent : Colors.white12)),
              child: ListTile(
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => JogadorPage(jogador: j))),
                leading: CircleAvatar(
                  radius: 26,
                  backgroundColor: Colors.purple,
                  backgroundImage: j['foto'] != null
                      ? MemoryImage(base64Decode(j['foto']))
                      : const AssetImage('Assets/IMG-20261225-WA0132.webp') as ImageProvider,
                ),
                title: Text('$medalha ${j['nome']} $simbolo${eu ? ' (você)' : ''}', style: TextStyle(fontWeight: eu ? FontWeight.bold : FontWeight.normal)),
                subtitle: Text('Nível ${j['nivel']}  •  Rank ${j['rank']}  •  ${j['corpo'] ?? ''}'),
                trailing: Text('${j['xpTotal']} XP', style: const TextStyle(color: Colors.purpleAccent, fontWeight: FontWeight.bold)),
              ),
            );
          }),
        ],
      )),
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
    relogio = Timer.periodic(const Duration(seconds: 1), (_) {
      verificarPrazo();
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    relogio?.cancel();
    super.dispose();
  }

  String tempoRestante() {
    final falta = prazoGlobal.difference(DateTime.now());
    if (falta.isNegative) return '00:00:00';
    final h = falta.inHours.toString().padLeft(2, '0');
    final m = (falta.inMinutes % 60).toString().padLeft(2, '0');
    final s = (falta.inSeconds % 60).toString().padLeft(2, '0');
    return '$h:$m:$s';
  }

  void verificarPrazo() {
    bool mudou = false;
    while (DateTime.now().isAfter(prazoGlobal)) {
      mudou = true;
      final diaQueAcabou = prazoGlobal.subtract(const Duration(seconds: 1)).weekday;
      if (!diasTreinoGlobal.contains(diaQueAcabou)) {
        prazoGlobal = prazoGlobal.add(const Duration(hours: 24));
        continue;
      }
      final fezTudo = exerciciosGlobal.every((e) => e['feito'] == e['meta']);
      if (fezTudo) {
        diasAtraso = 0;
        diasCompletos++;
        sequenciaDias++;
        if (sequenciaDias.compareTo(maiorSequencia) == 1) {
          maiorSequencia = sequenciaDias;
        }
        for (int i = 0; i < exerciciosGlobal.length; i++) {
          int aumento = (metasBase[i] * 0.07).ceil();
          if (aumento.compareTo(1) == -1) aumento = 1;
          metasBase[i] = metasBase[i] + aumento;
          exerciciosGlobal[i]['meta'] = metasBase[i];
          exerciciosGlobal[i]['feito'] = 0;
        }
      } else {
        diasAtraso++;
        sequenciaDias = 0;
        for (int i = 0; i < exerciciosGlobal.length; i++) {
          int feito = exerciciosGlobal[i]['feito'] as int;
          int meta = exerciciosGlobal[i]['meta'] as int;
          int faltou = meta - feito;
          if (faltou.compareTo(0) == 1) {
            exerciciosGlobal[i]['meta'] = faltou * 2;
          } else {
            exerciciosGlobal[i]['meta'] = metasBase[i];
          }
          exerciciosGlobal[i]['feito'] = 0;
        }
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          showDialog(context: context, builder: (context) {
            return AlertDialog(
              backgroundColor: const Color(0xFF1A1A2E),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: const BorderSide(color: Colors.redAccent, width: 2)),
              content: Column(mainAxisSize: MainAxisSize.min, children: [
                const Icon(Icons.warning, size: 70, color: Colors.redAccent),
                const SizedBox(height: 12),
                const Text('PENALIDADE!', style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold, letterSpacing: 2, color: Colors.redAccent)),
                const SizedBox(height: 8),
                Text('Jogador, você não completou a missão.\nO que faltou foi dobrado.\nDias de atraso: $diasAtraso', textAlign: TextAlign.center),
              ]),
              actions: [
                Center(child: ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.purple),
                  onPressed: () => Navigator.pop(context),
                  child: const Text('ENTENDI'),
                )),
              ],
            );
          });
        });
      }
      prazoGlobal = prazoGlobal.add(const Duration(hours: 24));
    }
    if (mudou) salvarProgresso();
  }

  void mostrarLevelUp() {
    showDialog(context: context, builder: (context) {
      return AlertDialog(
        backgroundColor: const Color(0xFF1A1A2E),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: const BorderSide(color: Colors.purpleAccent, width: 2)),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.bolt, size: 70, color: Colors.amber),
          const SizedBox(height: 12),
          const Text('LEVEL UP!', style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, letterSpacing: 2, color: Colors.purpleAccent)),
          const SizedBox(height: 8),
          Text('Você chegou ao nível $nivelGlobal', style: const TextStyle(fontSize: 18)),
          const SizedBox(height: 6),
          Text('Rank ${rankAtual()}', style: const TextStyle(color: Colors.white54)),
        ]),
        actions: [
          Center(child: ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.purple),
            onPressed: () => Navigator.pop(context),
            child: const Text('CONTINUAR'),
          )),
        ],
      );
    });
  }

  void treinar(int i) {
    if (!hojeEDiaDeTreino()) return;
    bool subiu = false;
    setState(() {
      int feito = exerciciosGlobal[i]['feito'] as int;
      int meta = exerciciosGlobal[i]['meta'] as int;
      if (feito != meta) {
        int novo = feito + 10;
        if (novo.compareTo(meta) == 1) novo = meta;
        exerciciosGlobal[i]['feito'] = novo;
        if (novo == meta) {
          xpGlobal = xpGlobal + (exerciciosGlobal[i]['xp'] as int);
          xpTotalGlobal = xpTotalGlobal + (exerciciosGlobal[i]['xp'] as int);
          if (i == 0) forcaGlobal++;
          if (i == 1) {
            resistenciaGlobal++;
            agilidadeGlobal++;
          }
          if (i == 2) disciplinaGlobal++;
          if (xpGlobal.compareTo(99) == 1) {
            xpGlobal = xpGlobal - 100;
            nivelGlobal++;
            subiu = true;
          }
        }
      }
    });
    salvarProgresso();
    if (subiu) mostrarLevelUp();
  }

  @override
  Widget build(BuildContext context) {
    final descanso = !hojeEDiaDeTreino();
    final diasTexto = diasTreinoGlobal.map((d) => nomesDias[d - 1]).join(', ');
    return Stack(children: [
      Positioned.fill(child: Image.asset('Assets/IMG-20261225-WA0132.webp', fit: BoxFit.cover)),
      Positioned.fill(child: Container(color: Colors.black.withOpacity(0.55))),
      SafeArea(child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('MISSÃO DIÁRIA', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, letterSpacing: 2)),
          const SizedBox(height: 4),
          Text('Treino de $objetivoGlobal  •  $diasTexto  •  🔥 $sequenciaDias dias', style: const TextStyle(color: Colors.white70)),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.6),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: descanso ? Colors.greenAccent : (diasAtraso.compareTo(0) == 1 ? Colors.redAccent : Colors.purpleAccent)),
            ),
            child: Text(
              descanso
                  ? '🌙 Hoje é dia de descanso. Sem penalidade, Jogador.'
                  : (diasAtraso.compareTo(0) == 1
                      ? '⏰ ${tempoRestante()}  •  PENALIDADE x${diasAtraso + 1}'
                      : '⏰ Tempo restante: ${tempoRestante()}'),
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: descanso ? Colors.greenAccent : (diasAtraso.compareTo(0) == 1 ? Colors.redAccent : Colors.white),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: Colors.black.withOpacity(0.6), borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.purpleAccent)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('$nomeGlobal  •  RANK ${rankAtual()}', style: const TextStyle(color: Colors.purpleAccent, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text('Nível $nivelGlobal', style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              LinearProgressIndicator(value: xpGlobal / 100, minHeight: 12, color: Colors.purpleAccent, backgroundColor: Colors.white24),
              const SizedBox(height: 6),
              Text('XP: $xpGlobal / 100'),
            ]),
          ),
          const SizedBox(height: 20),
          Text(descanso ? 'Sua próxima missão:' : 'Complete a missão de hoje:', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          ...List.generate(exerciciosGlobal.length, (i) {
            final e = exerciciosGlobal[i];
            final pronto = e['feito'] == e['meta'];
            return Card(
              color: Colors.black.withOpacity(0.65),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: pronto ? Colors.greenAccent : Colors.purpleAccent.withOpacity(0.6))),
              child: ListTile(
                leading: Icon(pronto ? Icons.check_circle : Icons.fitness_center, color: pronto ? Colors.greenAccent : Colors.purpleAccent),
                title: Text('${e['nome']}'),
                subtitle: Text("${e['feito']} / ${e['meta']} ${e['unidade']}  •  +${e['xp']} XP"),
                trailing: ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.purple),
                  onPressed: (pronto || descanso) ? null : () => treinar(i),
                  child: Text(e['unidade'] == 'seg' ? '+10 seg' : '+10'),
                ),
              ),
            );
          }),
        ],
      )),
    ]);
  }
}
