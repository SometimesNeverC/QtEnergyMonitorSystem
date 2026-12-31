#include "datastatisticsmodule.h"

DataStatisticsModule::DataStatisticsModule(QObject *parent)
    : QObject{parent}
{

}

void DataStatisticsModule::slotOnRawMeterData(const EnergyMeterData &raw)
{

    // 抛信号：入库
    // emit sigSaveEnergyRecord(raw);
    // 抛信号：UI 刷新实时指标
    emit sigStatUpdate(raw);
}

