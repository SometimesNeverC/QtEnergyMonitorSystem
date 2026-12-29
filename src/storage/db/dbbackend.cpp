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
        qDebug() << "数据库已关闭";
    }
    // 移除命名连接，防止残留
    QSqlDatabase::removeDatabase("energy_db_conn");
}

bool DbBackend::slotInsertMeterData(const EnergyMeterData &data)
{
    if(!m_database.isOpen())
    {
        qDebug()<<"数据库未打开";
        return false;
    }
    QSqlQuery query(m_database);
    query.prepare(R"(
        INSERT INTO t_meter_history(device_id,collect_time,voltage,current,active_power,total_energy)
        VALUES(:devid,:ctime,:volt,:curr,:pwr,:e)
    )");
    query.bindValue(":devid",data.deviceId);
    query.bindValue(":ctime",data.collectTime);
    query.bindValue(":volt",data.voltage);
    query.bindValue(":curr",data.current);
    query.bindValue(":pwr",data.activePower);
    query.bindValue(":e",data.totalEnergy);

    if(!query.exec())
    {
        qDebug()<<"插入失败:"<<query.lastError().text();
        return false;
    }
    return true;
}
