# Quiz Crash 🚀🌍

**Quiz Crash** é um jogo educativo feito em Flutter com a engine [Flame](https://flame-engine.org/). Responda perguntas de ciência para salvar a Terra da chuva de meteoros!

## 🎮 Como jogar

- Uma **chuva de meteoros** está caindo em direção à Terra.
- Responda **perguntas de múltipla escolha** sobre Astronomia, Biologia e Física.
- Cada resposta **correta** afasta o meteoro e soma pontos.
- Cada resposta **errada** faz o meteoro tremer e reduz o tempo restante.
- Se o **tempo acabar** ou o **meteoro colidir com a Terra**, o jogo acaba.
- A cada fase, a velocidade dos meteoros aumenta e as perguntas ficam mais difíceis.

## 📋 Pré-requisitos

- **Flutter 3.44+** (SDK Dart ^3.12.1)
- Dispositivo/emulador Android, iOS, Web, macOS, Windows ou Linux

## 🔧 Como executar

### 1. Verifique se o Flutter está instalado

```bash
flutter --version
```

Se não estiver instalado, siga o guia oficial: [flutter.dev/docs/get-started/install](https://flutter.dev/docs/get-started/install)

### 2. Instale as dependências

```bash
cd quiz_crash
flutter pub get
```

### 3. Execute o jogo

**Desktop (macOS / Windows / Linux):**
```bash
flutter run -d macos   # macOS
flutter run -d windows # Windows
flutter run -d linux   # Linux
```

**Web:**
```bash
flutter run -d chrome
```

**Mobile (Android / iOS):**
```bash
flutter run              # roda no dispositivo conectado ou emulador
flutter run -d android   # Android específico
flutter run -d ios       # iOS específico
```

### 4. (Opcional) Build de produção

```bash
flutter build apk                    # Android
flutter build ios                    # iOS (requer Xcode)
flutter build macos                  # macOS
flutter build web                    # Web
flutter build windows                # Windows
flutter build linux                  # Linux
```

## 🧪 Testes

O jogo possui 85 testes automatizados. Para executá-los:

```bash
flutter test
```

## 📁 Estrutura do projeto

```
quiz_crash/
├── assets/
│   ├── audio/          # Efeitos sonoros (correct.mp3, wrong.mp3, etc.)
│   ├── fonts/          # Fontes personalizadas
│   └── images/         # Imagens (não usadas atualmente — tudo é renderizado via Canvas)
├── lib/
│   ├── core/           # App entry, constantes, event bus, game context
│   ├── data/           # Repositório JSON e implementações dos serviços
│   │   ├── repositories/
│   │   └── services/
│   ├── domain/         # Entidades, contratos, enums
│   │   ├── contracts/
│   │   ├── entities/
│   │   └── enums/
│   ├── presentation/   # Game engine, overlays, screens, estados, widgets
│   │   ├── game/
│   │   │   └── components/
│   │   ├── overlays/
│   │   ├── screens/
│   │   ├── states/
│   │   └── widgets/
│   └── testing/        # Mocks para testes
├── test/               # Testes unitários e de integração
└── pubspec.yaml
```

## 🌐 Idioma

Atualmente o jogo possui **30 perguntas em português** (pt) nas categorias:
- 🌌 Astronomia
- 🧬 Biologia
- ⚛️ Física

O banco de perguntas em inglês está vazio (pronto para ser preenchido).

## 🎵 Áudio

O jogo tenta carregar arquivos de áudio (`correct.mp3`, `wrong.mp3`, `explosion.mp3`, etc.) mas **funciona perfeitamente sem eles** — os efeitos sonoros são opcionais. Basta colocar os arquivos `.mp3` na pasta `assets/audio/`.

## 🏗️ Status do projeto (completo)

| Funcionalidade | Status |
|---|---|
| Menu inicial com animação | ✅ |
| Sistema de fases (5 fases) | ✅ |
| Perguntas com 4 alternativas | ✅ |
| Feedback visual (acerto/erro) | ✅ |
| Barra de temporizador com alerta | ✅ |
| Indicador de streak | ✅ |
| Sistema de pontuação com multiplicador | ✅ |
| Tela de pausa | ✅ |
| Tela de Game Over com revisão de erros | ✅ |
| Explosão na colisão do meteoro | ✅ |
| Partículas (acerto/erro) | ✅ |
| Efeito de tremedeira no meteoro | ✅ |
| Pausa automática ao minimizar | ✅ |
| Testes automatizados | ✅ (85 testes) |
| 30 perguntas em português | ✅ |
