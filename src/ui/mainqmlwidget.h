#ifndef MAINQMLWIDGET_H
#define MAINQMLWIDGET_H

#include <QWidget>
#include <QDebug>
#include <QQuickWidget>
#include <QDir>
#include <QUrl>
#include <QResource>
#include <QVBoxLayout>
#include <QQuickItem>
#include <QQmlError>

#include "energydatastruct.h"

namespace Ui {
class MainQmlWidget;
}

class MainQmlWidget : public QWidget
{
    Q_OBJECT
    // Q_PROPERTY(type name READ name WRITE setName NOTIFY nameChanged FINAL)

public:
    explicit MainQmlWidget(QWidget *parent = nullptr);
    ~MainQmlWidget();

    void setWebCannel();

public slots:
    void slotRefreshDashboard(const EnergyMeterData &rcvData);

private:
    // Ui::MainQmlWidget *ui;
    void setUpQmlUi();

    QQuickWidget *m_quickWidget = nullptr;
    EnergyMeterData rcvData;
};

#endif // MAINQMLWIDGET_H
