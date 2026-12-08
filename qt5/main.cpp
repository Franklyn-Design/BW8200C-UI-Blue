#include <QApplication>
#include <QCommandLineParser>
#include <QQmlContext>
#include <QQuickView>
#include <QQuickItem>
#include <QPrinter>
#include <QPrintDialog>
#include <QTextDocument>
#include <QUrl>

class PrintHandler : public QObject {
    Q_OBJECT
public slots:
    void printReport(const QString &text) {
        QPrinter printer(QPrinter::HighResolution);
        QPrintDialog dialog(&printer);
        if (dialog.exec() == QDialog::Accepted) {
            QTextDocument report;
            report.setPlainText(text);
            report.print(&printer);
        }
    }
};

int main(int argc, char **argv) {
    QApplication app(argc, argv);
    QCoreApplication::setApplicationName("bw8200c");
    QCommandLineParser parser;
    parser.addHelpOption();
    parser.addOption({QStringList{"screen"}, "Initial page ID", "id", "boot"});
    parser.addOption({QStringList{"lang"}, "UI language (zh or en)", "lang", "zh"});
    parser.addOption({QStringList{"video"}, "Operation video file", "file"});
    parser.addOption({QStringList{"fullscreen"}, "Use the whole display"});
    parser.process(app);
    QQuickView view;
    view.setTitle("BW-8200C");
    view.rootContext()->setContextProperty("startupScreen", parser.value("screen"));
    view.rootContext()->setContextProperty("startupLanguage", parser.value("lang"));
    const QString video = parser.value("video");
    view.rootContext()->setContextProperty("startupVideo", video.isEmpty() ? QUrl() : QUrl::fromUserInput(video));
    view.setResizeMode(QQuickView::SizeRootObjectToView);
    view.setSource(QUrl("qrc:/qml/Main.qml"));
    if (view.status() != QQuickView::Ready) return 1;
    PrintHandler printHandler;
    QObject::connect(view.rootObject(), SIGNAL(printRequested(QString)), &printHandler, SLOT(printReport(QString)));
    if (parser.isSet("fullscreen")) view.showFullScreen(); else view.show();
    return app.exec();
}
#include "main.moc"
