#include <QQmlApplicationEngine>
#include <QQuickItem>
#include <QQuickWindow>
#include <QtTest>

class WindowTest : public QObject
{
    Q_OBJECT

private slots:
    void navigation()
    {
        QQmlApplicationEngine engine;
        engine.load(":/Main.qml");
        QCOMPARE(engine.rootObjects().size(), 1);
        auto *window = qobject_cast<QQuickWindow *>(engine.rootObjects().first());
        QVERIFY(window);
        auto *shell = window->findChild<QQuickItem *>("dashboard");
        QVERIFY(shell);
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
                for (auto *other : buttons)
                    QCOMPARE(other->property("active").toBool(), other == button);
            }
            shell->setProperty("currentPage", "home");
            QVERIFY(buttons.first()->property("active").toBool());
        }
    }

    void startupAndResize()
    {
        QQmlApplicationEngine engine;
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
