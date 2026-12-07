#include "WaveWindow.h"

#include <QCursor>
#ifdef Q_OS_WIN
#ifndef NOMINMAX
#define NOMINMAX
#endif
#include <windows.h>
#endif

WaveWindow::WaveWindow(QWindow* parent)
    : QQuickView(parent)
{
    setTitle(QStringLiteral("KIKYO WAVE · Qt"));
    setFlags(Qt::Window | Qt::FramelessWindowHint);
    setColor(QColor(QStringLiteral("#080809")));
    setResizeMode(QQuickView::SizeRootObjectToView);
    setMinimumSize(QSize(960, 640));
    resize(1440, 936);
    updateMotionPreference();
    connect(this, &QWindow::visibilityChanged, this, [this](QWindow::Visibility) {
        endWindowDrag();
        endResize();
        emit stateChanged();
    });
    connect(this, &QWindow::activeChanged, this, [this] {
        if (!isActive()) { endWindowDrag(); endResize(); }
    });
}

bool WaveWindow::maximized() const
{
    return windowState() == Qt::WindowMaximized;
}

bool WaveWindow::minimized() const
{
    return windowState() == Qt::WindowMinimized;
}

void WaveWindow::minimizeWindow()
{
    showMinimized();
}

void WaveWindow::toggleMaximize()
{
    endWindowDrag();
    endResize();
    if (maximized()) showNormal();
    else showMaximized();
    emit stateChanged();
}

void WaveWindow::closeWindow()
{
    close();
}

void WaveWindow::beginWindowDrag()
{
    if (maximized()) return;
    m_resizeEdges = 0;
    m_pointerStart = QCursor::pos();
    m_windowStart = position();
    m_dragging = true;
}

void WaveWindow::updateWindowDrag()
{
    if (m_dragging && !maximized()) setPosition(m_windowStart + QCursor::pos() - m_pointerStart);
}

void WaveWindow::endWindowDrag()
{
    m_dragging = false;
}

void WaveWindow::beginResize(int edges)
{
    if (maximized() || (edges & 15) == 0) return;
    endWindowDrag();
    m_pointerStart = QCursor::pos();
    m_resizeStart = geometry();
    m_resizeEdges = edges & 15;
}

void WaveWindow::updateResize()
{
    if (m_resizeEdges == 0 || maximized()) return;
    const QPoint delta = QCursor::pos() - m_pointerStart;
    int left = m_resizeStart.x();
    int top = m_resizeStart.y();
    int right = left + m_resizeStart.width();
    int bottom = top + m_resizeStart.height();
    if (m_resizeEdges & 1) left = qMin(right - minimumWidth(), left + delta.x());
    if (m_resizeEdges & 2) right = qMax(left + minimumWidth(), right + delta.x());
    if (m_resizeEdges & 4) top = qMin(bottom - minimumHeight(), top + delta.y());
    if (m_resizeEdges & 8) bottom = qMax(top + minimumHeight(), bottom + delta.y());
    setGeometry(left, top, right - left, bottom - top);
}

void WaveWindow::endResize()
{
    m_resizeEdges = 0;
}

void WaveWindow::updateMotionPreference()
{
    bool reduced = false;
#ifdef Q_OS_WIN
    BOOL animations = TRUE;
    if (SystemParametersInfoW(SPI_GETCLIENTAREAANIMATION, 0, &animations, 0)) reduced = !animations;
#endif
    if (m_reducedMotion != reduced) {
        m_reducedMotion = reduced;
        emit stateChanged();
    }
}

bool WaveWindow::nativeEvent(const QByteArray& eventType, void* message, long* result)
{
#ifdef Q_OS_WIN
    const MSG* msg = static_cast<const MSG*>(message);
    if (msg && msg->message == WM_SETTINGCHANGE) updateMotionPreference();
#endif
    return QQuickView::nativeEvent(eventType, message, result);
}
