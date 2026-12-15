// b-terminal — terminal bash con motor de Konsole (KParts) y barra de símbolos.
// SPDX-License-Identifier: GPL-3.0-or-later
#include <QApplication>
#include <QWidget>
#include <QVBoxLayout>
#include <QHBoxLayout>
#include <QLabel>
#include <QPushButton>
#include <QTabWidget>
#include <QTabBar>
#include <QShortcut>
#include <QKeyEvent>
#include <QDir>
#include <QFileInfo>
#include <QPointer>
#include <QTimer>
#include <QIcon>
#include <QMessageBox>
#include <QStyle>
#include <QFile>
#include <QJsonDocument>
#include <QJsonObject>
#include <QJsonArray>
#include <QStandardPaths>
#include <QPluginLoader>
#include <algorithm>
#include <functional>
#include <vector>
#include <cstdio>
#include <KPluginFactory>
#include <KPluginMetaData>
#include <KParts/ReadOnlyPart>
#include <kde_terminal_interface.h>

static const char *PROFILE = "b-terminal";

struct Sym { QString label, insert, hint; };
struct Group { QString name; std::vector<Sym> syms; };

// Símbolos por defecto (sin pistas de teclado) si no hay archivo de distribución.
static const char *DEFAULT_LAYOUT = "{\"split\":3,\"groups\":[{\"name\":\"AGRUPAR\",\"symbols\":[\"(\",\")\",\"[\",\"]\",\"{\",\"}\",\"<\",\">\"]},{\"name\":\"SHELL\",\"symbols\":[\"|\",\"&\",\";\",\"!\",\"$\",\"#\",\"*\",\"?\",{\"label\":\"&&\",\"insert\":\" && \"},{\"label\":\"||\",\"insert\":\" || \"},{\"label\":\"2>&1\",\"insert\":\" 2>&1\"}]},{\"name\":\"RUTAS\",\"symbols\":[\"~\",\"/\",\"\\\\\",\".\",{\"label\":\"..\",\"insert\":\"../\"},\"_\",\"-\",\":\"]},{\"name\":\"TEXTO\",\"symbols\":[\"'\",\"\\\"\",\"`\",\"^\",\"@\",\"%\",\"=\",\"+\"]},{\"name\":\"ESPAÑOL\",\"symbols\":[\"ñ\",\"á\",\"é\",\"í\",\"ó\",\"ú\",\"ü\",\"¿\",\"¡\",\"°\",\"€\"]}]}";

// Carga ~/.config/b-terminal/symbols.json (o $B_TERMINAL_SYMBOLS).
static std::vector<Group> loadGroups(int &split) {
  QByteArray data;
  QString path = qEnvironmentVariable("B_TERMINAL_SYMBOLS");
  if (path.isEmpty())
    path = QStandardPaths::writableLocation(QStandardPaths::GenericConfigLocation) + "/b-terminal/symbols.json";
  QFile f(path);
  if (f.open(QIODevice::ReadOnly)) data = f.readAll();
  QJsonParseError err{};
  QJsonDocument doc = QJsonDocument::fromJson(data, &err);
  if (data.isEmpty() || err.error != QJsonParseError::NoError || !doc.isObject()) {
    if (!data.isEmpty()) qWarning("symbols.json inválido (%s): usando los símbolos por defecto", qPrintable(err.errorString()));
    doc = QJsonDocument::fromJson(DEFAULT_LAYOUT);
  }
  std::vector<Group> groups;
  const QJsonObject root = doc.object();
  for (const auto &gv : root.value("groups").toArray()) {
    const QJsonObject go = gv.toObject();
    Group g{go.value("name").toString(), {}};
    for (const auto &sv : go.value("symbols").toArray()) {
      if (sv.isString()) { g.syms.push_back({sv.toString(), sv.toString(), QString()}); continue; }
      const QJsonObject so = sv.toObject();
      const QString label = so.value("label").toString();
      g.syms.push_back({label, so.value("insert").toString(label), so.value("hint").toString()});
    }
    if (!g.syms.empty()) groups.push_back(g);
  }
  split = root.value("split").toInt(int((groups.size() + 1) / 2));
  return groups;
}

static const char *STYLE = R"(
QWidget#symbar { border-bottom: 1px solid palette(mid); }
QWidget#group[sep="true"] { border-right: 1px solid palette(mid); }
QLabel#glabel { font-size: 8pt; font-weight: bold; padding: 0 4px 0 2px; }
QPushButton#sym { font-family: monospace; font-size: 11pt; font-weight: bold; min-height: 24px; padding: 0 5px; }
QPushButton#newtab { font-weight: bold; font-size: 13pt; padding: 0 10px; }
)";

// Carga el motor de Konsole. KDE 6 lo instala en kf6/parts/; KDE 5 (p. ej. Ubuntu 24.04) en la raíz de plugins.
static KPluginFactory::Result<KParts::ReadOnlyPart> loadKonsolePart(QObject *parent) {
#if QT_VERSION_MAJOR >= 6
  QPluginLoader loader(QStringLiteral("kf6/parts/konsolepart"));
#else
  QPluginLoader loader(QStringLiteral("konsolepart"));
  if (loader.fileName().isEmpty()) loader.setFileName(QStringLiteral("kf5/parts/konsolepart"));
#endif
  return KPluginFactory::instantiatePlugin<KParts::ReadOnlyPart>(KPluginMetaData(loader), parent, {});
}

class Window;

// Barra de símbolos: una fila si cabe, si no dos; los botones se estiran a todo el ancho.
class SymBar : public QWidget {
public:
  std::function<void(const QString &)> onInsert;
  explicit SymBar(QWidget *parent) : QWidget(parent) {
    setObjectName("symbar"); setAttribute(Qt::WA_StyledBackground);
    auto *v = new QVBoxLayout(this); v->setContentsMargins(6, 4, 6, 4); v->setSpacing(3);
    for (int i = 0; i < 2; ++i) {
      rows[i] = new QWidget(this); rowLay[i] = new QHBoxLayout(rows[i]);
      rowLay[i]->setContentsMargins(0, 0, 0, 0); rowLay[i]->setSpacing(8); v->addWidget(rows[i]);
    }
    groupsData = loadGroups(split);
    for (const auto &g : groupsData) {
      auto *gw = new QWidget(this); gw->setObjectName("group"); gw->setAttribute(Qt::WA_StyledBackground);
      auto *h = new QHBoxLayout(gw); h->setContentsMargins(0, 0, 8, 0); h->setSpacing(2);
      auto *lab = new QLabel(g.name, gw); lab->setObjectName("glabel");
      lab->setFixedWidth(lab->fontMetrics().horizontalAdvance(lab->text()) + 14); h->addWidget(lab);
      for (const auto &s : g.syms) {
        auto *b = new QPushButton(QString(s.label).replace("&", "&&"), gw); b->setObjectName("sym");
        b->setFocusPolicy(Qt::NoFocus); b->setCursor(Qt::PointingHandCursor);
        b->setSizePolicy(QSizePolicy::Expanding, QSizePolicy::Fixed); b->setMinimumWidth(24);
        b->setToolTip(s.hint.isEmpty() ? QStringLiteral("<b>%1</b>").arg(s.label.toHtmlEscaped())
                                       : QStringLiteral("<b>%1</b><br>%2").arg(s.label.toHtmlEscaped(), s.hint.toHtmlEscaped()));
        const QString ins = s.insert;
        QObject::connect(b, &QPushButton::clicked, this, [this, ins] { if (onInsert) onInsert(ins); });
        h->addWidget(b);
      }
      groups.push_back(gw);
    }
    reflow(true);
  }
protected:
  void resizeEvent(QResizeEvent *e) override {
    QWidget::resizeEvent(e);
    int total = 12;
    for (auto *g : groups) total += g->sizeHint().width() + 8;
    reflow(total > width());
  }
private:
  QWidget *rows[2]; QHBoxLayout *rowLay[2]; std::vector<QWidget *> groups; int mode = -1;
  std::vector<Group> groupsData; int split = 3;
  void reflow(bool twoRows) {
    if (mode == int(twoRows)) return;
    mode = twoRows;
    size_t cut = twoRows ? size_t(std::clamp(split, 1, int(groups.size()))) : groups.size();
    for (size_t i = 0; i < groups.size(); ++i) {
      auto *g = groups[i];
      int r = i < cut ? 0 : 1;
      rowLay[r]->addWidget(g, int(groupsData[i].syms.size()) * 10 + 8);
      bool last = (i + 1 == cut) || (i + 1 == groups.size());
      g->setProperty("sep", !last); g->style()->unpolish(g); g->style()->polish(g);
    }
    rows[1]->setVisible(twoRows && cut < groups.size());
  }
};

class Window : public QWidget {
  Q_OBJECT
public:
  QString firstDir, firstCommand;
  Window() {
    setObjectName("root");
    setWindowTitle("b-terminal"); setWindowIcon(QIcon::fromTheme("utilities-terminal"));
    resize(1180, 720);
    auto *v = new QVBoxLayout(this); v->setContentsMargins(0, 0, 0, 0); v->setSpacing(0);
    bar = new SymBar(this); v->addWidget(bar);
    bar->onInsert = [this](const QString &t) {
      if (auto *ti = currentTerm()) ti->sendInput(t);
      if (auto *p = currentPart()) p->widget()->setFocus();
    };
    tabs = new QTabWidget(this); tabs->setDocumentMode(true); tabs->setTabsClosable(true);
    tabs->setMovable(true); tabs->setTabBarAutoHide(true);
    auto *plus = new QPushButton("+", tabs); plus->setObjectName("newtab"); plus->setFocusPolicy(Qt::NoFocus);
    plus->setToolTip("Nueva pestaña  (Ctrl+Shift+T)");
    tabs->setCornerWidget(plus, Qt::TopRightCorner);
    connect(plus, &QPushButton::clicked, this, [this] { newTab(); });
    connect(tabs, &QTabWidget::tabCloseRequested, this, [this](int i) { closeTab(i); });
    connect(tabs, &QTabWidget::currentChanged, this, [this](int) {
      if (auto *p = currentPart()) { p->widget()->setFocus(); updateTitle(); }
    });
    v->addWidget(tabs, 1);

    auto sc = [this](const QKeySequence &k, std::function<void()> f) {
      auto *s = new QShortcut(k, this); s->setContext(Qt::WindowShortcut);
      connect(s, &QShortcut::activated, this, f);
    };
    sc(QKeySequence("Ctrl+Shift+T"), [this] { newTab(); });
    sc(QKeySequence("Ctrl+Shift+W"), [this] { closeTab(tabs->currentIndex()); });
    sc(QKeySequence("Ctrl+Shift+B"), [this] { bar->setVisible(!bar->isVisible()); });
    sc(QKeySequence("Ctrl+PgDown"), [this] { tabs->setCurrentIndex((tabs->currentIndex() + 1) % tabs->count()); });
    sc(QKeySequence("Ctrl+PgUp"), [this] { tabs->setCurrentIndex((tabs->currentIndex() + tabs->count() - 1) % tabs->count()); });
  }

  KParts::ReadOnlyPart *currentPart() {
    auto *w = tabs->currentWidget();
    return w ? parts.value(w) : nullptr;
  }
  TerminalInterface *currentTerm() {
    auto *p = currentPart(); return p ? qobject_cast<TerminalInterface *>(p) : nullptr;
  }

  void newTab(QString dir = QString()) {
    if (dir.isEmpty()) {
      if (auto *ti = currentTerm()) dir = ti->currentWorkingDirectory();
      if (dir.isEmpty()) dir = firstDir.isEmpty() ? QDir::homePath() : firstDir;
    }
    auto res = loadKonsolePart(this);
    if (!res) {
      QMessageBox::critical(this, "b-terminal", "No se pudo cargar el componente de Konsole:\n" + res.errorText);
      return;
    }
    KParts::ReadOnlyPart *part = res.plugin;
    QWidget *w = part->widget();
    parts.insert(w, part);
    // Que nuestros atajos tengan prioridad sobre la terminal
    connect(part, SIGNAL(overrideShortcut(QKeyEvent*, bool&)), this, SLOT(overrideShortcut(QKeyEvent*, bool&)));
    connect(part, &KParts::Part::setWindowCaption, this, [this, w](const QString &c) {
      int i = tabs->indexOf(w); if (i < 0) return;
      tabs->setTabText(i, c.isEmpty() ? "bash" : c); if (tabs->currentWidget() == w) updateTitle();
    });
    connect(part, &QObject::destroyed, this, [this, w] {
      parts.remove(w); int i = tabs->indexOf(w);
      if (i >= 0) tabs->removeTab(i);
      if (tabs->count() == 0) close();
    });
    int i = tabs->addTab(w, "bash"); tabs->setCurrentIndex(i);

    // Sesión con el perfil b-terminal (bash)
    // Se pasa la ruta completa del perfil: si Konsole no lo encuentra por nombre, se cae.
    // Sin perfil instalado, se usa el predeterminado de Konsole.
    const QString profile = QStandardPaths::locate(QStandardPaths::GenericDataLocation,
                                                   QStringLiteral("konsole/%1.profile").arg(QLatin1String(PROFILE)));
    bool ok = QMetaObject::invokeMethod(part, "createSession", Q_ARG(QString, profile), Q_ARG(QString, dir));
    auto *ti = qobject_cast<TerminalInterface *>(part);
    if (!ok && ti) ti->showShellInDir(dir);
    if (!firstCommand.isEmpty() && ti) { ti->sendInput(firstCommand + "\n"); firstCommand.clear(); }
    w->setFocus();
  }

  void closeTab(int i) {
    if (i < 0) return;
    QWidget *w = tabs->widget(i);
    if (auto *p = parts.value(w)) { p->deleteLater(); }
  }

  void updateTitle() {
    QString t = tabs->tabText(tabs->currentIndex());
    setWindowTitle(t.isEmpty() ? "b-terminal" : t + " — b-terminal");
  }

public Q_SLOTS:
  void overrideShortcut(QKeyEvent *e, bool &override) {
    const auto m = e->modifiers() & (Qt::ControlModifier | Qt::ShiftModifier | Qt::AltModifier | Qt::MetaModifier);
    const int k = e->key();
    if ((m == (Qt::ControlModifier | Qt::ShiftModifier) && (k == Qt::Key_T || k == Qt::Key_W || k == Qt::Key_B)) ||
        (m == Qt::ControlModifier && (k == Qt::Key_PageUp || k == Qt::Key_PageDown)))
      override = false;
  }

private:
  SymBar *bar; QTabWidget *tabs; QHash<QWidget *, KParts::ReadOnlyPart *> parts;
};

int main(int argc, char **argv) {
  QApplication app(argc, argv);
  app.setApplicationName("b-terminal");
  app.setApplicationDisplayName("b-terminal");
  app.setDesktopFileName("b-terminal");
  app.setStyleSheet(QString::fromUtf8(STYLE));

  QStringList args = app.arguments(); args.removeFirst();
  if (args.contains("--help") || args.contains("-h")) {
    printf("b-terminal — terminal bash con barra de símbolos\n\n"
           "  -w, --workdir DIR   abrir en esa carpeta\n"
           "  -e COMANDO          ejecutar un comando al abrir\n"
           "  --check             comprobar que el motor de Konsole funciona\n");
    return 0;
  }
  if (args.contains("--check")) {   // diagnóstico: ¿carga el motor de Konsole?
    auto res = loadKonsolePart(nullptr);
    if (!res) { fprintf(stderr, "✗ No se pudo cargar el motor de Konsole: %s\n", qPrintable(res.errorText)); return 1; }
    const bool term = qobject_cast<TerminalInterface *>(res.plugin) != nullptr;
    printf("%s Motor de Konsole cargado (Qt %s)%s\n", term ? "✓" : "✗", qVersion(), term ? "" : " pero sin interfaz de terminal");
    delete res.plugin;
    return term ? 0 : 1;
  }
  Window win;
  for (int i = 0; i < args.size(); ++i) {
    const QString a = args[i];
    if ((a == "--workdir" || a == "-w" || a == "--working-directory") && i + 1 < args.size()) { win.firstDir = args[++i]; continue; }
    if (a.startsWith("--workdir=") || a.startsWith("--working-directory=")) { win.firstDir = a.section('=', 1); continue; }
    if (a == "-e" || a == "-x" || a == "--") { win.firstCommand = args.mid(i + 1).join(' '); break; }
  }
  if (win.firstDir.isEmpty()) win.firstDir = QDir::currentPath();
  if (!QFileInfo(win.firstDir).isDir()) win.firstDir = QDir::homePath();
  win.newTab(win.firstDir);
  win.show();
  return app.exec();
}

#include "main.moc"  // generado por build.sh en build/
