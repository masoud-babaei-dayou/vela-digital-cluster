#include "backend/ClimateController.h"
#include "backend/MusicController.h"
#include <QGuiApplication>
#include <QFontDatabase>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include <QQuick3D>
#include <QSurfaceFormat>
#include <QCoreApplication>
#include <QObject>

int main(int argc, char *argv[])
{
    QGuiApplication app(argc, argv);
    QSurfaceFormat::setDefaultFormat(QQuick3D::idealSurfaceFormat());

    const int fontId = QFontDatabase::addApplicationFont(":/assets/fonts/Inter.ttf");
    const auto families = QFontDatabase::applicationFontFamilies(fontId);
    if (!families.isEmpty()) {
        QFont font = app.font();
        font.setFamily(families.first());
        app.setFont(font);
    } else {
        qWarning("Could not load Inter. Using the system font.");
    }

    ClimateController climate;
    qmlRegisterSingletonType<MusicController>("Vela.Audio", 1, 0, "Music",
        [](QQmlEngine *, QJSEngine *) {
            auto *music = new MusicController;
            music->restoreLibrary();
            return music;
        });
    QQmlApplicationEngine engine;
    engine.rootContext()->setContextProperty("climate", &climate);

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
