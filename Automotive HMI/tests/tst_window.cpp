#include "../backend/ClimateController.h"
#include "../backend/MusicController.h"
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include <QQuickItem>
#include <QQuickWindow>
#include <QtTest>

class WindowTest : public QObject
{
    Q_OBJECT

private slots:
    void initTestCase()
    {
        qmlRegisterSingletonType<MusicController>("Vela.Audio", 1, 0, "Music",
            [](QQmlEngine *, QJSEngine *) { return new MusicController; });
    }

    void temperatureLimits()
    {
        ClimateController climate;
        climate.setDriverTemperature(15.5);
        climate.setPassengerTemperature(30.5);
        QCOMPARE(climate.driverTemperature(), 16.0);
        QCOMPARE(climate.passengerTemperature(), 30.0);
        climate.setDriverTemperature(21.4);
        QCOMPARE(climate.driverTemperature(), 21.5);
    }

    void mediaPlayback()
    {
        MusicController music;
        music.audio()->setMuted(true);
        QCOMPARE(music.current()["title"].toString(), "Neon Horizon");
        QVERIFY(!music.player()->isPlaying());
        QCOMPARE(music.upcoming().size(), 4);
        music.toggle();
        QTRY_VERIFY(music.player()->position() > 0);
        music.toggle();
        QVERIFY(!music.player()->isPlaying());
        music.createPlaylist("Drive", {2, 3, 1});
        QCOMPARE(music.playlists().size(), 1);
        music.playList({2, 3, 1}, 2);
        music.next();
        QCOMPARE(music.current()["title"].toString(), "Sunset Boulevard");
        music.setShuffle(true);
        QCOMPARE(music.current()["id"].toInt(), 3);
        QCOMPARE(music.upcoming().size(), 2);
        music.setShuffle(false);
        music.toggleFavorite(3);
        QVERIFY(music.current()["favorite"].toBool());
        music.previous();
        QCOMPARE(music.current()["id"].toInt(), 2);

        QTemporaryDir folder;
        const auto path = folder.filePath("local.wav");
        QVERIFY(QFile::copy(":/audio/neon-horizon.wav", path));
        const auto url = QUrl::fromLocalFile(path);
        music.addFiles({url, url});
        QCOMPARE(music.current()["title"].toString(), "local");
        QVERIFY(music.upcoming().isEmpty());
        QTRY_VERIFY(music.player()->position() > 0);
        music.player()->setPosition(10000);
        QTRY_VERIFY(music.player()->position() >= 10000);
        music.player()->setSource({});
    }

    void fanSpeed()
    {
        ClimateController climate;
        climate.setFanSpeed(9);
        QCOMPARE(climate.fanSpeed(), 8);
        climate.setAutoEnabled(true);
        QCOMPARE(climate.fanSpeed(), 3);
        climate.setFanSpeed(3);
        QVERIFY(!climate.autoEnabled());
        climate.setFanSpeed(-1);
        QCOMPARE(climate.fanSpeed(), 0);
        climate.setEcoEnabled(true);
        QCOMPARE(climate.fanSpeed(), 2);
        climate.setMaxAcEnabled(true);
        QVERIFY(!climate.ecoEnabled());
        QCOMPARE(climate.fanSpeed(), 8);
        climate.setAutoEnabled(true);
        QVERIFY(!climate.maxAcEnabled());
        climate.setRearTemperature(31);
        QCOMPARE(climate.rearTemperature(), 30.0);
    }

    void seatLevels()
    {
        ClimateController climate;
        QCOMPARE(climate.driverSeatLevel(), 0);
        QCOMPARE(climate.passengerSeatLevel(), 0);
        climate.setSyncEnabled(true);
        for (int level : {1, 2, 3, 0}) {
            climate.toggleHeating(true);
            climate.toggleCooling(false);
            QCOMPARE(climate.driverSeatLevel(), level);
            QCOMPARE(climate.passengerSeatLevel(), -level);
        }
        climate.setDriverSeatLevel(4);
        climate.setPassengerSeatLevel(-4);
        QCOMPARE(climate.driverSeatLevel(), 3);
        QCOMPARE(climate.passengerSeatLevel(), -3);
        climate.toggleCooling(true);
        QCOMPARE(climate.driverSeatLevel(), -1);
        QCOMPARE(climate.passengerSeatLevel(), -3);
        climate.toggleHeating(false);
        QCOMPARE(climate.passengerSeatLevel(), 1);
        QVERIFY(climate.syncEnabled());
    }

    void climateBar()
    {
        ClimateController climate;
        QQmlApplicationEngine engine;
        engine.rootContext()->setContextProperty("climate", &climate);
        engine.load(":/Main.qml");
        QCOMPARE(engine.rootObjects().size(), 1);
        auto *window = qobject_cast<QQuickWindow *>(engine.rootObjects().first());
        QVERIFY(window);
        QVERIFY(QTest::qWaitForWindowExposed(window));
        auto *driver = window->findChild<QQuickItem *>("driverControl");
        auto *passenger = window->findChild<QQuickItem *>("passengerControl");
        auto *sync = window->findChild<QQuickItem *>("syncButton");
        QVERIFY(driver && passenger && sync);
        auto click = [window](QQuickItem *item, double x) {
            const auto point = item->mapToScene({item->width() * x, item->height() / 2});
            QTest::mouseClick(window, Qt::LeftButton, Qt::NoModifier, point.toPoint());
        };
        QCOMPARE(driver->property("temperature").toDouble(), 21.5);
        QCOMPARE(passenger->property("temperature").toDouble(), 22.0);
        click(sync, 0.5);
        QCOMPARE(passenger->property("temperature").toDouble(), 21.5);
        click(driver, 0.9);
        QCOMPARE(driver->property("temperature").toDouble(), 22.0);
        QCOMPARE(passenger->property("temperature").toDouble(), 22.0);
        click(passenger, 0.1);
        QVERIFY(!sync->property("checked").toBool());
        QCOMPARE(driver->property("temperature").toDouble(), 22.0);
        QCOMPARE(passenger->property("temperature").toDouble(), 21.5);

        auto *fan = window->findChild<QQuickItem *>("fanButton");
        auto *automatic = window->findChild<QQuickItem *>("autoButton");
        auto *ac = window->findChild<QQuickItem *>("acButton");
        auto *defrost = window->findChild<QQuickItem *>("defrostButton");
        auto *air = window->findChild<QQuickItem *>("airButton");
        QVERIFY(fan && automatic && ac && defrost && air);
        QCOMPARE(climate.fanSpeed(), 3);
        click(fan, 0.5);
        QCOMPARE(climate.fanSpeed(), 0);
        click(automatic, 0.5);
        QVERIFY(climate.autoEnabled());
        QCOMPARE(climate.fanSpeed(), 3);
        click(fan, 0.5);
        QVERIFY(!automatic->property("checked").toBool());
        click(fan, 0.5);
        QCOMPARE(climate.fanSpeed(), 1);
        click(ac, 0.5);
        click(defrost, 0.5);
        click(air, 0.5);
        QVERIFY(!climate.acEnabled());
        QVERIFY(climate.defrostEnabled());
        QVERIFY(climate.recirculationEnabled());

        auto *driverSeat = window->findChild<QQuickItem *>("driverSeat");
        auto *passengerSeat = window->findChild<QQuickItem *>("passengerSeat");
        QVERIFY(driverSeat && passengerSeat);
        click(driverSeat, 0.25);
        click(passengerSeat, 0.75);
        QCOMPARE(driverSeat->property("level").toInt(), 1);
        QCOMPARE(passengerSeat->property("level").toInt(), -1);
        click(driverSeat, 0.75);
        click(passengerSeat, 0.25);
        QCOMPARE(climate.driverSeatLevel(), -1);
        QCOMPARE(climate.passengerSeatLevel(), 1);

        auto *shell = window->findChild<QQuickItem *>("dashboard");
        QVERIFY(shell);
        shell->setProperty("currentPage", "climate");
        auto *plus = window->findChild<QQuickItem *>("driverPlus");
        auto *dial = window->findChild<QQuickItem *>("driverDial");
        auto *maxAc = window->findChild<QQuickItem *>("maxAcButton");
        QVERIFY(plus && dial && maxAc);
        QTRY_VERIFY(plus->isVisible() && dial->width() > 0);
        click(plus, 0.5);
        QCOMPARE(driver->property("temperature").toDouble(), 22.5);
        click(driver, 0.1);
        QCOMPARE(dial->property("value").toDouble(), 22.0);
        click(maxAc, 0.5);
        QCOMPARE(climate.fanSpeed(), 8);
        QVERIFY(ac->property("checked").toBool());
    }

    void settings()
    {
        ClimateController climate;
        QQmlApplicationEngine engine;
        engine.rootContext()->setContextProperty("climate", &climate);
        engine.load(":/Main.qml");
        QVERIFY(!engine.rootObjects().isEmpty());
        auto *window = qobject_cast<QQuickWindow *>(engine.rootObjects().first());
        QVERIFY(QTest::qWaitForWindowExposed(window));
        auto *shell = window->findChild<QQuickItem *>("dashboard");
        shell->setProperty("currentPage", "settings");
        auto *page = shell->findChild<QQuickItem *>("settingsPage");
        QVERIFY(page && page->isVisible());
        QCOMPARE(page->property("section").toInt(), 2);
        if (qEnvironmentVariableIsSet("VELA_PREVIEW")) {
            QTest::qWait(550);
            window->grabWindow().save("build/settings.png");
        }
        for (int section = 0; section < 7; ++section) {
            page->setProperty("section", section);
            QCoreApplication::processEvents();
        }
    }

    void phone()
    {
        ClimateController climate;
        QQmlApplicationEngine engine;
        engine.rootContext()->setContextProperty("climate", &climate);
        engine.load(":/Main.qml");
        QVERIFY(!engine.rootObjects().isEmpty());
        auto *window = qobject_cast<QQuickWindow *>(engine.rootObjects().first());
        QVERIFY(QTest::qWaitForWindowExposed(window));
        auto *shell = window->findChild<QQuickItem *>("dashboard");
        shell->setProperty("currentPage", "phone");
        auto *page = shell->findChild<QQuickItem *>("phonePage");
        QVERIFY(page && page->isVisible());
        auto click = [window](const QString &name) {
            std::function<QQuickItem *(QQuickItem *)> find = [&](QQuickItem *node) -> QQuickItem * {
                if (node->objectName() == name) return node;
                for (auto *child : node->childItems())
                    if (auto *match = find(child)) return match;
                return nullptr;
            };
            auto *button = find(window->contentItem());
            QVERIFY(button && button->isVisible());
            QTest::mouseClick(window, Qt::LeftButton, Qt::NoModifier,
                              button->mapToScene(button->boundingRect().center()).toPoint());
        };
        auto *list = page->findChild<QQuickItem *>("phoneList");
        auto *search = page->findChild<QQuickItem *>("phoneSearch");
        QVERIFY(list && search);
        QTRY_VERIFY(list->height() > 0);
        click("digit-5");
        QCOMPARE(page->property("digits").toString(), "5");
        click("phoneCall");
        QCOMPARE(page->property("digits").toString(), "");
        QCOMPARE(list->property("count").toInt(), 7);
        click("phoneCall");
        click("phone-Contacts");
        QCOMPARE(page->property("tab").toString(), "Contacts");
        search->setProperty("text", "Sarah");
        QTRY_COMPARE(list->property("count").toInt(), 1);
        QTRY_VERIFY(!list->childItems().first()->childItems().isEmpty());
        click("favorite-0");
        click("phone-Favorites");
        QTRY_COMPARE(list->property("count").toInt(), 0);
        search->setProperty("text", "");
        QTRY_COMPARE(list->property("count").toInt(), 2);
    }

    void navigation()
    {
        ClimateController climate;
        QQmlApplicationEngine engine;
        engine.rootContext()->setContextProperty("climate", &climate);
        engine.load(":/Main.qml");
        QCOMPARE(engine.rootObjects().size(), 1);
        auto *window = qobject_cast<QQuickWindow *>(engine.rootObjects().first());
        QVERIFY(window);
        auto *shell = window->findChild<QQuickItem *>("dashboard");
        QVERIFY(shell);
        auto *home = shell->findChild<QQuickItem *>("homePage");
        QVERIFY(home);
        auto *sidebar = shell->findChild<QQuickItem *>("sideBar");
        QVERIFY(sidebar);
        const QStringList pages = {"home", "navigation", "media", "vehicle",
                                   "climate", "phone", "settings"};
        QList<QQuickItem *> buttons;
        auto *menu = sidebar->findChild<QQuickItem *>("navigationMenu");
        QVERIFY(menu);
        for (auto *item : menu->childItems()) {
            if (item->objectName().startsWith("nav-"))
                buttons.append(item);
        }
        QCOMPARE(buttons.size(), pages.size());
        QVERIFY(QTest::qWaitForWindowExposed(window));
        QCOMPARE(shell->property("currentPage").toString(), pages.first());
        QVERIFY(buttons.first()->property("active").toBool());
        for (const QSize size : {QSize(1280, 720), QSize(640, 360), QSize(1920, 1080)}) {
            window->resize(size);
            QTRY_COMPARE(sidebar->height(), qreal(size.height()));
            QTRY_COMPARE(buttons.first()->height(), qMax(36, qRound(88.0 * size.height() / 1080)));
            qreal previousBottom = 0;
            for (int i = 0; i < buttons.size(); ++i) {
                auto *button = buttons.at(i);
                const auto bounds = button->mapRectToScene(button->boundingRect());
                QVERIFY(bounds.top() >= previousBottom);
                QVERIFY(bounds.bottom() <= size.height());
                previousBottom = bounds.bottom();
                QTest::mouseClick(window, Qt::LeftButton, Qt::NoModifier, bounds.center().toPoint());
                QCOMPARE(shell->property("currentPage").toString(), pages.at(i));
                QCOMPARE(home->isVisible(), pages.at(i) == "home");
                for (auto *other : buttons)
                    QCOMPARE(other->property("active").toBool(), other == button);
            }
            shell->setProperty("currentPage", "home");
            QVERIFY(buttons.first()->property("active").toBool());
        }
    }

    void navigationMap()
    {
        ClimateController climate;
        QQmlApplicationEngine engine;
        engine.rootContext()->setContextProperty("climate", &climate);
        engine.load(":/Main.qml");
        QCOMPARE(engine.rootObjects().size(), 1);
        auto *window = qobject_cast<QQuickWindow *>(engine.rootObjects().first());
        QVERIFY(window);
        QVERIFY(QTest::qWaitForWindowExposed(window));

        auto click = [window](QQuickItem *item) {
            QTest::mouseClick(window, Qt::LeftButton, Qt::NoModifier,
                              item->mapToScene(item->boundingRect().center()).toPoint());
        };
        auto *preview = window->findChild<QQuickItem *>("navigationPreview");
        QVERIFY(preview);
        click(preview);
        auto *widget = window->findChild<QQuickItem *>("navigationWidget");
        auto *map = window->findChild<QQuickItem *>("streetMap");
        auto *overlay = window->findChild<QQuickItem *>("routeOverlay");
        auto *zoomIn = window->findChild<QQuickItem *>("zoomIn");
        auto *zoomOut = window->findChild<QQuickItem *>("zoomOut");
        auto *recenter = window->findChild<QQuickItem *>("recenter");
        QVERIFY(widget && map && overlay && zoomIn && zoomOut && recenter);
        QVERIFY(QFile::exists(":/shaders/night-map.frag.qsb"));
        QTRY_VERIFY(map->property("mapReady").toBool());
        QTRY_VERIFY(overlay->property("mapReady").toBool());
        QVERIFY(!preview->isVisible());
        QTRY_VERIFY(widget->property("showArtwork").toBool());
        auto *settings = window->findChild<QQuickItem *>("settingsPage");
        QVERIFY(settings);
        for (auto mode : {0, 1}) {
            settings->setProperty("appearance", mode);
            const auto file = mode ? "frankfurt.svg" : "frankfurt-day.svg";
            for (auto *view : {preview, widget}) {
                auto *image = view->findChild<QQuickItem *>("mapArtwork");
                QVERIFY(image);
                QTRY_COMPARE(image->property("source").toUrl().fileName(), QString::fromLatin1(file));
                QTRY_COMPARE(image->property("status").toInt(), 1); // Image.Ready
            }
        }

        const double zoom = map->property("zoomLevel").toDouble();
        const auto overview = map->property("center");
        click(zoomIn);
        QCOMPARE(map->property("zoomLevel").toDouble(), zoom + 1);
        QCOMPARE(overlay->property("zoomLevel"), map->property("zoomLevel"));
        click(zoomOut);
        QCOMPARE(map->property("zoomLevel").toDouble(), zoom);
        click(zoomOut);
        QTRY_VERIFY(!widget->property("showArtwork").toBool());
        click(recenter);
        QVERIFY(map->property("center") != overview);
        QCOMPARE(overlay->property("center"), map->property("center"));
        QCOMPARE(map->property("center"), widget->property("vehiclePosition"));
        QTRY_VERIFY(widget->property("showArtwork").toBool());

        // Exercise selection and clearing without depending on a live search server.
        auto *search = window->findChild<QQuickItem *>("destinationSearch");
        auto *clear = widget->findChild<QQuickItem *>("clearDestination");
        auto *homeName = preview->findChild<QQuickItem *>("destinationName");
        QVERIFY(search && clear && homeName);
        const QVariantMap place{{"name", "Frankfurt"}, {"address", "Germany"},
                                {"coordinate", overview}, {"zoom", 16}};
        QVERIFY(QMetaObject::invokeMethod(search, "chosen", Q_ARG(QVariant, place)));
        QCOMPARE(map->property("center"), overview);
        QCOMPARE(map->property("zoomLevel").toDouble(), 16.0);
        QCOMPARE(homeName->property("text").toString(), "Frankfurt");
        QVERIFY(clear->isVisible());
        click(clear);
        QVERIFY(!clear->isVisible());
        QVERIFY(homeName->property("text").toString().isEmpty());
        QCOMPARE(map->property("zoomLevel").toDouble(), zoom);
    }

    void vehiclePressure()
    {
        ClimateController climate;
        QQmlApplicationEngine engine;
        engine.rootContext()->setContextProperty("climate", &climate);
        engine.load(":/Main.qml");
        QCOMPARE(engine.rootObjects().size(), 1);
        auto *window = qobject_cast<QQuickWindow *>(engine.rootObjects().first());
        QVERIFY(window);
        QVERIFY(QTest::qWaitForWindowExposed(window));
        QVERIFY(QFile::exists(":/assets/models/BMW.glb"));

        auto *shell = window->findChild<QQuickItem *>("dashboard");
        auto *card = window->findChild<QQuickItem *>("vehiclePreview");
        auto *pressure = window->findChild<QQuickItem *>("homeFrontPressure");
        QVERIFY(shell && card && pressure);
        QCOMPARE(pressure->property("text").toString(), "27 psi");
        auto click = [window](QQuickItem *item) {
            QTest::mouseClick(window, Qt::LeftButton, Qt::NoModifier,
                              item->mapToScene(item->boundingRect().center()).toPoint());
        };
        click(card);
        QCOMPARE(shell->property("currentPage").toString(), "vehicle");
        auto *page = window->findChild<QQuickItem *>("vehiclePage");
        QVERIFY(page);
        auto *simulate = page->findChild<QQuickItem *>("simulatePressure");
        QVERIFY(simulate);
        if (page->property("has3D").toBool()) {
            auto *car = page->findChild<QQuickItem *>("carView");
            auto *xray = page->findChild<QQuickItem *>("xrayButton");
            QVERIFY(car && xray);
            QTRY_VERIFY(car->property("ready").toBool());
            click(xray);
            QVERIFY(!car->property("xray").toBool());
        }
        click(simulate);
        QCOMPARE(pressure->property("text").toString(), "36 psi");
        shell->setProperty("currentPage", "home");
        QVERIFY(card->isVisible());
        QTRY_VERIFY(!window->findChild<QQuickItem *>("vehiclePage"));
        QCOMPARE(pressure->property("text").toString(), "36 psi");
        click(card);
        QCOMPARE(shell->property("currentPage").toString(), "vehicle");
        page = window->findChild<QQuickItem *>("vehiclePage");
        QVERIFY(page);
        simulate = page->findChild<QQuickItem *>("simulatePressure");
        QVERIFY(simulate);
        click(simulate);
        QCOMPARE(pressure->property("text").toString(), "27 psi");
    }

    void startupAndResize()
    {
        ClimateController climate;
        QQmlApplicationEngine engine;
        engine.rootContext()->setContextProperty("climate", &climate);
        engine.load(":/Main.qml");
        QCOMPARE(engine.rootObjects().size(), 1);
        auto *window = qobject_cast<QQuickWindow *>(engine.rootObjects().first());
        QVERIFY(window);
        QCOMPARE(window->title(), QStringLiteral("Vela"));
        QCOMPARE(window->color(), QColor("#0B1018"));
        QCOMPARE(window->size(), QSize(1280, 720));

        auto *dashboard = window->findChild<QQuickItem *>("dashboard");
        QVERIFY(dashboard);
        for (const QSize size : {QSize(640, 360), QSize(1024, 768), QSize(1920, 1080)}) {
            window->resize(size);
            QTRY_COMPARE(dashboard->size(), QSizeF(size));
            QCOMPARE(dashboard->scale(), 1.0);
        }
    }
};

QTEST_MAIN(WindowTest)
#include "tst_window.moc"
