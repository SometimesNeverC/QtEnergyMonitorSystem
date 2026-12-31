#include "mainwindow.h"
#include <QDebug>

MainWindow::MainWindow(QWidget *parent)
    : QMainWindow(parent)
{
    initQmlUi();

    initComponent();
}

MainWindow::~MainWindow(){
    // 顺序：先停所有设备采集并回收通信线程，再关数据库
    if (m_deviceManager) {
        m_deviceManager->stopAll();
    }
    if (m_dbbackend) {
        m_dbbackend->closeDB();
    }
}

void MainWindow::initQmlUi()
{
    setWindowTitle("能源监测管理系统");
    setMinimumSize(1120, 640);

    /* 仪表盘按 1600x900 设计，但小屏笔记本（比如 1280x720 缩放 150%）放不下，
       这里按屏幕可用区域取 96%/92%，再居中显示；QML 内部是三栏比例布局，
       窗口小一点只会等比压缩，不会错位。 */
    QScreen *scr = QGuiApplication::primaryScreen();
    if (scr) {
        const QRect avail = scr->availableGeometry();
        const int w = qMin(1600, int(avail.width()  * 0.96));
        const int h = qMin(900,  int(avail.height() * 0.92));
        resize(w, h);
        move(avail.center() - QPoint(w / 2, h / 2));
    } else {
        resize(1600, 900);
    }

    m_show = new MainQmlWidget(this);

    // 必须设成中心部件，否则 QQuickWidget 不会铺满窗口（会停在左上角）
    setCentralWidget(m_show);
}

void MainWindow::initComponent()
{
    // 注册元类型，跨线程信号槽安全
    qRegisterMetaType<RawModbusMeterData>("RawModbusMeterData");
    qRegisterMetaType<EnergyMeterData>("EnergyMeterData");

    m_deviceManager = new DeviceManager(this);
    m_datamodule = new DataStatisticsModule(this);
    m_dbbackend = new DbBackend(this);
    // if(!m_dbbackend->initDB())
    // {
    //     qDebug() << "数据库连接失败";
    //     return;
    // }

    // 初始化信号
    connect(m_deviceManager,&DeviceManager::sigMeterDataReady,
            m_datamodule,&DataStatisticsModule::slotOnRawMeterData);

    // 连接数据库
    connect(m_datamodule,&DataStatisticsModule::sigSaveEnergyRecord,
            m_dbbackend,&DbBackend::slotInsertMeterData);

    // 连接qml界面
    connect(m_datamodule,&DataStatisticsModule::sigStatUpdate,
            m_show,&MainQmlWidget::slotRefreshDashboard);


    connect(m_deviceManager,&DeviceManager::sigConnectionStateChanged,
            this,[](int deviceId,bool connected){
        qDebug() << "设备" << deviceId << (connected ? "已上线" : "已离线");
    });

    connect(m_deviceManager, &DeviceManager::sigMeterError,
            this, [](int deviceId, const QString &err) {
                qDebug() << "设备" << deviceId << "通信异常:" << err;
            });

    // 配置并添加设备
    DeviceConfig meter1;
    meter1.deviceId   = 1;
    meter1.deviceName = QStringLiteral("1号配电柜电表");
    meter1.protocol   = ProtocolType::ModbusTcp;
    meter1.host       = "127.0.0.1";
    meter1.port       = 502;
    meter1.startAddr  = 0;
    meter1.regCount   = 10;

    m_deviceManager->addDevice(meter1);
    m_deviceManager->startPolling(5000);
}

