// Copyright (C) 2023 MapLibre contributors

// SPDX-License-Identifier: MIT

#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQuickWindow>
#include <QLoggingCategory>

#include <QMapLibre/Utils>

int main(int argc, char *argv[])
{

    QGuiApplication app(argc, argv);

    // // Enable verbose logging for debugging
    QLoggingCategory::setFilterRules(
        "qt.location.*.debug=true\n"
        "qt.positioning.*.debug=true\n"
        "maplibre.*.debug=true");
    // Set up graphics API and instance for each platform
    const QMapLibre::RendererType rendererType = QMapLibre::supportedRendererType();
    auto graphicsApi = static_cast<QSGRendererInterface::GraphicsApi>(rendererType);
    QQuickWindow::setGraphicsApi(graphicsApi);

    if (rendererType == QMapLibre::Vulkan)
    {
        // Enable Vulkan debug output
        qputenv("QT_VULKAN_DEBUG_OUTPUT", "1");
    }

    qDebug() << "Platform:" << QGuiApplication::platformName();
    qDebug() << "Graphics API:" << QQuickWindow::graphicsApi();
    qDebug() << "Renderer Type:" << rendererType;

    qDebug() << "QML Import Path:" << qgetenv("QML_IMPORT_PATH");
    qDebug() << "QT Plugin Path:" << qgetenv("QT_PLUGIN_PATH");

    QQmlApplicationEngine engine;

    engine.loadFromModule("MyApp", "Main");

    return app.exec();
}