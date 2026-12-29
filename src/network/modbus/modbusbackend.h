#ifndef MODBUSBACKEND_H
#define MODBUSBACKEND_H

#include <QObject>
#include <QTcpSocket>
#include <QTcpServer>
#include <QDateTime>
#include "energydatastruct.h"
#include <QTimer>


class ModbusBackend : public QObject
{
    Q_OBJECT
public:
    explicit ModbusBackend(QObject *parent = nullptr);
    ~ModbusBackend();

    //从站id、起始地址、寄存器数量
    void startReadMeter(quint8 slaveId,quint16 startAddr,quint16 regCnt);

    void closeModbus();

signals:
    // 解析完成向外部抛出数据信息
    void sigMeterDataReady(const RawModbusMeterData &data);
    void sigMeterError(QString errMsg);

private slots:
    void onSocketReadyRead();
    // 重连定时器回调
    void tryReconnect();


private:
    // Modbus解析完后 组装结构体
    void parseModusResponse(const QByteArray &rawFrame);

    QTcpSocket *m_tcpsocket = nullptr;
    QTimer *m_reconnectTimer = nullptr;
    const QString m_host = "127.0.0.1";
    const quint16 m_port = 502;

};

#endif // MODBUSBACKEND_H
