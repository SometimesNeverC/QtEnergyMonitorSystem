#include "dbbackend.h"

DbBackend::DbBackend(QObject *parent)
    : QObject(parent)
{
}

DbBackend::~DbBackend()
{
    closeDB();
}

bool DbBackend::initDB()
{
    // 使用命名连接，避免默认连接冲突
    m_database = QSqlDatabase::addDatabase("QMYSQL", "energy_db_conn");
    m_database.setDatabaseName("DB_ENERGY");
    m_database.setUserName("root");
    m_database.setPassword("123456");

    if (!m_database.open())
    {
        qDebug() << "数据库打开失败：" << m_database.lastError().text();
        return false;
    }
    qDebug() << "数据库打开成功";
    return true;
}

void DbBackend::closeDB()
{
    if (m_database.isOpen())
    {
        m_database.close();
    }
    // 移除命名连接，防止残留
    QSqlDatabase::removeDatabase("energy_db_conn");
}
