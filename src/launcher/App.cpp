// Implements simple helpers invoked from QML and controller events.
#include "App.h"

#include <QDebug>
#include <QFileInfo>
#include <QProcess>

App::App(QObject *parent) : QObject(parent) {}

void App::launchGame(const QString &path) {
    QFileInfo candidate(path);
    if (!candidate.exists() || !candidate.isExecutable()) {
        const QString reason = QStringLiteral("Path '%1' is not executable").arg(path);
        qWarning() << reason;
        emit gameLaunchFailed(path, reason);
        return;
    }

    if (QProcess::startDetached(path)) {
        emit gameLaunched(path);
    } else {
        const QString reason = QStringLiteral("Failed to start '%1'").arg(path);
        qWarning() << reason;
        emit gameLaunchFailed(path, reason);
    }
}
