#pragma once

#include <QObject>
#include <QMatrix4x4>
#include <QSettings>
#include <QSet>
#include <QVariantList>
#include <QVariantMap>
#include <QVector>

class WaveBackend final : public QObject
{
    Q_OBJECT
    Q_PROPERTY(QVariantList visibleCovers READ visibleCovers NOTIFY coversChanged)
    Q_PROPERTY(QVariantMap currentCover READ currentCover NOTIFY selectionChanged)
    Q_PROPERTY(QString query READ query WRITE setQuery NOTIFY stateChanged)
    Q_PROPERTY(int mode READ mode WRITE setMode NOTIFY stateChanged)
    Q_PROPERTY(bool favoritesOnly READ favoritesOnly WRITE setFavoritesOnly NOTIFY stateChanged)
    Q_PROPERTY(int selectedId READ selectedId WRITE setSelectedId NOTIFY selectionChanged)
    Q_PROPERTY(QVariantList favoriteIds READ favoriteIds NOTIFY favoritesChanged)
    Q_PROPERTY(bool motionEnabled READ motionEnabled WRITE setMotionEnabled NOTIFY motionChanged)
    Q_PROPERTY(qreal speed READ speed WRITE setSpeed NOTIFY motionChanged)
    Q_PROPERTY(QString scene READ scene WRITE setScene NOTIFY stateChanged)

public:
    explicit WaveBackend(QObject* parent = nullptr);

    QVariantList visibleCovers() const { return m_visible; }
    QVariantMap currentCover() const;
    QString query() const { return m_query; }
    int mode() const { return m_mode; }
    bool favoritesOnly() const { return m_favoritesOnly; }
    int selectedId() const { return m_selectedId; }
    QVariantList favoriteIds() const;
    bool motionEnabled() const { return m_motionEnabled; }
    qreal speed() const { return m_speed; }
    QString scene() const { return m_scene; }

    void setQuery(const QString& value);
    void setMode(int value);
    void setFavoritesOnly(bool value);
    void setSelectedId(int value);
    void setMotionEnabled(bool value);
    void setSpeed(qreal value);
    void setScene(const QString& value);

    Q_INVOKABLE bool isFavorite(int id) const;
    Q_INVOKABLE void toggleFavorite(int id);
    Q_INVOKABLE void reshuffle();
    Q_INVOKABLE void stepSelection(int direction);
    Q_INVOKABLE void clearFilter();
    Q_INVOKABLE QVariantMap viewBounds(qreal width, qreal height) const;
    Q_INVOKABLE QMatrix4x4 viewMatrix(qreal width, qreal height,
        qreal rotateX, qreal rotateY, qreal rotateZ, qreal scale, qreal perspective) const;

signals:
    void coversChanged();
    void selectionChanged();
    void favoritesChanged();
    void motionChanged();
    void stateChanged();

private:
    void rebuildVisible();
    bool validId(int id) const;

    QSettings m_settings;
    QVariantList m_covers;
    QVariantList m_visible;
    QVector<int> m_order;
    QSet<int> m_favorites;
    QString m_query;
    QString m_scene = QStringLiteral("dusk");
    int m_mode = 0;
    int m_selectedId = -1;
    bool m_favoritesOnly = false;
    bool m_motionEnabled = true;
    qreal m_speed = 1.0;
};
