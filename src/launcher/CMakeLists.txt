# Builds the AstraNova launcher executable and bundles QML resources (related: SDLController.cpp, Main.qml).
set(LAUNCHER_SOURCES
    ${CMAKE_CURRENT_SOURCE_DIR}/main.cpp
    ${CMAKE_CURRENT_SOURCE_DIR}/App.cpp
    ${CMAKE_SOURCE_DIR}/src/sdl_input/SDLController.cpp
)

set(LAUNCHER_HEADERS
    ${CMAKE_CURRENT_SOURCE_DIR}/App.h
    ${CMAKE_SOURCE_DIR}/src/sdl_input/SDLController.h
)

qt_add_resources(QML_BUNDLE
    ${CMAKE_SOURCE_DIR}/resources/qml.qrc
)

add_executable(astranova
    ${LAUNCHER_SOURCES}
    ${LAUNCHER_HEADERS}
    ${QML_BUNDLE}
)

set_target_properties(astranova PROPERTIES
    AUTOMOC ON
    AUTORCC ON
)

target_include_directories(astranova PRIVATE
    ${CMAKE_CURRENT_SOURCE_DIR}
    ${CMAKE_SOURCE_DIR}/src/sdl_input
)

target_link_libraries(astranova PRIVATE
    Qt6::Core
    Qt6::Quick
    Qt6::QuickControls2
    Qt6::Qml
    Qt6::Gui
    SDL2::SDL2
)

install(TARGETS astranova RUNTIME DESTINATION bin)
