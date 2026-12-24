#include "mainwindow.h"

MainWindow::MainWindow(QWidget *parent)
    : QMainWindow(parent)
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

MainWindow::~MainWindow() = default;
