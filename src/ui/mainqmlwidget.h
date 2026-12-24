#ifndef MAINQMLWIDGET_H
#define MAINQMLWIDGET_H

#include <QWebEngineHistory>
#include <QWebEngineHistoryItem>
#include <QWebEnginePage>
#include <QWebEngineView>
#include <QtWebEngineWidgets>
#include <QWebChannel>
#include <QWebEnginePage>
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

    QWebChannel *m_webChannel;
};

#endif // MAINQMLWIDGET_H
