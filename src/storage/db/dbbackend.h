#ifndef DBBACKEND_H
#define DBBACKEND_H

#include <QObject>
#include <QSqlDatabase>
#include <QSqlQuery>
#include <QDebug>
#include <QSqlError>

class DbBackend : public QObject
{
    Q_OBJECT

public:
    explicit DbBackend(QObject *parent = nullptr);
    ~DbBackend();

    bool initDB();
    void closeDB();

private:
    QSqlDatabase m_database;
};

#endif // DBBACKEND_H
