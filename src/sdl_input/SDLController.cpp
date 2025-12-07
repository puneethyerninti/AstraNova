// SDL2 polling loop that forwards controller input to QML (related: SDLController.h, Main.qml).
#include "SDLController.h"

#include <SDL2/SDL.h>

#include <algorithm>

#include <QDebug>
#include <QMetaObject>

#ifdef ASTRA_DEBUG_CONTROLS
#define ASTRA_CTRL_DEBUG(...) qDebug() << "[SDLController]" << __VA_ARGS__
#else
#define ASTRA_CTRL_DEBUG(...) do { } while (false)
#endif

namespace {
QString buttonLabel(Uint8 button) {
    switch (button) {
    case SDL_CONTROLLER_BUTTON_A: return QStringLiteral("button_a");
    case SDL_CONTROLLER_BUTTON_B: return QStringLiteral("button_b");
    case SDL_CONTROLLER_BUTTON_X: return QStringLiteral("button_x");
    case SDL_CONTROLLER_BUTTON_Y: return QStringLiteral("button_y");
    case SDL_CONTROLLER_BUTTON_DPAD_UP: return QStringLiteral("dpad_up");
    case SDL_CONTROLLER_BUTTON_DPAD_DOWN: return QStringLiteral("dpad_down");
    case SDL_CONTROLLER_BUTTON_DPAD_LEFT: return QStringLiteral("dpad_left");
    case SDL_CONTROLLER_BUTTON_DPAD_RIGHT: return QStringLiteral("dpad_right");
    case SDL_CONTROLLER_BUTTON_START: return QStringLiteral("start");
    case SDL_CONTROLLER_BUTTON_BACK: return QStringLiteral("select");
    default: return QStringLiteral("unknown");
    }
}

QString axisLabel(Uint8 axis) {
    switch (axis) {
    case SDL_CONTROLLER_AXIS_LEFTX: return QStringLiteral("axis_left_x");
    case SDL_CONTROLLER_AXIS_LEFTY: return QStringLiteral("axis_left_y");
    case SDL_CONTROLLER_AXIS_RIGHTX: return QStringLiteral("axis_right_x");
    case SDL_CONTROLLER_AXIS_RIGHTY: return QStringLiteral("axis_right_y");
    case SDL_CONTROLLER_AXIS_TRIGGERLEFT: return QStringLiteral("axis_trigger_left");
    case SDL_CONTROLLER_AXIS_TRIGGERRIGHT: return QStringLiteral("axis_trigger_right");
    default: return QStringLiteral("axis_%1").arg(axis);
    }
}

inline double normalizeAxis(Sint16 value) {
    constexpr double denom = 32767.0;
    return std::max(-1.0, std::min(1.0, static_cast<double>(value) / denom));
}
} // namespace

SDLController::SDLController(QObject *parent) : QObject(parent) {
    const auto now = std::chrono::steady_clock::now();
    horizontalAxis_.lastEmit = now;
    verticalAxis_.lastEmit = now;
}

SDLController::~SDLController() {
    stop();
    if (sdlReady_) {
        SDL_QuitSubSystem(SDL_INIT_GAMECONTROLLER | SDL_INIT_EVENTS);
        sdlReady_ = false;
    }
}

void SDLController::start() {
    if (running_.load()) {
        return;
    }

    if (!sdlReady_) {
        if (SDL_Init(SDL_INIT_GAMECONTROLLER | SDL_INIT_EVENTS) != 0) {
            qWarning() << "SDL_Init failed:" << SDL_GetError();
            return;
        }
        sdlReady_ = true;
    }

    running_.store(true);
    worker_ = std::thread(&SDLController::run, this);
}

void SDLController::stop() {
    running_.store(false);
    if (worker_.joinable()) {
        worker_.join();
    }
}

void SDLController::run() {
    SDL_Event event;
    while (running_.load()) {
        while (SDL_PollEvent(&event)) {
            switch (event.type) {
            case SDL_CONTROLLERBUTTONDOWN:
                emitButton(buttonLabel(event.cbutton.button));
                break;
            case SDL_CONTROLLERAXISMOTION:
                handleAxisMotion(event.caxis);
                break;
            default:
                break;
            }
        }
        SDL_Delay(16);
    }
}

void SDLController::emitButton(const QString &button) {
    if (button.isEmpty() || button == QStringLiteral("unknown")) {
        return;
    }
    ASTRA_CTRL_DEBUG("button" << button);
    QMetaObject::invokeMethod(this, [this, button]() {
        emit buttonPressed(button);
    }, Qt::QueuedConnection);
    if (button.startsWith(QStringLiteral("dpad_"))) {
        emitDpad(button);
    }
}

void SDLController::emitAxis(const QString &axis, double value) {
    ASTRA_CTRL_DEBUG("axis" << axis << value);
    QMetaObject::invokeMethod(this, [this, axis, value]() {
        emit axisMoved(axis, value);
    }, Qt::QueuedConnection);
}

void SDLController::emitDpad(const QString &direction) {
    if (direction.isEmpty()) {
        return;
    }
    ASTRA_CTRL_DEBUG("dpad" << direction);
    QMetaObject::invokeMethod(this, [this, direction]() {
        emit dpadPressed(direction);
    }, Qt::QueuedConnection);
}

void SDLController::handleAxisMotion(const SDL_ControllerAxisEvent &axisEvent) {
    emitAxis(axisLabel(axisEvent.axis), normalizeAxis(axisEvent.value));
    processAxisAsDpad(axisEvent.axis, axisEvent.value);
}

void SDLController::processAxisAsDpad(Uint8 axis, Sint16 value) {
    constexpr int threshold = 16000;
    QString direction;
    AxisState *state = nullptr;

    if (axis == SDL_CONTROLLER_AXIS_LEFTX) {
        state = &horizontalAxis_;
        if (value > threshold) {
            direction = QStringLiteral("dpad_right");
        } else if (value < -threshold) {
            direction = QStringLiteral("dpad_left");
        }
    } else if (axis == SDL_CONTROLLER_AXIS_LEFTY) {
        state = &verticalAxis_;
        if (value > threshold) {
            direction = QStringLiteral("dpad_down");
        } else if (value < -threshold) {
            direction = QStringLiteral("dpad_up");
        }
    }

    if (!state) {
        return;
    }

    if (direction.isEmpty()) {
        state->activeDirection.clear();
        return;
    }

    const auto now = std::chrono::steady_clock::now();
    const bool directionChanged = direction != state->activeDirection;
    const auto elapsed = std::chrono::duration_cast<std::chrono::milliseconds>(now - state->lastEmit).count();

    if (directionChanged || elapsed >= 200) {
        state->activeDirection = direction;
        state->lastEmit = now;
        emitDpad(direction);
    }
}
