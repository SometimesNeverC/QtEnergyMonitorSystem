#ifndef DBBACKEND_H
#define DBBACKEND_H

#include <QObject>
#include <QSqlDatabase>
#include <QSqlQuery>
#include <QDebug>
#include <QSqlError>
#include "energydatastruct.h"

class DbBackend : public QObject
{
    Q_OBJECT

public:
    explicit DbBackend(QObject *parent = nullptr);
    ~DbBackend();

    bool initDB();
    void closeDB();
public slots:
    // 接收Modbus发过来的数据，执行数据库插入
    bool slotInsertMeterData(const EnergyMeterData& data);

private:
    QSqlDatabase m_database;
};

#endif // DBBACKEND_H
