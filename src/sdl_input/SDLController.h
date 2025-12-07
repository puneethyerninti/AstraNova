// SDL2-backed controller poller that proxies events into Qt signals (related: SDLController.cpp, Main.qml).
#pragma once

#include <QObject>
#include <QString>
#include <SDL2/SDL.h>
#include <atomic>
#include <chrono>
#include <thread>

class SDLController : public QObject {
    Q_OBJECT
public:
    explicit SDLController(QObject *parent = nullptr);
    ~SDLController() override;

    Q_INVOKABLE void start();
    Q_INVOKABLE void stop();

signals:
    void buttonPressed(const QString &button);
    void axisMoved(const QString &axis, double value);
    void dpadPressed(const QString &direction);

private:
    void run();
    void emitButton(const QString &button);
    void emitAxis(const QString &axis, double value);
    void emitDpad(const QString &direction);
    void handleAxisMotion(const SDL_ControllerAxisEvent &axisEvent);
    void processAxisAsDpad(Uint8 axis, Sint16 value);

    struct AxisState {
        QString activeDirection;
        std::chrono::steady_clock::time_point lastEmit;
    };

    std::thread worker_;
    std::atomic<bool> running_{false};
    bool sdlReady_ = false;
    AxisState horizontalAxis_;
    AxisState verticalAxis_;
};
