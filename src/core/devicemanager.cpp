#include "devicemanager.h"
#include "backendfactory.h"
#include <QDebug>
#include <QMetaObject>

DeviceManager::DeviceManager(QObject *parent)
    : QObject{parent}
{
    m_commThread = new QThread(this);
    m_commThread->start();

    m_pollTimer = new QTimer(this);
    connect(m_pollTimer,&QTimer::timeout,this,&DeviceManager::onPollTimeout);
}

DeviceManager::~DeviceManager(){
    stopAll();
}

bool DeviceManager::addDevice(const DeviceConfig &config)
{
    if(m_backends.contains(config.deviceId)){
        qWarning() << "设备已存在，deviceId:" << config.deviceId;
        return false;
    }

    // 注意：parent 必须传 nullptr，否则无法调用 moveToThread
    IDeviceBackend *backend = BackendFactory::createBackend(config, nullptr);
    if(!backend){
        qWarning() << "创建协议后端失败，deviceId:" << config.deviceId;
        return false;
    }

    backend->moveToThread(m_commThread);

    // 跨线程信号转发（Qt 自动采用 QueuedConnection，线程安全）
    connect(backend, &IDeviceBackend::sigMeterDataReady,
            this, &DeviceManager::sigMeterDataReady);
    connect(backend, &IDeviceBackend::sigConnectionStateChanged,
            this, &DeviceManager::sigConnectionStateChanged);
    connect(backend, &IDeviceBackend::sigMeterError,
            this, &DeviceManager::sigMeterError);

    m_backends.insert(config.deviceId,backend);

    // 在通信线程中异步触发连接
    QMetaObject::invokeMethod(backend, [backend]() {
        backend->connectDevice();
    }, Qt::QueuedConnection);

    return true;
}

void DeviceManager::startPolling(int intervalMs)
{
    m_pollTimer->start(intervalMs);
    qDebug() << "设备周期采集定时器已启动，周期(ms):" << intervalMs;
}

void DeviceManager::stopPolling()
{
    if (m_pollTimer->isActive()) {
        m_pollTimer->stop();
    }
}

void DeviceManager::stopAll()
{
    stopPolling();

    // 让每个设备在通信线程里面安全销毁
    for(auto it = m_backends.begin(); it != m_backends.end(); ++it){
        IDeviceBackend *backend = it.value();
        QMetaObject::invokeMethod(backend, [backend](){
            backend->disconnectDevice();
            backend->deleteLater();
        },Qt::QueuedConnection);
    }
    m_backends.clear();

    if(m_commThread && m_commThread->isRunning()){
        m_commThread->quit();
        m_commThread->wait();
    }
}

void DeviceManager::onPollTimeout()
{
    for (auto it = m_backends.begin(); it != m_backends.end(); ++it) {
        IDeviceBackend *backend = it.value();
        QMetaObject::invokeMethod(backend, [backend]() {
            if (backend->isConnected()) {
                backend->pollData();
            }
        }, Qt::QueuedConnection);
    }
}
