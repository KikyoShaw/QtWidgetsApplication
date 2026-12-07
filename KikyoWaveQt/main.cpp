#include "WaveBackend.h"
#include "WaveWindow.h"

#include <QCoreApplication>
#include <QGuiApplication>
#include <QQmlContext>
#include <QQmlError>
#include <QScreen>
#include <QDebug>

int main(int argc, char* argv[])
{
    QCoreApplication::setAttribute(Qt::AA_EnableHighDpiScaling);
    QCoreApplication::setAttribute(Qt::AA_UseHighDpiPixmaps);
    QGuiApplication app(argc, argv);
    QCoreApplication::setOrganizationName(QStringLiteral("KikyoShaw"));
    QCoreApplication::setApplicationName(QStringLiteral("KikyoWaveQt"));
    QCoreApplication::setApplicationVersion(QStringLiteral("0.1.0"));

    WaveBackend backend;
    WaveWindow window;
    window.rootContext()->setContextProperty(QStringLiteral("waveBackend"), &backend);
    window.rootContext()->setContextProperty(QStringLiteral("waveWindow"), &window);
    QObject::connect(&window, &QQuickView::statusChanged, &app, [&window](QQuickView::Status status) {
        if (status != QQuickView::Error) return;
        const QList<QQmlError> errors = window.errors();
        for (const QQmlError& error : errors) qCritical().noquote() << error.toString();
        QCoreApplication::exit(1);
    });
    window.setSource(QUrl(QStringLiteral("qrc:/qml/Main.qml")));
    if (window.status() == QQuickView::Error) return 1;
    if (QScreen* screen = window.screen()) {
        const QRect available = screen->availableGeometry();
        window.resize(qMin(window.width(), qMax(960, available.width())),
            qMin(window.height(), qMax(640, available.height())));
        window.setPosition(available.center() - QPoint(window.width() / 2, window.height() / 2));
    }
    window.show();
    return app.exec();
}
