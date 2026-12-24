// SPDX-License-Identifier: GPL-3.0-or-later
#pragma once

#include <QObject>
#include <QPointer>
#include <QRectF>
#include <QTimer>
#include <QWindow>
#include <qqmlregistration.h>

// Asks the compositor to blur what is behind a rounded rectangle of a window.
// Plasma only does it for its own dialog background, which the menu doesn't
// use: it draws its own. The request is sent again when the window is shown,
// since Plasma's dialog turns the blur off when it shows a window without
// its background.
class BlurBehind : public QObject
{
    Q_OBJECT
    QML_ELEMENT

    // The window to blur behind
    Q_PROPERTY(QWindow *window READ window WRITE setWindow NOTIFY windowChanged)
    // Off removes the blur
    Q_PROPERTY(bool enabled READ enabled WRITE setEnabled NOTIFY enabledChanged)
    // The part of the window to blur, in its own coordinates; empty = all of it
    Q_PROPERTY(QRectF rect READ rect WRITE setRect NOTIFY rectChanged)
    // Corner radius of that part
    Q_PROPERTY(qreal radius READ radius WRITE setRadius NOTIFY radiusChanged)

public:
    explicit BlurBehind(QObject *parent = nullptr);
    ~BlurBehind() override;

    QWindow *window() const;
    void setWindow(QWindow *window);
    bool enabled() const;
    void setEnabled(bool enabled);
    QRectF rect() const;
    void setRect(const QRectF &rect);
    qreal radius() const;
    void setRadius(qreal radius);

Q_SIGNALS:
    void windowChanged();
    void enabledChanged();
    void rectChanged();
    void radiusChanged();

protected:
    bool eventFilter(QObject *watched, QEvent *event) override;

private:
    void schedule();
    void apply();

    QPointer<QWindow> m_window;
    bool m_enabled = true;
    QRectF m_rect;
    qreal m_radius = 0;
    QTimer m_timer;
};
