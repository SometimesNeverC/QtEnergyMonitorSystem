#ifndef MAINWINDOW_H
#define MAINWINDOW_H

#include <QMainWindow>
#include <QWidget>
#include <QVBoxLayout>
#include <QGuiApplication>
#include <QScreen>
#include <QTimer>

#include "datastatistics/datastatisticsmodule.h"
#include "modbus/modbusbackend.h"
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

    void onTimerPoll();

    QWidget *m_widget = nullptr;
    QVBoxLayout *mainLayout = nullptr;

    DataStatisticsModule *m_datamodule = nullptr;
    ModbusBackend *m_modbusbackend = nullptr;
    DbBackend *m_dbbackend = nullptr;
    MainQmlWidget *m_show = nullptr;

    QTimer *m_timer = nullptr;
};
#endif // MAINWINDOW_H
