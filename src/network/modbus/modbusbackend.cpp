#include "modbusbackend.h"

ModbusBackend::ModbusBackend(QObject *parent)
    : QObject{parent}
{
    m_tcpsocket = new QTcpSocket(this);
    m_reconnectTimer = new QTimer(this);

    // 5s尝试一次重连
    m_reconnectTimer->setInterval(5000);

    connect(m_tcpsocket,&QTcpSocket::readyRead,
            this,&ModbusBackend::onSocketReadyRead);

    connect(m_reconnectTimer,&QTimer::timeout,
            this,&ModbusBackend::tryReconnect);

    m_reconnectTimer->start();
    tryReconnect();
}

ModbusBackend::~ModbusBackend()
{
    closeModbus();
}

void ModbusBackend::startReadMeter(quint8 slaveId,
                                   quint16 startAddr,
                                   quint16 regCnt)
{
    // 是否处于已连接状态
    if (m_tcpsocket->state() != QTcpSocket::ConnectedState)
    {
        emit sigMeterError("TCP 未连接");
        return;
    }

    // 构造协议
    QByteArray frame;
    frame.append((char)0x00);frame.append((char)0x00); // 事务id
    frame.append((char)0x00);frame.append((char)0x00); // 协议id
    frame.append((char)0x00);frame.append((char)0x06); // 字节长度
    frame.append((char)slaveId); // 单元标识符
    frame.append((char)0x03); // 功能码
    /* 起始地址和寄存器个数都占用两个字节，所以需要右移八位再与上0xff
     * 得到高位16进制数，最后再得到低位16进制数
    */
    frame.append((startAddr >> 8) & 0xff);
    frame.append(startAddr & 0xff);
    // 读取寄存器个数
    frame.append((regCnt >> 8) & 0xff);
    frame.append(regCnt & 0xff);

    m_tcpsocket->write(frame);

}

void ModbusBackend::closeModbus()
{
    m_tcpsocket->deleteLater();
}

void ModbusBackend::onSocketReadyRead()
{
    // 接收消息数据
    QByteArray rcvData = m_tcpsocket->readAll();
    if(rcvData.isEmpty()){
        qDebug() << "数据为空";
        return;
    }
    parseModusResponse(rcvData);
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
        emit sigMeterError("报文长度不足");
        return;
    }

    // 单元标识符
    quint8 slaveId = static_cast<quint8>(rawFrame.at(6));
    // 功能码
    quint8 funcCode = static_cast<quint8>(rawFrame.at(7));

    if(funcCode != 0x03){
        emit sigMeterError("收到异常功能码");
        return;
    }

    // 后续线圈数据字节个数 N
    quint8 datalen = static_cast<quint8>(rawFrame.at(8));
    qDebug() << "线圈个数(75行)" << datalen;

    /*  假设0,1,2寄存器分别对应电压、电流、总有功功率
     *  线圈寄存器每个寄存器占 1 位，传输时通常以字节为单位，可读可写（读0x01，写单个寄存器0x05）
     *  离散输入寄存器同线圈寄存器，但是只能读不能写（0x02）
     *  保持寄存器每个寄存器占 2 字节，可读可写（读0x03，写单个寄存器0x06）
     *  输入寄存器每个寄存器占 2 字节，只读（0x04）
    */
    quint16 regVoltage = (quint8)rawFrame[9] <<8 | (quint8)rawFrame[10];
    quint16 regCurrent = (quint8)rawFrame[11]<<8 | (quint8)rawFrame[12];
    quint16 regPower = (quint8)rawFrame[13]<<8 | (quint8)rawFrame[14];

    RawModbusMeterData meterData;
    meterData.deviceId = slaveId;
    meterData.collectTime = QDateTime::currentDateTime();
    meterData.regVolt = regVoltage;    // 电表变比换算
    meterData.regCurr = regCurrent;
    meterData.regPower = regPower;
    meterData.regEnergy = 0;

    emit sigMeterDataReady(meterData);
}

