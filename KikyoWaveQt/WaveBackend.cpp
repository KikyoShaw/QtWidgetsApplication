#include "WaveBackend.h"

#include <QRandomGenerator>
#include <QRegularExpression>
#include <QStringList>
#include <QtMath>
#include <algorithm>
#include <cmath>

WaveBackend::WaveBackend(QObject* parent)
    : QObject(parent)
{
    const QStringList titles = {
        QStringLiteral("恰好是你"), QStringLiteral("把晚风留住"),
        QStringLiteral("慢慢喜欢你"), QStringLiteral("柔软的时光"),
        QStringLiteral("今天也晴朗"), QStringLiteral("夏日来信"),
        QStringLiteral("在光里相遇"), QStringLiteral("心动的频率"),
        QStringLiteral("一场温柔的梦"), QStringLiteral("晚风的独白"),
        QStringLiteral("好久不见"), QStringLiteral("漫游春日")
    };
    const QStringList moods = {
        QStringLiteral("温柔"), QStringLiteral("清新"), QStringLiteral("心动"),
        QStringLiteral("温柔"), QStringLiteral("清新"), QStringLiteral("夏日"),
        QStringLiteral("心动"), QStringLiteral("心动"), QStringLiteral("夜晚"),
        QStringLiteral("夜晚"), QStringLiteral("回忆"), QStringLiteral("清新")
    };
    for (int index = 0; index < titles.size(); ++index) {
        const int id = index + 1;
        QVariantMap cover;
        cover.insert(QStringLiteral("id"), id);
        cover.insert(QStringLiteral("title"), titles.at(index));
        cover.insert(QStringLiteral("subtitle"), QStringLiteral("本地封面 · %1").arg(id, 2, 10, QLatin1Char('0')));
        cover.insert(QStringLiteral("source"), QStringLiteral("qrc:/covers/%1.jpg").arg(id));
        cover.insert(QStringLiteral("tags"), QStringList{ QStringLiteral("人像"), moods.at(index) });
        m_covers.append(cover);
        m_order.append(index);
    }
    const QVariantList stored = m_settings.value(QStringLiteral("favorites")).toList();
    for (const QVariant& value : stored) {
        bool ok = false;
        const int id = value.toInt(&ok);
        if (ok && validId(id)) m_favorites.insert(id);
    }
    rebuildVisible();
}

bool WaveBackend::validId(int id) const
{
    return id >= 1 && id <= m_covers.size();
}

QVariantMap WaveBackend::currentCover() const
{
    return validId(m_selectedId) ? m_covers.at(m_selectedId - 1).toMap() : QVariantMap();
}

QVariantList WaveBackend::favoriteIds() const
{
    QVariantList result;
    for (int id = 1; id <= m_covers.size(); ++id) {
        if (m_favorites.contains(id)) result.append(id);
    }
    return result;
}

void WaveBackend::rebuildVisible()
{
    QVector<int> ordered = m_order;
    if (m_mode == 2) {
        std::stable_sort(ordered.begin(), ordered.end(), [this](int left, int right) {
            return m_favorites.contains(left + 1) && !m_favorites.contains(right + 1);
        });
    }
    const QStringList terms = m_query.normalized(QString::NormalizationForm_KC)
        .trimmed().toCaseFolded().split(QRegularExpression(QStringLiteral("\\s+")), QString::SkipEmptyParts);
    QVariantList next;
    for (int index : ordered) {
        const QVariantMap cover = m_covers.at(index).toMap();
        const int id = cover.value(QStringLiteral("id")).toInt();
        if (m_favoritesOnly && !m_favorites.contains(id)) continue;
        const QString text = QStringLiteral("%1 %2 %3 %4 %5")
            .arg(cover.value(QStringLiteral("title")).toString())
            .arg(cover.value(QStringLiteral("subtitle")).toString())
            .arg(id).arg(id, 2, 10, QLatin1Char('0'))
            .arg(cover.value(QStringLiteral("tags")).toStringList().join(QLatin1Char(' ')))
            .normalized(QString::NormalizationForm_KC).toCaseFolded();
        bool matches = true;
        for (const QString& term : terms) {
            if (!text.contains(term)) { matches = false; break; }
        }
        if (matches) next.append(cover);
    }
    bool selectionVisible = false;
    for (const QVariant& entry : next) {
        if (entry.toMap().value(QStringLiteral("id")).toInt() == m_selectedId) {
            selectionVisible = true;
            break;
        }
    }
    const int selection = selectionVisible ? m_selectedId
        : next.isEmpty() ? -1 : next.first().toMap().value(QStringLiteral("id")).toInt();
    const bool changed = next != m_visible;
    m_visible = next;
    const bool selectionChangedValue = selection != m_selectedId;
    m_selectedId = selection;
    if (changed) emit coversChanged();
    if (selectionChangedValue) emit selectionChanged();
}

void WaveBackend::setQuery(const QString& value)
{
    if (m_query == value) return;
    m_query = value;
    rebuildVisible();
    emit stateChanged();
}

void WaveBackend::setMode(int value)
{
    value = qBound(0, value, 2);
    if (m_mode == value) return;
    m_mode = value;
    if (value == 1) reshuffle();
    else {
        for (int index = 0; index < m_order.size(); ++index) m_order[index] = index;
        rebuildVisible();
    }
    emit stateChanged();
}

void WaveBackend::setFavoritesOnly(bool value)
{
    if (m_favoritesOnly == value) return;
    m_favoritesOnly = value;
    rebuildVisible();
    emit stateChanged();
}

void WaveBackend::setSelectedId(int value)
{
    if (m_selectedId == value) return;
    for (const QVariant& cover : m_visible) {
        if (cover.toMap().value(QStringLiteral("id")).toInt() == value) {
            m_selectedId = value;
            emit selectionChanged();
            return;
        }
    }
}

void WaveBackend::setMotionEnabled(bool value)
{
    if (m_motionEnabled == value) return;
    m_motionEnabled = value;
    emit motionChanged();
}

void WaveBackend::setSpeed(qreal value)
{
    if (!std::isfinite(value)) return;
    value = qBound(qreal(0.2), value, qreal(3.0));
    if (qFuzzyCompare(m_speed, value)) return;
    m_speed = value;
    emit motionChanged();
}

void WaveBackend::setScene(const QString& value)
{
    if (value != QLatin1String("dusk") && value != QLatin1String("midnight") && value != QLatin1String("forest")) return;
    if (m_scene == value) return;
    m_scene = value;
    emit stateChanged();
}

bool WaveBackend::isFavorite(int id) const
{
    return m_favorites.contains(id);
}

void WaveBackend::toggleFavorite(int id)
{
    if (!validId(id)) return;
    if (m_favorites.contains(id)) m_favorites.remove(id);
    else m_favorites.insert(id);
    m_settings.setValue(QStringLiteral("favorites"), favoriteIds());
    if (m_favoritesOnly || m_mode == 2) rebuildVisible();
    emit favoritesChanged();
}

void WaveBackend::reshuffle()
{
    for (int index = m_order.size() - 1; index > 0; --index) {
        const int other = int(QRandomGenerator::global()->bounded(quint32(index + 1)));
        qSwap(m_order[index], m_order[other]);
    }
    rebuildVisible();
}

void WaveBackend::stepSelection(int direction)
{
    if (m_visible.isEmpty()) return;
    int index = 0;
    for (int item = 0; item < m_visible.size(); ++item) {
        if (m_visible.at(item).toMap().value(QStringLiteral("id")).toInt() == m_selectedId) {
            index = item;
            break;
        }
    }
    index = (index + (direction < 0 ? -1 : 1) + m_visible.size()) % m_visible.size();
    setSelectedId(m_visible.at(index).toMap().value(QStringLiteral("id")).toInt());
}

void WaveBackend::clearFilter()
{
    m_query.clear();
    m_favoritesOnly = false;
    rebuildVisible();
    emit stateChanged();
}

QVariantMap WaveBackend::viewBounds(qreal width, qreal height) const
{
    width = qMax(qreal(1), width);
    height = qMax(qreal(1), height);
    const qreal sx = qSin(qDegreesToRadians(qreal(16)));
    const qreal sy = qSin(qDegreesToRadians(qreal(32)));
    const qreal sz = qSin(qDegreesToRadians(qreal(3)));
    const qreal nz = qCos(qDegreesToRadians(qreal(16))) * qCos(qDegreesToRadians(qreal(32)));
    const qreal depth = sx * height / 2 + sy * width / 2;
    const qreal perspective = qMax(qMax(qreal(1200), qMax(width, height)), 2 * depth / nz);
    // Include scale=1 (the flat endpoint) in the conservative camera envelope.
    const qreal denominator = nz - depth / perspective;
    return {
        { QStringLiteral("width"), qCeil((width + height * sz) / denominator) + 24 },
        { QStringLiteral("height"), qCeil((height + width * (sz + sx * sy)) / denominator) + 24 },
        { QStringLiteral("perspective"), perspective }
    };
}

QMatrix4x4 WaveBackend::viewMatrix(qreal width, qreal height,
    qreal rotateX, qreal rotateY, qreal rotateZ, qreal scale, qreal perspective) const
{
    QMatrix4x4 matrix;
    matrix.translate(float(width / 2), float(height / 2));
    QMatrix4x4 projection;
    projection(3, 2) = float(-1.0 / qMax(qreal(1), perspective));
    matrix *= projection;
    matrix.rotate(float(rotateX), 1, 0, 0);
    matrix.rotate(float(rotateY), 0, 1, 0);
    matrix.rotate(float(rotateZ), 0, 0, 1);
    matrix.scale(float(scale));
    matrix.translate(float(-width / 2), float(-height / 2));
    // This is a projectively transformed 2D wall, not a depth-tested 3D scene.
    // Keep the projected X/Y/W but pass input Z through so z=0 card surfaces
    // remain on the Qt Quick painter plane. Preserve a non-singular 4x4
    // extension of the same 2D homography used for visual and hit coordinates.
    matrix(2, 0) = 0;
    matrix(2, 1) = 0;
    matrix(2, 2) = 1;
    matrix(2, 3) = 0;
    return matrix;
}
