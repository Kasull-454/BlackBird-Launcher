// SPDX-License-Identifier: GPL-3.0-or-later
#include "blurbehind.h"

#include <KWindowEffects>
#include <QEvent>
#include <QPainterPath>
#include <QRegion>

BlurBehind::BlurBehind(QObject *parent)
    : QObject(parent)
{
    // One request for many changes in a row, after Plasma's own handling of them
    m_timer.setSingleShot(true);
    m_timer.setInterval(0);
    connect(&m_timer, &QTimer::timeout, this, &BlurBehind::apply);
}

BlurBehind::~BlurBehind()
{
    if (m_window) {
        KWindowEffects::enableBlurBehind(m_window, false);
    }
}

QWindow *BlurBehind::window() const
{
    return m_window;
}

void BlurBehind::setWindow(QWindow *window)
{
    if (m_window == window) {
        return;
    }
    if (m_window) {
        m_window->removeEventFilter(this);
        KWindowEffects::enableBlurBehind(m_window, false);
    }
    m_window = window;
    if (m_window) {
        m_window->installEventFilter(this);
    }
    schedule();
    Q_EMIT windowChanged();
}

bool BlurBehind::enabled() const
{
    return m_enabled;
}

void BlurBehind::setEnabled(bool enabled)
{
    if (m_enabled != enabled) {
        m_enabled = enabled;
        schedule();
        Q_EMIT enabledChanged();
    }
}

QRectF BlurBehind::rect() const
{
    return m_rect;
}

void BlurBehind::setRect(const QRectF &rect)
{
    if (m_rect != rect) {
        m_rect = rect;
        schedule();
        Q_EMIT rectChanged();
    }
}

qreal BlurBehind::radius() const
{
    return m_radius;
}

void BlurBehind::setRadius(qreal radius)
{
    if (!qFuzzyCompare(m_radius, radius)) {
        m_radius = radius;
        schedule();
        Q_EMIT radiusChanged();
    }
}

bool BlurBehind::eventFilter(QObject *watched, QEvent *event)
{
    if (watched == m_window) {
        switch (event->type()) {
        case QEvent::Show:
        case QEvent::Expose:
        case QEvent::PlatformSurface:
        case QEvent::Resize:
            schedule();
            break;
        default:
            break;
        }
    }
    return QObject::eventFilter(watched, event);
}

void BlurBehind::schedule()
{
    m_timer.start();
}

void BlurBehind::apply()
{
    if (!m_window) {
        return;
    }
    if (!m_enabled) {
        KWindowEffects::enableBlurBehind(m_window, false);
        return;
    }

    const QRectF area = m_rect.isEmpty() ? QRectF(QPointF(0, 0), m_window->size()) : m_rect;
    QRegion region;
    if (m_radius > 0) {
        QPainterPath path;
        path.addRoundedRect(area, m_radius, m_radius);
        region = QRegion(path.toFillPolygon().toPolygon());
    } else {
        region = QRegion(area.toAlignedRect());
    }
    KWindowEffects::enableBlurBehind(m_window, true, region);
}
