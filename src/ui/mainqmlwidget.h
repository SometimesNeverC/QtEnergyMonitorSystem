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
#include <QDateTime>

#include "energydatastruct.h"

namespace Ui {
class MainQmlWidget;
}

class MainQmlWidget : public QWidget
{
    Q_OBJECT
    Q_PROPERTY(int deviceId READ deviceId NOTIFY deviceIdChanged)
    Q_PROPERTY(QDateTime collectTime READ collectTime NOTIFY collectTimeChanged)
    Q_PROPERTY(double voltage READ voltage NOTIFY voltageChanged)
    Q_PROPERTY(double current READ current NOTIFY currentChanged)
    Q_PROPERTY(double activePower READ activePower NOTIFY activePowerChanged)
    Q_PROPERTY(double totalEnergy READ totalEnergy NOTIFY totalEnergyChanged)

public:
    explicit MainQmlWidget(QWidget *parent = nullptr);
    ~MainQmlWidget();

    void setWebCannel();

    // getter
    int deviceId() const;
    QDateTime collectTime() const;
    double voltage() const;
    double current() const;
    double activePower() const;
    double totalEnergy() const;


signals:
    void deviceIdChanged();
    void collectTimeChanged();
    void voltageChanged();
    void currentChanged();
    void activePowerChanged();
    void totalEnergyChanged();


public slots:
    void slotRefreshDashboard(const EnergyMeterData &rcvData);

private:
    // Ui::MainQmlWidget *ui;
    void setUpQmlUi();

    QQuickWidget *m_quickWidget = nullptr;
    EnergyMeterData rcvData;

    int m_deviceId = 1;
    QDateTime m_collectTime = QDateTime::currentDateTime();
    double m_voltage = 0.0;
    double m_current = 0.0;
    double m_activePower = 0.0;
    double m_totalEnergy = 0.0;
};

#endif // MAINQMLWIDGET_H
