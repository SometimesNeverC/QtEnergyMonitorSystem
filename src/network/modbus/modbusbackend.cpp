#include "modbusbackend.h"

ModbusBackend::ModbusBackend(const DeviceConfig &config, QObject *parent)
    : IDeviceBackend(config, parent)
{
    m_tcpsocket = new QTcpSocket(this);
    m_reconnectTimer = new QTimer(this);

    // 5s尝试一次重连
    m_reconnectTimer->setInterval(5000);

    connect(m_tcpsocket, &QTcpSocket::readyRead,
            this, &ModbusBackend::onSocketReadyRead);
    connect(m_tcpsocket, &QTcpSocket::connected,
            this, &ModbusBackend::onSocketConnected);
    connect(m_tcpsocket, &QTcpSocket::disconnected,
            this, &ModbusBackend::onSocketDisconnected);
    connect(m_tcpsocket, &QTcpSocket::errorOccurred,
            this,&ModbusBackend::onSocketError);

    connect(m_reconnectTimer,&QTimer::timeout,
            this,&ModbusBackend::tryReconnect);

    // m_reconnectTimer->start();
    // tryReconnect();
}

ModbusBackend::~ModbusBackend()
{
    disconnectDevice();
}

void ModbusBackend::connectDevice()
{
    m_recvBuffer.clear();
    if(!m_reconnectTimer->isActive())
        m_reconnectTimer->start();
    tryReconnect();
}

void ModbusBackend::disconnectDevice()
{
    if(m_reconnectTimer->isActive()){
        m_reconnectTimer->stop();
    }
    if(m_tcpsocket->state() != QTcpSocket::UnconnectedState)
        m_tcpsocket->abort();
    m_recvBuffer.clear();
}

bool ModbusBackend::isConnected() const
{
    return m_tcpsocket->state() == QTcpSocket::ConnectedState;
}

void ModbusBackend::pollData()
{
    startReadMeter(static_cast<quint8>(m_config.deviceId),
                   m_config.startAddr,
                   m_config.regCount);
}

void ModbusBackend::startReadMeter(quint8 slaveId,
                                   quint16 startAddr,
                                   quint16 regCnt)
{
    // 是否处于已连接状态
    if (m_tcpsocket->state() != QTcpSocket::ConnectedState)
    {
        emit sigMeterError(m_config.deviceId,"TCP 未连接");
        return;
    }

    ++m_transactionId;
    // 构造协议
    QByteArray frame;
    frame.reserve(12);
    frame.append(static_cast<char>((m_transactionId >> 8) & 0xFF));
    frame.append(static_cast<char>(m_transactionId & 0xFF));// 事务id
    frame.append(static_cast<char>(0x00)); // 协议 ID 高位
    frame.append(static_cast<char>(0x00)); // 协议 ID 低位
    frame.append(static_cast<char>(0x00)); // 长度高位
    frame.append(static_cast<char>(0x06)); // 长度低位（后续 6 字节）
    frame.append(static_cast<char>(slaveId));
    frame.append(static_cast<char>(0x03)); // 读保持寄存器(功能码)
    /* 起始地址和寄存器个数都占用两个字节，所以需要右移八位再与上0xff
     * 得到高位16进制数，最后再得到低位16进制数
    */
    frame.append(static_cast<char>((startAddr >> 8) & 0xff));
    frame.append(static_cast<char>(startAddr & 0xFF));
    // 读取寄存器个数
    frame.append(static_cast<char>((regCnt >> 8) & 0xFF));
    frame.append(static_cast<char>(regCnt & 0xFF));

    m_tcpsocket->write(frame);

}


void ModbusBackend::onSocketReadyRead()
{
    // 接收消息数据
    m_recvBuffer.append(m_tcpsocket->readAll());
    processBuffer();
}

void ModbusBackend::processBuffer()
{
    while(m_recvBuffer.size() >= 6){
        quint16 protocolId = (static_cast<quint8>(m_recvBuffer[2])) << 8 |
                             static_cast<quint8>(m_recvBuffer[3]);
        quint16 mbaplen = (static_cast<quint8>(m_recvBuffer[4])) << 8 |
                          static_cast<quint8>(m_recvBuffer[5]);

        // 异常帧防护：协议ID必须为 0x0000;长度合法范围 2~260
        if(protocolId != 0x0000 || mbaplen < 2 || mbaplen > 260){
            emit sigMeterError(m_config.deviceId,"检测到非法 MBAP 帧头，已清空缓存");
            m_recvBuffer.clear();
            return;
        }

        int totalFrameLen = 6 + mbaplen;
        if(m_recvBuffer.size() < totalFrameLen){
            // 拆包：数据还没有接收完，等待下一次readyRead
            return;
        }

        // 切出完整的一帧并从缓冲区移除（解决粘包）
        QByteArray oneFrame = m_recvBuffer.left(totalFrameLen);
        m_recvBuffer.remove(0,totalFrameLen);

        parseModusResponse(oneFrame);
    }
}

void ModbusBackend::tryReconnect()
{
    if(m_tcpsocket->state() == QTcpSocket::ConnectedState){
        return;
    }
    if(m_tcpsocket->state() == QTcpSocket::ConnectingState){
        return;
    }
    qDebug() << "尝试连接 Modbus Slave" << m_host << m_port;
    m_tcpsocket->connectToHost(QHostAddress(m_host), m_port);
}



/*  处理返回的数据报
 *  响应返回的数据报格式:
 *  事务标识符   2 和请求保持一致，0x0000
 *  协议标识符   2 固定 0x0000
 *  长度字段     2 后面剩余字节总数（单元 ID + 功能码 + 字节计数 + 线圈数据）
 *  单元标识符   1 从站地址，和请求一致，示例 '0x01'
 *  功能码       1 '0x03'
 *  字节计数     1 后续线圈数据字节个数 N
 *  线圈数据     N 线圈状态，低位对应起始线圈
*/
void ModbusBackend::parseModusResponse(const QByteArray &rawFrame)
{
    if(rawFrame.size() < 9){
        emit sigMeterError(m_config.deviceId,"报文长度不足");
        return;
    }

    // 单元标识符
    quint8 slaveId = static_cast<quint8>(rawFrame[6]);
    // 功能码
    quint8 funcCode = static_cast<quint8>(rawFrame[7]);

    if(funcCode != 0x03){
        emit sigMeterError(m_config.deviceId,"收到异常功能码");
        return;
    }

    // 后续线圈数据字节个数 N
    quint8 datalen = static_cast<quint8>(rawFrame[8]);
    if(rawFrame.size() < 9 + datalen || datalen < 6){
        emit sigMeterError(m_config.deviceId,"保持寄存器数据长度不足");
        return;
    }
    qDebug() << "线圈个数(75行)" << datalen;

    auto readReg = [&rawFrame](int offset)-> quint16{
        return static_cast<quint16>((static_cast<quint8>(rawFrame[offset]) << 8) |
                                    static_cast<quint8>(rawFrame[offset + 1]));
    };

    /*  假设0,1,2寄存器分别对应电压、电流、总有功功率
     *  线圈寄存器每个寄存器占 1 位，传输时通常以字节为单位，可读可写（读0x01，写单个寄存器0x05）
     *  离散输入寄存器同线圈寄存器，但是只能读不能写（0x02）
     *  保持寄存器每个寄存器占 2 字节，可读可写（读0x03，写单个寄存器0x06）
     *  输入寄存器每个寄存器占 2 字节，只读（0x04）
    */
    RawModbusMeterData raw;
    raw.deviceId = slaveId;
    raw.collectTime = QDateTime::currentDateTime();
    raw.regVolt   = readReg(9);
    raw.regCurr   = readReg(11);
    raw.regPower  = readReg(13);
    raw.regEnergy = (datalen >= 8) ? readReg(15) : 0;

    // 变比换算（假设寄存器按 0.1 精度存储，后续也可从 m_config.extra 读取系数）
    EnergyMeterData meterData;
    meterData.deviceId    = raw.deviceId;
    meterData.collectTime = raw.collectTime;
    meterData.voltage     = raw.regVolt * 0.1;
    meterData.current     = raw.regCurr * 0.1;
    meterData.activePower = raw.regPower * 0.1;
    meterData.totalEnergy = raw.regEnergy * 0.1;

    emit sigMeterDataReady(meterData);
}

void ModbusBackend::onSocketConnected()
{
    qDebug() << "Modbus 连接成功:" << m_config.host << m_config.port;
    emit sigConnectionStateChanged(m_config.deviceId, true);
}

void ModbusBackend::onSocketDisconnected()
{
    qDebug() << "Modbus 连接断开:" << m_config.host << m_config.port;
    m_recvBuffer.clear();
    emit sigConnectionStateChanged(m_config.deviceId, false);
}

void ModbusBackend::onSocketError(QAbstractSocket::SocketError socketError)
{
    Q_UNUSED(socketError)
    emit sigMeterError(m_config.deviceId, m_tcpsocket->errorString());
}
