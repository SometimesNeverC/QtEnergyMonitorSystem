//数据统计
#ifndef DATASTATISTICSMODULE_H
#define DATASTATISTICSMODULE_H

#include <QObject>
#include <QList>
#include <QDebug>
#include "energydatastruct.h"

class DataStatisticsModule : public QObject
{
    Q_OBJECT  

public:
    explicit DataStatisticsModule(QObject *parent = nullptr);

public slots:
    // 接收 modbus 原始数据入口
    void slotOnRawMeterData(const RawModbusMeterData &raw);

signals:
    // 交给 storage 层入库
    void sigSaveEnergyRecord(const EnergyMeterData &rec);
    // 发给 UI/QML 刷新仪表盘实时统计
    void sigStatUpdate(const EnergyMeterData &rec);

private:
    double m_todaySumEnergy = 0.0;
};

#endif // DATASTATISTICSMODULE_H
