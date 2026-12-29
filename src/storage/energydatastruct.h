#ifndef ENERGYDATASTRUCT_H
#define ENERGYDATASTRUCT_H

#include <QObject>
#include <QDateTime>
#include <QDebug>

// 原始服务器响应数据
struct RawModbusMeterData
{
    int deviceId;
    QDateTime collectTime;
    quint16 regVolt;
    quint16 regCurr;
    quint16 regPower;
    quint16 regEnergy;
};

// 封装数据结构体，Modbus解析完成后向外输出
struct EnergyMeterData
{
    int deviceId;          // 从站id
    QDateTime collectTime;  //采集时间戳
    double voltage;         // 电压
    double current;         // 电流
    double activePower;     // 有功功率
    double totalEnergy;     // 累积电能
};

// 重载 qDebug 输出 RawModbusMeterData
inline QDebug operator<<(QDebug debug, const RawModbusMeterData &data)
{
    debug << "RawModbusMeterData{"
          << "deviceId:" << data.deviceId
          << ", collectTime:" << data.collectTime
          << ", regVolt:" << data.regVolt
          << ", regCurr:" << data.regCurr
          << ", regPower:" << data.regPower
          << ", regEnergy:" << data.regEnergy
          << "}";
    return debug;
}

// 重载 qDebug 输出 EnergyMeterData
inline QDebug operator<<(QDebug debug, const EnergyMeterData &data)
{
    debug << "EnergyMeterData{"
          << "deviceId:" << data.deviceId
          << ", collectTime:" << data.collectTime
          << ", voltage(V):" << data.voltage
          << ", current(A):" << data.current
          << ", activePower(kW):" << data.activePower
          << ", totalEnergy(kWh):" << data.totalEnergy
          << "}";
    return debug;
}

Q_DECLARE_METATYPE(RawModbusMeterData)
Q_DECLARE_METATYPE(EnergyMeterData) // Qt信号槽支持自定义结构体

#endif // ENERGYDATASTRUCT_H
