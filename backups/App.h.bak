// Minimal Qt helper exposing launcher actions to QML.
#pragma once

#include <QObject>
#include <QString>

class App : public QObject {
    Q_OBJECT
public:
    explicit App(QObject *parent = nullptr);

    Q_INVOKABLE void launchGame(const QString &path);

signals:
    void gameLaunched(const QString &path);
    void gameLaunchFailed(const QString &path, const QString &reason);
};
