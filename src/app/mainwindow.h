#ifndef MAINWINDOW_H
#define MAINWINDOW_H

#include <QMainWindow>
#include <QGuiApplication>
#include <QScreen>

#include "devicemanager.h"
#include "datastatistics/datastatisticsmodule.h"
#include "db/dbbackend.h"
#include "mainqmlwidget.h"

class MainWindow : public QMainWindow
{
    Q_OBJECT

public:
    explicit MainWindow(QWidget *parent = nullptr);
    ~MainWindow() override;

private:
    void initQmlUi();

    void initComponent();

    DeviceManager *m_deviceManager = nullptr;
    DataStatisticsModule *m_datamodule = nullptr;
    DbBackend *m_dbbackend = nullptr;
    MainQmlWidget *m_show = nullptr;
};
#endif // MAINWINDOW_H
