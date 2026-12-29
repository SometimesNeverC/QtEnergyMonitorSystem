#include "datastatisticsmodule.h"

DataStatisticsModule::DataStatisticsModule(QObject *parent)
    : QObject{parent}
{

}

void DataStatisticsModule::slotOnRawMeterData(const RawModbusMeterData &raw)
{

    EnergyMeterData rec;
    rec.deviceId = raw.deviceId;
    rec.collectTime = raw.collectTime;
    rec.voltage    = raw.regVolt * 0.1;
    rec.current    = raw.regCurr * 0.01;
    rec.activePower= raw.regPower * 0.001;
    rec.totalEnergy= raw.regEnergy * 0.01;


    m_todaySumEnergy += rec.activePower * (5.0 / 3600.0);

    // 抛信号：入库
    // emit sigSaveEnergyRecord(rec);
    // 抛信号：UI 刷新实时指标
    emit sigStatUpdate(rec);
}

