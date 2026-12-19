#include <QGuiApplication>
#include <QFontDatabase>
#include <QQmlApplicationEngine>
#include <QCoreApplication>
#include <QObject>

int main(int argc, char *argv[])
{
    QGuiApplication app(argc, argv);

    const int fontId = QFontDatabase::addApplicationFont(":/assets/fonts/Inter.ttf");
    const auto families = QFontDatabase::applicationFontFamilies(fontId);
    if (!families.isEmpty()) {
        QFont font = app.font();
        font.setFamily(families.first());
        app.setFont(font);
    } else {
        qWarning("Could not load Inter. Using the system font.");
    }

    QQmlApplicationEngine engine;

    QObject::connect(
        &engine,
        &QQmlApplicationEngine::objectCreationFailed,
        &app,
        []() {
            QCoreApplication::exit(-1);
        },
        Qt::QueuedConnection
        );

    engine.load(":/Main.qml");

    return app.exec();
}
