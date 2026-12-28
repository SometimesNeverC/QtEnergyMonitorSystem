#ifndef MAINWINDOW_H
#define MAINWINDOW_H

#include <QMainWindow>
#include <QWidget>
#include <QVBoxLayout>
#include <QGuiApplication>
#include <QScreen>
#include "mainqmlwidget.h"

class MainWindow : public QMainWindow
{
    Q_OBJECT

public:
    explicit MainWindow(QWidget *parent = nullptr);
    ~MainWindow() override;

private:
    QWidget *m_widget = nullptr;
    QVBoxLayout *mainLayout = nullptr;

    MainQmlWidget *m_show = nullptr;
};
#endif // MAINWINDOW_H
