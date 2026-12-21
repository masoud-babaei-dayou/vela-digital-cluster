#include "../backend/ClimateController.h"
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include <QQuickItem>
#include <QQuickWindow>
#include <QtTest>

class WindowTest : public QObject
{
    Q_OBJECT

private slots:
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

    void fanSpeed()
    {
        ClimateController climate;
        climate.setFanSpeed(7);
        QCOMPARE(climate.fanSpeed(), 5);
        climate.setAutoEnabled(true);
        QCOMPARE(climate.fanSpeed(), 3);
        climate.setFanSpeed(3);
        QVERIFY(!climate.autoEnabled());
        climate.setFanSpeed(-1);
        QCOMPARE(climate.fanSpeed(), 0);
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
