#ifndef DEVICEMANAGER_H
#define DEVICEMANAGER_H

#include <QObject>
#include <QHash>
#include <QThread>
#include <QTimer>
#include "idevicebackend.h"

class DeviceManager : public QObject
{
    Q_OBJECT
public:
    explicit DeviceManager(QObject *parent = nullptr);
    ~DeviceManager() override;

    // 添加并启动设备（自动按协议类型通过工厂创建，并移入通信线程）
    bool addDevice(const DeviceConfig &config);

    // 启动/停止周期轮询
    void startPolling(int intervalMs = 5000);
    void stopPolling();

    // 断开并清理所有设备与线程
    void stopAll();

signals:
    void sigMeterDataReady(const EnergyMeterData &data);
    void sigConnectionStateChanged(int deviceId, bool connected);
    void sigMeterError(int deviceId, const QString &errMsg);

private slots:
    void onPollTimeout();

private:
    QThread *m_commThread = nullptr;
    QTimer *m_pollTimer = nullptr;
    QHash<int, IDeviceBackend *> m_backends; // key: deviceId

};

#endif // DEVICEMANAGER_H
