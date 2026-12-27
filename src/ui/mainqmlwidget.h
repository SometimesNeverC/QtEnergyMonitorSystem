#ifndef MAINQMLWIDGET_H
#define MAINQMLWIDGET_H

#include <QWidget>
#include <QDebug>
#include <QQuickWidget>
#include <QDir>
#include <QUrl>
#include <QResource>
#include <QVBoxLayout>
#include <QQuickItem>
#include <QQmlError>


namespace Ui {
class MainQmlWidget;
}

class MainQmlWidget : public QWidget
{
    Q_OBJECT


public:
    explicit MainQmlWidget(QWidget *parent = nullptr);
    ~MainQmlWidget();

    void setWebCannel();

private:
    // Ui::MainQmlWidget *ui;
    void setUpQmlUi();

    QQuickWidget *m_quickWidget = nullptr;
};

#endif // MAINQMLWIDGET_H
