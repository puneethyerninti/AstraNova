// Qt Quick entry point wiring the SDL controller into the UI layer.
#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include <QQuickStyle>

#include "App.h"
#include "SDLController.h"

int main(int argc, char *argv[]) {
    QGuiApplication app(argc, argv);
    QQuickStyle::setStyle(QStringLiteral("Material"));

    App launcher;
    SDLController controller;
    controller.start();

    QQmlApplicationEngine engine;
    engine.rootContext()->setContextProperty(QStringLiteral("controller"), &controller);
    engine.rootContext()->setContextProperty(QStringLiteral("App"), &launcher);

    const QUrl mainUrl(QStringLiteral("qrc:/AstraNova/Main.qml"));
    QObject::connect(&engine, &QQmlApplicationEngine::objectCreated, &app,
                     [mainUrl](QObject *obj, const QUrl &objUrl) {
                         if (!obj && mainUrl == objUrl) {
                             QCoreApplication::exit(-1);
                         }
                     }, Qt::QueuedConnection);
    engine.load(mainUrl);

    return app.exec();
}
