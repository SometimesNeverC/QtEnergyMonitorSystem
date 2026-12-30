#include "mainqmlwidget.h"


MainQmlWidget::MainQmlWidget(QWidget *parent)
    : QWidget(parent)
{
    // 显式初始化名为 htmlResource 的 Qt 资源库（对应 htmlResource.qrc）。
    // AUTORCC 已自动把 qrc 编进 ui_lib 静态库，这里保留 Q_INIT_RESOURCE 是为了
    // 避免静态库中资源在某些链接顺序下未被实例化，导致 qrc:/ 路径找不到文件。
    Q_INIT_RESOURCE(htmlResource);

    // 调试：列出编译进资源的文件，便于确认 index.html / qwebchannel.js 是否打进 qrc
    // qDebug() << ":/ entryList:" << QDir(":/").entryList();
    // qDebug() << ":/html entryList:" << QDir(":/html").entryList();

    setUpQmlUi();

}


MainQmlWidget::~MainQmlWidget()
{
    // delete ui;
}

void MainQmlWidget::setUpQmlUi()
{

    m_quickWidget = new QQuickWidget(this);
    m_quickWidget->setResizeMode(QQuickWidget::SizeRootObjectToView);
    m_quickWidget->setSizePolicy(QSizePolicy::Expanding, QSizePolicy::Expanding);

    // QQuickWidget 默认背景是浅色/透明，大屏界面在窗口缩放的一瞬间会闪白，
    // 这里直接把清屏色设成 QML 底色的深蓝。
    m_quickWidget->setClearColor(QColor(0x02091A));

    QVBoxLayout *layout = new QVBoxLayout(this);
    layout->setContentsMargins(0,0,0,0);
    layout->setSpacing(0);
    layout->addWidget(m_quickWidget);

    // 向 QML 暴露 C++ 对象
    connect(m_quickWidget, &QQuickWidget::statusChanged, this, [this](QQuickWidget::Status s) {
        if (s == QQuickWidget::Ready) {
            QQuickItem *root = m_quickWidget->rootObject();
            if (root) {
                root->setProperty("qmlUi", QVariant::fromValue(this));
            }
        }
    });

    m_quickWidget->setSource(QUrl("qrc:/qml/ui.qml"));

    // 检查 QML 加载错误
    if (m_quickWidget->status() == QQuickWidget::Error) {
        for (const auto &err : m_quickWidget->errors())
            qWarning() << "HTTP QML Error:" << err.toString();
    }

    setWebCannel();
}

void MainQmlWidget::setWebCannel()
{
    // ---- Qt <-> 网页 JavaScript 双向通信通道 ----
    // 给当前页面设置 WebChannel，并向网页注册名为 JSInterface 的对象。
    // 注意：注册对象必须是 QObject 子类；这里把 QWebEngineView 自身暴露给 JS，
    // 网页端通过 window.JSInterface 即可调用其槽函数/读取属性。
    // m_dataStatistics = new DataStatisticsModule;
    // m_webChannel = new QWebChannel(this);
    // m_webChannel->registerObject("JSInterface", m_dataStatistics);
    // ui->widget->page()->setWebChannel(m_webChannel);

    //ui->widget 是 QWebEngineView，它内部封装了 Chromium 浏览器内核。
    //load 告诉内置浏览器内核，发起一次网络请求，去访问这个地址
    // 1. Chromium 内核解析 `http://127.0.0.1:8888/`
    // 2. 发起 TCP 连接，连到我们自己写的 `HttpServer`（QTcpServer）
    // 3. 我们的简易服务收到 GET 请求，从 qrc 资源读出 `html/index.html`
    // 4. 把 html 文本 + 响应头返回给浏览器内核
    // 5. Chromium 拿到 html 之后，解析里面的标签、`<script>`（百度地图 JS、qwebchannel.js）
    // 6. 继续自动发起后续请求：加载地图 JS、瓦片资源，渲染地图
    // ui->widget->load(QUrl(m_httpServer->getUrl()));

    // 页面加载结果，便于在应用输出里排查地图脚本是否加载成功
    // connect(ui->widget, &QWebEngineView::loadFinished, this, [](bool ok) {
    //     qDebug() << "页面加载完成：" << ok;
    // });
}


void MainQmlWidget::slotRefreshDashboard(const EnergyMeterData &rcvData)
{
    qDebug() << rcvData;
}

int MainQmlWidget::deviceId() const {return m_deviceId;}
QDateTime MainQmlWidget::collectTime() const{ return m_collectTime;}
double MainQmlWidget::voltage() const { return m_voltage; }
double MainQmlWidget::current() const { return m_current; }
double MainQmlWidget::activePower() const{ return m_activePower; }
double MainQmlWidget::totalEnergy() const{ return m_totalEnergy; }
