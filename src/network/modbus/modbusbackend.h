#ifndef MODBUSBACKEND_H
#define MODBUSBACKEND_H

#include <QObject>
#include <QTcpSocket>
#include <QTcpServer>
#include <QDateTime>

// 封装数据结构体，Modbus解析完成后向外输出
struct EnergyMeterData
{
    int devicedId;          // 从站id
    QDateTime collectTime;  //采集时间戳
    double voltage;         // 电压
    double current;         // 电流
    double activePower;     // 有功功率
    double totalEnergy;     // 累积电能
};

class ModbusBackend : public QObject
{
    Q_OBJECT
public:
    explicit ModbusBackend(QObject *parent = nullptr);
    ~ModbusBackend();

    //从站id、起始地址、寄存器数量
    void startReadMeter(quint8 slaveId,quint16 startAddr,quint16 regCnt);

signals:
    // 解析完成向外部抛出数据信息
    void sigMeterDataReady(const EnergyMeterData &data);
    void sigMeterError(QString errMsg);

private slots:
    void onSocketReadyRead();

private:
    QTcpSocket *m_tcpsocket = nullptr;

    // Modbus解析完后 组装结构体
    void parseModusResponse(const QByteArray &rawFrame);
};

#endif // MODBUSBACKEND_H
