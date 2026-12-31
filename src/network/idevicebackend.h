// 通信层统一抽象接口
#ifndef IDEVICEBACKEND_H
#define IDEVICEBACKEND_H

#include <QObject>
#include <QString>
#include <QVariantMap>
#include "energydatastruct.h"

enum class ProtocolType{
    ModbusTcp,
    Mqtt
};

struct DeviceConfig {
    int deviceId = 1;                   // 设备ID / Modbus 从站地址
    QString deviceName;                 // 设备名称
    ProtocolType protocol = ProtocolType::ModbusTcp;
    QString host = "127.0.0.1";
    quint16 port = 502;
    quint16 startAddr = 0;              // Modbus 起始寄存器地址
    quint16 regCount = 4;               // 读取寄存器个数（电压/电流/功率/电能）
    int pollIntervalMs = 1000;          // 轮询周期
    QVariantMap extra;                  // 协议特有扩展参数（如 MQTT Topic、变比系数）
};

class IDeviceBackend : public QObject{
    Q_OBJECT
public:
    explicit IDeviceBackend(const DeviceConfig &config, QObject *parent = nullptr)
        :QObject(parent),m_config(config){}
    ~IDeviceBackend() override = default;

    virtual void connectDevice() = 0;
    virtual void disconnectDevice() = 0;
    virtual bool isConnected() const = 0;

    // 触发一次采集
    virtual void pollData() = 0;

    int deviceId() const { return m_config.deviceId; }
    ProtocolType protocolType() const { return m_config.protocol; }

signals:
    // 解析完成向外部抛出数据信息
    void sigMeterDataReady(const EnergyMeterData &data);
    void sigConnectionStateChanged(int deviceId, bool connected);
    void sigMeterError(int deviceId, const QString &errMsg);

protected:
    DeviceConfig m_config;
};

#endif // IDEVICEBACKEND_H
