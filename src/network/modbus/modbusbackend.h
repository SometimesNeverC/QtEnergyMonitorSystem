#ifndef MODBUSBACKEND_H
#define MODBUSBACKEND_H

#include "idevicebackend.h"
#include <QTcpSocket>
#include <QDateTime>
#include <QTimer>
#include <QHostAddress>

class ModbusBackend : public IDeviceBackend
{
    Q_OBJECT
public:
    explicit ModbusBackend(const DeviceConfig &config, QObject *parent = nullptr);
    ~ModbusBackend() override;

    void connectDevice() override;
    void disconnectDevice() override;
    bool isConnected() const override;
    void pollData() override;

    //从站id、起始地址、寄存器数量
    void startReadMeter(quint8 slaveId,quint16 startAddr,quint16 regCnt);

private slots:
    void onSocketReadyRead();
    void onSocketConnected();
    void onSocketDisconnected();
    void onSocketError(QAbstractSocket::SocketError socketError);
    // 重连定时器回调
    void tryReconnect();


private:

    void processBuffer();
    // Modbus解析完后 组装结构体
    void parseModusResponse(const QByteArray &rawFrame);

    const QString m_host = "127.0.0.1";
    const quint16 m_port = 502;

    QTcpSocket *m_tcpsocket = nullptr;
    QTimer *m_reconnectTimer = nullptr;
    QByteArray m_recvBuffer;       // TCP 接收缓冲区（解决粘包/拆包）
    quint16 m_transactionId = 0;   // 递增事务 ID
};

#endif // MODBUSBACKEND_H
