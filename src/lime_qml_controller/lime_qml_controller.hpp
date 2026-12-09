#pragma once

#include "structs.hpp"

#include <QObject>
#include <QString>
#include <QVariantList>

#include <atomic>
#include <mutex>
#include <thread>

class LimeQmlController : public QObject
{
	Q_OBJECT

	Q_PROPERTY(QString hostname READ hostname NOTIFY statsChanged)
	Q_PROPERTY(QString uptime READ uptime NOTIFY statsChanged)
	Q_PROPERTY(QString battery READ battery NOTIFY statsChanged)
	Q_PROPERTY(QString kernelVersion READ kernelVersion NOTIFY statsChanged)
	Q_PROPERTY(float cpuUsage READ cpuUsage NOTIFY statsChanged)
	Q_PROPERTY(QVariantList perCoreUsage READ perCoreUsage NOTIFY statsChanged)
	Q_PROPERTY(int cpuTemp READ cpuTemp NOTIFY statsChanged)
	Q_PROPERTY(int cpuFreqMhz READ cpuFreqMhz NOTIFY statsChanged)
	Q_PROPERTY(double netRxBps READ netRxBps NOTIFY statsChanged)
	Q_PROPERTY(double netTxBps READ netTxBps NOTIFY statsChanged)
	Q_PROPERTY(double diskReadBps READ diskReadBps NOTIFY statsChanged)
	Q_PROPERTY(double diskWriteBps READ diskWriteBps NOTIFY statsChanged)
	Q_PROPERTY(float ramUsage READ ramUsage NOTIFY statsChanged)
	Q_PROPERTY(double ramUsedKb READ ramUsedKb NOTIFY statsChanged)
	Q_PROPERTY(double ramTotalKb READ ramTotalKb NOTIFY statsChanged)
	Q_PROPERTY(QVariantList ramPillarHeights READ ramPillarHeights NOTIFY statsChanged)
	Q_PROPERTY(int ramGridSide READ ramGridSide CONSTANT)
	Q_PROPERTY(int ramPillarMax READ ramPillarMax CONSTANT)
	Q_PROPERTY(float gpuUsage READ gpuUsage NOTIFY statsChanged)
	Q_PROPERTY(bool gpuAvailable READ gpuAvailable NOTIFY statsChanged)
	Q_PROPERTY(int gpuFreqMhz READ gpuFreqMhz NOTIFY statsChanged)
	Q_PROPERTY(float gpuMemUsedMiB READ gpuMemUsedMiB NOTIFY statsChanged)

public:
	explicit LimeQmlController(QObject *parent = nullptr);
	~LimeQmlController() override;

	QString hostname() const { return m_hostname; }
	QString uptime() const { return m_uptime; }
	QString battery() const { return m_battery; }
	QString kernelVersion() const { return m_kernelVersion; }
	float cpuUsage() const { return m_cpuUsage; }
	QVariantList perCoreUsage() const { return m_perCoreUsage; }
	int cpuTemp() const { return m_cpuTemp; }
	int cpuFreqMhz() const { return m_cpuFreqMhz; }
	double netRxBps() const { return m_netRxBps; }
	double netTxBps() const { return m_netTxBps; }
	double diskReadBps() const { return m_diskReadBps; }
	double diskWriteBps() const { return m_diskWriteBps; }
	float ramUsage() const { return m_ramUsage; }
	double ramUsedKb() const { return m_ramUsedKb; }
	double ramTotalKb() const { return m_ramTotalKb; }
	QVariantList ramPillarHeights() const { return m_ramPillarHeights; }
	int ramGridSide() const;
	int ramPillarMax() const;
	float gpuUsage() const { return m_gpuUsage; }
	bool gpuAvailable() const { return m_gpuAvailable; }
	int gpuFreqMhz() const { return m_gpuFreqMhz; }
	float gpuMemUsedMiB() const { return m_gpuMemUsedMiB; }

public slots:
	void refresh();

signals:
	void statsChanged();

private:
	void applyState(const STATE &s);

	STATE m_state;
	std::mutex m_mutex;
	std::atomic<bool> m_run{true};
	std::thread m_worker;

	QString m_hostname;
	QString m_uptime;
	QString m_battery;
	QString m_kernelVersion;
	float m_cpuUsage = 0;
	QVariantList m_perCoreUsage;
	int m_cpuTemp = 0;
	int m_cpuFreqMhz = 0;
	double m_netRxBps = 0;
	double m_netTxBps = 0;
	double m_diskReadBps = 0;
	double m_diskWriteBps = 0;
	float m_ramUsage = 0;
	double m_ramUsedKb = 0;
	double m_ramTotalKb = 0;
	QVariantList m_ramPillarHeights;
	float m_gpuUsage = 0;
	bool m_gpuAvailable = false;
	int m_gpuFreqMhz = 0;
	float m_gpuMemUsedMiB = 0;
};
