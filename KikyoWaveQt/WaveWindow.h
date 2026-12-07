#pragma once

#include <QPoint>
#include <QQuickView>
#include <QRect>

class WaveWindow final : public QQuickView
{
    Q_OBJECT
    Q_PROPERTY(bool maximized READ maximized NOTIFY stateChanged)
    Q_PROPERTY(bool minimized READ minimized NOTIFY stateChanged)
    Q_PROPERTY(bool reducedMotion READ reducedMotion NOTIFY stateChanged)

public:
    explicit WaveWindow(QWindow* parent = nullptr);
    bool maximized() const;
    bool minimized() const;
    bool reducedMotion() const { return m_reducedMotion; }

    Q_INVOKABLE void minimizeWindow();
    Q_INVOKABLE void toggleMaximize();
    Q_INVOKABLE void closeWindow();
    Q_INVOKABLE void beginWindowDrag();
    Q_INVOKABLE void updateWindowDrag();
    Q_INVOKABLE void endWindowDrag();
    // Edge bits: left=1, right=2, top=4, bottom=8.
    Q_INVOKABLE void beginResize(int edges);
    Q_INVOKABLE void updateResize();
    Q_INVOKABLE void endResize();

signals:
    void stateChanged();

protected:
    bool nativeEvent(const QByteArray& eventType, void* message, long* result) override;

private:
    void updateMotionPreference();
    QPoint m_pointerStart;
    QPoint m_windowStart;
    QRect m_resizeStart;
    int m_resizeEdges = 0;
    bool m_dragging = false;
    bool m_reducedMotion = false;
};
