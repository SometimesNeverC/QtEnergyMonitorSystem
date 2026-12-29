#include "mainwindow.h"

MainWindow::MainWindow(QWidget *parent)
    : QMainWindow(parent)
{
    initQmlUi();

    initComponent();
}

MainWindow::~MainWindow(){
    if(m_timer){
        m_timer->stop();
    }
    // 顺序：先停采集，再关库，Qt 父子树也会自动回收
    if (m_modbusbackend)
    {
        m_modbusbackend->closeModbus();
    }
    if (m_dbbackend)
    {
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
    qRegisterMetaType<RawModbusMeterData>();
    qRegisterMetaType<EnergyMeterData>();

    m_datamodule = new DataStatisticsModule(this);
    m_modbusbackend = new ModbusBackend(this);
    m_dbbackend = new DbBackend(this);
    // if(!m_dbbackend->initDB())
    // {
    //     qDebug() << "数据库连接失败";
    //     return;
    // }

    // 初始化信号
    connect(m_modbusbackend,&ModbusBackend::sigMeterDataReady,
            m_datamodule,&DataStatisticsModule::slotOnRawMeterData);

    connect(m_datamodule,&DataStatisticsModule::sigSaveEnergyRecord,
            m_dbbackend,&DbBackend::slotInsertMeterData);

    connect(m_datamodule,&DataStatisticsModule::sigStatUpdate,
            m_show,&MainQmlWidget::slotRefreshDashboard);

    connect(m_modbusbackend,&ModbusBackend::sigMeterError,[](QString err){
        qDebug() << "modbus err" << err;
    });

    // 设置定时器
    m_timer = new QTimer(this);
    m_timer->setInterval(5000);

    connect(m_timer,&QTimer::timeout,this,&MainWindow::onTimerPoll);

    // 启动定时器，开始周期轮询
    m_timer->start();
    qDebug() << "Modbus周期采集定时器已启动，周期5s";
}

void MainWindow::onTimerPoll()
{
    // qDebug() << "触发采集";
    m_modbusbackend->startReadMeter(1, 0, 10);
}
